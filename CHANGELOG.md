# Changelog

## Unreleased
- Memperbesar ukuran tulisan antarmuka agar nyaman dibaca petugas: tidak ada lagi teks di bawah 12px, sementara isi tabel, tombol, dan kolom isian berukuran 14px (sebelumnya banyak yang 9 sampai 11px).
- Menolak penyerahan obat yang sudah kedaluwarsa (divalidasi di server, dalam transaksi yang sama) dan menampilkan peringatan pada detail resep. Obat yang kedaluwarsa dalam 90 hari diberi peringatan tetapi tetap dapat diserahkan.
- Memperbaiki filter kedaluwarsa pada Laporan stok agar mencakup obat yang sudah kedaluwarsa.
- Menambahkan kartu obat kedaluwarsa pada dashboard, penanda "Lewat"/"Segera" pada Laporan stok, dan label kedaluwarsa pada pilihan obat saat membuat resep.
- Menambahkan docs/AUDIT-AWAL.md, database/seed_simulasi.sql (data simulasi lokal), dan skenario uji EXP-01 sampai EXP-09.

## 1.2.0 — Security hardening and public repository preparation
- Menambahkan pembatasan percobaan login berbasis database.
- Menambahkan peran ADMIN/PETUGAS untuk pengelolaan akun; modul operasional tetap sama.
- Menambahkan pemaksaan penggantian password sementara dan halaman ubah password.
- Menambahkan timeout idle dan batas absolut sesi.
- Memverifikasi status akun pada request terlindungi.
- Memindahkan konfigurasi database ke environment/.env.
- Menambahkan schema, seed demo sintetis, migration, dokumentasi ERD, keamanan, dan hosting.
- Memperbaiki validasi stok dan saldo berjalan pada mutasi penyerahan resep untuk item obat berulang.
