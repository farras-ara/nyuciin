-- Create database
CREATE DATABASE IF NOT EXISTS db_laundry;
USE db_laundry;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    role ENUM('customer', 'admin', 'karyawan', 'superadmin') DEFAULT 'customer',
    nomor_telp VARCHAR(15),
    alamat TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create laundries table
CREATE TABLE IF NOT EXISTS laundries (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nama_laundry VARCHAR(150) NOT NULL,
    alamat TEXT NOT NULL,
    nomor_telp VARCHAR(15),
    jam_buka TIME,
    jam_tutup TIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_nama (nama_laundry)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create layanan table
CREATE TABLE IF NOT EXISTS layanan (
    id INT PRIMARY KEY AUTO_INCREMENT,
    laundry_id INT NOT NULL,
    nama_layanan VARCHAR(100) NOT NULL,
    harga INT NOT NULL,
    deskripsi TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (laundry_id) REFERENCES laundries(id) ON DELETE CASCADE,
    INDEX idx_laundry (laundry_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create pesanan table
CREATE TABLE IF NOT EXISTS pesanan (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    laundry_id INT NOT NULL,
    layanan_id INT NOT NULL,
    jumlah INT NOT NULL,
    total_harga INT NOT NULL,
    status ENUM('pending', 'diproses', 'selesai', 'completed') DEFAULT 'pending',
    is_paid INT DEFAULT 0,
    payment_method ENUM('offline', 'online') DEFAULT 'offline',
    tanggal_pesan DATETIME DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (laundry_id) REFERENCES laundries(id) ON DELETE CASCADE,
    FOREIGN KEY (layanan_id) REFERENCES layanan(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_laundry (laundry_id),
    INDEX idx_status (status),
    INDEX idx_tanggal (tanggal_pesan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create pembayaran table (for payment history)
CREATE TABLE IF NOT EXISTS pembayaran (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pesanan_id INT NOT NULL,
    jumlah INT NOT NULL,
    metode ENUM('offline', 'online', 'transfer') DEFAULT 'offline',
    status ENUM('pending', 'success', 'failed') DEFAULT 'pending',
    tanggal_pembayaran DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE,
    INDEX idx_pesanan (pesanan_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert sample users
INSERT INTO users (email, password, name, role, nomor_telp) VALUES
('customer@example.com', 'password123', 'Budi Santoso', 'customer', '08123456789'),
('admin@example.com', 'admin123', 'Admin Laundry', 'admin', '08198765432'),
('karyawan@example.com', 'karyawan123', 'Karyawan Laundry', 'karyawan', '08112345678'),
('superadmin@example.com', 'superadmin123', 'SuperAdmin', 'superadmin', '08100000000');

-- Insert sample laundries
INSERT INTO laundries (nama_laundry, alamat, nomor_telp, jam_buka, jam_tutup) VALUES
('Laundry Kuwok', 'Jl. Merdeka No. 123, Kota', '08123456789', '07:00:00', '21:00:00'),
('Laundry Express', 'Jl. Sudirman No. 45, Kota', '08198765432', '06:00:00', '22:00:00'),
('Laundry Premium', 'Jl. Ahmad Yani No. 67, Kota', '08112345678', '08:00:00', '20:00:00');

-- Insert sample layanan
INSERT INTO layanan (laundry_id, nama_layanan, harga, deskripsi) VALUES
(1, 'Cuci Biasa', 5000, 'Layanan cuci biasa kiloan'),
(1, 'Cuci Baju', 2000, 'Layanan cuci per item'),
(1, 'Cuci Karpet', 15000, 'Layanan cuci karpet'),
(2, 'Cuci Biasa', 6000, 'Layanan cuci biasa kiloan'),
(2, 'Cuci Kering', 10000, 'Layanan dry cleaning'),
(2, 'Cuci Karpet', 20000, 'Layanan cuci karpet premium'),
(3, 'Cuci Biasa', 7000, 'Layanan cuci biasa kiloan'),
(3, 'Cuci Express', 12000, 'Layanan cuci express 24 jam'),
(3, 'Cuci Karpet', 25000, 'Layanan cuci karpet eksklusif');
