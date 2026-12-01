# 00_MASTER_CONTEXT: Immuno (v1.0)

> Acuan tunggal proyek. Dibaca AI dan manusia di awal setiap sesi, bersama `DESIGN.md` dan `README.md`.
> Jika dokumen lain bertentangan dengan dokumen ini, **dokumen ini yang berlaku**. Untuk urusan tampilan, `DESIGN.md` yang berlaku.

## 1. Ringkasan

- **Immuno:** aplikasi mobile (Flutter, Android) komunitas untuk penyintas penyakit autoimun: "ruang aman" untuk bercerita, saling mendukung, bergabung di Ruang (komunitas per topik), ikut event, berteman ("Teman Senasib"), dan berkirim pesan. Tagline: "Bersama, lebih kuat."
- **Konteks:** proyek akhir semester, dikerjakan **sendiri**, didokumentasikan lewat GitHub dan **log harian bersertakan screenshot** (makin banyak perubahan yang terdokumentasi, makin baik). Karena itu pekerjaan dipecah menjadi sub-tugas kecil (T-kode, Bagian 9): 1 sub-tugas = 1 commit = 1 entri log.
- **Prinsip produk:** (1) **anonim secara bawaan** (username samaran, nama asli tidak pernah tampil); (2) **bukan layanan medis** (tidak ada diagnosis, saran obat, atau dosis); (3) postingan punya **maksud** ("Butuh Didengar" atau "Butuh Saran") yang membatasi jenis tanggapan.
- **MVP lokal/online ringan**, data **fiktif**. Desain: 32 layar (390×844) sudah jadi; spesifikasi visual ada di `DESIGN.md`.
- **Di luar lingkup (jangan dibuat):** login Google (tombolnya ada di desain, hanya tampil dengan pesan "Segera hadir"), push notification (FCM), panggilan suara/video, chat grup, moderasi lewat dashboard admin, pembuatan Ruang oleh pengguna, mode gelap, iOS, multi-bahasa, pesan dari non-teman, verifikasi email, pembayaran, integrasi data medis/wearable.
- **Batasan etika (wajib di laporan):** aplikasi ini menyimpan informasi kondisi kesehatan (data sensitif). Untuk demo hanya **data fiktif**. Pemakaian data pengguna nyata perlu persetujuan eksplisit dan kajian UU PDP No. 27/2022 _(perlu verifikasi ke teks resmi)_. Aplikasi tidak menggantikan tenaga medis.

## 2. Peran

| Peran | Boleh | Tidak boleh |
|---|---|---|
| Pengguna (anggota) | Daftar/login, bergabung dan keluar Ruang, posting (termasuk anonim), memberi reaksi dan komentar sesuai jenis postingan, menyimpan postingan, berteman, chat dengan teman, ikut event, melapor, memblokir, mengatur privasi | Melihat identitas asli atau email pengguna lain, melihat penulis postingan anonim, melihat postingan akun privat tanpa berteman, mengirim pesan ke non-teman |
| Admin / Moderator Ruang | Ditandai di daftar anggota (tag Admin/Mod), menjadi penyelenggara event, menyematkan postingan | _(Di MVP peran ini hanya ada dari seed; tidak ada layar moderasi. Laporan hanya disimpan di database.)_ |

## 3. Tech Stack dan Konvensi

**Mobile (`app/`):** Flutter (versi stabil terbaru saat inisialisasi, **kunci versi di `pubspec.yaml`**, catat di Bagian 13), Dart (null safety), Material 3 yang ditimpa tema `DESIGN.md`.

| Kebutuhan | Paket |
|---|---|
| State management | `flutter_riverpod` |
| Navigasi | `go_router` |
| HTTP | `dio` (interceptor token + penanganan 401) |
| Token | `flutter_secure_storage`; preferensi ringan (riwayat pencarian) `shared_preferences` |
| Gambar/video | `cached_network_image`, `image_picker`, `video_player` |
| Realtime | `socket_io_client` |
| Font/ikon | `google_fonts` (Plus Jakarta Sans), `lucide_icons_flutter` |
| Waktu | `intl` (locale `id_ID`), `timeago` (pesan Indonesia) |
| Lain | `url_launcher` (peta/tautan) |

**Backend (`backend/`):** Node.js, Express, TypeScript, Prisma, **MySQL**, `zod` (validasi), `jsonwebtoken` + `bcryptjs`, `socket.io`, `multer` + Cloudinary (upload), `nodemailer` (email reset sandi; dev: Mailtrap/Ethereal).

**Alat:** Git/GitHub, Postman, phpMyAdmin/Prisma Studio, Antigravity IDE.
Menambah paket di luar daftar: sebutkan alasan dan **tanya dulu**.

**Konvensi:**
- **Bahasa:** UI Bahasa Indonesia. Kode, nama berkas, dan komentar teknis boleh Bahasa Inggris; nama fitur domain tetap Indonesia bila sudah baku di desain (Ruang, Peluk, dst.).
- **Waktu:** simpan UTC di database; tampil WIB (`Asia/Jakarta`), format relatif ("2 jam lalu") dan tanggal Indonesia ("Sabtu, 23 Nov").
- **Dart:** berkas `snake_case.dart`, kelas `PascalCase`, variabel `camelCase`. `flutter analyze` harus bersih; `dart format` sebelum commit. Tidak ada logika bisnis di widget (taruh di provider/repository).
- **Pola Flutter:** `screen → provider (Riverpod) → repository → model`. Model dari JSON dibuat manual (`fromJson`/`toJson`) atau `json_serializable` bila disetujui.
- **Pola backend:** `route → controller → service → Prisma`. Otorisasi dicek **di server pada setiap endpoint**.
- **Respons API:** `{ "success": true, "data": {}, "message": "..." }` atau `{ "success": false, "message": "...", "errors": [] }`. Status: 200, 201, 400 (input salah), 401 (belum login), 403 (tidak berhak), 404, 409 (konflik), 429, 500. Prefix `/api/v1`, JSON `camelCase`, daftar berpaginasi dengan `cursor`.
- **Commit:** `feat(room): ...`, `fix(feed): ...`, `docs: ...`, `refactor: ...`, `style: ...`, `chore: ...`; sertakan ID fitur bila relevan (mis. `feat(POST-02): ...`).

