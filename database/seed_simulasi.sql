-- EightMedi - Data SIMULASI untuk uji coba alur (lokal saja)
-- Prasyarat: schema.sql dan seed_demo.sql sudah diimport ke database simrs_farmasi.
-- Isi: obat uji (kedaluwarsa & hampir kedaluwarsa), 3 penerimaan obat, 8 pasien,
--      6 kunjungan, 6 resep (PENDING, IN_PROCESS, PARTIALLY_DISPENSED, COMPLETED,
--      CANCELLED), 3 penyerahan, beserta mutasi stok (ledger) yang konsisten.
-- Semua data FIKTIF. Jangan dipakai di hosting publik.
-- JALANKAN SEKALI. Jika dijalankan lagi, perintah pertama gagal (nomor penerimaan
-- sudah ada) sehingga tidak ada data ganda dan stok tidak berubah dua kali.
-- Untuk mengulang dari awal: kosongkan database, lalu import ulang schema.sql,
-- seed_demo.sql, dan file ini.

SET NAMES utf8mb4;
START TRANSACTION;

SET @uid = (SELECT id FROM users WHERE username = 'adminfarmasi' LIMIT 1);

-- 0. Penjaga: gagal jika simulasi sudah pernah diimport.
INSERT INTO purchases (receipt_number, supplier_id, received_at, received_by, notes)
SELECT 'SIM-RCV-001', s.id, DATE_SUB(NOW(), INTERVAL 14 DAY), @uid, 'Penerimaan simulasi'
FROM suppliers s WHERE s.supplier_name = 'PT Sehat Farma Nusantara (DEMO)';

-- 1. Obat uji khusus untuk menguji pengecekan kedaluwarsa dan peringatan stok.
INSERT IGNORE INTO drugs
(drug_code, drug_name, category_id, dosage_form, strength, unit, unit_price, stock_qty, minimum_stock, expiry_date, description, is_active)
SELECT v.drug_code, v.drug_name, c.id, 'Tablet', 'Standar', 'tablet', 500.00, 0.00, 20.00, v.expiry_date,
       'Obat uji SIMULASI (bukan obat nyata).', 1
FROM (
    SELECT 'OBT-SIM1' AS drug_code, 'Vitamin Uji Kedaluwarsa (SIMULASI)' AS drug_name, '2026-01-31' AS expiry_date
    UNION ALL SELECT 'OBT-SIM2', 'Vitamin Uji Hampir Kedaluwarsa (SIMULASI)', '2027-01-15'
) AS v
INNER JOIN drug_categories c ON c.category_name = 'Vitamin & Suplemen';

-- 2. Penerimaan obat dari pemasok (purchases, purchase_items, mutasi IN, stok bertambah).
INSERT INTO purchase_items (purchase_id, drug_id, quantity_received, notes)
SELECT p.id, d.id, v.q, 'Data simulasi'
FROM (
    SELECT 'OBT-001' AS c, 500 AS q
    UNION ALL SELECT 'OBT-002' AS c, 200 AS q
    UNION ALL SELECT 'OBT-003' AS c, 300 AS q
    UNION ALL SELECT 'OBT-005' AS c, 200 AS q
    UNION ALL SELECT 'OBT-010' AS c, 300 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN purchases p ON p.receipt_number = 'SIM-RCV-001';

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, purchase_item_id, notes, created_by)
SELECT pi.drug_id, 'IN', pi.quantity_received, d.stock_qty, d.stock_qty + pi.quantity_received, pi.id, 'Penerimaan SIM-RCV-001 (simulasi)', @uid
FROM purchase_items pi
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-001'
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN purchase_items pi ON pi.drug_id = d.id
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-001'
SET d.stock_qty = d.stock_qty + pi.quantity_received;

INSERT INTO purchases (receipt_number, supplier_id, received_at, received_by, notes)
SELECT 'SIM-RCV-002', s.id, DATE_SUB(NOW(), INTERVAL 12 DAY), @uid, 'Penerimaan simulasi'
FROM suppliers s WHERE s.supplier_name = 'CV Medika Persada (DEMO)';

