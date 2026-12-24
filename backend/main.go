// Backend demo NetKu: data disimpan di memori, hanya untuk pengembangan.
package main

import (
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"log"
	"net/http"
	"os"
	"strings"
	"sync"
	"time"
)

type Plan struct {
	Name       string `json:"name"`
	SpeedMbps  int    `json:"speed_mbps"`
	PriceIDR   int    `json:"price_idr"`
	ActiveTill string `json:"active_until"`
}

type Invoice struct {
	ID     string `json:"id"`
	Period string `json:"period"`
	Amount int    `json:"amount"`
	Paid   bool   `json:"paid"`
}

type Ticket struct {
	ID          int    `json:"id"`
	Subject     string `json:"subject"`
	Description string `json:"description"`
	Status      string `json:"status"`
	CreatedAt   string `json:"created_at"`
}

type server struct {
	mu      sync.Mutex
	tokens  map[string]bool
	tickets []Ticket
}

func writeJSON(w http.ResponseWriter, code int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(code)
	_ = json.NewEncoder(w).Encode(v)
}

func fail(w http.ResponseWriter, code int, msg string) {
	writeJSON(w, code, map[string]string{"error": msg})
}

func decode(w http.ResponseWriter, r *http.Request, v any) bool {
	r.Body = http.MaxBytesReader(w, r.Body, 1<<16)
	if err := json.NewDecoder(r.Body).Decode(v); err != nil {
		fail(w, http.StatusBadRequest, "format data tidak valid")
		return false
	}
	return true
}

func (s *server) login(w http.ResponseWriter, r *http.Request) {
	var in struct{ Email, Password string }
	if !decode(w, r, &in) {
		return
	}
	// Akun demo. Aplikasi sungguhan wajib memakai database dan password ter-hash.
	if in.Email != "demo@netku.test" || in.Password != "demo123" {
		fail(w, http.StatusUnauthorized, "email atau password salah")
		return
	}
	b := make([]byte, 24)
	if _, err := rand.Read(b); err != nil {
		fail(w, http.StatusInternalServerError, "gagal membuat sesi")
		return
	}
	token := hex.EncodeToString(b)
	s.mu.Lock()
	s.tokens[token] = true
	s.mu.Unlock()
	writeJSON(w, http.StatusOK, map[string]string{"token": token})
}

func (s *server) auth(next http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		token, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
		s.mu.Lock()
		valid := ok && s.tokens[token]
		s.mu.Unlock()
		if !valid {
			fail(w, http.StatusUnauthorized, "sesi tidak valid, silakan login ulang")
			return
		}
		next(w, r)
	}
}

func (s *server) plan(w http.ResponseWriter, _ *http.Request) {
	writeJSON(w, http.StatusOK, Plan{"Rumah 30", 30, 250000, "2027-01-10"})
}

func (s *server) invoices(w http.ResponseWriter, _ *http.Request) {
	writeJSON(w, http.StatusOK, []Invoice{
		{"INV-2026-12", "Desember 2026", 250000, false},
		{"INV-2026-11", "November 2026", 250000, true},
	})
}

func (s *server) listTickets(w http.ResponseWriter, _ *http.Request) {
	s.mu.Lock()
	out := append([]Ticket{}, s.tickets...)
	s.mu.Unlock()
	writeJSON(w, http.StatusOK, out)
}

func (s *server) createTicket(w http.ResponseWriter, r *http.Request) {
	var in Ticket
	if !decode(w, r, &in) {
		return
	}
	in.Subject = strings.TrimSpace(in.Subject)
	in.Description = strings.TrimSpace(in.Description)
	if in.Subject == "" || in.Description == "" {
		fail(w, http.StatusBadRequest, "judul dan deskripsi wajib diisi")
		return
	}
	s.mu.Lock()
	in.ID = len(s.tickets) + 1
	in.Status = "open"
	in.CreatedAt = time.Now().Format(time.RFC3339)
	s.tickets = append(s.tickets, in)
	s.mu.Unlock()
	writeJSON(w, http.StatusCreated, in)
}

func newHandler() http.Handler {
	s := &server{tokens: map[string]bool{}}
	mux := http.NewServeMux()
	mux.HandleFunc("POST /api/login", s.login)
	mux.HandleFunc("GET /api/plan", s.auth(s.plan))
	mux.HandleFunc("GET /api/invoices", s.auth(s.invoices))
	mux.HandleFunc("GET /api/tickets", s.auth(s.listTickets))
	mux.HandleFunc("POST /api/tickets", s.auth(s.createTicket))
	return mux
}

func main() {
	addr := os.Getenv("ADDR")
	if addr == "" {
		addr = "127.0.0.1:8080"
	}
	srv := &http.Server{Addr: addr, Handler: newHandler(), ReadHeaderTimeout: 5 * time.Second}
	log.Printf("NetKu API di http://%s", addr)
	log.Fatal(srv.ListenAndServe())
}