**Struktur repo:**
```
immuno/
├── app/lib/
│   ├── core/{theme,router,network,widgets,utils,constants}
│   ├── data/{models,repositories}
│   ├── providers/
│   ├── features/{auth,home,rooms,friends,chat,profile,notifications,settings,search}/{screens,widgets}
│   └── main.dart
├── backend/
│   ├── prisma/{schema.prisma,seed.ts}
│   └── src/{routes,controllers,services,middlewares,sockets,lib/config.ts}
├── design/                 # OPSIONAL: 32 layar HTML sebagai referensi visual saja
├── docs/{logs,screenshots,PROGRESS.md,erd.png,api.md}
├── 00_MASTER_CONTEXT.md  DESIGN.md  README.md
```
Folder `design/` tidak dipakai kode. Semua nilai visual yang dibutuhkan sudah ada di `DESIGN.md`.

**Rute Flutter (`go_router`):**
- Umum: `/splash`, `/login`, `/lupa-sandi`, `/daftar`, `/onboarding/ruang`
- Shell (bottom nav): `/beranda`, `/komunitas`, `/teman`, `/profil` (FAB Tulis membuka `/tulis`)
- Lainnya: `/cari`, `/notifikasi`, `/pesan`, `/chat/:conversationId`, `/tulis`, `/post/:id`, `/ruang/:id` (tab Postingan, Event, Anggota, Aturan), `/event/:id`, `/pengguna/:id`, `/profil/edit`, `/tersimpan`, `/pengaturan`, `/pengaturan/privasi`, `/pengaturan/blokir`, `/laporkan?type=&id=`, `/info/:slug` (aturan komunitas, kebijakan privasi, bantuan, tentang)
- Pemetaan rute ke layar desain: tabel Bagian 9 dan `DESIGN.md` Bagian 9.

## 4. Konfigurasi (backend `config.ts`; Flutter `app_constants.dart`; AI dilarang mengarang angka lain)

Nilai bertanda ★ berasal dari desain; sisanya **asumsi desain**, boleh diubah pemilik proyek.

| Konstanta | Nilai | Konstanta | Nilai |
|---|---|---|---|
| `TIMEZONE` | Asia/Jakarta | `MAX_PHOTOS_PER_POST` ★ | 4 |
| `PASSWORD_MIN_LENGTH` ★ | 8 | `MAX_VIDEOS_PER_POST` ★ | 1 |
| `USERNAME_REGEX` | `^[a-z0-9_]{3,20}$` | `VIDEO_MAX_SECONDS` | 60 |
| `BIO_MAX` | 160 | `IMAGE_MAX_MB` | 5 |
| `POST_MAX_CHARS` | 2000 | `VIDEO_MAX_MB` | 30 |
| `COMMENT_MAX_CHARS` | 500 | `FEED_PAGE_SIZE` | 10 |
| `MESSAGE_MAX_CHARS` | 1000 | `LIST_PAGE_SIZE` | 20 |
| `JWT_EXPIRES_IN` | 7d | `RESET_TOKEN_TTL` | 1 jam |
| `RECENT_SEARCH_MAX` | 10 | `POPULAR_TOPICS_COUNT` ★ | 5 |
| `POPULAR_ROOMS_WINDOW_DAYS` | 7 | `NEW_ROOMS_WINDOW_DAYS` | 30 |

Daftar tetap: **Kondisi** = Lupus, Hashimoto, RA, Psoriasis, Lainnya ★. **Kategori Ruang** = Kondisi, Gaya hidup, Mental, Kampus & kerja ★. **Alasan laporan** ★ = Saran obat atau dosis berbahaya, Informasi menyesatkan, Perundungan atau pelecehan, Spam atau promosi, Konten sensitif tanpa peringatan, Lainnya.

## 5. Aturan Bisnis (keputusan tetap)

**D-01 Anonimitas dan identitas.** Pengguna dikenal hanya lewat **username samaran** (unik, `USERNAME_REGEX`). Email dan data akun **tidak pernah** dikirim API ke pengguna lain. Postingan **anonim**: server **tidak mengirim** `authorId`, `username`, atau avatar penulis ke pengguna lain (klien menampilkan "Anonim"); penulis sendiri tetap bisa mengelola postingannya. Server wajib menegakkan ini, bukan klien.

**D-02 Visibilitas dan privasi.** _Akun privat_: postingan hanya terlihat oleh **teman** (di profil, feed, pencarian, dan Ruang), kecuali oleh penulisnya. _Blokir_: dua arah; pengguna yang saling memblokir tidak melihat satu sama lain (profil, postingan, pencarian, rekomendasi, chat) dan hubungan pertemanan/permintaan di antara mereka dihapus. Kondisi dan kota tampil di profil **hanya jika** switch "Tampilkan kondisi/kota" aktif (**default nonaktif**, privasi dulu).

**D-03 Jenis postingan.** Setiap postingan punya `kind`: **DIDENGAR** (tag "Butuh Didengar") atau **SARAN** (tag "Butuh Saran"), dipilih saat menulis ("Aku butuh"). Boleh disertai media (maks. 4 foto **atau** 1 video, tidak dicampur), memilih ruang tujuan (wajib satu Ruang yang diikuti), dan opsi anonim. Postingan bisa dihapus penulisnya; tidak ada edit di MVP.

