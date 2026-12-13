# Progres Proyek — Immuno

Acuan: [`00_MASTER_CONTEXT.md`](../document/00_MASTER_CONTEXT.md) · [`DESIGN.md`](../document/DESIGN.md)

## Ringkasan Tahap

| Tahap | Nama | Status |
|---|---|---|
| 0 | Setup Proyek | ✅ |
| 1 | Database | 🔄 |
| 2 | Backend Dasar dan Auth | 🔄 |
| 3 | Fondasi Flutter dan Tema | ✅ |
| 4 | Autentikasi dan Onboarding (UI Dummy) | ✅ |
| 5 | Beranda dan Postingan (UI Dummy) | ✅ |
| 6 | Komunitas / Ruang (UI Dummy) | ⬜ |
| 7 | Teman dan Profil (UI Dummy) | ⬜ |
| 8 | Pesan dan Notifikasi (UI Dummy) | ⬜ |
| 9 | Pengaturan, Privasi, Laporkan (UI Dummy) | ⬜ |
| 10 | Testing dan Polish | ⬜ |
| 11 | Deploy dan Dokumentasi | ⬜ |

## Daftar Tugas (Checklist)

### Tahap 0.4 & Tahap 1 — Setup Backend dan Database MySQL
- [x] T0.4 Setup `backend/` (`npm init`, TypeScript strict, Express, `config.ts`, `app.ts`, `server.ts`, `GET /api/v1/health`, `.gitignore`, `.env.example`, `.env`)
- [x] T1.1 Diagram ERD di `docs/erd.md`
- [x] T1.2 `backend/prisma/schema.prisma` (23 model + enum + relasi + constraint) & `prisma validate` / `prisma generate`
- [ ] T1.3 Migrasi `prisma migrate dev --name init` *(tertunda: MySQL lokal di port 3306 belum berjalan)*
- [ ] T1.4 Eksekusi `prisma/seed.ts` (`db:reset`) *(kode `seed.ts` + `seedData.ts` + `seedPostsData.ts` sudah siap dan lulus typecheck; menunggu MySQL aktif)*

### Tahap 2 — Backend Dasar dan Auth (kode siap; menunggu uji live terhadap MySQL)
- [x] T2.1 Infrastruktur env (`zod`), CORS, helmet, error handler, format respons standar, rate limit
- [x] T2.2 Middleware validasi `zod` & `requireAuth` (JWT)
- [x] T2.3 `POST /api/v1/auth/register` (transaksi User + Profile + UserSettings + ProfileCondition)
- [x] T2.4 `POST /api/v1/auth/login` & `GET /api/v1/auth/me`
- [x] T2.5 `POST /api/v1/auth/forgot-password` & `POST /api/v1/auth/reset-password`
- [x] T2.6 `PATCH /api/v1/auth/password`
- [x] T2.7 `GET /api/v1/rooms` & `POST /api/v1/rooms/join`
- [x] T2.8 `docs/postman_collection.json`, `docs/api.md`, dan `backend/README.md`

### Tahap 3 — Fondasi Flutter dan Tema
- [x] T3.1 Install paket dasar (`flutter_riverpod`, `go_router`, `google_fonts`, `lucide_icons_flutter`, `intl`, `timeago`, `shared_preferences`) & struktur `lib/`
- [x] T3.2 Tema dari `DESIGN.md`: `app_colors`, `app_text_styles`, `app_spacing`, `app_radius`, `app_theme`
- [x] T3.3 Widget reusable (`DESIGN.md` Bagian 6) + header & bottom nav shell
- [x] T3.4 Router (`go_router`) + semua rute Bagian 3 Master Context + shell bottom nav 5 posisi
- [x] T3.5 Lapisan data dummy (models, repositories, mock data, providers) sesuai pengecualian sesi prototipe UI
- [x] T3.6 Layar `Gallery` (`/gallery`) memajang seluruh widget reusable

### Tahap 4 — Autentikasi dan Onboarding (UI Dummy)
- [x] T4.1 Splash Screen
- [x] T4.2 Login Screen
- [x] T4.3 Daftar Screen
- [x] T4.4 Lupa Kata Sandi Screen
- [x] T4.5 Pilih Ruang Onboarding Screen
- [x] T4.6 Sesi dummy (memori / `shared_preferences`)

### Tahap 5 — Beranda dan Postingan (UI Dummy)
- [x] T5.1 Beranda + chip filter + `PostCard` variasi + pull-to-refresh
- [x] T5.2 Tulis Postingan + pilihan ruang, jenis, anonim
- [x] T5.3 Detail Postingan + komentar (aturan D-04)
- [x] T5.4 Reaksi Peluk/Semangat
- [x] T5.5 Suka komentar
- [x] T5.6 Tersimpan / Bookmark
- [x] T5.7 Cari (tab, riwayat lokal, topik populer) & cek D-01/D-02/D-04 + unit test

