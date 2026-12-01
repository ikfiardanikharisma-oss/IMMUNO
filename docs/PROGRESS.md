# Progres Proyek — Immuno

Acuan: [`00_MASTER_CONTEXT.md`](../document/00_MASTER_CONTEXT.md) · [`DESIGN.md`](../document/DESIGN.md)

## Ringkasan Tahap

| Tahap | Nama | Status |
|---|---|---|
| 0 | Setup Proyek | ✅ |
| 1 | Database | ⬜ |
| 2 | Backend Dasar dan Auth | ⬜ |
| 3 | Fondasi Flutter dan Tema | ✅ |
| 4 | Autentikasi dan Onboarding (UI Dummy) | ⬜ |
| 5 | Beranda dan Postingan (UI Dummy) | ⬜ |
| 6 | Komunitas / Ruang (UI Dummy) | ⬜ |
| 7 | Teman dan Profil (UI Dummy) | ⬜ |
| 8 | Pesan dan Notifikasi (UI Dummy) | ⬜ |
| 9 | Pengaturan, Privasi, Laporkan (UI Dummy) | ⬜ |
| 10 | Testing dan Polish | ⬜ |
| 11 | Deploy dan Dokumentasi | ⬜ |

## Daftar Tugas (Checklist)

### Tahap 3 — Fondasi Flutter dan Tema
- [x] T3.1 Install paket dasar (`flutter_riverpod`, `go_router`, `google_fonts`, `lucide_icons_flutter`, `intl`, `timeago`, `shared_preferences`) & struktur `lib/`
- [x] T3.2 Tema dari `DESIGN.md`: `app_colors`, `app_text_styles`, `app_spacing`, `app_radius`, `app_theme`
- [x] T3.3 Widget reusable (`DESIGN.md` Bagian 6) + header & bottom nav shell
- [x] T3.4 Router (`go_router`) + semua rute Bagian 3 Master Context + shell bottom nav 5 posisi
- [x] T3.5 Lapisan data dummy (models, repositories, mock data, providers) sesuai pengecualian sesi prototipe UI
- [x] T3.6 Layar `Gallery` (`/gallery`) memajang seluruh widget reusable

### Tahap 4 — Autentikasi dan Onboarding (UI Dummy)
- [ ] T4.1 Splash Screen
- [ ] T4.2 Login Screen
- [ ] T4.3 Daftar Screen
- [ ] T4.4 Lupa Kata Sandi Screen
- [ ] T4.5 Pilih Ruang Onboarding Screen
- [ ] T4.6 Sesi dummy (memori / `shared_preferences`)

### Tahap 5 — Beranda dan Postingan (UI Dummy)
- [ ] T5.1 Beranda + chip filter + `PostCard` variasi + pull-to-refresh
- [ ] T5.2 Tulis Postingan + pilihan ruang, jenis, anonim
- [ ] T5.3 Detail Postingan + komentar (aturan D-04)
- [ ] T5.4 Reaksi Peluk/Semangat
- [ ] T5.5 Suka komentar
- [ ] T5.6 Tersimpan / Bookmark
- [ ] T5.7 Cari (tab, riwayat lokal, topik populer)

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
