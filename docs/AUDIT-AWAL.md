# Audit Awal EightMedi SIMRS Farmasi

Dokumen ini berisi hasil tinjauan awal terhadap kode dan alur aplikasi, sebagai dasar perbaikan dan pengembangan berikutnya.

- Penyusun: Tubagus Moda Rafly
- Tanggal: 8 Desember 2026 (diperbarui 10 Desember 2026)
- Metode: tinjauan kode sumber, uji coba lokal di XAMPP (PHP + MariaDB), pencocokan dengan `docs/TEST-PLAN.md`, dan pengujian otomatis berbasis skrip (MariaDB 10.11, PHP 8.3)

## 1. Ringkasan

Aplikasi sudah memiliki fondasi yang baik: query terparameter, escaping output, token CSRF, pembatasan percobaan login, timeout sesi, dan transaksi stok dengan penguncian baris. Temuan di bawah berfokus pada kelengkapan alur farmasi, kemudahan simulasi, dan pengalaman pengguna.

## 2. Hal yang sudah baik

- Query yang memakai input pengguna menggunakan prepared statement.
- Output di-escape lewat fungsi `e()`.
- Ada token CSRF, pembatasan login, timeout sesi, dan pengecekan peran.
- Penerimaan, penyerahan, dan stok keluar memakai transaksi dengan `FOR UPDATE`.

## 3. Temuan, status, dan bukti