**D-04 Reaksi dan komentar.** Reaksi: **Peluk** dan **Semangat** (satu reaksi per jenis per pengguna per postingan, bisa dibatalkan). Komentar punya `kind`: **DUKUNGAN** atau **SARAN**.
- Postingan **DIDENGAR**: reaksi Peluk dan Semangat; komentar hanya **DUKUNGAN**. Server menolak komentar SARAN (400). UI menampilkan catatan "Komentar saran dinonaktifkan karena postingan ini meminta didengar." dan kolom "Kirim dukungan...".
- Postingan **SARAN**: reaksi Peluk; komentar boleh **SARAN** (dan DUKUNGAN). Tombol di kartu bertuliskan "Saran N" (jumlah komentar SARAN).
- Komentar punya "Suka"; "Balas" = menulis komentar baru berawalan `@username` (tanpa balasan bersarang). Penulis atau pemilik postingan boleh menghapus komentar.
- _(Catatan: desain berlabel "Didengar = Hanya reaksi" namun menampilkan komentar dukungan; keputusan di atas menyelaraskan keduanya.)_

**D-05 Ruang dan keanggotaan.** Ruang dibuat lewat seed (bukan oleh pengguna). Anggota punya peran `MEMBER`/`MODERATOR`/`ADMIN`. "Ruang saya" = ruang yang diikuti; "Jelajahi" = semua ruang, difilter kategori/pencarian; **Populer minggu ini** = ruang dengan pertambahan anggota terbanyak dalam `POPULAR_ROOMS_WINDOW_DAYS`; **Baru dibuat** = dibuat dalam `NEW_ROOMS_WINDOW_DAYS`; **Disarankan untukmu** = ruang kategori Kondisi yang cocok dengan kondisi di profil, di luar yang sudah diikuti. "N postingan baru" = postingan sejak `lastReadAt` anggota (diperbarui saat membuka Ruang). Tombol "Notifikasi" di Ruang = `notifyEnabled`. Satu postingan boleh **disematkan** per Ruang (`isPinned`, tampil di atas tab Postingan). Aturan Ruang (judul + penjelasan) bernomor, dari tabel `room_rules`.

**D-06 Feed.** Chip **"Untukmu"** = postingan dari Ruang yang diikuti **dan** dari teman, terbaru dulu; **"Ruang saya"** = hanya Ruang yang diikuti; chip nama Ruang = filter satu Ruang. Postingan dari pengguna yang diblokir dan dari akun privat non-teman tidak muncul (D-02). Paginasi kursor `FEED_PAGE_SIZE`.

**D-07 Pertemanan.** Status hubungan antara dua pengguna: `NONE` → `PENDING_OUT` (permintaan terkirim) / `PENDING_IN` (menerima permintaan) → `FRIENDS`. Satu baris `friendships` per pasangan (tidak boleh ganda). Aksi: ajak berteman, batalkan (pengirim), terima/tolak (penerima), hapus teman. Profil Orang Lain menampilkan **satu layar** dengan 4 tombol sesuai status (lihat `DESIGN.md`). **Rekomendasi:** pengguna dengan kondisi sama atau kota sama atau Ruang sama, bukan teman, tidak diblokir; urut jumlah kesamaan; tampil "N teman sama" bila ada (hitung teman bersama). Hormati pengaturan "Siapa boleh mengajak berteman" (D-13).

**D-08 Pesan.** Chat **1-lawan-1 hanya antar teman** (server menolak selain itu). Satu percakapan per pasangan. Pesan teks atau satu foto. Daftar pesan memuat pesan terakhir, jam, dan **jumlah belum dibaca**; membuka chat menandai pesan lawan sebagai terbaca. "Online" memakai kehadiran socket (opsional). Tab "Permintaan" di layar Pesan: di MVP selalu menampilkan keadaan kosong ("Belum ada permintaan pesan") karena pesan dari non-teman di luar lingkup.

**D-09 Notifikasi.** Dibuat otomatis oleh server (tidak ke diri sendiri, dan hormati switch di Pengaturan): `REACTION` (Peluk/Semangat), `COMMENT`, `FRIEND_REQUEST`, `FRIEND_ACCEPTED`, `ROOM_POST` (postingan baru di Ruang dengan `notifyEnabled`), `EVENT_REMINDER` (event H-1, via penjadwal sederhana atau dibuat saat seed), `ROOM_JOINED`. Pengelompokan tab: **Dukungan** = REACTION, COMMENT; **Teman** = FRIEND_*; **Komunitas** = ROOM_POST, EVENT_REMINDER, ROOM_JOINED. Bagian "Baru" = belum dibaca, "Sebelumnya" = sudah dibaca. Lencana di header = jumlah belum dibaca.

**D-10 Event.** Event milik satu Ruang: judul, deskripsi, waktu mulai, lokasi (nama + tautan peta) atau online, sampul, penyelenggara. Pengguna **Daftar/Batalkan** kehadiran; Detail menampilkan avatar peserta dan "+N lainnya". "Lihat di peta" membuka tautan peta; "Tambah ke kalender" boleh diganti pesan "Segera hadir" jika waktu mepet. Event lampau tampil tanpa tombol daftar.

**D-11 Profil.** Statistik: **Postingan** (jumlah postingan non-anonim milik pengguna), **Teman**, **Dukungan** (total reaksi + komentar DUKUNGAN yang diterima di postingan miliknya), dan di profil orang lain **Ruang sama** menggantikan Dukungan. Tab Profil: Postingan, Media, Tersimpan (Tersimpan hanya di profil sendiri). **Usia** (`ageRange`, mis. "20-25 th") adalah kolom opsional yang hanya **ditampilkan bila ada** (diisi seed); tidak ada UI untuk mengisinya di MVP karena tidak ada di desain. Postingan anonim tidak tampil di profil penulis.

**D-12 Laporan.** Target: `POST` atau `USER`. Alasan dari daftar tetap (Bagian 4), keterangan opsional. Identitas pelapor **tidak pernah** dikirim ke penulis. Satu laporan per pelapor per target (laporan ganda ditolak 409). Laporan disimpan dengan status `OPEN`; tidak ada layar penindakan di MVP.