INSERT INTO purchase_items (purchase_id, drug_id, quantity_received, notes)
SELECT p.id, d.id, v.q, 'Data simulasi'
FROM (
    SELECT 'OBT-007' AS c, 150 AS q
    UNION ALL SELECT 'OBT-008' AS c, 40 AS q
    UNION ALL SELECT 'OBT-009' AS c, 100 AS q
    UNION ALL SELECT 'OBT-011' AS c, 150 AS q
    UNION ALL SELECT 'OBT-012' AS c, 200 AS q
    UNION ALL SELECT 'OBT-014' AS c, 300 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN purchases p ON p.receipt_number = 'SIM-RCV-002';

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, purchase_item_id, notes, created_by)
SELECT pi.drug_id, 'IN', pi.quantity_received, d.stock_qty, d.stock_qty + pi.quantity_received, pi.id, 'Penerimaan SIM-RCV-002 (simulasi)', @uid
FROM purchase_items pi
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-002'
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN purchase_items pi ON pi.drug_id = d.id
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-002'
SET d.stock_qty = d.stock_qty + pi.quantity_received;

INSERT INTO purchases (receipt_number, supplier_id, received_at, received_by, notes)
SELECT 'SIM-RCV-003', s.id, DATE_SUB(NOW(), INTERVAL 10 DAY), @uid, 'Penerimaan simulasi'
FROM suppliers s WHERE s.supplier_name = 'PT Prima Medis Indonesia (DEMO)';

INSERT INTO purchase_items (purchase_id, drug_id, quantity_received, notes)
SELECT p.id, d.id, v.q, 'Data simulasi'
FROM (
    SELECT 'OBT-004' AS c, 20 AS q
    UNION ALL SELECT 'OBT-016' AS c, 30 AS q
    UNION ALL SELECT 'OBT-020' AS c, 100 AS q
    UNION ALL SELECT 'OBT-SIM1' AS c, 50 AS q
    UNION ALL SELECT 'OBT-SIM2' AS c, 80 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN purchases p ON p.receipt_number = 'SIM-RCV-003';

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, purchase_item_id, notes, created_by)
SELECT pi.drug_id, 'IN', pi.quantity_received, d.stock_qty, d.stock_qty + pi.quantity_received, pi.id, 'Penerimaan SIM-RCV-003 (simulasi)', @uid
FROM purchase_items pi
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-003'
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN purchase_items pi ON pi.drug_id = d.id
INNER JOIN purchases p ON p.id = pi.purchase_id AND p.receipt_number = 'SIM-RCV-003'
SET d.stock_qty = d.stock_qty + pi.quantity_received;

-- 3. Pasien fiktif (tanpa NIK).
INSERT IGNORE INTO patients (medical_record_no, nik, full_name, gender, birth_date, address, phone, is_active, created_by)
SELECT v.mr, NULL, v.nm, v.g, v.bd, 'Alamat simulasi', NULL, 1, @uid
FROM (
    SELECT 'MR-SIM-001' AS mr, 'Siti Rahma' AS nm, 'P' AS g, '1990-04-12' AS bd
    UNION ALL SELECT 'MR-SIM-002' AS mr, 'Budi Hartono' AS nm, 'L' AS g, '1978-09-03' AS bd
    UNION ALL SELECT 'MR-SIM-003' AS mr, 'Ayu Lestari' AS nm, 'P' AS g, '2018-02-20' AS bd
    UNION ALL SELECT 'MR-SIM-004' AS mr, 'Rudi Kurniawan' AS nm, 'L' AS g, '1965-11-30' AS bd
    UNION ALL SELECT 'MR-SIM-005' AS mr, 'Maya Putri' AS nm, 'P' AS g, '1995-07-08' AS bd
    UNION ALL SELECT 'MR-SIM-006' AS mr, 'Dewi Anggraini' AS nm, 'P' AS g, '1988-01-25' AS bd
    UNION ALL SELECT 'MR-SIM-007' AS mr, 'Hendra Wijaya' AS nm, 'L' AS g, '1972-06-14' AS bd
    UNION ALL SELECT 'MR-SIM-008' AS mr, 'Nadia Safitri' AS nm, 'P' AS g, '2015-10-05' AS bd
) AS v;

