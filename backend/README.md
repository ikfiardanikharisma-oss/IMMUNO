# Immuno Backend

REST API berbasis Node.js, Express, TypeScript, Prisma ORM (v7), dan MySQL untuk aplikasi komunitas **Immuno**.

## Prasyarat
- Node.js >= 20
- MySQL berjalan (mis. lewat XAMPP / Laragon) dan database kosong bernama `immuno`

## Cara Menjalankan
1. Masuk ke folder `backend/` dan pasang dependensi:
   ```bash
   cd backend
   npm install
   ```
2. Salin `.env.example` menjadi `.env` (jika belum ada), lalu sesuaikan `DATABASE_URL` (host, user, password MySQL, port) dan `JWT_SECRET`:
   ```bash
   cp .env.example .env
   ```
3. Jalankan migrasi dan seed database:
   ```bash
   npm run db:reset
   ```
4. Jalankan server mode development:
   ```bash
   npm run dev
   ```
   Server berjalan di `http://localhost:3000/api/v1` (cek `GET /api/v1/health`).

## Perintah Penting
- `npm run dev` — Menjalankan server development (`tsx watch`)
- `npm run build` — Kompilasi TypeScript (`tsc`) ke folder `dist/`
- `npm start` — Menjalankan hasil build produksi
- `npm run db:migrate` — Menjalankan `prisma migrate dev`
- `npm run db:seed` — Mengisi data seed (idempoten)
- `npm run db:reset` — Menghapus, migrasi ulang, dan menjalankan seed

## Akun Demo Seed
Semua akun seed memakai kata sandi: `Immuno123`
- Utama: `kupu_ungu` (`kupu_ungu@immuno.demo`)
- Lainnya: `rembulan`, `senja_tenang`, `ombak_kecil`, `fajar_baru`, `lintang`, `mentari_pagi`, `admin_lupus`, `moderator_ani`