**D-13 Autentikasi dan pengaturan.** Login dengan **email atau username** + sandi. Daftar: username samaran, email, sandi (≥ 8), kondisi (opsional, boleh lebih dari satu), kota, persetujuan Aturan Komunitas dan Kebijakan Privasi (wajib dicentang). Setelah daftar → Pilih Ruang (boleh "Lewati dulu"; tombol menampilkan "Lanjut (N dipilih)"). **Lupa sandi:** kirim tautan reset berumur `RESET_TOKEN_TTL` (token disimpan ter-hash, sekali pakai), respons selalu sama baik email terdaftar atau tidak. Sesi: JWT di `flutter_secure_storage`; 401 → keluar ke Login. **Pengaturan:** switch notifikasi (Dukungan & komentar, Permintaan teman, Event & pengingat), ganti sandi. **Privasi:** Akun privat; "Siapa boleh mengajak berteman" ∈ {Semua anggota, Tidak ada}; "Siapa boleh mengirim pesan" ∈ {Hanya teman, Tidak ada}; kondisi/kota; Akun diblokir. "Unduh data saya" dan "Hapus akun" bersifat **opsional** (Tahap 9, T9.6).

**D-14 Pencarian.** Tab Postingan (isi teks, hormati D-02), Ruang (nama/deskripsi), Orang (username). **Pencarian terakhir** disimpan di perangkat (`RECENT_SEARCH_MAX`, "Hapus semua"). **Topik populer** = hashtag (`#kelelahan`) yang paling sering muncul di postingan 7 hari terakhir; hashtag diparsing dari isi postingan saat dibuat (`post_tags`). Mengetuk topik menjalankan pencarian `#tag`.

**D-15 Media.** Upload lewat backend ke Cloudinary; klien hanya menyimpan URL. Validasi tipe dan ukuran di **server** (`IMAGE_MAX_MB`, `VIDEO_MAX_MB`, `VIDEO_MAX_SECONDS`). Foto profil opsional (default avatar huruf).

**D-16 Waktu dan kehadiran data.** Semua penilaian waktu (kedaluwarsa token, event lampau, penanda "baru") memakai **jam server**.

## 6. Model Data (Prisma, MySQL)

`id` = `String @id @default(uuid()) @db.Char(36)`; semua tabel punya `createdAt`/`updatedAt` kecuali tabel penghubung.

User(email unik, passwordHash, lastLoginAt) · Profile(userId unik, username unik, bio, city, ageRange?, avatarUrl?, showCondition, showCity, isPrivate) · ProfileCondition(userId, condition enum) · UserSettings(userId unik, notifSupport, notifFriend, notifEvent, notifOther, whoCanFriendRequest, whoCanMessage) · PasswordResetToken(userId, tokenHash, expiresAt, usedAt?) ·
Room(name, slug unik, description, category enum, coverUrl?, pinnedPostId?) · RoomRule(roomId, order, title, body) · RoomMember(roomId, userId, role, notifyEnabled, lastReadAt, joinedAt; unik roomId+userId) ·
Post(authorId, roomId, kind enum DIDENGAR/SARAN, content, isAnonymous, isPinned, deletedAt?) · PostMedia(postId, type IMAGE/VIDEO, url, durationSec?, order) · PostTag(postId, tag) · Reaction(postId, userId, type PELUK/SEMANGAT; unik trio) · Comment(postId, authorId, kind DUKUNGAN/SARAN, content, deletedAt?) · CommentLike(commentId, userId) · Bookmark(postId, userId) ·
Friendship(requesterId, addresseeId, status PENDING/ACCEPTED; unik pasangan tak berarah) · Block(blockerId, blockedId) ·
Conversation(userAId, userBId; unik pasangan) · Message(conversationId, senderId, type TEXT/IMAGE, content?, imageUrl?, readAt?) ·
Event(roomId, title, description, startAt, locationName?, locationUrl?, isOnline, coverUrl?, organizerId) · EventAttendee(eventId, userId) ·
Notification(userId, type enum, actorId?, postId?, roomId?, eventId?, friendshipId?, readAt?) · Report(reporterId, targetType POST/USER, targetId, reason enum, detail?, status OPEN/…).

Skema dibekukan setelah Tahap 1 (lihat Bagian 10 aturan 2).

## 7. Daftar API (`/api/v1`, semua butuh login kecuali auth)

| Modul | Endpoint |
|---|---|
| Auth | `POST /auth/register`, `POST /auth/login`, `POST /auth/forgot-password`, `POST /auth/reset-password`, `GET /auth/me`, `PATCH /auth/password`, `DELETE /auth/account` (opsional) |
| Ruang | `GET /rooms?scope=mine\|explore&category=&q=`, `GET /rooms/suggested`, `GET /rooms/:id` (termasuk aturan), `POST /rooms/join` (banyak, untuk onboarding), `POST /rooms/:id/join`, `DELETE /rooms/:id/join`, `PATCH /rooms/:id/membership`, `GET /rooms/:id/posts`, `GET /rooms/:id/members`, `GET /rooms/:id/events` |
| Postingan | `GET /posts?feed=for-you\|rooms&roomId=&cursor=`, `POST /posts`, `GET /posts/:id`, `DELETE /posts/:id`, `PUT\|DELETE /posts/:id/reactions/:type`, `PUT\|DELETE /posts/:id/bookmark`, `GET /posts/saved`, `GET\|POST /posts/:id/comments`, `DELETE /comments/:id`, `PUT\|DELETE /comments/:id/like`, `POST /uploads` |
| Cari | `GET /search?q=&type=posts\|rooms\|users`, `GET /search/topics` |
| Profil | `GET /users/:id`, `GET /users/:id/posts?type=posts\|media`, `PATCH /users/me` |
| Event | `GET /events/:id`, `PUT\|DELETE /events/:id/attendance` |
| Teman | `GET /friends`, `GET /friends/suggestions`, `GET /friends/requests?direction=incoming\|outgoing`, `POST /friends/requests`, `PATCH /friends/requests/:id` (accept/reject), `DELETE /friends/requests/:id` (batalkan), `DELETE /friends/:userId` |
| Pesan | `GET /conversations`, `POST /conversations` (ambil/buat, hanya teman), `GET /conversations/:id/messages`, `POST /conversations/:id/messages`, `PATCH /conversations/:id/read`; socket: `message:new`, `presence` |
| Notifikasi | `GET /notifications?group=`, `PATCH /notifications/read-all`, `PATCH /notifications/:id/read`, `GET /me/badges` (jumlah notifikasi + pesan belum dibaca) |
| Pengaturan | `GET\|PATCH /settings`, `GET /blocks`, `PUT\|DELETE /blocks/:userId` |
| Laporan | `POST /reports` |

