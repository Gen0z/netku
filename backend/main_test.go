package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func call(h http.Handler, method, path, token, body string) *httptest.ResponseRecorder {
	r := httptest.NewRequest(method, path, strings.NewReader(body))
	if token != "" {
		r.Header.Set("Authorization", "Bearer "+token)
	}
	w := httptest.NewRecorder()
	h.ServeHTTP(w, r)
	return w
}

func TestFlow(t *testing.T) {
	h := newHandler()
	if c := call(h, "GET", "/api/plan", "", "").Code; c != 401 {
		t.Fatalf("tanpa token: %d", c)
	}
	if c := call(h, "POST", "/api/login", "", `{"email":"demo@netku.test","password":"x"}`).Code; c != 401 {
		t.Fatalf("password salah: %d", c)
	}
	w := call(h, "POST", "/api/login", "", `{"email":"demo@netku.test","password":"demo123"}`)
	var out map[string]string
	if err := json.Unmarshal(w.Body.Bytes(), &out); err != nil || out["token"] == "" {
		t.Fatalf("login gagal: %s", w.Body)
	}
	tok := out["token"]
	for _, p := range []string{"/api/plan", "/api/invoices", "/api/tickets"} {
		if c := call(h, "GET", p, tok, "").Code; c != 200 {
			t.Fatalf("%s: %d", p, c)
		}
	}
	if c := call(h, "POST", "/api/tickets", tok, `{"subject":" ","description":"a"}`).Code; c != 400 {
		t.Fatalf("validasi: %d", c)
	}
	if c := call(h, "POST", "/api/tickets", tok, `{"subject":"LOS merah","description":"Sejak pagi"}`).Code; c != 201 {
		t.Fatalf("buat tiket: %d", c)
	}
}
