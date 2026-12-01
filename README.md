# MaxRep

**Catat Beban, Atur Diet & Bulking, Capai Performa Terbaikmu.**

MaxRep adalah aplikasi Flutter frontend-only untuk mencatat rutinitas latihan beban, progres set dan repetisi, jeda istirahat, asupan kalori/makro, riwayat sesi, dan personal record.

## Masalah dan solusi

Catatan latihan dan nutrisi yang terpisah membuat progressive overload, waktu istirahat, dan kecukupan kalori/protein sulit dipantau. MaxRep menyatukan pencatatan sesi gym dan menu makanan dalam satu antarmuka dengan ringkasan progres yang diperbarui langsung. Semua data merupakan data demo lokal di memori; aplikasi tidak mengakses backend atau API.

## Fitur

- Rutinitas Push, Pull, Legs, dan Upper Body Express; sesi bebas; tambah gerakan dan set; edit beban/reps; tandai set selesai.
- Rest timer otomatis dengan pilihan 60/90/120 detik, pause/resume, tambah 15 detik, dan skip.
- Ringkasan sesi menyimpan riwayat dan menghitung total volume dari set yang selesai.
- Mode Bulking/Cutting, estimasi target kalori dari profil, target manual, 14 rekomendasi makanan dan sumber protein dengan takaran saji/makro/waktu makan, filter kategori & waktu, menu custom, dan log porsi.
- Filter dan detail riwayat sesi, hapus riwayat, profil fisik, pengaturan timer, serta tracker PR.
- Login, registrasi profil demo, akun tamu satu klik, dan logout; autentikasi berjalan lokal tanpa backend.
- Antarmuka gelap merah dengan kartu frosted-glass dan panduan singkat pada fitur penting.

### Akun demo

- **Email:** `raihaan@maxrep.app`
- **Password:** `maxrep123`

Email dan password akun baru hanya disimpan di memori aplikasi untuk keperluan demo dan akan hilang saat aplikasi dimulai ulang.

## Struktur

```text
lib/
  data/app_state.dart                # Reactive state dan data mock aplikasi
  models/workout_model.dart          # Model latihan, profil, PR, dan nutrisi
  pages/
    account_page.dart                # Profil, PR, pengaturan timer
    history_page.dart                # Filter, detail, dan penghapusan sesi
    home_page.dart                   # Dashboard dan pilihan rutin
    login_page.dart                  # Login dan registrasi frontend-only
    nutrition_page.dart              # Target makro, menu, dan log makanan
    workout_session_page.dart        # Pencatatan sesi dan set
  widgets/
    liquid_glass.dart                # Komponen glass dan latar aplikasi
    rest_timer_banner.dart           # Timer istirahat interaktif
```

## Menjalankan aplikasi

Pastikan Flutter SDK tersedia, lalu dari direktori proyek jalankan:

```sh
flutter pub get
flutter run
```

Validasi kode:

```sh
flutter analyze
flutter test
```

## Poster proyek

- **Judul:** MaxRep — Workout, Gym, Diet & Bulking Tracker
- **Tagline:** Catat Beban, Atur Diet & Bulking, Capai Performa Terbaikmu.
- **Masalah:** Catatan terpisah membuat progres latihan dan asupan sulit konsisten dipantau.
- **Solusi:** Satu aplikasi untuk sesi latihan, progressive overload, rest timer, nutrisi, dan PR.
- **Fitur utama:** Rutin & sesi bebas, logging set, target kalori/makro, menu dan log makan, riwayat, profil, dan PR.
- **Tech stack:** Flutter, Dart, ChangeNotifier, Material 3, Google Fonts (frontend-only, tanpa backend/API).

## Alur video demo (1,5–2 menit)

1. **0:00–0:15** — Buka MaxRep, jelaskan dashboard, ringkasan minggu, dan kartu program.
2. **0:15–0:55** — Mulai Push Day, ubah beban/reps, centang set, demonstrasikan rest timer (pause, +15 detik, skip), lalu simpan sesi.
3. **0:55–1:20** — Buka Nutrisi, bandingkan mode Bulking/Diet, ubah target, tambahkan menu ke log dan tandai sudah dimakan.
4. **1:20–1:40** — Tampilkan Riwayat, gunakan filter, buka detail sesi, dan tunjukkan volume.
5. **1:40–1:55** — Tampilkan profil, update PR, dan jelaskan pilihan rest timer default.
