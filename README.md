# Pemrograman Berbasis Mobile (PBM) — Semester 6

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![SQLite](https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite&logoColor=white)](https://www.sqlite.org/)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com/)
[![Mata Kuliah](https://img.shields.io/badge/Semester%206-Teknik%20Informatika-1B6B4A)](https://github.com/samudratsaputra08-lang/pemrograman-berbasis-mobile)

Kumpulan proyek dan praktikum mata kuliah **Pemrograman Berbasis Mobile (PBM)** Semester 6 — Program Studi Teknik Informatika, mulai dari latihan dasar Flutter, CRUD database lokal SQLite (`sqflite`), hingga aplikasi pelacak keuangan **Budgeta**.

## Alur Pembelajaran & Proyek

```mermaid
flowchart LR
    P1["01. Flutter Latihan & Tugas 4 (Dasar UI & Widget)"] --> P2["02. CRUD Mahasiswa SQLite (Penyimpanan Lokal sqflite)"]
    P2 --> P3["03. Budgeta Finance Tracker (Provider, fl_chart, Supabase, Ekspor CSV/PDF)"]
```

## Daftar Proyek di Repositori Ini

| Modul | Folder | Teknologi Utama | Ringkasan |
|---|---|---|---|
| 01 | [01-flutter-latihan](01-flutter-latihan/) | Flutter, Dart | Arsip latihan dasar Flutter (`latihan_flutter1.rar`, `latihan_flutter02.rar`) dan laporan Tugas 4 |
| 02 | [02-flutter-sqlite-crud](02-flutter-sqlite-crud/) | Flutter, Dart, SQLite (`sqflite`) | Aplikasi CRUD data mahasiswa dengan database SQLite lokal |
| 03 | [03-budgeta-flutter](03-budgeta-flutter/) | Flutter, Provider, `fl_chart`, Supabase | Aplikasi pelacak keuangan pribadi lengkap dengan grafik tren, tema gelap/terang, dan ekspor CSV/PDF |

## Menjalankan Proyek

Clone seluruh modul sekaligus:

```bash
git clone https://github.com/samudratsaputra08-lang/pemrograman-berbasis-mobile.git
cd pemrograman-berbasis-mobile
```

Masuk ke folder modul Flutter yang ingin dijalankan (misalnya `02-flutter-sqlite-crud` atau `03-budgeta-flutter`), lalu jalankan:

```bash
flutter pub get
flutter run
```