## 8. Data Seed (fiktif)

- **Akun demo utama:** `@kupu_ungu` (kondisi Lupus, kota Surabaya, bergabung di Lupus, Hashimoto, Curhat). Kata sandi demo ditulis di README. Pengguna lain dari desain: `@mentari_pagi`, `@senja_tenang`, `@rembulan`, `@ombak_kecil`, `@lintang`, `@fajar_baru`, `@admin_lupus` (ADMIN), `@moderator_ani` (MODERATOR), ditambah ±15 pengguna fiktif.
- **Ruang (10):** Lupus, Hashimoto, Curhat, Rheumatoid Arthritis, Psoriasis, Event & Kopdar, Nutrisi & Resep Sehat, Kuliah Sambil Sakit, Sjögren, Tanya Pengalaman; lengkap dengan kategori, deskripsi, dan 5 aturan Ruang Lupus seperti di desain ("Saling menghormati", "Tanpa saran obat & dosis", "Hormati label postingan", "Jaga privasi", "Beri peringatan konten sensitif").
- **Konten:** 40–60 postingan campuran DIDENGAR/SARAN (teks, foto, 2 video, beberapa anonim, 1 disematkan di Lupus), reaksi, komentar DUKUNGAN/SARAN. **Isi postingan netral dan tidak berisi saran medis atau dosis.**
- **Event (Ruang Lupus, tanggal relatif hari seed):** Webinar "Hidup Seimbang dengan Autoimun" (online), Kopdar Penyintas Surabaya (Surabaya), Sesi Berbagi Cerita (Audio, online); peserta contoh.
- **Hubungan untuk demo (sengaja mencakup 4 status profil):** teman `@kupu_ungu`: `@rembulan`, `@senja_tenang` (punya percakapan dengan beberapa pesan, termasuk 1 foto dan pesan belum dibaca); permintaan masuk: `@ombak_kecil`, `@fajar_baru`; permintaan terkirim: `@lintang`; belum ada hubungan: `@mentari_pagi`. (Seed disesuaikan agar konsisten; desain mencampur beberapa status untuk pengguna yang sama.)
- **Notifikasi:** beberapa dari tiap jenis (dibaca dan belum). **Pengaturan:** default semua switch notifikasi aktif, akun tidak privat, kondisi/kota tidak tampil.
- `npm run db:reset` (hapus, migrasi, seed) memulihkan data demo dalam satu perintah.

## 9. Tahap Pengerjaan

Perkiraan durasi untuk 1 orang dengan bantuan AI (hari kerja; **koreksi di Bagian 13 bila meleset**): T0 1 · T1 2 · T2 2 · T3 3 · T4 3 · T5 4 · T6 4 · T7 4 · T8 4 · T9 2 · T10 3 · T11 2.
Ketergantungan: T2 butuh T1; T4+ butuh T2 dan T3; T7 butuh T5 (postingan) dan T6; T8 butuh T7 (teman). Skema dibekukan setelah T1.

Pemetaan layar desain → tahap (berkas desain → judul):
T4: Splash, Login, LupaSandi, Daftar, Onboarding(Pilih Ruang) · T5: Main(Beranda), Cari, Tulis, HariBuruk(Detail Postingan), Tersimpan · T6: Baterai(Komunitas/Ruang saya), Jelajahi, Ruang, RuangEvent, EventDetail, RuangAnggota, RuangAturan · T7: Teman, TemanSaya, Permintaan, ProfilLain 1–4, Event(Profil Saya), EditProfil · T8: Pesan, Dokter(Chat), Notifikasi · T9: Pengaturan, Privasi, Laporkan.

### Tahap 0 — Setup Proyek (±1 hari)
**Hasil:** repo rapi, tools siap. **Tugas:**
- T0.1 Cek Flutter, Node.js, MySQL (XAMPP/Laragon), Git, Postman.
- T0.2 Rapikan repo: `app/`, `backend/`, `docs/`; taruh `00_MASTER_CONTEXT.md`, `DESIGN.md`, (opsional) `design/`.
- T0.3 `flutter create` ke `app/`, jalankan di emulator/HP.
- T0.4 Backend: `npm init`, TypeScript, Express, `GET /api/v1/health`, `.env.example`, `.gitignore`.
- T0.5 `README.md` awal, `docs/PROGRESS.md`, `docs/logs/`, `docs/screenshots/`.

**Selesai jika:** app default jalan, `/health` mengembalikan `{ success: true }`.

### Tahap 1 — Database (±2 hari)
**Hasil:** skema final, terhubung, ter-seed. **Tugas:**
- T1.1 Finalkan ERD dari Bagian 6 (`docs/erd.png`), cek terhadap data yang tampil di tiap layar.
- T1.2 Buat database MySQL, isi `DATABASE_URL` di `.env`.
- T1.3 `schema.prisma` bagian akun, profil, ruang. **Tampilkan ke pemilik proyek untuk review sebelum migrasi.**
- T1.4 Tambah postingan, media, tag, reaksi, komentar, bookmark.
- T1.5 Tambah friendship, block, conversation, message, event, notification, report, settings, reset token.
- T1.6 `prisma migrate dev`.
- T1.7 `seed.ts` sesuai Bagian 8, `npm run db:reset`.

