# projekappsatu

A new Flutter project.

## Setup

Salin `env.example.json` menjadi `env.json`, lalu isi `SUPABASE_URL` dan
`SUPABASE_ANON_KEY` sesuai project Supabase kamu (Settings > API di dashboard
Supabase). `env.json` tidak ikut di-commit ke git.

Jalankan dengan:

```
flutter run --dart-define-from-file=env.json
```

## Reset password

Fitur reset password memakai deep link berikut:

```
com.example.projekappsatu://reset-password
```

Tambahkan URL tersebut ke daftar **Redirect URLs** di Supabase Dashboard
(Authentication > URL Configuration). Email reset akan membuka kembali aplikasi;
pengguna kemudian dapat membuat password baru di halaman reset.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