### Tahap 6 — Komunitas / Ruang (UI Dummy)
- [ ] T6.1 Komunitas: tab Ruang saya & Jelajahi
- [ ] T6.2 Gabung/keluar Ruang & switch notifikasi
- [ ] T6.3 Halaman Ruang: Postingan (+ Disematkan)
- [ ] T6.4 Tab Anggota & Aturan
- [ ] T6.5 Tab Event & Detail Event

### Tahap 7–9 — Teman, Profil, Pesan, Notifikasi, Pengaturan (UI Dummy)
- [ ] T7.1–T7.6 Teman (Rekomendasi, Teman saya, Permintaan), Profil Orang Lain (4 kondisi), Profil Saya, Edit Profil
- [ ] T8.2–T8.6 Daftar Pesan, Layar Chat, Notifikasi, Lencana header
- [ ] T9.1–T9.5 Pengaturan, Privasi & Keamanan, Akun Diblokir, Laporkan, Info statis

## Catatan
- **Pengecualian sementara (sesi prototipe UI):** Sebelum backend (Tahap 1–2) dibangun, prototipe UI Tahap 3–9 menggunakan **data dummy** melalui lapisan abstraksi `data/models/`, `data/repositories/` (interface + `Mock*Repository` dengan simulasi jeda 300–600 ms), `data/mock/mock_data.dart`, dan Riverpod providers agar mudah diganti ke REST API (`dio`) + `socket_io_client` pada tahap integrasi. Konten dummy bersifat netral tanpa saran obat, dosis, atau klaim medis.
- Paket jaringan/media native (`dio`, `flutter_secure_storage`, `cached_network_image`, `image_picker`, `video_player`, `socket_io_client`, `url_launcher`) belum dipasang pada sesi prototipe UI ini; fitur terkait menampilkan UI lengkap dengan pesan `"Segera hadir"`.
- **Penyesuaian tema & widget inti (atas permintaan pemilik proyek agar lebih bersih/profesional):** `app_colors.dart`, `app_text_styles.dart`, `app_radius.dart`, `app_spacing.dart`, dan `app_theme.dart` diperhalus ke latar netral `#FAFAFB` + kartu putih `#FFFFFF`, teks utama charcoal `#18181B`, dan aksen plum `#7A2E7A`. Pada `core/widgets/`: `AppTextField` diberi border `1px` `AppColors.border` agar kontras di atas latar putih, `SkeletonBox` memakai shimmer abu-abu netral, `AppCenterFab` memakai warna `primary` + ikon putih, dan `PostCard` dilengkapi tombol `Komentar` untuk postingan `DIDENGAR` serta penanda `isOwnPost` pada postingan anonim milik sendiri.
- **Konfigurasi Prisma 7 (`backend/`):** Karena `@prisma/client` v7.10.1 menggunakan `prisma.config.ts` dan driver adapter untuk koneksi MySQL, proyek memakai `prisma@7.10.1` + `@prisma/adapter-mariadb` + `mariadb` (dicocokkan dari `prisma@8.0.0-rc` agar versi stabil dan serasi). Paket pendukung yang dipasang: `dotenv`, `cors`, `helmet`, `express-rate-limit`, `tsx`.
- **Status MySQL saat sesi backend:** `Test-NetConnection localhost:3306` gagal (`TcpTestSucceeded: False`) meski `C:\xampp\mysql\bin\mysqld.exe` terpasang. Kode backend (`npm run build` lolos) dan `seed.ts` sudah siap; `T1.3` (`migrate dev`), `db:reset`, dan pengujian endpoint terhadap MySQL perlu dijalankan setelah MySQL XAMPP dinyalakan.

## Asumsi
- Pada `MockPostRepository`, postingan anonim disanitasi saat dipetakan ke model tampilan (`authorId: ''`, `authorUsername: 'Anonim'`, `authorAvatarUrl: null`, dan `isOwnPost` boolean untuk pemiliknya) sehingga identitas penulis tidak pernah sampai ke widget UI pengguna lain (D-01).
- Di layar `Profil` placeholder sementara ditambahkan tombol `"Buka Tersimpan"` untuk memudahkan pengujian manual rute `/tersimpan` sebelum Checkpoint 5 selesai.
- Pada `Tulis Postingan`, pilihan ruang default terisi otomatis dengan ruang pertama yang diikuti agar lebih cepat saat demo, namun tetap dapat diganti.
- Pada `backend/prisma/seed.ts`, data percakapan/pesan/notifikasi ditunda ke Tahap 8 karena fokus sesi adalah Tahap 0.4 + 1 + 2.
- Pada `Friendship`, kolom `pairKey` (`minUserId:maxUserId`) digunakan untuk menjamin keunikan pasangan tak berarah di MySQL.
- `authRateLimiter` dipasang pada `/auth/login` dan `/auth/forgot-password` (maks. 20 permintaan per 15 menit).
