# Dokumentasi API Immuno (`/api/v1`)

Format respons standar:
- Sukses: `{ "success": true, "data": {}, "message": "..." }`
- Galat: `{ "success": false, "message": "...", "errors": [{ "field": "...", "message": "..." }] }`

## Health
- `GET /health`
  - Respons `200`: `{ "success": true, "data": { "status": "ok" }, "message": "Immuno API berjalan." }`

## Autentikasi
- `POST /auth/register`
  - Body: `{ "username": "bintang_baru", "email": "bintang@immuno.demo", "password": "Immuno123", "conditions": ["LUPUS"], "city": "Surabaya" }`
  - Respons `201`: `{ "success": true, "data": { "token": "...", "user": { "id": "...", "username": "...", "email": "...", "conditions": ["LUPUS"] } }, "message": "Akun berhasil dibuat." }`
  - Galat: `400` validasi, `409` email/username sudah dipakai.
- `POST /auth/login`
  - Body: `{ "identifier": "kupu_ungu", "password": "Immuno123" }` (`identifier` = email atau username)
  - Respons `200`: `{ "success": true, "data": { "token": "...", "user": { ... } }, "message": "Berhasil masuk." }`
  - Galat: `401` `"Email/username atau kata sandi salah."`
- `GET /auth/me` _(Bearer token)_
  - Respons `200`: `{ "success": true, "data": { "user": { ... } }, "message": "Profil akun termuat." }`
- `POST /auth/forgot-password`
  - Body: `{ "email": "kupu_ungu@immuno.demo" }`
  - Respons `200` (selalu seragam): `{ "success": true, "data": null, "message": "Jika email terdaftar, tautan pengaturan ulang kata sandi telah dikirim." }`
- `POST /auth/reset-password`
  - Body: `{ "token": "...", "password": "Baru12345" }`
  - Respons `200`: `{ "success": true, "data": null, "message": "Kata sandi berhasil diperbarui." }`
- `PATCH /auth/password` _(Bearer token)_
  - Body: `{ "currentPassword": "...", "newPassword": "..." }`
  - Respons `200`: `{ "success": true, "data": null, "message": "Kata sandi berhasil diganti." }`

## Ruang (Onboarding)
- `GET /rooms?scope=mine|explore&category=&q=` _(Bearer token)_
  - Respons `200`: `{ "success": true, "data": { "rooms": [...] }, "message": "Daftar Ruang termuat." }`
- `POST /rooms/join` _(Bearer token)_
  - Body: `{ "roomIds": ["<uuid>"] }`
  - Respons `200`: `{ "success": true, "data": { "joinedRoomIds": [...] }, "message": "Berhasil bergabung ke Ruang pilihan." }`


## Postingan (Tahap 5 — API Inti)
Semua endpoint di bawah wajib Bearer token (`requireAuth`).

- `GET /posts?feed=for-you|rooms&roomId=&cursor=`
  - Mengembalikan maksimal `FEED_PAGE_SIZE` (`10`) postingan terbaru beserta `nextCursor` (`string | null`).
  - Menegakkan D-01 (`author: null` untuk postingan anonim, dengan `isOwnPost: boolean`) dan D-02 (menyembunyikan postingan akun privat non-teman dan pengguna saling blokir).
  - Respons `200`: `{ "success": true, "data": { "posts": [...], "nextCursor": "..." }, "message": "Daftar postingan termuat." }`
- `GET /posts/:id`
  - Respons `200`: `{ "success": true, "data": { "post": { ... } }, "message": "Detail postingan termuat." }`
  - Galat: `404` bila tidak ada, terhapus, diblokir, atau akun privat non-teman.
- `POST /posts`
  - Body: `{ "roomId": "<uuid>", "kind": "DIDENGAR|SARAN", "content": "...", "isAnonymous": false, "media": [{ "type": "IMAGE|VIDEO", "url": "https://...", "durationSec": 30 }] }`
  - Validasi: anggota harus tergabung di `roomId` (`403` jika belum), `content` 1–2000 karakter, maks. 4 foto atau 1 video (maks. 60 detik, tidak boleh dicampur). Hashtag `#tag` diparsing ke `PostTag`.
  - Respons `201`: `{ "success": true, "data": { "post": { ... } }, "message": "Postingan berhasil dibuat." }`
- `PUT /posts/:id/reaction`
  - Body: `{ "type": "PELUK|SEMANGAT" }` (idempoten; postingan `SARAN` menolak `SEMANGAT` dengan `400`).
  - Respons `200`: `{ "success": true, "data": { "postId": "...", "type": "PELUK", "active": true, "reactionCounts": { "PELUK": 1, "SEMANGAT": 0 }, "myReactions": ["PELUK"] }, "message": "Reaksi ditambahkan." }`