**Selesai jika:** migrasi sukses, seed terisi, tabel terlihat di phpMyAdmin/Prisma Studio.

### Tahap 2 — Backend Dasar dan Auth (±2 hari)
**Fitur:** AUTH-01 daftar, AUTH-02 login/sesi, AUTH-03 lupa sandi, AUTH-04 guard otorisasi. **Tugas:**
- T2.1 Config env, CORS, error handler, format respons, rate limit login.
- T2.2 Middleware `requireAuth` (JWT) dan validasi `zod`.
- T2.3 `POST /auth/register` (hash bcrypt, user + profile + settings dalam satu transaksi, username/email ganda → 409).
- T2.4 `POST /auth/login` (email atau username), `GET /auth/me`.
- T2.5 `forgot-password` + `reset-password` (token ter-hash, sekali pakai, nodemailer).
- T2.6 `PATCH /auth/password`.
- T2.7 Koleksi Postman `docs/postman_collection.json`.

**Selesai jika:** semua endpoint auth teruji (kasus sukses dan gagal), sandi ter-hash, respons tidak memuat `passwordHash`.

### Tahap 3 — Fondasi Flutter dan Tema (±3 hari)
**Hasil:** kerangka app dan sistem desain. **Tugas:**
- T3.1 Install paket (Bagian 3), struktur `lib/` sesuai Bagian 3.
- T3.2 Tema dari `DESIGN.md`: `app_colors`, `app_text_styles`, `app_spacing`, `app_radius`, `app_theme`.
- T3.3 Widget reusable (`DESIGN.md` Bagian 6): `AppAvatar`, `AppTag`, tombol, `AppTextField`, `AppChip`, `AppTabs`, `PostCard`, `ReactionButton`, `AppListTile`, `SettingSwitch`, `ChatBubble`, `EmptyState`, `SkeletonBox`, `ImmunoLogo`, dll.
- T3.4 Router (`go_router`) + shell bottom nav 5 posisi dengan FAB tengah.
- T3.5 API client (`dio` + interceptor token), secure storage, konfigurasi base URL.
- T3.6 Layar "gallery" sementara yang menampilkan semua widget (untuk screenshot dan cek visual terhadap desain).

**Selesai jika:** gallery tampil sama dengan desain; tidak ada warna/ukuran mentah di luar `core/theme`.

### Tahap 4 — Autentikasi dan Onboarding (±3 hari)
**Fitur:** AUTH-01..03 (UI), ONB-01. **Backend tambahan:** `GET /rooms`, `POST /rooms/join`. **Tugas:**
- T4.1 Splash: cek token → `/beranda` atau `/login`.
- T4.2 Login (validasi, loading, galat ramah). Tombol Google menampilkan "Segera hadir".
- T4.3 Daftar (username samaran + catatan, chip kondisi, kota, checkbox setuju).
- T4.4 Lupa Kata Sandi + "Kirim ulang".
- T4.5 Pilih Ruang (`OptionCard`, "Lanjut (N dipilih)", "Lewati dulu").
- T4.6 Logout, 401 → Login, simpan sesi.

**Selesai jika:** daftar → pilih ruang → Beranda berjalan; tutup-buka app tetap login.

### Tahap 5 — Beranda dan Postingan (±4 hari)
**Fitur:** POST-01..06. **Tugas:**
- T5.1 API feed + `PostCard` (teks/foto/video) + Beranda dengan chip filter, paginasi, pull-to-refresh.
- T5.2 Upload media (`POST /uploads`) dan layar Tulis Postingan (ruang, jenis, anonim, maks. media).
- T5.3 Detail Postingan + daftar komentar (D-04) dan kolom komentar.
- T5.4 Reaksi Peluk/Semangat (optimistic update).
- T5.5 Suka komentar, hapus komentar, hapus postingan.
- T5.6 Simpan/bookmark + layar Tersimpan (tab Postingan/Media).
- T5.7 Cari: tab, riwayat lokal, topik populer.
- T5.8 Pastikan D-01 (anonim) dan D-02 (privasi) ditegakkan di server + uji.

**Selesai jika:** postingan (termasuk anonim) muncul di feed, anonim tidak membocorkan penulis di respons API.

### Tahap 6 — Komunitas / Ruang (±4 hari)
**Fitur:** ROOM-01..03. **Tugas:**
- T6.1 Komunitas: tab Ruang saya (dengan "N postingan baru") dan Jelajahi (kategori, populer, baru, disarankan).
- T6.2 Gabung/keluar Ruang, switch notifikasi Ruang.
- T6.3 Halaman Ruang: header + tab Postingan (disematkan + daftar) + tombol "+ Posting di ruang ini".
- T6.4 Tab Anggota (Admin/Mod, cari, Ajak/Teman) dan Aturan.
- T6.5 Tab Event + Detail Event + daftar/batal hadir, "Lihat di peta".

**Selesai jika:** gabung/keluar dan hadir/batal tersimpan, tiap tab menampilkan data asli.

### Tahap 7 — Teman dan Profil (±4 hari)
**Fitur:** FRI-01..04, PRO-01..02. **Tugas:**
- T7.1 API profil + upload avatar; Profil Saya (stat, tab Postingan/Media/Tersimpan).
- T7.2 Edit Profil (username, bio, kota, kondisi, switch tampil).
- T7.3 API pertemanan (D-07) + Rekomendasi.
- T7.4 Permintaan Teman (masuk dan terkirim) + Teman Saya.
- T7.5 Profil Orang Lain: satu layar, 4 kondisi tombol.
- T7.6 Hapus teman, ajak dari daftar anggota Ruang.

**Selesai jika:** alur kirim → terima → berteman berjalan antar dua akun; tombol profil berubah sesuai status.

