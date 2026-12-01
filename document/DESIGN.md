# DESIGN: Immuno (acuan UI Flutter sampai akhir proyek)

> Dibaca AI Agent bersama `00_MASTER_CONTEXT.md` dan `README.md`. Berkas ini hanya soal **tampilan dan konsistensi UI/UX**; aturan bisnis dan isi layar mengikuti `00_MASTER_CONTEXT.md`.
> Semua nilai di bawah **diekstrak dari 32 layar desain** (artboard 390×844), bukan karangan. Aplikasi dibangun dengan **Flutter/Dart**; folder `design/` (HTML) hanya referensi visual opsional dan **tidak dipakai di kode**.

## 1. Prinsip

- **Hangat, lembut, aman.** Aplikasi untuk penyintas penyakit autoimun: tidak klinis, tidak ramai, tidak menghakimi. Permukaan putih, aksen ungu, sudut membulat, hampir tanpa bayangan.
- **Light mode saja.** Antarmuka **Bahasa Indonesia** seluruhnya. Portrait, patokan lebar 390 dp (harus tetap rapi di 360–430 dp).
- Material 3 dipakai sebagai **dasar** (`useMaterial3: true`), tetapi seluruh warna, font, bentuk, dan jarak **ditimpa** token di bawah. Dilarang memakai warna atau gaya bawaan Material (ungu/biru default, `ElevatedButton` bawaan tanpa tema, dll).
- **Tidak ada nilai desain langsung di layar.** Warna lewat `AppColors`, teks lewat `AppTextStyles`, jarak lewat `AppSpacing`, sudut lewat `AppRadius`. Tidak ada `Color(0xFF...)`, `fontSize: 14`, atau `EdgeInsets.all(16)` mentah di berkas layar (`features/**/screens`).
- Pakai **widget reusable di `lib/core/widgets/`** (Bagian 6). Jangan membuat widget duplikat.
- Layar dibuat dengan konten yang bisa digulir (`ListView`/`CustomScrollView`), bukan tinggi tetap 844. Gunakan `SafeArea` (padding atas 28 di desain hanyalah tiruan status bar).

## 2. Warna

Nama token = nama konstanta di `lib/core/theme/app_colors.dart`.

| Token | Hex | Pemakaian |
|---|---|---|
| `primary` | `#853385` | tombol utama, tab/nav aktif, tag, avatar teks, switch aktif, bubble pesan sendiri, border pilihan |
| `onPrimary` | `#FFFFFF` | teks/ikon di atas `primary` |
| `primaryDeep` | `#660066` | ikon tombol tengah (FAB) di bottom nav |
| `accent` | `#EFBBFF` | latar FAB tengah, lingkaran kedua logo, awal gradien media |
| `primarySoft` | `#F4E9F7` | latar avatar, tag standar, kotak tanggal event |
| `primarySurface` | `#F7EEF9` | latar pilihan terpilih, kartu "Disematkan", latar sorotan |
| `inputFill` | `#F6F0F7` | latar input dan chip tidak aktif |
| `textPrimary` | `#3B1243` | judul dan isi utama |
| `textSecondary` | `#6E5775` | meta (waktu, subjudul), teks bantu |
| `textMuted` | `#7A6580` | placeholder, ikon/label nav nonaktif, label tab nonaktif |
| `chipText` | `#5A3F63` | teks chip filter tidak aktif |
| `border` | `#E8D8EC` | border input outline, tombol reaksi, chip |
| `borderSoft` | `#F0E6F3` | border kartu, garis atas bottom nav, garis bawah tab |
| `radioBorder` | `#CC9ACC` | lingkaran radio belum dipilih |
| `switchOff` | `#D9CFDC` | trek switch nonaktif |
| `dotInactive` | `#E3CBEA` | titik indikator splash nonaktif |
| `surface` | `#FFFFFF` | latar layar, kartu, bubble lawan bicara |
| `successBg` / `successText` | `#DDF3EA` / `#14694A` | tag "Butuh Saran", pill "Terdaftar/Tergabung" ringan |
| `warmBg` / `warmText` | `#FFE9E1` / `#A83A18` | tag "Butuh Didengar" |
| `peach` | `#FFD9C7` | ujung gradien placeholder media/sampul |
| `danger` | `#C2362B` | teks dan border tombol "Keluar", "Hapus akun", aksi destruktif |
| `badge` | `#E5484D` | lencana angka notifikasi/pesan |
| `scrim` | `rgba(34,32,74,0.75)` | tombol play video, tombol hapus (x) di thumbnail |
| `fabShadow` | `rgba(133,51,133,0.30)` | satu-satunya bayangan: tombol tengah bottom nav |