- `DELETE /posts/:id/reaction`
  - Body `{ "type": "PELUK|SEMANGAT" }` atau query `?type=PELUK|SEMANGAT` (idempoten).
  - Respons `200`: `{ "success": true, "data": { "postId": "...", "type": "PELUK", "active": false, "reactionCounts": { ... }, "myReactions": [...] }, "message": "Reaksi dibatalkan." }`


## Komentar (Tahap 5 — API Komentar)
Semua endpoint di bawah wajib Bearer token (`requireAuth`).

- `GET /posts/:id/comments?cursor=`
  - Daftar komentar urut terlama ke terbaru, paginasi cursor, dengan `nextCursor` (`string | null`).
  - Komentar dari pengguna yang saling blokir disembunyikan (D-02). Postingan yang tidak boleh dilihat (privat non-teman, diblokir, terhapus) mengembalikan `404`.
  - Respons `200`: `{ "success": true, "data": { "comments": [...], "nextCursor": "..." }, "message": "..." }`
  - Isi tiap komentar: `id`, `postId`, `kind`, `content`, `isAnonymous`, `isOwnComment`, `author` (`null` bila anonim), `createdAt`.
- `POST /posts/:id/comments`
  - Body: `{ "kind": "DUKUNGAN|SARAN", "content": "..." }` (`content` wajib, dipotong spasi, maksimal `COMMENT_MAX_CHARS`).
  - Aturan D-03/D-04: postingan `DIDENGAR` hanya menerima `DUKUNGAN`; `SARAN` ditolak `400` dengan pesan "Postingan "Butuh Didengar" hanya menerima komentar dukungan, bukan saran." Postingan `SARAN` menerima keduanya.
  - Aturan D-01: bila penulis postingan anonim berkomentar di postingannya sendiri, komentarnya juga `author: null`.
  - Respons `200`: `{ "success": true, "data": { "comment": { ... } }, "message": "Komentar berhasil dikirim." }`
- `DELETE /comments/:id`
  - Hanya pemilik komentar (`403` bila bukan). Soft delete: komentar tidak muncul lagi di daftar dan tidak dihitung di `commentCount`.
  - Respons `200`: `{ "success": true, "data": { "deletedId": "<uuid>" }, "message": "..." }`
  - Galat: `404` bila komentar atau postingannya sudah terhapus.
- Tanpa token: semua endpoint mengembalikan `401`.


## Bookmark & Pencarian (Tahap 5)
Semua endpoint di bawah wajib Bearer token (`requireAuth`).

- `PUT /posts/:id/bookmark` & `DELETE /posts/:id/bookmark`
  - Idempoten. Menegakkan `canViewPost` (`404` bila postingan tidak ditemukan, terhapus, diblokir, atau akun privat non-teman).
  - Respons `200`: `{ "success": true, "data": { "postId": "...", "isBookmarked": true|false }, "message": "..." }`
- `GET /bookmarks?cursor=`
  - Daftar postingan tersimpan milik user login, paginasi cursor (`FEED_PAGE_SIZE = 10`), format item sama dengan `GET /posts` (termasuk `isBookmarked: true` dan `author: null` untuk anonim).
  - Respons `200`: `{ "success": true, "data": { "posts": [...], "nextCursor": "..." }, "message": "Daftar postingan tersimpan termuat." }`
- `GET /search?q=&cursor=`
  - Mencari isi postingan dan hashtag (`#tag`). `q` minimal 2 karakter (`400` bila terlalu pendek).
  - Menegakkan D-01 (`author: null` untuk anonim) dan D-02 (menyembunyikan akun privat non-teman dan blokir dua arah).
  - Respons `200`: `{ "success": true, "data": { "posts": [...], "nextCursor": "..." }, "message": "Hasil pencarian termuat." }`


## Bookmark & Pencarian (Tahap 5)
Semua endpoint di bawah wajib Bearer token (`requireAuth`).

- `PUT /posts/:id/bookmark` & `DELETE /posts/:id/bookmark`
  - Idempoten. Menegakkan `canViewPost` (`404` bila postingan tidak ditemukan, terhapus, diblokir, atau akun privat non-teman).
  - Respons `200`: `{ "success": true, "data": { "postId": "...", "isBookmarked": true|false }, "message": "..." }`
- `GET /bookmarks?cursor=`
  - Daftar postingan tersimpan milik user login, paginasi cursor (`FEED_PAGE_SIZE = 10`), format item sama dengan `GET /posts` (termasuk `isBookmarked: true` dan `author: null` untuk anonim).
  - Respons `200`: `{ "success": true, "data": { "posts": [...], "nextCursor": "..." }, "message": "Daftar postingan tersimpan termuat." }`