-- 4. Kunjungan dari poliklinik.
INSERT IGNORE INTO visits (visit_number, patient_id, polyclinic_id, doctor_id, visit_date, visit_notes, created_by)
SELECT v.vn, pt.id, pl.id, dc.id, DATE_SUB(NOW(), INTERVAL v.da DAY), v.nt, @uid
FROM (
    SELECT 'VST-SIM-001' AS vn, 'MR-SIM-001' AS mr, 'POLI-UMU' AS pc, 'dr. Andi Pratama' AS dn, 9 AS da, 'Demam dan alergi ringan (data simulasi)' AS nt
    UNION ALL SELECT 'VST-SIM-002' AS vn, 'MR-SIM-002' AS mr, 'POLI-INT' AS pc, 'dr. Dimas Saputra' AS dn, 8 AS da, 'Kontrol rutin (data simulasi)' AS nt
    UNION ALL SELECT 'VST-SIM-003' AS vn, 'MR-SIM-003' AS mr, 'POLI-ANA' AS pc, 'dr. Budi Santoso' AS dn, 3 AS da, 'Diare ringan (data simulasi)' AS nt
    UNION ALL SELECT 'VST-SIM-004' AS vn, 'MR-SIM-004' AS mr, 'POLI-UMU' AS pc, 'dr. Andi Pratama' AS dn, 2 AS da, 'Keluhan lambung (data simulasi)' AS nt
    UNION ALL SELECT 'VST-SIM-005' AS vn, 'MR-SIM-005' AS mr, 'POLI-GIG' AS pc, 'drg. Citra Lestari' AS dn, 6 AS da, 'Sakit gigi (data simulasi)' AS nt
    UNION ALL SELECT 'VST-SIM-006' AS vn, 'MR-SIM-006' AS mr, 'POLI-KAN' AS pc, 'dr. Eka Wulandari' AS dn, 5 AS da, 'Kontrol kehamilan (data simulasi)' AS nt
) AS v
INNER JOIN patients pt ON pt.medical_record_no = v.mr
INNER JOIN polyclinics pl ON pl.polyclinic_code = v.pc
INNER JOIN doctors dc ON dc.doctor_name = v.dn AND dc.polyclinic_id = pl.id;

-- 5. Resep dan rincian obat.
INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-001', vi.id, DATE_SUB(NOW(), INTERVAL 9 DAY), 'COMPLETED', NULL, @uid, DATE_SUB(NOW(), INTERVAL 9 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-001';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-001' AS c, '500 mg' AS ds, '3 x sehari' AS fr, 'Sesudah makan' AS us, 15 AS q
    UNION ALL SELECT 'OBT-005' AS c, '10 mg' AS ds, '1 x sehari' AS fr, 'Malam hari' AS us, 5 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-001';

INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-002', vi.id, DATE_SUB(NOW(), INTERVAL 8 DAY), 'PARTIALLY_DISPENSED', 'Stok disiapkan bertahap (simulasi)', @uid, DATE_SUB(NOW(), INTERVAL 8 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-002';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-012' AS c, '5 mg' AS ds, '1 x sehari' AS fr, 'Pagi hari' AS us, 30 AS q
    UNION ALL SELECT 'OBT-014' AS c, '500 mg' AS ds, '2 x sehari' AS fr, 'Bersama makan' AS us, 60 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-002';

INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-003', vi.id, DATE_SUB(NOW(), INTERVAL 3 DAY), 'PENDING', NULL, @uid, DATE_SUB(NOW(), INTERVAL 3 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-003';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-009' AS c, '1 sachet' AS ds, 'Setiap diare' AS fr, 'Larutkan dalam 200 ml air' AS us, 6 AS q
    UNION ALL SELECT 'OBT-001' AS c, '1/2 tablet' AS ds, '3 x sehari' AS fr, 'Bila demam' AS us, 6 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-003';

INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-004', vi.id, DATE_SUB(NOW(), INTERVAL 2 DAY), 'IN_PROCESS', NULL, @uid, DATE_SUB(NOW(), INTERVAL 2 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-004';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-007' AS c, '20 mg' AS ds, '1 x sehari' AS fr, 'Sebelum makan pagi' AS us, 14 AS q
    UNION ALL SELECT 'OBT-008' AS c, '10 ml' AS ds, '3 x sehari' AS fr, 'Sebelum makan' AS us, 1 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-004';

INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-005', vi.id, DATE_SUB(NOW(), INTERVAL 6 DAY), 'COMPLETED', NULL, @uid, DATE_SUB(NOW(), INTERVAL 6 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-005';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-003' AS c, '500 mg' AS ds, '3 x sehari' AS fr, 'Habiskan' AS us, 15 AS q
    UNION ALL SELECT 'OBT-002' AS c, '200 mg' AS ds, '3 x sehari' AS fr, 'Sesudah makan, bila nyeri' AS us, 10 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-005';

INSERT INTO prescriptions (prescription_number, visit_id, prescription_date, status, notes, received_by, received_at)
SELECT 'RX-SIM-006', vi.id, DATE_SUB(NOW(), INTERVAL 5 DAY), 'CANCELLED', 'Dibatalkan: pasien tidak jadi menebus (simulasi)', @uid, DATE_SUB(NOW(), INTERVAL 5 DAY)
FROM visits vi WHERE vi.visit_number = 'VST-SIM-006';