**Gradien media/sampul** (`AppColors.mediaGradient`): linear 135°, `#EFBBFF` → `#FFD9C7`. Dipakai sebagai placeholder saat gambar belum termuat atau tidak ada, dengan label teks `primary` 13/700 ("Foto", "Sampul ruang").

**Makna warna tag (wajib teks, bukan warna saja):**
| Teks tag | Latar / teks |
|---|---|
| Butuh Didengar | `warmBg` / `warmText` |
| Butuh Saran | `successBg` / `successText` |
| Disematkan, kondisi, ruang | `primarySoft` / `primary` |

**Kontras (dihitung):** `textPrimary`/putih 15.5, `textSecondary`/putih 6.4, `textMuted`/putih 5.3, `textMuted`/`inputFill` 4.7, putih/`primary` 7.5, `warmText`/`warmBg` 5.5, `successText`/`successBg` 5.7, `danger`/putih 5.5. Semua ≥ 4.5 (WCAG AA). **Pengecualian kecil:** putih di atas `badge` = 3.9 (teks 11/700 pada lencana); biarkan sesuai desain, jangan diperkecil.

## 3. Tipografi

- **Satu font: Plus Jakarta Sans** (bobot 400, 600, 700) lewat paket `google_fonts`. Fallback `sans-serif`. Tidak ada font lain.
- Ukuran dalam `sp`. Tingkatan (nama = `AppTextStyles.*`):

| Token | Ukuran / bobot | Dipakai untuk |
|---|---|---|
| `display` | 36 / 700 | nama "Immuno" di Splash |
| `h1` | 24 / 700 | judul layar utama di header (Beranda, Komunitas, Pesan, Pengaturan) |
| `h2` | 20 / 700 | judul bagian dalam layar ("Buat akun", angka statistik profil) |
| `h3` | 18 / 700 | nama ruang, judul di header chat, tanggal pada kotak event |
| `titleItem` | 15 / 700 | username di kartu/baris, judul item daftar |
| `body` | 14 / 400, tinggi 1.5 | isi postingan, komentar, input, tab, bubble (tinggi 1.45) |
| `label` | 13 / 700 | label field di atas input |
| `meta` | 13 / 400 | waktu, subjudul, info sekunder, teks chip dan tombol reaksi |
| `tag` | 12 / 400 (12/700 untuk pill status) | tag postingan, kondisi |
| `micro` | 11 / 400 (11/700 aktif) | label bottom nav, lencana angka, "NOV" di kotak tanggal |
| `button` | 16 / 700 | teks tombol primer dan sekunder |

- Ukuran 26, 28, dan 30 muncul sekali-dua kali di desain (judul/angka besar khusus). Cek berkas desain terkait sebelum dipakai; jangan dijadikan token baru.
- Angka statistik dan jam memakai `FontFeature.tabularFigures()`.

## 4. Jarak, Bentuk, Elevasi

**Jarak** (`AppSpacing`): kelipatan 2–4 dp. Nilai yang ada di desain:

| Token | dp | Pemakaian |
|---|---|---|
| `screenH` | 20 | padding horizontal semua layar |
| `headerTop` / `headerBottom` | SafeArea / 10 | header layar |
| `gapSection` | 12 | jarak vertikal antar blok di body |
| `gapRow` | 12 | jarak horizontal dalam baris (avatar–teks) |
| `gapCard` | 10 | jarak vertikal di dalam kartu |
| `gapChip` | 8 | jarak antar chip dan tombol reaksi |
| `gapIcon` | 10 | jarak antar ikon header |
| `cardPad` | 16 | padding kartu |
| `listItemPad` | 14 | padding baris daftar |
| `fieldGap` | 6 | jarak label–input |

**Radius** (`AppRadius`):

| Token | dp | Dipakai pada |
|---|---|---|
| `full` | 999 | avatar, FAB, tombol ikon bulat, titik, radio |
| `chip` | 20 | chip filter |
| `card` | 18 | kartu postingan/ruang, tombol reaksi, bubble chat |
| `item` | 16 | baris daftar, kartu pilihan |
| `control` | 14 | tombol, input, placeholder media |
| `switch` | 13 | switch |
| `small` | 12 | tag, thumbnail, kotak tanggal, pill status |
| `grid` | 10 | sel grid media |
| `badge` | 9 | lencana angka |
| bubble tail | 4 | sudut bawah bubble (kanan untuk sendiri, kiri untuk lawan) |

**Elevasi:** **datar.** Kartu tanpa bayangan (cukup border 1 `borderSoft`). Satu-satunya bayangan: FAB tengah (`0 4 12 fabShadow`). Dialog dan bottom sheet (tidak ada di desain) memakai putih, radius `card`, tanpa bayangan tambahan selain scrim bawaan.

**Interaksi:** umpan balik tekan lembut (ripple/`InkWell` warna `primarySoft`), tanpa animasi berlebihan. **Area sentuh minimal 44 dp** (desain memakai `min-height: 44` pada tombol dan 48 pada item nav).

## 5. Layout dan Navigasi

- **Shell utama (setelah login):** bottom navigation 5 posisi: **Beranda · Komunitas · [Tulis] · Teman · Profil**. Posisi tengah adalah **FAB bulat** (bukan tab) yang membuka layar Tulis Postingan.
- **Bottom nav:** latar putih, garis atas 1 `borderSoft`, padding `8 / 6 / 18` (atas / samping / bawah; bawah ditambah safe area), tiap item min-tinggi 48, ikon 24 (stroke 1.8), label 11. Aktif: warna `primary` + label 700. Nonaktif: `textMuted`. **FAB:** 52 dp bulat, latar `accent`, ikon `+` warna `primaryDeep`, `fabShadow`, naik 22 dp dari garis nav.
- **Header layar utama** (Beranda, Komunitas, Teman, Pesan, Profil): judul `h1` kiri, hingga tiga tombol ikon bulat di kanan: Cari, Pesan (lencana jumlah belum dibaca), Notifikasi (lencana). Beranda menampilkan logo + "Immuno" sebagai judul.
- **Header sub-layar** (Pengaturan, Detail, Ruang, dst.): tombol kembali bulat (44) di kiri, judul `h1` (atau `h3` untuk judul panjang/ruang), aksi opsional di kanan (teks "Laporkan", "Profil", "Batal", ikon lainnya).
- **Tombol ikon bulat:** 44×44, latar putih, border 1 `borderSoft`, ikon 22 warna `textPrimary`. Lencana: pojok kanan atas (offset -4), min 18×18, `badge`, teks putih 11/700, padding horizontal 5.
- **Tab di dalam layar** (Ruang, Teman, Pesan, Profil, Tersimpan, Notifikasi): label 14, aktif `primary` 700 dengan garis bawah 3 dp `primary`, nonaktif `textMuted`; garis bawah penuh 1 `borderSoft`; padding vertikal 10; tiap tab lebar sama.
- **Chip filter** (Beranda, Jelajahi, Notifikasi, Cari): padding `8×14`, radius `chip`, 13. Nonaktif: latar `inputFill`, teks `chipText`, tanpa border. Aktif: latar `primary`, teks putih. Gulir horizontal, jarak 8.

