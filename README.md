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