- `GET /search?q=&cursor=`
  - Mencari isi postingan dan hashtag (`#tag`). `q` minimal 2 karakter (`400` bila terlalu pendek).
  - Menegakkan D-01 (`author: null` untuk anonim) dan D-02 (menyembunyikan akun privat non-teman dan blokir dua arah).
  - Respons `200`: `{ "success": true, "data": { "posts": [...], "nextCursor": "..." }, "message": "Hasil pencarian termuat." }`


## Teman, Profil Pengguna Lain, & Blokir (Tahap 7)
Semua endpoint di bawah wajib Bearer token (`requireAuth`). Email pengguna tidak pernah dikirim ke pengguna lain (D-01).

- `GET /friends`
  - Mengembalikan `{ friends, incomingRequests, outgoingRequests }` milik user login (pengguna yang saling blokir disembunyikan).
- `POST /friends/requests`
  - Body: `{ "userId": "<uuid>" }`. Menegakkan D-07 (1 baris per pasangan `pairKey`, tolak diri sendiri `400`, tolak duplikat `409`, tolak jika diblokir `404`).
- `POST /friends/requests/:id/accept` & `POST /friends/requests/:id/reject`
  - Hanya penerima (`addresseeId`) yang boleh menerima atau menolak (`403` jika bukan).
- `DELETE /friends/:userId`
  - Menghapus pertemanan atau membatalkan permintaan pertemanan dengan `userId`.
- `GET /users/search?q=`
  - Mencari pengguna berdasarkan `username` (minimal 2 karakter, `400` jika kurang). Tidak menampilkan pengguna yang saling blokir.
- `GET /users/:id`
  - Profil pengguna lain dengan `friendshipStatus` (`NONE` | `PENDING_OUT` | `PENDING_IN` | `FRIENDS`). Menghormati `isPrivate`, `showCity`, `showCondition` (D-02). Pengguna yang saling blokir mengembalikan `404`.
- `POST /users/:id/block` & `DELETE /users/:id/block`
  - Blokir dua arah (`POST` memutus pertemanan dan permintaan yang ada).
- `GET /users/:id` (tambahan): menyertakan `joinedAt`, `friendCount`, `postCount` (publik non-anonim), dan `rooms` (maks. 5 nama); akun privat non-teman hanya menerima info dasar.
- `GET /users/:id/posts?cursor=`: daftar postingan publik non-anonim milik pengguna, format sama dengan `GET /posts`, menghormati privasi dan blokir.


## Chat 1-lawan-1 (Tahap 8)
Semua endpoint di bawah wajib Bearer token (`requireAuth`). Menegakkan aturan D-08 (hanya antar teman berstatus `ACCEPTED`) dan D-02 (blokir dua arah ditolak).

- `GET /conversations`
  - Daftar percakapan user login, diurutkan dari pesan terbaru (`peer: { id, username, avatarUrl }`, `lastMessage`, `unreadCount`, `updatedAt`). Percakapan dengan pengguna yang saling blokir disembunyikan.
- `GET /conversations/unread-count`
  - Respons `200`: `{ "success": true, "data": { "unreadCount": 2 }, "message": "..." }`
- `POST /conversations`
  - Body: `{ "userId": "<uuid>" }`. Membuat atau mengembalikan percakapan yang sudah ada dengan teman.
  - Galat: `400` jika diri sendiri, `403` jika bukan teman, `404` jika pengguna tidak ada/diblokir.
- `GET /conversations/:id/messages?cursor=`
  - Daftar pesan dalam percakapan (paginasi cursor `LIST_PAGE_SIZE = 20`, terbaru dulu) sekaligus menandai pesan lawan bicara sebagai terbaca (`readAt`).
  - Galat: `403` jika bukan peserta atau ada blokir, `404` jika percakapan tidak ditemukan.
- `POST /conversations/:id/messages`
  - Body: `{ "content": "..." }` (wajib 1–1000 karakter, `MESSAGE_MAX_CHARS = 1000`).
  - Respons `201`: `{ "success": true, "data": { "message": { "id", "conversationId", "senderId", "isOwnMessage", "content", "readAt", "createdAt" } }, "message": "Pesan terkirim." }`
  - Galat: `400` jika kosong/`> 1000` karakter, `403` jika bukan peserta, pertemanan putus, atau diblokir.
- `PATCH /users/me` _(Bearer token)_
  - Body (opsional, minimal satu harus diisi): `{ "city": "Bandung", "conditions": ["LUPUS", "HASHIMOTO"] }`
  - Hanya mengubah `city` dan `conditions` milik user login (`username`, `email`, dan `role` tidak dapat diubah).
  - Respons `200`: `{ "success": true, "data": { "user": { ... } }, "message": "Profil berhasil diperbarui." }` (format `user` sama dengan `GET /auth/me`).
  - Galat: `400` validasi (kosong, kota > 100 karakter, kondisi tidak valid), `401` tanpa token.