## 6. Komponen Reusable

Dibuat sekali di `lib/core/widgets/`, dipakai semua layar. Ukuran persis:

| Widget | Spesifikasi |
|---|---|
| `AppAvatar` | lingkaran 38, latar `primarySoft`, inisial username `primary` 14/700. Varian 56 (header ruang, border putih 3, huruf 20). Foto profil bila ada (`cached_network_image`). |
| `AppTag` | padding `4×10`, radius 12, teks 12; warna sesuai Bagian 2. |
| `PrimaryButton` | tinggi min 44, padding vertikal 12, radius 14, latar `primary`, teks putih 16/700, tanpa bayangan; lebar penuh secara default. Keadaan loading: spinner putih 20. Nonaktif: `primary` 40% opasitas. |
| `SecondaryButton` | seperti primer, latar putih, border 1 `primary`, teks `primary`. |
| `DangerButton` | seperti sekunder dengan teks dan border `danger` (Keluar, Hapus akun). |
| `AppTextField` | latar `inputFill`, tanpa border, radius 14, padding `13×14`, teks 14 `textPrimary`, placeholder `textMuted`. Label di atas: 13/700, jarak 6. Galat: border 1 `danger` + pesan 12 `danger` di bawah. |
| `AppChip` | Bagian 5 (chip filter). Varian pilihan kondisi di Daftar/Edit Profil sama. |
| `AppTabs` | Bagian 5. |
| `PostCard` | kartu putih, border 1 `borderSoft`, radius 18, padding 16, jarak isi 10. Baris atas: `AppAvatar` + (username `titleItem` / meta `meta`: "Nama ruang · waktu relatif"). Lalu `AppTag` jenis postingan, isi `body`, media (opsional), baris reaksi. |
| `ReactionButton` | tinggi min 44, padding `8×12`, radius 18, latar putih, border 1 `border`, teks 13 `textPrimary` ("Peluk 24"). Aktif (sudah diberi reaksi): latar `primarySoft`, border `primary`, teks `primary`. |
| `MediaPreview` | tinggi 170, radius 14, gambar penuh (`BoxFit.cover`); fallback `mediaGradient` + label. Video: tombol play 46 bulat `scrim` + durasi 12 putih pojok kanan bawah (offset 10/8). |
| `MediaThumb` | 84×84, radius 12; tombol hapus 22 bulat `scrim` pojok kanan atas (offset 4). |
| `MediaGrid` | 3 kolom, jarak 6, kotak 1:1, radius 10 (tab Media). |
| `AppListTile` | kartu putih border 1 `borderSoft`, radius 16, padding 14, min tinggi 56. Judul `titleItem`, subjudul `meta`, trailing `›` atau switch. |
| `SettingSwitch` | 44×26, radius 13, padding 3, thumb putih 20. Aktif `primary` (thumb kanan), nonaktif `switchOff` (thumb kiri). |
| `RadioDot` | 22 bulat, border 2 `radioBorder`; terpilih: border `primary` + titik dalam 10 `primary`. |
| `OptionCard` | radius 16, padding `12×14`, border 2 `borderSoft`, latar putih; terpilih: border `primary` + latar `primarySurface`. Judul `titleItem`, subjudul `meta`. (Pilihan "Aku butuh", pilih Ruang.) |
| `ChatBubble` | maks lebar 78%, padding `10×14`, radius 18, teks 14 tinggi 1.45. Sendiri: latar `primary`, teks putih, rata kanan, sudut kanan-bawah 4. Lawan: latar putih, border 1 `borderSoft`, rata kiri, sudut kiri-bawah 4. Bubble foto: padding 6, gambar 190×120 radius 14. |
| `DateBlock` | lebar 52, latar `primarySoft`, radius 12, padding vertikal 8, tanggal 18/700 `primary` + bulan 11 kapital. |
| `StatPair` | angka `h2` di atas label `meta`, rata tengah, tiga kolom sama lebar. |
| `CountBadge` | Bagian 5. |
| `ImmunoLogo` | dua lingkaran (lihat Bagian 7), ukuran 30 (header) dan 104 (splash). |
| `EmptyState` | teks `titleItem` + satu kalimat `meta`, rata tengah. |
| `SkeletonBox` | blok `primarySoft` dengan shimmer lembut, radius sesuai komponen yang digantikan. |
| `ConfirmDialog` | putih, radius 18, judul `h3`, isi `body`, dua tombol (sekunder + primer, atau `DangerButton` untuk destruktif). |

