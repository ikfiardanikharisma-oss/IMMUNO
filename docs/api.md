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
