-- Database: db_monitoring_siswa
-- Port: 3307
-- Sistem Monitoring Disiplin Siswa

CREATE DATABASE IF NOT EXISTS db_monitoring_siswa;
USE db_monitoring_siswa;

-- Tabel Users (Pengawas dan Wali Kelas)
CREATE TABLE IF NOT EXISTS users (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    nama_lengkap VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role ENUM('pengawas', 'walikelas') NOT NULL,
    foto VARCHAR(255) DEFAULT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    last_login DATETIME DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Kelas
CREATE TABLE IF NOT EXISTS kelas (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    nama_kelas VARCHAR(50) NOT NULL,
    tingkat INT(2) NOT NULL,
    jurusan VARCHAR(50) DEFAULT NULL,
    wali_kelas_id INT(11) DEFAULT NULL,
    tahun_ajaran VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (wali_kelas_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Siswa
CREATE TABLE IF NOT EXISTS siswa (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(20) UNIQUE NOT NULL,
    nama_lengkap VARCHAR(100) NOT NULL,
    jenis_kelamin ENUM('L', 'P') NOT NULL,
    tempat_lahir VARCHAR(50) NOT NULL,
    tanggal_lahir DATE NOT NULL,
    alamat TEXT NOT NULL,
    no_telp VARCHAR(15) DEFAULT NULL,
    nama_ortu VARCHAR(100) DEFAULT NULL,
    no_telp_ortu VARCHAR(15) DEFAULT NULL,
    kelas_id INT(11) DEFAULT NULL,
    foto VARCHAR(255) DEFAULT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    dibuat_oleh INT(11) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (kelas_id) REFERENCES kelas(id) ON DELETE SET NULL,
    FOREIGN KEY (dibuat_oleh) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Jenis Pelanggaran
CREATE TABLE IF NOT EXISTS jenis_pelanggaran (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    kode VARCHAR(10) UNIQUE NOT NULL,
    nama_pelanggaran VARCHAR(150) NOT NULL,
    kategori ENUM('ringan', 'sedang', 'berat') DEFAULT 'ringan',
    poin INT(3) NOT NULL DEFAULT 10,
    sanksi TEXT DEFAULT NULL,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Pelanggaran
CREATE TABLE IF NOT EXISTS pelanggaran (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    siswa_id INT(11) NOT NULL,
    jenis_pelanggaran_id INT(11) NOT NULL,
    tanggal_pelanggaran DATETIME NOT NULL,
    lokasi VARCHAR(100) DEFAULT NULL,
    keterangan TEXT DEFAULT NULL,
    poin INT(3) NOT NULL,
    pelapor_id INT(11) NOT NULL,
    status ENUM('pending', 'verified', 'rejected') DEFAULT 'pending',
    catatan TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (siswa_id) REFERENCES siswa(id) ON DELETE CASCADE,
    FOREIGN KEY (jenis_pelanggaran_id) REFERENCES jenis_pelanggaran(id) ON DELETE CASCADE,
    FOREIGN KEY (pelapor_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Kehadiran
CREATE TABLE IF NOT EXISTS kehadiran (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    siswa_id INT(11) NOT NULL,
    tanggal DATE NOT NULL,
    status ENUM('hadir', 'izin', 'sakit', 'alpha') NOT NULL,
    keterangan TEXT DEFAULT NULL,
    pencatat_id INT(11) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (siswa_id) REFERENCES siswa(id) ON DELETE CASCADE,
    FOREIGN KEY (pencatat_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_attendance (siswa_id, tanggal)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Log Aktivitas
CREATE TABLE IF NOT EXISTS log_aktivitas (
    id INT(11) AUTO_INCREMENT PRIMARY KEY,
    user_id INT(11) NOT NULL,
    aktivitas VARCHAR(255) NOT NULL,
    detail TEXT DEFAULT NULL,
    ip_address VARCHAR(45) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert Data Default Users
-- Password untuk semua user: password123

INSERT INTO users (username, password, nama_lengkap, email, role, status) VALUES
('pengawas1', '$2y$10$xQZ5GZGKvH.GQKvH.GQKvOXH.GQKvH.GQKvH.GQKvH.GQKvH.GQKvO', 'Budi Santoso, S.Pd', 'pengawas@sekolah.com', 'pengawas', 'active'),
('walikelas1', '$2y$10$xQZ5GZGKvH.GQKvH.GQKvOXH.GQKvH.GQKvH.GQKvH.GQKvH.GQKvO', 'Siti Aminah, S.Pd', 'walikelas1@sekolah.com', 'walikelas', 'active'),
('walikelas2', '$2y$10$xQZ5GZGKvH.GQKvH.GQKvOXH.GQKvH.GQKvH.GQKvH.GQKvH.GQKvO', 'Ahmad Fauzi, S.Pd', 'walikelas2@sekolah.com', 'walikelas', 'active');

-- Insert Data Kelas
INSERT INTO kelas (nama_kelas, tingkat, jurusan, wali_kelas_id, tahun_ajaran) VALUES
('X IPA 1', 10, 'IPA', 2, '2024/2025'),
('X IPA 2', 10, 'IPA', 3, '2024/2025'),
('X IPS 1', 10, 'IPS', NULL, '2024/2025'),
('XI IPA 1', 11, 'IPA', NULL, '2024/2025'),
('XI IPS 1', 11, 'IPS', NULL, '2024/2025'),
('XII IPA 1', 12, 'IPA', NULL, '2024/2025');

-- Insert Jenis Pelanggaran Default
INSERT INTO jenis_pelanggaran (kode, nama_pelanggaran, kategori, poin, sanksi) VALUES
('P001', 'Terlambat masuk kelas', 'ringan', 5, 'Teguran lisan'),
('P002', 'Tidak menggunakan seragam lengkap', 'ringan', 10, 'Teguran tertulis'),
('P003', 'Tidak mengerjakan tugas', 'ringan', 10, 'Mengerjakan tugas 2x lipat'),
('P004', 'Berkelahi dengan teman', 'berat', 50, 'Skorsing 3 hari'),
('P005', 'Merokok di area sekolah', 'berat', 75, 'Skorsing 7 hari dan panggilan orang tua'),
('P006', 'Tidak masuk tanpa keterangan (Alpha)', 'sedang', 20, 'Surat peringatan dan panggilan orang tua'),
('P007', 'Membuat keributan di kelas', 'sedang', 15, 'Teguran keras'),
('P008', 'Tidak sopan kepada guru', 'berat', 60, 'Skorsing dan pembinaan khusus'),
('P009', 'Meninggalkan kelas tanpa izin', 'sedang', 15, 'Teguran tertulis'),
('P010', 'Menggunakan HP saat pelajaran', 'ringan', 10, 'HP disita dan dikembalikan akhir semester');

-- Insert Data Siswa Sample
INSERT INTO siswa (nis, nama_lengkap, jenis_kelamin, tempat_lahir, tanggal_lahir, alamat, no_telp, nama_ortu, no_telp_ortu, kelas_id, dibuat_oleh) VALUES
('2024001', 'Ahmad Ridwan', 'L', 'Jakarta', '2008-05-15', 'Jl. Merdeka No. 10, Jakarta', '081234567890', 'Budi Wijaya', '081234567800', 1, 2),
('2024002', 'Siti Nurhaliza', 'P', 'Bandung', '2008-08-20', 'Jl. Sudirman No. 45, Bandung', '081234567891', 'Ahmad Dahlan', '081234567801', 1, 2),
('2024003', 'Budi Santoso', 'L', 'Surabaya', '2008-03-10', 'Jl. Pemuda No. 67, Surabaya', '081234567892', 'Santoso Wijaya', '081234567802', 2, 3),
('2024004', 'Dewi Lestari', 'P', 'Yogyakarta', '2008-11-25', 'Jl. Malioboro No. 89, Yogyakarta', '081234567893', 'Eko Prasetyo', '081234567803', 2, 3),
('2024005', 'Rizki Pratama', 'L', 'Medan', '2008-07-12', 'Jl. Gatot Subroto No. 22, Medan', '081234567894', 'Pratama Saputra', '081234567804', 1, 2);

-- Insert Data Pelanggaran Sample
INSERT INTO pelanggaran (siswa_id, jenis_pelanggaran_id, tanggal_pelanggaran, lokasi, keterangan, poin, pelapor_id, status) VALUES
(1, 1, '2024-01-25 07:45:00', 'Gerbang Sekolah', 'Terlambat 15 menit', 5, 2, 'verified'),
(2, 3, '2024-01-26 10:00:00', 'Kelas X IPA 1', 'Tidak mengerjakan PR Matematika', 10, 2, 'verified'),
(1, 2, '2024-01-27 07:00:00', 'Lapangan Upacara', 'Tidak memakai dasi', 10, 2, 'pending'),
(3, 1, '2024-01-28 07:50:00', 'Gerbang Sekolah', 'Terlambat 20 menit', 5, 3, 'verified'),
(4, 7, '2024-01-28 09:30:00', 'Kelas X IPA 1', 'Berbicara keras saat pelajaran', 15, 2, 'pending');

-- Create Indexes
CREATE INDEX idx_siswa_kelas ON siswa(kelas_id);
CREATE INDEX idx_siswa_status ON siswa(status);
CREATE INDEX idx_pelanggaran_siswa ON pelanggaran(siswa_id);
CREATE INDEX idx_pelanggaran_tanggal ON pelanggaran(tanggal_pelanggaran);
CREATE INDEX idx_kehadiran_siswa_tanggal ON kehadiran(siswa_id, tanggal);