**State wajib di setiap layar data:** memuat (skeleton, bukan spinner layar penuh), kosong (`EmptyState`), galat (pesan ramah + tombol "Coba lagi", tanpa jejak teknis), sukses. Aksi gagal memakai `SnackBar` (latar `textPrimary`, teks putih).

## 7. Ikon dan Logo

- **Gaya ikon desain:** outline, ukuran 24 (22 di tombol bulat), `stroke-width` 1.8, ujung dan sambungan bulat, tanpa isian. Pakai paket **Lucide** (`lucide_icons_flutter`; nama paket dan ikon diperiksa di pub.dev saat instalasi) agar gaya sama. Tidak ada paket ikon lain.

| Kebutuhan | Ikon Lucide (acuan) |
|---|---|
| Beranda | `house` |
| Komunitas | `users` |
| Tulis (FAB) | `plus` |
| Teman | `heart` |
| Profil | `user` |
| Cari | `search` |
| Pesan | `message-square` |
| Notifikasi | `bell` |
| Kembali | `arrow-left` |
| Foto / Video | `image` / `play` |
| Tutup/Hapus | `x` |
| Terdaftar/Tergabung | `check` |

- **Logo Immuno:** dua lingkaran sama besar yang saling menimpa, di kanvas 64×64: lingkaran kiri pusat (23, 32) jari-jari 17 `primary`; lingkaran kanan pusat (41, 32) jari-jari 17 `accent` dengan opasitas 0.85. Buat dengan `CustomPainter` (tanpa SVG), skala menurut ukuran widget. Wordmark "Immuno" 700. Tagline di Splash: "Bersama, lebih kuat." (`meta` ukuran 15, `textSecondary`). Tagline di Login: "Ruang aman untuk penyintas autoimun".

```dart
class ImmunoLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas.drawCircle(Offset(23 * s, 32 * s), 17 * s, Paint()..color = AppColors.primary);
    canvas.drawCircle(Offset(41 * s, 32 * s), 17 * s,
        Paint()..color = AppColors.accent.withOpacity(0.85));
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
```

## 8. Pemetaan ke Flutter

Berkas theme di `app/lib/core/theme/`: `app_colors.dart`, `app_text_styles.dart`, `app_spacing.dart`, `app_radius.dart`, `app_theme.dart`.

```dart
ThemeData buildAppTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    ),
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
    splashFactory: InkRipple.splashFactory,
    dividerColor: AppColors.borderSoft,
  );
}
```

`AppTextStyles` dibuat dari `GoogleFonts.plusJakartaSans(...)` sesuai tabel Bagian 3. Router dan struktur fitur ada di `00_MASTER_CONTEXT.md`.

## 9. Inventaris Layar (32)

Nama berkas di `design/` tidak selalu sama dengan judul layar. Tabel ini yang berlaku.