### Tahap 8 — Pesan dan Notifikasi (±4 hari)
**Fitur:** CHAT-01..02, NOT-01. **Tugas:**
- T8.1 API percakapan + pesan (REST, hanya teman).
- T8.2 Daftar Pesan (tab Teman/Permintaan kosong, belum dibaca).
- T8.3 Layar Chat (REST dulu, termasuk kirim foto).
- T8.4 Socket.io (auth JWT): pesan realtime + status online.
- T8.5 Notifikasi otomatis (D-09) + API + layar Notifikasi (tab, Baru/Sebelumnya, Terima/Tolak, "Tandai dibaca").
- T8.6 Lencana header (`/me/badges`).

**Selesai jika:** dua akun di dua perangkat/emulator chat realtime; notifikasi muncul dan lencana sesuai. Jangan menulis isi pesan ke log konsol.

### Tahap 9 — Pengaturan, Privasi, Laporkan (±2 hari)
**Fitur:** SET-01..04. **Tugas:**
- T9.1 Pengaturan (akun, switch notifikasi, ganti sandi, keluar).
- T9.2 Privasi: akun privat, siapa boleh ajak berteman/kirim pesan, tampil kondisi/kota.
- T9.3 Blokir + layar Akun diblokir.
- T9.4 Laporkan (`/laporkan`) dari postingan dan profil.
- T9.5 Layar statis: Aturan Komunitas, Kebijakan Privasi, Bantuan, Tentang (pola `AppListTile`/teks).
- T9.6 _(opsional)_ Unduh data saya, Hapus akun.

**Selesai jika:** pengaturan tersimpan setelah app ditutup; blokir menyembunyikan konten dua arah; laporan masuk tabel `reports`.

### Tahap 10 — Testing dan Polish (±3 hari)
- T10.1 Uji alur utama dari awal sampai akhir (skenario demo Bagian 12).
- T10.2 Catat bug di `docs/bugs.md`, perbaiki.
- T10.3 Bandingkan tiap layar dengan desain (spacing, warna, font, ukuran); rapikan selisih.
- T10.4 Pastikan state memuat/kosong/galat ada di semua layar; uji koneksi putus.
- T10.5 Rapikan kode (`flutter analyze` bersih, hapus kode mati, pecah widget besar).
- T10.6 Beberapa unit/widget test sederhana (opsional).

### Tahap 11 — Deploy dan Dokumentasi (±2 hari)
- T11.1 Deploy backend (Render/Railway) + MySQL hosting (Aiven/TiDB Cloud); env produksi.
- T11.2 Arahkan app ke URL produksi; `flutter build apk --release`.
- T11.3 `README.md` lengkap (fitur, stack, cara menjalankan, screenshot, akun demo), `docs/api.md`.
- T11.4 Video demo singkat; rapikan riwayat commit; tag `v1.0.0`.

## 10. Aturan untuk AI (wajib)

1. Baca dokumen ini, `DESIGN.md`, `README.md`, dan `docs/PROGRESS.md` sebelum menulis kode. Kerjakan **hanya** tahap/sub-tugas yang diminta.
2. **Jangan mengubah `schema.prisma`** atau menjalankan migrasi tanpa instruksi eksplisit setelah Tahap 1. Bila butuh perubahan skema, catat usulan di Bagian 13 dan tanyakan.
3. Konstanta dan batas hanya dari `config.ts` / `app_constants.dart` (Bagian 4); **jangan mengarang angka baru**.
4. **Tampilan:** ikuti `DESIGN.md`. Tidak ada warna, ukuran font, radius, atau jarak mentah di layar; pakai token dan widget di `core/`. Teks UI Bahasa Indonesia.
5. **Anonimitas dan privasi ditegakkan di server** (D-01, D-02): jangan pernah mengirim email, nama asli, atau identitas penulis anonim; jangan bergantung pada klien untuk menyembunyikan data.
6. Setiap endpoint memeriksa sesi dan hak (kepemilikan, keanggotaan Ruang, status pertemanan, blokir). Validasi semua input dengan `zod`.
7. Data layar berasal dari API; tidak ada data hardcode (kecuali tahap awal yang eksplisit memakai dummy, dan dicatat). Setiap layar punya state memuat, kosong, galat, sukses.
8. **Keamanan:** sandi di-hash; rahasia (`DATABASE_URL`, `JWT_SECRET`, kunci Cloudinary, SMTP) hanya di `.env` dan tidak di-commit; jangan log isi pesan, postingan, atau kondisi kesehatan.
9. **Konten:** jangan membuat teks seed/contoh yang berisi saran obat, dosis, atau klaim medis. Jangan membuat fitur yang menyiratkan diagnosis.
10. Dart: null safety, tanpa `dynamic` bila bisa dihindari, tanpa logika bisnis di widget, berkas ≲ 300 baris (pecah widget). `flutter analyze` bersih.
11. Jangan menambah fitur atau paket di luar daftar tanpa bertanya. Bila instruksi tidak jelas atau bertentangan dengan dokumen ini, **berhenti dan tanyakan**.
12. Jangan menjalankan `git commit/push` kecuali diminta; sarankan pesan commit.
13. **Setelah tiap sub-tugas, laporkan:**
```
## Ringkasan
- Sub-tugas: <T-kode>
- File dibuat/diubah: <daftar + 1 baris per file>
- Cara menguji: <langkah singkat>
- Screenshot yang perlu diambil: <layar/terminal/Postman/database>
- Saran commit: <feat(...): ...>
- Hal meragukan: <jika ada>
```
Lalu centang sub-tugas di `docs/PROGRESS.md` dan tambahkan **draf** entri ke `docs/logs/<YYYY-MM-DD>.md` (format Bagian 11). Pemilik proyek menambahkan screenshot dan memeriksa isinya.

## 11. Aturan Kerja dan Log Harian

