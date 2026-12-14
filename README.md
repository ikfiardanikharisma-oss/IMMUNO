# Immuno

Aplikasi mobile komunitas untuk penyintas dan pejuang kondisi autoimun — tempat berbagi cerita, saling mendengarkan, dan memberi dukungan secara aman dan nyaman.

## Fitur

### Sudah Berjalan (Terhubung ke Backend API)
- **Autentikasi & Onboarding**: Daftar akun, masuk (email/username), lupa/reset kata sandi, pilih Ruang awal, dan keluar (`logout`).
- **Beranda & Postingan**: Feed `Untukmu`, `Ruang saya`, dan filter per Ruang dengan paginasi cursor; buat postingan (`Butuh Didengar` / `Butuh Saran`), postingan anonim, serta reaksi **Peluk** & **Semangat** (optimistis).
- **Detail Postingan & Komentar**: Daftar komentar dengan paginasi cursor, kirim komentar sesuai aturan `DIDENGAR`/`SARAN`, dan hapus komentar milik sendiri.
- **Komunitas**: Tab `Ruang saya` dan `Jelajahi`, pencarian Ruang, gabung Ruang, serta halaman Detail Ruang.
- **Bookmark / Tersimpan & Pencarian**: Simpan postingan ke daftar Tersimpan (`GET /bookmarks`), serta cari cerita dan hashtag (`GET /search`).
- **Teman & Profil**: Daftar teman, permintaan masuk/keluar, cari pengguna, profil pengguna lain (4 kondisi tombol + blokir dua arah), dan layar Profil dengan akses ke Tersimpan.

### Tahap Pengembangan Berikutnya
- Chat 1-lawan-1 antar teman, notifikasi realtime, halaman Event Ruang, pelaporan konten, unggah media foto/video, serta pengaturan & privasi lanjutan.

## Tech Stack
- **Mobile (`app/`)**: Flutter, Dart, Riverpod (`flutter_riverpod`), `go_router`, `dio`, `flutter_secure_storage`, `google_fonts` (Plus Jakarta Sans), `lucide_icons_flutter`.
- **Backend (`backend/`)**: Node.js, TypeScript, Express 5, Prisma ORM, MySQL, Zod, JWT (`jsonwebtoken`), `bcryptjs`.

## Arsitektur
- **Flutter**: `Screen` → `Provider (Riverpod)` → `Repository (Api* / Mock*)` → `Model`
- **Backend**: `Route` → `Controller` → `Service` → `Prisma (MySQL)`

## Struktur Folder
```text
IMMUNO/
├── app/          # Aplikasi Flutter (lib/core, lib/data, lib/providers, lib/features)
├── backend/      # REST API Express + TypeScript + Prisma
├── docs/         # Dokumentasi API, ERD, progres, dan log harian
└── document/     # Dokumen konteks & acuan desain proyek
```

## Cara Menjalankan

### Prasyarat
- MySQL lokal berjalan (mis. melalui **XAMPP** atau **Laragon**) dengan database kosong bernama `immuno`.
- Node.js (disarankan LTS) dan Flutter SDK.

### 1. Backend (`backend/`)
1. Masuk ke folder `backend/` dan pasang dependensi:
   ```bash
   npm install
   ```
2. Salin `backend/.env.example` menjadi `backend/.env`, lalu sesuaikan `DATABASE_URL` dan `JWT_SECRET` (jangan gunakan nilai default di produksi).
3. Jalankan migrasi dan seed database:
   ```bash
   npm run db:migrate
   npm run db:seed
   ```
   _(Untuk reset ulang database dari awal: `npm run db:reset`)_
4. Jalankan server pengembangan:
   ```bash
   npm run dev
   ```
   Server berjalan di `http://localhost:3000/api/v1`.

### 2. Aplikasi Flutter (`app/`)
1. Masuk ke folder `app/` dan pasang dependensi:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi (secara default terhubung ke backend API):
   ```bash
   flutter run -d chrome
   ```
   Untuk menjalankan dengan data dummy lokal (tanpa backend):
   ```bash
   flutter run -d chrome --dart-define=USE_MOCK_API=true
   ```

## Akun Demo Seed
- **Username**: `kupu_ungu`
- **Kata sandi**: `Immuno123`

## Dokumentasi Terkait
- [Dokumentasi API (`docs/api.md`)](docs/api.md)
- [Diagram ERD (`docs/erd.md`)](docs/erd.md)