| Berkas | Judul layar | Komponen kunci |
|---|---|---|
| Splash | Splash | logo 104, wordmark `display`, tagline, 3 titik indikator (8 dp, aktif `primary`, lainnya `dotInactive`) |
| Login | Login | logo, `AppTextField` x2, link "Lupa kata sandi?", `PrimaryButton`, pemisah "atau", tombol "Lanjut dengan Google", link Daftar |
| LupaSandi | Lupa Kata Sandi | kembali, penjelasan, `AppTextField` email, `PrimaryButton`, "Kirim ulang" |
| Daftar | Daftar | username samaran + catatan "Nama aslimu tidak ditampilkan.", email, sandi, chip kondisi (opsional), kota, checkbox setuju, `PrimaryButton` |
| Onboarding | Pilih Ruang | `OptionCard` + `RadioDot` per ruang, tombol "Lanjut (N dipilih)", tautan "Lewati dulu" |
| Main | Beranda | header logo + 3 ikon, chip filter (Untukmu, Ruang saya, per ruang), `PostCard` (teks/foto/video), bottom nav |
| Cari | Cari | field cari + "Batal", tab Postingan/Ruang/Orang, pencarian terakhir (+ "Hapus semua"), topik populer (chip `#tag`) |
| Notifikasi | Notifikasi | "Tandai dibaca", chip Semua/Dukungan/Teman/Komunitas, bagian "Baru"/"Sebelumnya", baris dengan avatar, aksi Terima/Tolak |
| HariBuruk | Detail Postingan | header "Cerita" + "Laporkan", `PostCard` lengkap, "Dukungan (N)", komentar (Suka · Balas), catatan komentar saran nonaktif, input "Kirim dukungan..." |
| Tulis | Tulis Postingan | "Batal", pilih ruang, area teks, `MediaThumb`, "Tambah Foto/Video" (maks. 4 foto atau 1 video), pilihan "Aku butuh" (Didengar / Saran), switch "Posting anonim", catatan larangan saran obat, "Kirim" |
| Tersimpan | Tersimpan | tab Postingan/Media, `PostCard` + "Hapus tersimpan" |
| Baterai | Komunitas (Ruang saya) | tab Ruang saya/Jelajahi, cari ruang, baris ruang (avatar huruf, "N postingan baru", "Tergabung"), "Disarankan untukmu" |
| Jelajahi | Komunitas (Jelajahi) | chip kategori (Semua, Kondisi, Gaya hidup, Mental, Kampus & kerja), "Populer minggu ini", "Baru dibuat", tombol Gabung |
| Ruang | Ruang (Postingan) | sampul 90 penuh lebar, avatar 56, nama, deskripsi, "Tergabung" + "Notifikasi", tab, tombol "+ Posting di ruang ini", kartu Disematkan, `PostCard` |
| RuangEvent | Ruang (Event) | `DateBlock` + judul + lokasi + tombol Daftar/"✓ Terdaftar" |
| EventDetail | Detail Event | gambar event, judul, ruang, waktu + "Tambah ke kalender", lokasi + "Lihat di peta", deskripsi, penyelenggara, peserta (avatar + "+N lainnya"), "✓ Terdaftar · Batalkan" |
| RuangAnggota | Ruang (Anggota) | cari anggota, "Admin & moderator" (tag Admin/Mod), "Anggota" dengan tombol Ajak/Teman |
| RuangAturan | Ruang (Aturan) | daftar bernomor (judul + penjelasan), "Laporkan ke moderator" |
| Teman | Teman (Rekomendasi) | tab Rekomendasi/Teman saya/Permintaan, kartu rekomendasi (kondisi · usia · kota, bio), "Ajak Berteman", "Lihat Profil", baris ringkas "Ajak" |
| TemanSaya | Teman Saya | cari teman, baris teman + tombol "Pesan" |
| Permintaan | Permintaan Teman | baris masuk (Terima/Tolak, "N teman sama"), "Permintaan terkirim" (Batalkan) |
| ProfilLain (1–4) | Profil Orang Lain | satu layar, 4 kondisi tombol: **Ajak Berteman** (+catatan pesan), **Permintaan terkirim · Batalkan**, **"@x ingin berteman denganmu" Terima/Tolak**, **✓ Berteman + Kirim Pesan**; `StatPair` (Postingan, Teman, Ruang sama), chip ruang, tab Postingan/Media |
| Event | Profil Saya | avatar, username, kondisi, bio, `StatPair` (Postingan, Teman, Dukungan), "Edit Profil", chip ruang, tab Postingan/Media/Tersimpan |
| EditProfil | Edit Profil | "Ganti foto", username, bio, kota, chip kondisi, switch "Tampilkan kondisi" / "Tampilkan kota", "Simpan" |
| Pesan | Pesan | tab Teman/Permintaan (N), cari percakapan, baris (avatar, pesan terakhir, jam, lencana belum dibaca) |
| Dokter | Chat | header (avatar, username, "Online", "Profil"), pemisah tanggal, `ChatBubble`, input (+, field, "Kirim") |
| Pengaturan | Pengaturan | bagian Akun, Notifikasi (3 switch), Lainnya, tombol "Keluar" (`DangerButton`) |
| Privasi | Privasi & Keamanan | switch Akun privat, pilihan siapa boleh mengajak berteman / mengirim pesan, switch kondisi/kota, Akun diblokir, Unduh data saya, Hapus akun (`danger`) |
| Laporkan | Laporkan | 6 alasan (radio), keterangan opsional, "Kirim laporan" |

