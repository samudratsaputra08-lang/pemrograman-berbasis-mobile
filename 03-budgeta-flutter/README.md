# Budgeta

Aplikasi seluler pelacak keuangan yang dibangun dengan Flutter.

## Arsitektur & Alur Aplikasi

```mermaid
flowchart TD
    Main["main.dart (Entry Point & Tema)"] --> Shell["HomeShell (Navigasi Tab Bawah & FAB)"]
    Shell --> Today["TodayScreen (Ringkasan & Transaksi Hari Ini)"]
    Shell --> History["HistoryScreen (Grafik Tren & Riwayat Harian)"]
    Shell --> Profile["ProfileScreen (Login, Daftar & Edit Profil)"]

    Today --> FAB["AddTransactionSheet (Tambah / Edit / Hapus)"]
    Today --> State["Provider State (Finance, Settings, Profile)"]
    History --> State
    Profile --> State

    State --> Prefs["SharedPreferences (Tema & Kredensial Lokal)"]
    State --> Supa["Supabase Backend"]
    History --> Export["ExportService (Ekspor CSV & PDF + Share)"]
```

## Fitur

Budgeta menggunakan navigasi tab bawah dengan tiga layar utama dan tombol tambah transaksi di `FloatingActionButton`:

- **Hari Ini**: ringkasan saldo, pemasukan/pengeluaran hari ini, daftar transaksi hari ini, dan toggle tema gelap/terang.
- **Riwayat**: grafik tren keuangan, daftar riwayat transaksi terkelompok per hari, dan ekspor data ke CSV/PDF.
- **Profil**: login/daftar pengguna, penyimpanan kredensial lokal, serta edit profil.

### Fitur utama

- **Tambah / Edit / Hapus transaksi** melalui tombol `+` di atas nav bar dan interaksi tap pada item transaksi.
- **Autentikasi lokal** (login, registrasi, dan edit profil) menggunakan `shared_preferences`.
- **Ekspor data** transaksi ke **CSV** dan **PDF** lalu dibagikan melalui `share_plus`.
- **Tema gelap/terang** yang tersimpan dan dipakai kembali saat aplikasi dibuka.

## Menjalankan

```bash
flutter pub get
flutter run
```
