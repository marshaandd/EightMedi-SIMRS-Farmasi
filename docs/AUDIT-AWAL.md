# Audit Awal EightMedi SIMRS Farmasi

Dokumen ini berisi hasil tinjauan awal terhadap kode dan alur aplikasi, sebagai dasar perbaikan dan pengembangan berikutnya.

- Penyusun: Tubagus Moda Rafly
- Tanggal: 8 Desember 2026
- Metode: tinjauan kode sumber, uji coba lokal di XAMPP (PHP + MariaDB), dan pencocokan dengan `docs/TEST-PLAN.md`

## 1. Ringkasan

Aplikasi sudah memiliki fondasi yang baik: query terparameter, escaping output, token CSRF, pembatasan percobaan login, timeout sesi, dan transaksi stok dengan penguncian baris. Temuan di bawah berfokus pada kelengkapan alur farmasi, kemudahan simulasi, dan pengalaman pengguna.

## 2. Hal yang sudah baik

- Query yang memakai input pengguna menggunakan prepared statement.
- Output di-escape lewat fungsi `e()`.
- Ada token CSRF, pembatasan login, timeout sesi, dan pengecekan peran.
- Penerimaan, penyerahan, dan stok keluar memakai transaksi dengan `FOR UPDATE`.

## 3. Temuan dan usulan perbaikan

| No | Temuan | Dampak | Usulan | Status verifikasi |
|---|---|---|---|---|
| 1 | Tanggal kedaluwarsa tidak dicek saat penyerahan obat | Obat kedaluwarsa dapat diserahkan ke pasien | Tampilkan peringatan atau blokir penyerahan | [ ] sudah dicoba di aplikasi |
| 2 | Kedaluwarsa hanya satu tanggal per obat, bukan per batch | Tidak realistis untuk stok dengan banyak batch | Rancang tabel batch dan aturan FEFO (jangka panjang) | [ ] |
| 3 | Data pasien belum menyimpan riwayat alergi | Skrining alergi tidak mungkin dilakukan | Tambah kolom/tabel alergi dan peringatan saat resep | [ ] |
| 4 | Belum ada validasi interaksi atau dosis, dan belum ada resep racikan | Keselamatan pengobatan belum didukung sistem | Catat sebagai pengembangan lanjutan | [ ] |
| 5 | ~~Kolom pencatat petugas belum ada~~ **Dicabut setelah verifikasi `schema.sql`:** pencatat petugas sudah ada (`received_by` pada resep dan penerimaan, `served_by` pada penyerahan, `created_by` pada pasien, kunjungan, dan mutasi stok) | Tidak ada | Tidak perlu perbaikan | [x] terverifikasi di schema |
| 6 | Peran ADMIN dan PETUGAS hanya berbeda pada pengelolaan akun | Pembagian tugas farmasi belum realistis | Usulkan peran tambahan (misal apoteker) | [ ] |
| 7 | Data demo tidak memuat pasien, kunjungan, resep, dan stok awal | Simulasi harus input manual dari nol, dan dashboard menampilkan semua obat sebagai stok perlu perhatian | Sediakan data simulasi atau generator data | [ ] |
| 8 | Alur Pelayanan resep kurang menuntun pengguna non-farmasi | Pengguna baru bingung urutan langkah | Tambah petunjuk langkah dan penjelasan istilah | [ ] |

Catatan: kolom "Status verifikasi" diisi setelah temuan dibuktikan langsung di aplikasi lokal.

## 3a. Prioritas dan batasan lingkup

Tidak semua temuan dikerjakan pada tahap ini. Pertimbangannya adalah dampak terhadap keselamatan pasien, kemudahan simulasi, dan waktu pengerjaan.

| Prioritas | Temuan | Alasan |
|---|---|---|
| Dikerjakan sekarang | 1, 7, 8 | Perubahan kecil, tidak mengubah desain data, dan berdampak langsung pada keselamatan serta kemudahan pakai |
| Dikerjakan jika waktu memadai | 3 | Perlu penambahan kolom atau tabel, namun nilainya jelas |
| Pengembangan lanjutan | 2, 4, 6 | Mengubah desain data atau hak akses secara signifikan, serta memerlukan masukan praktisi farmasi. Sistem ini dirancang sebagai demonstrasi dengan satu tanggal kedaluwarsa acuan per obat dan modul operasional yang sama untuk semua peran |

## 4. Hasil uji coba skenario `TEST-PLAN.md`

Diisi setelah pengujian dijalankan.

| ID | Skenario | Hasil | Catatan |
|---|---|---|---|
| STK-01 | Penerimaan obat | | |
| STK-02 | Penyerahan resep | | |
| STK-03 | Penyerahan sebagian | | |
| STK-04 | Penyerahan lanjutan | | |
| STK-05 | Stok kurang | | |
| STK-06 | Obat sama pada beberapa baris resep | | |
| STK-07 | Pembatalan resep | | |
| STK-08 | Dua proses bersamaan | | |

## 5. Rencana tindak lanjut

1. Membuka Issues untuk temuan 1, 3, 7, dan 8.
2. Menambahkan data simulasi (`database/seed_simulasi.sql`, sudah diuji pada MariaDB: stok cocok dengan ledger mutasi, tanpa stok minus).
3. Menambahkan pengecekan kedaluwarsa saat penyerahan dan petunjuk alur pelayanan resep.
4. Meminta masukan dari mahasiswa/praktisi farmasi terhadap alur resep dan stok.
5. Menyusun perbandingan fitur dengan SIMRS farmasi lain.
