-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: db
-- Generation Time: Nov 30, 2026 at 04:24 PM
-- Server version: 12.3.4-MariaDB-ubu2404
-- PHP Version: 8.3.37

USE `uas`;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `uas`
--

-- --------------------------------------------------------

--
-- Table structure for table `dokter_gigi`
--

CREATE TABLE `dokter_gigi` (
  `id_dokter` int(11) NOT NULL,
  `nama_lengkap` varchar(100) NOT NULL,
  `nip` varchar(20) NOT NULL,
  `str_number` varchar(30) NOT NULL COMMENT 'Surat Tanda Registrasi',
  `spesialisasi` varchar(50) NOT NULL COMMENT 'Misal: Ortodonti, Bedah Mulut, Umum',
  `no_telepon` varchar(15) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `status_aktif` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `dokter_gigi`
--

INSERT INTO `dokter_gigi` (`id_dokter`, `nama_lengkap`, `nip`, `str_number`, `spesialisasi`, `no_telepon`, `email`, `status_aktif`, `created_at`, `updated_at`) VALUES
(1, 'drg. Andi Wijaya, Sp.Ort', 'DRG-2020-001', 'STR-DRG-001', 'Ortodonti', '081111222233', 'drg.andi@klinik.com', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 'drg. Maya Sari, Sp.BM', 'DRG-2020-002', 'STR-DRG-002', 'Bedah Mulut', '081111222244', 'drg.maya@klinik.com', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 'drg. Hendra Kusuma', 'DRG-2021-003', 'STR-DRG-003', 'Umum', '081111222255', 'drg.hendra@klinik.com', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `jadwal_praktik`
--

CREATE TABLE `jadwal_praktik` (
  `id_jadwal` int(11) NOT NULL,
  `id_dokter` int(11) NOT NULL,
  `hari` enum('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu') NOT NULL,
  `jam_mulai` time NOT NULL,
  `jam_selesai` time NOT NULL,
  `kuota_pasien` int(11) NOT NULL DEFAULT 10,
  `status` enum('aktif','libur','penuh') NOT NULL DEFAULT 'aktif',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `jadwal_praktik`
--

INSERT INTO `jadwal_praktik` (`id_jadwal`, `id_dokter`, `hari`, `jam_mulai`, `jam_selesai`, `kuota_pasien`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 'Senin', '08:00:00', '12:00:00', 8, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 1, 'Rabu', '13:00:00', '17:00:00', 8, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 1, 'Jumat', '08:00:00', '12:00:00', 8, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(4, 2, 'Selasa', '08:00:00', '12:00:00', 6, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(5, 2, 'Kamis', '13:00:00', '17:00:00', 6, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(6, 3, 'Senin', '13:00:00', '17:00:00', 10, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(7, 3, 'Rabu', '08:00:00', '12:00:00', 10, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(8, 3, 'Sabtu', '08:00:00', '14:00:00', 12, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `janji_temu`
--

CREATE TABLE `janji_temu` (
  `id_janji` int(11) NOT NULL,
  `id_pasien` int(11) NOT NULL,
  `id_dokter` int(11) NOT NULL,
  `id_layanan` int(11) NOT NULL,
  `id_jadwal` int(11) NOT NULL,
  `tanggal_janji` date NOT NULL,
  `jam_janji` time NOT NULL,
  `keluhan` text DEFAULT NULL,
  `status` enum('terjadwal','selesai','batal') NOT NULL DEFAULT 'terjadwal',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `janji_temu`
--

INSERT INTO `janji_temu` (`id_janji`, `id_pasien`, `id_dokter`, `id_layanan`, `id_jadwal`, `tanggal_janji`, `jam_janji`, `keluhan`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 6, 1, '2026-11-24', '08:30:00', 'Ingin konsultasi pemasangan behel', 'selesai', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 2, 3, 2, 6, '2026-11-24', '13:30:00', 'Karang gigi sudah menumpuk', 'selesai', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 3, 2, 4, 4, '2026-11-25', '09:00:00', 'Gigi geraham goyang dan sakit', 'selesai', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(4, 4, 3, 1, 7, '2026-11-26', '08:30:00', 'Pemeriksaan rutin 6 bulanan', 'terjadwal', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(5, 5, 1, 3, 3, '2026-11-28', '09:00:00', 'Gigi depan berlubang', 'terjadwal', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `layanan_medis`
--

CREATE TABLE `layanan_medis` (
  `id_layanan` int(11) NOT NULL,
  `nama_layanan` varchar(100) NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `kategori` varchar(50) NOT NULL COMMENT 'Misal: Preventif, Restoratif, Bedah, Kosmetik',
  `biaya` decimal(12,2) NOT NULL DEFAULT 0.00,
  `estimasi_waktu_menit` int(11) NOT NULL DEFAULT 30,
  `status_aktif` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `layanan_medis`
--

INSERT INTO `layanan_medis` (`id_layanan`, `nama_layanan`, `deskripsi`, `kategori`, `biaya`, `estimasi_waktu_menit`, `status_aktif`, `created_at`, `updated_at`) VALUES
(1, 'Pemeriksaan Umum', 'Pemeriksaan kondisi gigi dan mulut secara umum', 'Preventif', 100000.00, 15, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 'Scaling (Pembersihan Karang Gigi)', 'Pembersihan karang gigi dengan alat ultrasonik', 'Preventif', 350000.00, 45, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 'Tambal Gigi Komposit', 'Penambalan gigi berlubang dengan bahan resin komposit', 'Restoratif', 250000.00, 30, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(4, 'Cabut Gigi Biasa', 'Pencabutan gigi non-bedah', 'Bedah', 200000.00, 30, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(5, 'Cabut Gigi Bungsu (Odontektomi)', 'Pencabutan gigi bungsu dengan prosedur bedah', 'Bedah', 1500000.00, 60, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(6, 'Pemasangan Behel (Bracket)', 'Pemasangan kawat gigi untuk perawatan ortodonti', 'Kosmetik', 5000000.00, 90, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(7, 'Bleaching Gigi', 'Pemutihan gigi dengan bahan peroksida', 'Kosmetik', 1000000.00, 60, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(8, 'Perawatan Saluran Akar', 'Perawatan endodontik untuk gigi yang infeksi saraf', 'Restoratif', 800000.00, 60, 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `pasien`
--

CREATE TABLE `pasien` (
  `id_pasien` int(11) NOT NULL,
  `nama_lengkap` varchar(100) NOT NULL,
  `nik` varchar(16) NOT NULL,
  `jenis_kelamin` enum('L','P') NOT NULL,
  `tanggal_lahir` date NOT NULL,
  `alamat` text NOT NULL,
  `no_telepon` varchar(15) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `golongan_darah` varchar(3) DEFAULT NULL COMMENT 'A, B, AB, O',
  `riwayat_alergi` text DEFAULT NULL,
  `tanggal_daftar` date NOT NULL DEFAULT curdate(),
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `pasien`
--

INSERT INTO `pasien` (`id_pasien`, `nama_lengkap`, `nik`, `jenis_kelamin`, `tanggal_lahir`, `alamat`, `no_telepon`, `email`, `golongan_darah`, `riwayat_alergi`, `tanggal_daftar`, `created_at`, `updated_at`) VALUES
(1, 'Ahmad Fauzi', '3201010101900001', 'L', '1990-01-01', 'Jl. Merdeka No. 10, Bandung', '081234567890', 'ahmad.fauzi@email.com', 'A', NULL, '2026-01-15', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 'Siti Nurhaliza', '3201020202950002', 'P', '1995-02-02', 'Jl. Sudirman No. 25, Jakarta', '082345678901', 'siti.nur@email.com', 'B', 'Alergi Penisilin', '2026-02-10', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 'Budi Santoso', '3201030303880003', 'L', '1988-03-03', 'Jl. Gatot Subroto No. 5, Bandung', '083456789012', NULL, 'O', NULL, '2026-03-05', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(4, 'Dewi Lestari', '3201040404920004', 'P', '1992-04-04', 'Jl. Asia Afrika No. 15, Bandung', '084567890123', 'dewi.les@email.com', 'AB', 'Alergi Ibuprofen', '2026-04-20', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(5, 'Reza Pratama', '3201050505970005', 'L', '1997-05-05', 'Jl. Dago No. 30, Bandung', '085678901234', 'reza.p@email.com', 'A', NULL, '2026-05-12', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `pembayaran`
--

CREATE TABLE `pembayaran` (
  `id_pembayaran` int(11) NOT NULL,
  `id_janji` int(11) NOT NULL,
  `id_pasien` int(11) NOT NULL,
  `total_biaya` decimal(12,2) NOT NULL DEFAULT 0.00,
  `diskon` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_bayar` decimal(12,2) NOT NULL DEFAULT 0.00,
  `metode_pembayaran` enum('tunai','debit','kredit','transfer','BPJS') NOT NULL DEFAULT 'tunai',
  `status_pembayaran` enum('lunas','belum_lunas','cicilan') NOT NULL DEFAULT 'belum_lunas',
  `tanggal_pembayaran` datetime DEFAULT NULL,
  `nomor_invoice` varchar(30) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `pembayaran`
--

INSERT INTO `pembayaran` (`id_pembayaran`, `id_janji`, `id_pasien`, `total_biaya`, `diskon`, `total_bayar`, `metode_pembayaran`, `status_pembayaran`, `tanggal_pembayaran`, `nomor_invoice`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 5000000.00, 500000.00, 4500000.00, 'transfer', 'lunas', '2026-11-24 12:00:00', 'INV-20261124-001', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 2, 2, 350000.00, 0.00, 350000.00, 'tunai', 'lunas', '2026-11-24 14:30:00', 'INV-20261124-002', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 3, 3, 200000.00, 0.00, 200000.00, 'debit', 'lunas', '2026-11-25 10:00:00', 'INV-20261125-001', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `perawat`
--

CREATE TABLE `perawat` (
  `id_perawat` int(11) NOT NULL,
  `nama_lengkap` varchar(100) NOT NULL,
  `nip` varchar(20) NOT NULL,
  `sip_number` varchar(30) NOT NULL COMMENT 'Surat Izin Praktik',
  `no_telepon` varchar(15) NOT NULL,
  `shift` enum('pagi','siang','malam') NOT NULL DEFAULT 'pagi',
  `status_aktif` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `perawat`
--

INSERT INTO `perawat` (`id_perawat`, `nama_lengkap`, `nip`, `sip_number`, `no_telepon`, `shift`, `status_aktif`, `created_at`, `updated_at`) VALUES
(1, 'Rina Anggraini', 'PRW-2021-001', 'SIP-PRW-001', '081222333344', 'pagi', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 'Yusuf Hidayat', 'PRW-2021-002', 'SIP-PRW-002', '081222333355', 'siang', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 'Linda Permata', 'PRW-2022-003', 'SIP-PRW-003', '081222333366', 'pagi', 'aktif', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `rekam_medis`
--

CREATE TABLE `rekam_medis` (
  `id_rekam` int(11) NOT NULL,
  `id_janji` int(11) NOT NULL,
  `id_pasien` int(11) NOT NULL,
  `id_dokter` int(11) NOT NULL,
  `id_perawat` int(11) NOT NULL,
  `tanggal_pemeriksaan` date NOT NULL,
  `diagnosis` text NOT NULL,
  `tindakan` text NOT NULL,
  `catatan_dokter` text DEFAULT NULL,
  `kondisi_gigi` text DEFAULT NULL COMMENT 'Pemetaan kondisi gigi (odontogram)',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `rekam_medis`
--

INSERT INTO `rekam_medis` (`id_rekam`, `id_janji`, `id_pasien`, `id_dokter`, `id_perawat`, `tanggal_pemeriksaan`, `diagnosis`, `tindakan`, `catatan_dokter`, `kondisi_gigi`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 1, '2026-11-24', 'Maloklusi kelas II, crowding pada rahang bawah', 'Pemasangan bracket metal pada rahang atas dan bawah', 'Kontrol 2 minggu lagi untuk penyesuaian wire', 'Gigi 11-21 rapi, gigi 31-41 crowding', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 2, 2, 3, 3, '2026-11-24', 'Kalkulus supragingiva dan subgingiva', 'Scaling ultrasonik seluruh regio', 'Disarankan scaling rutin setiap 6 bulan', 'Kalkulus banyak di regio lingual anterior bawah', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 3, 3, 2, 2, '2026-11-25', 'Gigi 46 periodontitis kronis, mobilitas grade III', 'Ekstraksi gigi 46 dengan anestesi lokal', 'Instruksi pasca cabut: kompres es, hindari makanan keras 24 jam', 'Gigi 46 mobilitas grade III, resesi gingiva', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

-- --------------------------------------------------------

--
-- Table structure for table `resep_obat`
--

CREATE TABLE `resep_obat` (
  `id_resep` int(11) NOT NULL,
  `id_rekam` int(11) NOT NULL,
  `nama_obat` varchar(100) NOT NULL,
  `dosis` varchar(50) NOT NULL COMMENT 'Misal: 500mg, 250mg',
  `frekuensi` varchar(50) NOT NULL COMMENT 'Misal: 3x sehari, 2x sehari',
  `jumlah` int(11) NOT NULL DEFAULT 1,
  `satuan` varchar(20) NOT NULL COMMENT 'Misal: tablet, kapsul, botol',
  `aturan_pakai` text DEFAULT NULL COMMENT 'Instruksi penggunaan',
  `catatan` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Dumping data for table `resep_obat`
--

INSERT INTO `resep_obat` (`id_resep`, `id_rekam`, `nama_obat`, `dosis`, `frekuensi`, `jumlah`, `satuan`, `aturan_pakai`, `catatan`, `created_at`, `updated_at`) VALUES
(1, 1, 'Ibuprofen', '400mg', '3x sehari', 10, 'tablet', 'Diminum setelah makan', 'Untuk mengurangi nyeri pasca pemasangan behel', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(2, 1, 'Chlorhexidine Mouthwash', '0.2%', '2x sehari', 1, 'botol', 'Kumur selama 30 detik, jangan ditelan', NULL, '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(3, 2, 'Povidone Iodine Gargle', '1%', '3x sehari', 1, 'botol', 'Kumur setelah menyikat gigi', 'Gunakan selama 5 hari', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(4, 3, 'Amoxicillin', '500mg', '3x sehari', 15, 'kapsul', 'Diminum setelah makan, habiskan', 'Antibiotik pasca ekstraksi', '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(5, 3, 'Asam Mefenamat', '500mg', '3x sehari', 10, 'tablet', 'Diminum setelah makan saat nyeri', NULL, '2026-11-30 16:22:14', '2026-11-30 16:22:14'),
(6, 3, 'Metronidazole', '500mg', '3x sehari', 15, 'tablet', 'Diminum setelah makan, habiskan', 'Kombinasi antibiotik', '2026-11-30 16:22:14', '2026-11-30 16:22:14');

CREATE TABLE `users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` varchar(10) NOT NULL,
  `id_dokter` int(11) DEFAULT NULL,
  `id_perawat` int(11) DEFAULT NULL,
  `id_pasien` int(11) DEFAULT NULL,
  `status_aktif` varchar(10) NOT NULL DEFAULT 'aktif',
  `last_login` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `id_dokter` (`id_dokter`),
  UNIQUE KEY `id_perawat` (`id_perawat`),
  UNIQUE KEY `id_pasien` (`id_pasien`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

CREATE TABLE `konsultasi` (
  `id_konsultasi` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `id_dokter` int(11) DEFAULT NULL,
  `id_layanan` int(11) DEFAULT NULL,
  `tanggal_diminta` date DEFAULT NULL,
  `jam_diminta` time DEFAULT NULL,
  `topik` varchar(150) NOT NULL,
  `keluhan` text NOT NULL,
  `status` varchar(15) NOT NULL DEFAULT 'menunggu',
  `balasan` text DEFAULT NULL,
  `dibalas_oleh` int(11) DEFAULT NULL,
  `dibalas_pada` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_konsultasi`),
  KEY `idx_konsultasi_user` (`id_user`),
  KEY `idx_konsultasi_dokter` (`id_dokter`),
  KEY `idx_konsultasi_layanan` (`id_layanan`),
  KEY `idx_konsultasi_pembalas` (`dibalas_oleh`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `dokter_gigi`
--
ALTER TABLE `dokter_gigi`
  ADD PRIMARY KEY (`id_dokter`),
  ADD UNIQUE KEY `nip` (`nip`),
  ADD UNIQUE KEY `str_number` (`str_number`);

--
-- Indexes for table `jadwal_praktik`
--
ALTER TABLE `jadwal_praktik`
  ADD PRIMARY KEY (`id_jadwal`),
  ADD KEY `fk_jadwal_dokter` (`id_dokter`),
  ADD KEY `idx_jadwal_hari` (`hari`);

--
-- Indexes for table `janji_temu`
--
ALTER TABLE `janji_temu`
  ADD PRIMARY KEY (`id_janji`),
  ADD KEY `fk_janji_pasien` (`id_pasien`),
  ADD KEY `fk_janji_dokter` (`id_dokter`),
  ADD KEY `fk_janji_layanan` (`id_layanan`),
  ADD KEY `fk_janji_jadwal` (`id_jadwal`),
  ADD KEY `idx_janji_tanggal` (`tanggal_janji`),
  ADD KEY `idx_janji_status` (`status`);

--
-- Indexes for table `layanan_medis`
--
ALTER TABLE `layanan_medis`
  ADD PRIMARY KEY (`id_layanan`);

--
-- Indexes for table `pasien`
--
ALTER TABLE `pasien`
  ADD PRIMARY KEY (`id_pasien`),
  ADD UNIQUE KEY `nik` (`nik`),
  ADD KEY `idx_pasien_nik` (`nik`),
  ADD KEY `idx_pasien_nama` (`nama_lengkap`);

--
-- Indexes for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD PRIMARY KEY (`id_pembayaran`),
  ADD UNIQUE KEY `nomor_invoice` (`nomor_invoice`),
  ADD KEY `fk_pembayaran_janji` (`id_janji`),
  ADD KEY `fk_pembayaran_pasien` (`id_pasien`),
  ADD KEY `idx_pembayaran_status` (`status_pembayaran`),
  ADD KEY `idx_pembayaran_invoice` (`nomor_invoice`);

--
-- Indexes for table `perawat`
--
ALTER TABLE `perawat`
  ADD PRIMARY KEY (`id_perawat`),
  ADD UNIQUE KEY `nip` (`nip`),
  ADD UNIQUE KEY `sip_number` (`sip_number`);

--
-- Indexes for table `rekam_medis`
--
ALTER TABLE `rekam_medis`
  ADD PRIMARY KEY (`id_rekam`),
  ADD KEY `fk_rekam_janji` (`id_janji`),
  ADD KEY `fk_rekam_pasien` (`id_pasien`),
  ADD KEY `fk_rekam_dokter` (`id_dokter`),
  ADD KEY `fk_rekam_perawat` (`id_perawat`),
  ADD KEY `idx_rekam_tanggal` (`tanggal_pemeriksaan`);

--
-- Indexes for table `resep_obat`
--
ALTER TABLE `resep_obat`
  ADD PRIMARY KEY (`id_resep`),
  ADD KEY `fk_resep_rekam` (`id_rekam`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `dokter_gigi`
--
ALTER TABLE `dokter_gigi`
  MODIFY `id_dokter` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `jadwal_praktik`
--
ALTER TABLE `jadwal_praktik`
  MODIFY `id_jadwal` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `janji_temu`
--
ALTER TABLE `janji_temu`
  MODIFY `id_janji` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `layanan_medis`
--
ALTER TABLE `layanan_medis`
  MODIFY `id_layanan` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `pasien`
--
ALTER TABLE `pasien`
  MODIFY `id_pasien` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `pembayaran`
--
ALTER TABLE `pembayaran`
  MODIFY `id_pembayaran` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `perawat`
--
ALTER TABLE `perawat`
  MODIFY `id_perawat` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `rekam_medis`
--
ALTER TABLE `rekam_medis`
  MODIFY `id_rekam` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `resep_obat`
--
ALTER TABLE `resep_obat`
  MODIFY `id_resep` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `jadwal_praktik`
--
ALTER TABLE `jadwal_praktik`
  ADD CONSTRAINT `fk_jadwal_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON UPDATE CASCADE;

--
-- Constraints for table `janji_temu`
--
ALTER TABLE `janji_temu`
  ADD CONSTRAINT `fk_janji_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_janji_jadwal` FOREIGN KEY (`id_jadwal`) REFERENCES `jadwal_praktik` (`id_jadwal`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_janji_layanan` FOREIGN KEY (`id_layanan`) REFERENCES `layanan_medis` (`id_layanan`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_janji_pasien` FOREIGN KEY (`id_pasien`) REFERENCES `pasien` (`id_pasien`) ON UPDATE CASCADE;

--
-- Constraints for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD CONSTRAINT `fk_pembayaran_janji` FOREIGN KEY (`id_janji`) REFERENCES `janji_temu` (`id_janji`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pembayaran_pasien` FOREIGN KEY (`id_pasien`) REFERENCES `pasien` (`id_pasien`) ON UPDATE CASCADE;

--
-- Constraints for table `rekam_medis`
--
ALTER TABLE `rekam_medis`
  ADD CONSTRAINT `fk_rekam_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rekam_janji` FOREIGN KEY (`id_janji`) REFERENCES `janji_temu` (`id_janji`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rekam_pasien` FOREIGN KEY (`id_pasien`) REFERENCES `pasien` (`id_pasien`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rekam_perawat` FOREIGN KEY (`id_perawat`) REFERENCES `perawat` (`id_perawat`) ON UPDATE CASCADE;

--
-- Constraints for table `resep_obat`
--
ALTER TABLE `resep_obat`
  ADD CONSTRAINT `fk_resep_rekam` FOREIGN KEY (`id_rekam`) REFERENCES `rekam_medis` (`id_rekam`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_perawat` FOREIGN KEY (`id_perawat`) REFERENCES `perawat` (`id_perawat`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_pasien` FOREIGN KEY (`id_pasien`) REFERENCES `pasien` (`id_pasien`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `konsultasi`
--
ALTER TABLE `konsultasi`
  ADD CONSTRAINT `fk_konsultasi_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_konsultasi_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_konsultasi_layanan` FOREIGN KEY (`id_layanan`) REFERENCES `layanan_medis` (`id_layanan`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_konsultasi_pembalas` FOREIGN KEY (`dibalas_oleh`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

-- Pemutakhiran aman untuk database uas yang sudah digunakan.
-- Untuk database lama, jalankan blok ini saja melalui tab SQL phpMyAdmin.
-- Import seluruh dump di atas hanya ke database baru/kosong.
USE `uas`;

CREATE TABLE IF NOT EXISTS `users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` varchar(10) NOT NULL,
  `id_dokter` int(11) DEFAULT NULL,
  `id_perawat` int(11) DEFAULT NULL,
  `id_pasien` int(11) DEFAULT NULL,
  `status_aktif` varchar(10) NOT NULL DEFAULT 'aktif',
  `last_login` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `id_dokter` (`id_dokter`),
  UNIQUE KEY `id_perawat` (`id_perawat`),
  UNIQUE KEY `id_pasien` (`id_pasien`),
  CONSTRAINT `fk_users_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_users_perawat` FOREIGN KEY (`id_perawat`) REFERENCES `perawat` (`id_perawat`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_users_pasien` FOREIGN KEY (`id_pasien`) REFERENCES `pasien` (`id_pasien`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `konsultasi` (
  `id_konsultasi` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `id_dokter` int(11) DEFAULT NULL,
  `id_layanan` int(11) DEFAULT NULL,
  `tanggal_diminta` date DEFAULT NULL,
  `jam_diminta` time DEFAULT NULL,
  `topik` varchar(150) NOT NULL,
  `keluhan` text NOT NULL,
  `status` varchar(15) NOT NULL DEFAULT 'menunggu',
  `balasan` text DEFAULT NULL,
  `dibalas_oleh` int(11) DEFAULT NULL,
  `dibalas_pada` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_konsultasi`),
  KEY `idx_konsultasi_user` (`id_user`),
  KEY `idx_konsultasi_dokter` (`id_dokter`),
  KEY `idx_konsultasi_layanan` (`id_layanan`),
  KEY `idx_konsultasi_pembalas` (`dibalas_oleh`),
  CONSTRAINT `fk_konsultasi_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_konsultasi_dokter` FOREIGN KEY (`id_dokter`) REFERENCES `dokter_gigi` (`id_dokter`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_konsultasi_layanan` FOREIGN KEY (`id_layanan`) REFERENCES `layanan_medis` (`id_layanan`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_konsultasi_pembalas` FOREIGN KEY (`dibalas_oleh`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `konsultasi`
  ADD COLUMN IF NOT EXISTS `id_layanan` int(11) DEFAULT NULL AFTER `id_dokter`,
  ADD COLUMN IF NOT EXISTS `tanggal_diminta` date DEFAULT NULL AFTER `id_layanan`,
  ADD COLUMN IF NOT EXISTS `jam_diminta` time DEFAULT NULL AFTER `tanggal_diminta`,
  MODIFY COLUMN `status` varchar(15) NOT NULL DEFAULT 'menunggu';

-- Akun demo lokal untuk pengujian login.
-- Password semua akun: KlinikDemo123! (disimpan sebagai hash bcrypt).
INSERT INTO `users` (`username`, `password_hash`, `role`)
SELECT 'admin.demo', '$2b$12$qmvDWu73HoCP4X6YYXG4fOCSlSmaojyXbH84PD4XKJSYcIy.trRIW', 'admin'
WHERE NOT EXISTS (SELECT 1 FROM `users` WHERE `username` = 'admin.demo');

INSERT INTO `users` (`username`, `password_hash`, `role`, `id_dokter`)
SELECT 'dokter.andi', '$2b$12$qmvDWu73HoCP4X6YYXG4fOCSlSmaojyXbH84PD4XKJSYcIy.trRIW', 'dokter', d.`id_dokter`
FROM `dokter_gigi` AS d
WHERE d.`nip` = 'DRG-2020-001'
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `username` = 'dokter.andi')
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `id_dokter` = d.`id_dokter`);

INSERT INTO `users` (`username`, `password_hash`, `role`, `id_perawat`)
SELECT 'perawat.rina', '$2b$12$qmvDWu73HoCP4X6YYXG4fOCSlSmaojyXbH84PD4XKJSYcIy.trRIW', 'perawat', p.`id_perawat`
FROM `perawat` AS p
WHERE p.`nip` = 'PRW-2021-001'
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `username` = 'perawat.rina')
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `id_perawat` = p.`id_perawat`);

INSERT INTO `users` (`username`, `password_hash`, `role`, `id_pasien`)
SELECT 'pasien.ahmad', '$2b$12$qmvDWu73HoCP4X6YYXG4fOCSlSmaojyXbH84PD4XKJSYcIy.trRIW', 'pasien', p.`id_pasien`
FROM `pasien` AS p
WHERE p.`nik` = '3201010101900001'
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `username` = 'pasien.ahmad')
  AND NOT EXISTS (SELECT 1 FROM `users` WHERE `id_pasien` = p.`id_pasien`);

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
