# CRUD Mahasiswa Flutter SQLite

[![Flutter](https://img.shields.io/badge/Flutter-SQLite%20CRUD-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev/)

Aplikasi mobile **CRUD (Create, Read, Update, Delete)** data mahasiswa menggunakan Flutter dan database lokal SQLite (`sqflite`) — Praktikum Pemrograman Berbasis Mobile (PBM).

**Pembuat:** Samudra Tsalasa Putra (`4523210100`)

## Alur CRUD Aplikasi

```mermaid
flowchart LR
    Home["Home Page (Daftar Mahasiswa)"] -->|"Tombol +"| Create["Halaman Tambah Data"]
    Home -->|"Tap Item"| Detail["Halaman Detail Profil"]
    Detail -->|"Edit"| Update["Perbarui Data"]
    Detail -->|"Hapus"| Delete["Hapus Data"]
    Create --> DB["Database SQLite Lokal (sqflite)"]
    Update --> DB
    Delete --> DB
    DB --> Home
```

## Fitur

- Tambah data mahasiswa
- Menampilkan daftar & detail data mahasiswa
- Edit data mahasiswa
- Hapus data mahasiswa
- Penyimpanan persisten lokal dengan SQLite (`sqflite`)

## Teknologi

- Flutter & Dart
- SQLite (`sqflite`)

## Tampilan

### Home Page
![Halaman utama daftar mahasiswa](image-2.png)

### Tambah Data
![Halaman tambah data mahasiswa](image-3.png)

### Detail Profil
![Halaman detail profil mahasiswa](image-4.png)

## Menjalankan Secara Lokal

```bash
git clone https://github.com/samudratsaputra08-lang/pbm-flutter-sqlite-crud.git
cd pbm-flutter-sqlite-crud
flutter pub get
flutter run
```
