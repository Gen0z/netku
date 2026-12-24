# NetKu

Aplikasi pelanggan internet (fiktif) untuk portofolio: login, info paket, tagihan, dan tiket gangguan.

**Stack:** Flutter, BLoC (Cubit), REST/JSON, backend Go (stdlib).

## Arsitektur

    app/lib/
      domain/        model dan kontrak repository
      data/          implementasi repository (REST API)
      core/          HTTP client, format
      presentation/  cubit dan halaman

## Menjalankan

Backend:

    cd backend
    go test ./...
    go run .

Aplikasi (folder android/ dan ios/ dibuat oleh Flutter):

    cd app
    flutter create --platforms=android,ios --org com.example --project-name netku .
    flutter pub get
    flutter test
    flutter run

`flutter create` juga membuat `test/widget_test.dart` bawaan yang tidak cocok; hapus file itu.

Sebelum `flutter run` di Android:

1. Di `android/app/src/debug/AndroidManifest.xml`, tambahkan
   `<application android:usesCleartextTraffic="true"/>` agar HTTP lokal diizinkan (hanya debug).
2. Di `android/app/src/main/AndroidManifest.xml`, tambahkan
   `<uses-permission android:name="android.permission.INTERNET"/>` untuk build rilis.

Simulator iOS: `flutter run --dart-define=API_URL=http://localhost:8080`

HP fisik: jalankan backend dengan `ADDR=0.0.0.0:8080 go run .` (hanya di jaringan tepercaya), lalu
`flutter run --dart-define=API_URL=http://IP_KOMPUTER:8080`

Akun demo: `demo@netku.test` / `demo123`

[screenshots/login.jpg]
[screenshots/login1.jpg]
[screenshots/login2.jpg]


## Batasan

Data backend ada di memori (hilang saat restart) dan akunnya hanya demo.
