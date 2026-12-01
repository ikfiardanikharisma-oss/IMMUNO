# Immuno

Aplikasi mobile komunitas untuk penyintas penyakit autoimun: ruang aman untuk bercerita, saling mendukung, bergabung di Ruang, ikut event, berteman, dan berkirim pesan.
*Bersama, lebih kuat.*

> Proyek akhir semester — <Pemograman Aplikasi Bergerak>
> Pembuat: <Ikfi Ardani Khariasma> (<24051214165>)

## Status
Sedang dikerjakan. Lihat progres tiap tahap di [`docs/PROGRESS.md`](docs/PROGRESS.md) dan catatan harian di [`docs/logs/`](docs/logs/).

| Tahap | Status |
|---|---|
| Fondasi Flutter + tema | 🔄 |
| UI Autentikasi & Onboarding | ⬜ |
| UI Beranda & Postingan | ⬜ |
| UI Komunitas | ⬜ |
| UI Teman, Profil, Pesan | ⬜ |
| Backend + Database | ⬜ |
| Integrasi & Deploy | ⬜ |

## Fitur
- Akun dengan username samaran (identitas asli tidak ditampilkan)
- Postingan "Butuh Didengar" / "Butuh Saran", opsi anonim, foto/video
- Reaksi (Peluk, Semangat) dan komentar
- Ruang komunitas: postingan, event, anggota, aturan
- Pertemanan dan chat antar teman
- Notifikasi, pengaturan privasi, laporkan konten

## Tech Stack
- **Mobile:** Flutter (Dart), Riverpod, go_router
- **Backend:** Node.js, Express, TypeScript, Prisma
- **Database:** MySQL
- **Alat:** Git/GitHub, Postman, Antigravity IDE

## Struktur Repo
```
app/        Aplikasi Flutter
backend/    REST API (menyusul)
docs/       Log harian, screenshot, ERD, dokumentasi API
design/     Referensi desain (opsional)
```
Dokumen acuan: [`00_MASTER_CONTEXT.md`](00_MASTER_CONTEXT.md) dan [`DESIGN.md`](DESIGN.md).

## Cara Menjalankan (Aplikasi)
```bash
cd app
flutter pub get
flutter run
```
Butuh emulator Android atau HP dengan USB debugging aktif.

## Akun Demo
Data masih dummy (fiktif).
- Username: `kupu_ungu`
- Kata sandi: `<isi sesuai yang dibuat agent>`

## Screenshot
_(Tambahkan setelah UI jadi: `docs/screenshots/...`)_

## Catatan
Aplikasi ini bukan layanan medis. Semua data pada demo adalah data fiktif.