- **Solo.** Satu branch per tahap (`tahap-4-auth`), digabung ke `main` setelah diuji manual. Review mandiri dibantu AI (prompt: "Review perubahan terakhir: cari bug, celah privasi/otorisasi, dan penyimpangan dari 00_MASTER_CONTEXT dan DESIGN. Jangan ubah apa pun.").
- **Satu sub-tugas = satu commit = satu entri log + 1–3 screenshot.** Commit tiap selesai, bukan menumpuk di akhir hari.
- **Struktur:** `docs/logs/2026-MM-DD.md`; screenshot di `docs/screenshots/tahap-N/T<kode>-<deskripsi>.png`.

```markdown
# Log Harian — <hari, tanggal>
**Tahap:** <N, nama>  **Durasi:** <jam>

## Yang dikerjakan
- [T4.2] Membuat layar Login + validasi form

## Perubahan
- `app/lib/features/auth/screens/login_screen.dart` (baru)

## Kendala dan solusi
- Kendala: ... / Solusi: ...

## Bukti
![Login](../screenshots/tahap-4/T4.2-login-sukses.png)

## Commit
- `feat(AUTH-02): add login screen` (<tautan commit>)

## Rencana besok
- ...
```

| Pekerjaan | Screenshot yang diambil |
|---|---|
| Layar Flutter | layar di emulator, dibandingkan dengan desain |
| Endpoint | request dan response di Postman |
| Database | tabel/data di phpMyAdmin atau Prisma Studio |
| Perbaikan bug | sebelum dan sesudah |
| Setup/deploy | terminal sukses, dasbor hosting |
| Git | halaman commit/branch di GitHub |

- **Cara memberi perintah ke AI:** `Kerjakan Tahap 4.` atau `Kerjakan T4.2 (layar Login).` Awali sesi baru dengan: *"Baca 00_MASTER_CONTEXT.md, DESIGN.md, README.md, dan docs/PROGRESS.md."*

## 12. Skenario Demo dan Kriteria Penerimaan

**Demo:** (1) Daftar akun baru (username samaran) → pilih 3 Ruang → Beranda · (2) Tulis postingan anonim "Butuh Didengar" dengan 1 foto di Ruang Lupus · (3) Login akun lain: postingan tampil tanpa identitas penulis; beri Peluk; coba komentar saran → ditolak, komentar dukungan berhasil · (4) Tulis postingan "Butuh Saran"; komentar saran diterima · (5) Kirim permintaan teman → terima di akun lain → profil berubah menjadi "✓ Berteman" · (6) Chat realtime antar dua perangkat, termasuk foto · (7) Daftar event di Ruang Lupus, lihat peserta · (8) Laporkan postingan; blokir pengguna lalu cek konten hilang dua arah · (9) Aktifkan akun privat; non-teman tidak melihat postingan · (10) Notifikasi dan lencana terbarui.

**Kriteria penerimaan:**
- API tidak pernah mengembalikan email atau `passwordHash` pengguna mana pun selain pemilik akun; respons postingan anonim tidak memuat penulis (diuji lewat Postman).
- Komentar SARAN pada postingan DIDENGAR ditolak server. Satu reaksi per jenis per pengguna per postingan.
- Pesan hanya bisa dikirim antar teman; non-teman mendapat 403.
- Akun privat dan blokir menyembunyikan konten di feed, profil, pencarian, rekomendasi, dan chat.
- Upload melebihi batas (jumlah, ukuran, durasi) ditolak server.
- Tautan reset sandi kedaluwarsa dan sekali pakai; respons forgot-password seragam.
- Profil Orang Lain menampilkan 4 kondisi tombol yang benar; tidak bisa ada dua baris pertemanan untuk satu pasangan.
- Semua layar punya state memuat/kosong/galat; tampilan sesuai `DESIGN.md` (tanpa nilai mentah di layar).
- `flutter analyze` bersih; `npm run db:reset` memulihkan data demo; APK rilis terpasang dan berjalan terhadap backend produksi.
- Log harian dan screenshot tersedia untuk setiap tahap.

**Risiko / perlu verifikasi:** data kesehatan bersifat sensitif (UU PDP, hanya data fiktif) · risiko konten berbahaya (saran dosis) tanpa moderasi aktif; mitigasi: aturan Ruang, catatan UI, tombol laporan · realtime chat di hosting gratis (cadangan: REST + polling, demo lokal + video) · hosting gratis bisa lambat/tidur · estimasi waktu bisa meleset · versi Flutter/paket perlu dikunci dan dicek di sumber resmi.

## 13. Keputusan dan Perubahan Antar Tahap

**Keputusan awal (v1.0):**
1. Backend sendiri (Express + MySQL), bukan BaaS, agar sesuai kebutuhan matkul dan menghasilkan lebih banyak langkah terdokumentasi.
2. Didengar vs komentar diselaraskan (D-04); usia hanya ditampilkan bila ada (D-11); pesan dari non-teman di luar lingkup (D-08); kondisi/kota default tersembunyi (D-02).
3. Login Google, push notification, moderasi admin: di luar MVP.
4. Seed menyesuaikan status hubungan agar konsisten (Bagian 8).
5. `design/` bersifat opsional; `DESIGN.md` adalah acuan visual tunggal.

**Status tahap** (perbarui setiap selesai):

| Tahap | Status | Tanggal selesai | Catatan |
|---|---|---|---|
| 0 Setup | ⬜ | | |
| 1 Database | ⬜ | | |
| 2 Backend dan Auth | ⬜ | | |
| 3 Fondasi Flutter | ⬜ | | |
| 4 Auth dan Onboarding | ⬜ | | |
| 5 Beranda dan Postingan | ⬜ | | |
| 6 Komunitas | ⬜ | | |
| 7 Teman dan Profil | ⬜ | | |
| 8 Pesan dan Notifikasi | ⬜ | | |
| 9 Pengaturan | ⬜ | | |
| 10 Testing | ⬜ | | |
| 11 Deploy | ⬜ | | |

**Catatan perubahan antar tahap:** _(isi saat ada perubahan skema, paket, versi, atau keputusan baru; format: `Tahap N: <perubahan> — alasan`)_