INSERT INTO prescription_items (prescription_id, drug_id, dose, frequency, usage_instruction, quantity_prescribed)
SELECT rx.id, d.id, v.ds, v.fr, v.us, v.q
FROM (
    SELECT 'OBT-020' AS c, '1 mg' AS ds, '1 x sehari' AS fr, 'Sesudah makan' AS us, 30 AS q
    UNION ALL SELECT 'OBT-011' AS c, '1 tablet' AS ds, '1 x sehari' AS fr, 'Sesudah makan' AS us, 30 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN prescriptions rx ON rx.prescription_number = 'RX-SIM-006';

-- 6. Penyerahan obat (dispensings, dispensing_items, mutasi OUT, stok berkurang).
INSERT INTO dispensings (dispensing_number, prescription_id, dispensed_at, served_by, notes)
SELECT 'DSP-SIM-001', rx.id, DATE_SUB(NOW(), INTERVAL 9 DAY), @uid, 'Penyerahan penuh (simulasi)'
FROM prescriptions rx WHERE rx.prescription_number = 'RX-SIM-001';

INSERT INTO dispensing_items (dispensing_id, prescription_item_id, quantity_dispensed)
SELECT dsp.id, pi.id, v.q
FROM (
    SELECT 'OBT-001' AS c, 15 AS q
    UNION ALL SELECT 'OBT-005' AS c, 5 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN dispensings dsp ON dsp.dispensing_number = 'DSP-SIM-001'
INNER JOIN prescription_items pi ON pi.prescription_id = dsp.prescription_id AND pi.drug_id = d.id;

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, dispensing_item_id, notes, created_by)
SELECT d.id, 'OUT', di.quantity_dispensed, d.stock_qty, d.stock_qty - di.quantity_dispensed, di.id, 'Penyerahan DSP-SIM-001 (simulasi)', @uid
FROM dispensing_items di
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-001'
INNER JOIN prescription_items pi ON pi.id = di.prescription_item_id
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN prescription_items pi ON pi.drug_id = d.id
INNER JOIN dispensing_items di ON di.prescription_item_id = pi.id
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-001'
SET d.stock_qty = d.stock_qty - di.quantity_dispensed;

INSERT INTO dispensings (dispensing_number, prescription_id, dispensed_at, served_by, notes)
SELECT 'DSP-SIM-002', rx.id, DATE_SUB(NOW(), INTERVAL 8 DAY), @uid, 'Penyerahan sebagian: amlodipine sisa 10 (simulasi)'
FROM prescriptions rx WHERE rx.prescription_number = 'RX-SIM-002';

INSERT INTO dispensing_items (dispensing_id, prescription_item_id, quantity_dispensed)
SELECT dsp.id, pi.id, v.q
FROM (
    SELECT 'OBT-012' AS c, 20 AS q
    UNION ALL SELECT 'OBT-014' AS c, 60 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN dispensings dsp ON dsp.dispensing_number = 'DSP-SIM-002'
INNER JOIN prescription_items pi ON pi.prescription_id = dsp.prescription_id AND pi.drug_id = d.id;

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, dispensing_item_id, notes, created_by)
SELECT d.id, 'OUT', di.quantity_dispensed, d.stock_qty, d.stock_qty - di.quantity_dispensed, di.id, 'Penyerahan DSP-SIM-002 (simulasi)', @uid
FROM dispensing_items di
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-002'
INNER JOIN prescription_items pi ON pi.id = di.prescription_item_id
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN prescription_items pi ON pi.drug_id = d.id
INNER JOIN dispensing_items di ON di.prescription_item_id = pi.id
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-002'
SET d.stock_qty = d.stock_qty - di.quantity_dispensed;

INSERT INTO dispensings (dispensing_number, prescription_id, dispensed_at, served_by, notes)
SELECT 'DSP-SIM-003', rx.id, DATE_SUB(NOW(), INTERVAL 6 DAY), @uid, 'Penyerahan penuh (simulasi)'
FROM prescriptions rx WHERE rx.prescription_number = 'RX-SIM-005';

INSERT INTO dispensing_items (dispensing_id, prescription_item_id, quantity_dispensed)
SELECT dsp.id, pi.id, v.q
FROM (
    SELECT 'OBT-003' AS c, 15 AS q
    UNION ALL SELECT 'OBT-002' AS c, 10 AS q
) AS v
INNER JOIN drugs d ON d.drug_code = v.c
INNER JOIN dispensings dsp ON dsp.dispensing_number = 'DSP-SIM-003'
INNER JOIN prescription_items pi ON pi.prescription_id = dsp.prescription_id AND pi.drug_id = d.id;

INSERT INTO stock_movements (drug_id, movement_type, quantity, stock_before, stock_after, dispensing_item_id, notes, created_by)
SELECT d.id, 'OUT', di.quantity_dispensed, d.stock_qty, d.stock_qty - di.quantity_dispensed, di.id, 'Penyerahan DSP-SIM-003 (simulasi)', @uid
FROM dispensing_items di
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-003'
INNER JOIN prescription_items pi ON pi.id = di.prescription_item_id
INNER JOIN drugs d ON d.id = pi.drug_id;

UPDATE drugs d
INNER JOIN prescription_items pi ON pi.drug_id = d.id
INNER JOIN dispensing_items di ON di.prescription_item_id = pi.id
INNER JOIN dispensings dsp ON dsp.id = di.dispensing_id AND dsp.dispensing_number = 'DSP-SIM-003'
SET d.stock_qty = d.stock_qty - di.quantity_dispensed;

COMMIT;

-- Verifikasi setelah import (hasil yang diharapkan di kanan):
-- SELECT COUNT(*) FROM patients;            -- 8
-- SELECT COUNT(*) FROM visits;              -- 6
-- SELECT COUNT(*) FROM prescriptions;       -- 6
-- SELECT COUNT(*) FROM dispensings;         -- 3
-- SELECT COUNT(*) FROM stock_movements;     -- 16 IN + 6 OUT = 22
-- Konsistensi ledger (harus 0 baris): stok tidak sama dengan jumlah IN dikurangi OUT
-- SELECT d.drug_code, d.stock_qty,
--   COALESCE(SUM(CASE WHEN m.movement_type IN ('OPENING','IN','ADJUSTMENT_IN') THEN m.quantity
--                     WHEN m.movement_type IN ('OUT','ADJUSTMENT_OUT') THEN -m.quantity END),0) AS ledger
-- FROM drugs d LEFT JOIN stock_movements m ON m.drug_id = d.id
-- GROUP BY d.id, d.drug_code, d.stock_qty HAVING d.stock_qty <> ledger;