| No | Temuan | Dampak | Verifikasi | Status |
|---|---|---|---|---|
| 1 | Tanggal kedaluwarsa tidak dicek saat penyerahan obat | Obat kedaluwarsa dapat diserahkan ke pasien | Terbukti 9 Des 2026: resep berisi obat kedaluwarsa berhasil diserahkan penuh dan stok berkurang | **Diperbaiki** (PR #2 blokir di server, PR #4 peringatan pada dashboard, laporan, dan pembuatan resep) |
| 2 | Kedaluwarsa hanya satu tanggal per obat, bukan per batch | Tidak realistis untuk stok dengan banyak batch | Terlihat pada `schema.sql` (kolom `drugs.expiry_date`) | Pengembangan lanjutan (sketsa desain pada bagian 6) |
| 3 | Data pasien belum menyimpan riwayat alergi | Skrining alergi tidak mungkin dilakukan | Terlihat pada `schema.sql` (tabel `patients`) | Belum dikerjakan, pengembangan lanjutan |
| 4 | Belum ada validasi interaksi atau dosis, dan belum ada resep racikan | Keselamatan pengobatan belum didukung sistem | Peninjauan fitur | Pengembangan lanjutan |
| 5 | ~~Kolom pencatat petugas belum ada~~ | Tidak ada | **Dicabut setelah verifikasi `schema.sql`:** pencatat petugas sudah ada (`received_by` pada resep dan penerimaan, `served_by` pada penyerahan, `created_by` pada pasien, kunjungan, dan mutasi stok) | Bukan temuan |
| 6 | Peran ADMIN dan PETUGAS hanya berbeda pada pengelolaan akun | Pembagian tugas farmasi belum realistis | Sesuai catatan README bahwa modul operasional sama untuk semua peran | Pengembangan lanjutan, perlu masukan praktisi farmasi |
| 7 | Data demo tidak memuat pasien, kunjungan, resep, dan stok awal | Simulasi harus input manual dari nol, dan dashboard menampilkan semua obat sebagai stok perlu perhatian | Impor pada database kosong, lalu pengecekan integritas ledger, status resep, dan urutan waktu (lihat bagian 4) | **Diperbaiki** (PR #1 versi awal, PR #3 versi 2) |
| 8 | Alur Pelayanan resep kurang menuntun pengguna non-farmasi | Pengguna baru bingung urutan langkah | Pengamatan penyusun saat uji coba | Belum dikerjakan |
| 9 | Laporan stok: filter "Kedaluwarsa" melewatkan obat yang sudah kedaluwarsa, dan kolom Kondisi menampilkan "Aman" untuk obat kedaluwarsa | Obat yang paling perlu perhatian tidak tampil atau tampak aman | Tangkapan layar laporan 9 Des 2026 dan pembacaan query (`BETWEEN` hari ini dan 90 hari) | **Diperbaiki** (PR #2 filter, PR #4 penanda "Lewat" dan "Segera") |
| 10 | Ukuran tulisan antarmuka terlalu kecil: 71% deklarasi ukuran huruf di bawah 12px (terkecil 8px, median 10px) | Sulit dibaca oleh petugas yang lebih senior | Penghitungan pada seluruh berkas CSS sebelum dan sesudah | **Diperbaiki** (PR #5: terkecil 12px, median 13px) |

## 3a. Prioritas dan batasan lingkup

Tidak semua temuan dikerjakan pada tahap ini. Pertimbangannya adalah dampak terhadap keselamatan pasien, kemudahan simulasi, risiko terhadap sistem yang sudah berjalan, dan waktu pengerjaan.

| Kelompok | Temuan | Alasan |
|---|---|---|
| Selesai | 1, 7, 9, 10 | Perubahan kecil dan terisolasi, tidak mengubah struktur database, serta teruji |
| Belum dikerjakan | 3, 8 | Bernilai, tetapi belum sempat dikerjakan dan diuji dengan baik |
| Pengembangan lanjutan | 2, 4, 6 | Mengubah desain data atau hak akses secara signifikan dan memerlukan masukan praktisi farmasi. Sistem ini dirancang sebagai demonstrasi dengan satu tanggal kedaluwarsa acuan per obat dan modul operasional yang sama untuk semua peran |

## 3b. Perubahan yang telah digabungkan

| PR | Isi | Pengujian |
|---|---|---|
| #1 | Dokumen audit dan data simulasi versi awal | Impor pada database kosong |
| #2 | Penyerahan obat kedaluwarsa diblokir (divalidasi di server, dalam transaksi yang sama), peringatan untuk obat yang kedaluwarsa dalam 90 hari, dan perbaikan filter laporan | Skenario EXP-01 sampai EXP-06, termasuk permintaan POST langsung dan transaksi campuran |
| #3 | Data simulasi versi 2: 64 pasien, 76 kunjungan, 72 resep dengan berbagai status, 18 penerimaan, 68 penyerahan, dan 143 mutasi stok | Integritas ledger dan status resep (bagian 4) |
| #4 | Kartu obat kedaluwarsa di dashboard, penanda "Lewat" dan "Segera" di laporan stok, dan label kedaluwarsa pada pilihan obat saat membuat resep | Skenario EXP-07 sampai EXP-09 |
| #5 | Ukuran tulisan antarmuka diperbesar berdasarkan peran (isi tabel, tombol, dan kolom isian 14px) | Pemeriksaan visual halaman utama dan regresi aplikasi |

## 4. Hasil pengujian

### 4a. Skenario `TEST-PLAN.md` bagian A (uji manual pada XAMPP)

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

### 4b. Pengujian otomatis berbasis skrip (10 Desember 2026)

Dijalankan pada MariaDB 10.11 dan PHP 8.3 dengan data simulasi versi 2, meniru petugas melalui permintaan HTTP.

- 21 pengecekan fungsional lulus: peringatan dan penolakan obat kedaluwarsa (termasuk permintaan POST langsung dan transaksi campuran), penyerahan sebagian, penyerahan obat hampir kedaluwarsa, penyerahan normal, penolakan saat stok kosong, kartu dashboard, label pada pembuatan resep, serta penanda dan filter pada laporan.
- 75 halaman detail resep dan 19 halaman utama atau laporan terbuka tanpa kesalahan, dan log PHP tidak memuat peringatan.
- Pada kode lama, skenario penyerahan obat kedaluwarsa gagal (obat berhasil diserahkan, stok berkurang), sedangkan pada kode baru ditolak.
- Integritas data simulasi: stok sama dengan jumlah mutasi, rantai `stock_before` dan `stock_after` tidak putus, tidak ada stok minus, jumlah diserahkan tidak melebihi jumlah diresepkan, status resep sesuai jumlah yang diserahkan, dan urutan waktu transaksi masuk akal.

## 5. Tindak lanjut

1. Mengisi hasil uji manual pada bagian 4a.
2. Meminta masukan mahasiswa atau praktisi farmasi terhadap alur resep, daftar obat, dosis, dan pola resep pada data simulasi (belum divalidasi).
3. Menyusun perbandingan fitur dengan SIMRS farmasi lain.
4. Mempertimbangkan temuan 3 (alergi) dan 8 (petunjuk alur) apabila waktu memadai.
5. Pengembangan lanjutan: stok per batch dengan FEFO (bagian 6), interaksi obat dan racikan, serta peran apoteker.

## 6. Sketsa pengembangan lanjutan: stok per batch (FEFO)

Praktik farmasi mengelola stok per batch dan mengeluarkan obat dari batch yang paling cepat kedaluwarsa (FEFO). Sistem saat ini menyimpan satu tanggal kedaluwarsa per obat. Rancangan yang diusulkan, belum dikerjakan:

- Tabel `drug_batches` (obat, nomor batch, tanggal kedaluwarsa, sisa jumlah, tanggal diterima, rujukan butir penerimaan).
- Kolom `batch_id` pada `purchase_items` dan `stock_movements`, dan form penerimaan meminta nomor batch serta tanggal kedaluwarsa per baris.
- Penyerahan mengalokasikan jumlah dari batch yang belum kedaluwarsa, dimulai dari yang paling cepat kedaluwarsa, dan mencatat satu mutasi per batch.
- `drugs.stock_qty` tetap menjadi total agar laporan dan dashboard yang ada tidak berubah.
- Migrasi: stok awal setiap obat menjadi satu batch dengan tanggal kedaluwarsa dari `drugs.expiry_date`.
- Dampak: sekitar delapan berkas dan tabel baru, sehingga perlu persetujuan pemilik repositori, cadangan database, dan skrip pembatalan sebelum diterapkan.