## 10. Nada Bahasa

- Hangat, suportif, tidak menghakimi. Contoh: "Pelan-pelan itu tetap maju." Hindari kata menyalahkan ("gagal", "salah kamu").
- Tidak memberi saran medis, dosis, atau diagnosis di teks bawaan aplikasi. Pesan pengingat: "Saran obat dan dosis tidak diperbolehkan."
- Pesan galat singkat dan ramah, tanpa istilah teknis ("Koneksi bermasalah. Coba lagi ya.").
- Panggilan "kamu". Istilah tetap: Ruang, Peluk, Semangat, Saran, Dukungan, Butuh Didengar, Butuh Saran, Teman Senasib.
- Waktu relatif "2 jam lalu", "Kemarin", nama hari; tanggal panjang "Sabtu, 23 Nov". Zona WIB.

## 11. Yang Tidak Boleh

- Warna/ukuran/radius/font mentah di layar; font, paket UI, atau paket ikon di luar daftar; komponen duplikat dari `core/widgets`.
- Dark mode, bayangan pada kartu, border tebal selain pada `OptionCard` (2 dp), gradien selain `mediaGradient`.
- Status yang hanya dibedakan warna tanpa teks (semua tag punya teks).
- Menampilkan nama asli atau email pengguna lain di UI; menampilkan identitas penulis pada postingan anonim.
- Fitur atau layar yang tidak ada di `00_MASTER_CONTEXT.md`.

## 12. Catatan dan Pertanyaan Terbuka dari Desain

1. **Didengar vs komentar:** pilihan "Didengar" berlabel "Hanya reaksi", tetapi Detail Postingan menampilkan komentar "Dukungan". Diputuskan di `00_MASTER_CONTEXT.md` D-04.
2. **Ruang.dc:** meta kartu tertulis "2 jam lalu · 2 jam lalu" (kemungkinan salah ketik). Di dalam halaman Ruang tampilkan **waktu saja**.
3. **Label ruang "Tanya Pengalaman"** di Beranda dianggap nama ruang (ada di seed).
4. **Usia ("20-25 th")** tampil di profil dan rekomendasi, tetapi tidak ada isian usia di Daftar/Edit Profil (lihat D-11).
5. **Layar yang belum didesain:** Kebijakan Privasi, Aturan Komunitas, Bantuan, Tentang Immuno, daftar Akun diblokir, pilihan privasi (siapa boleh...). Dibuat sederhana dengan pola `AppListTile` dan teks statis.
6. **Placeholder** `[JAM]`, `[jumlah]`, `[Nama tempat]`, `[x.x]` di desain adalah data dinamis dari API/seed.
7. Tombol **"Lanjut dengan Google"** ada di desain; di luar MVP (lihat `00_MASTER_CONTEXT.md` bagian 1).
8. Tinggi header 28 dp di atas hanyalah tiruan status bar: pakai `SafeArea`.
