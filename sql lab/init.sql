-- ============================================================
-- init.sql
-- Seed database: buat tabel + isi data awal.
-- Dieksekusi OTOMATIS oleh MySQL saat inisialisasi pertama
-- (volume data kosong). Tidak dijalankan ulang jika volume sudah ada.
-- Reset total: docker compose down -v
-- ============================================================

-- USE: pilih database yang akan dipakai.
-- labdb sudah dibuat oleh MYSQL_DATABASE: labdb di docker-compose.yml.
-- Tanpa USE, tabel akan dibuat di database default (salah).
USE labdb;

-- CREATE TABLE: buat tabel baru bernama "users".
-- Tabel ini menyimpan data user: username, password, role.
CREATE TABLE users (
  -- id: identifier unik tiap baris.
  -- INT = bilangan bulat.
  -- AUTO_INCREMENT = MySQL otomatis menaikkan nilai (1, 2, 3, ...).
  -- PRIMARY KEY = unik, tidak boleh NULL, otomatis di-index.
  id INT AUTO_INCREMENT PRIMARY KEY,

  -- username: nama user.
  -- VARCHAR(50) = string max 50 karakter.
  -- NOT NULL = wajib diisi.
  -- TIDAK ada UNIQUE → dua user bisa punya username sama (bug logika).
  username VARCHAR(50) NOT NULL,

  -- password: password user.
  -- VARCHAR(100) = string max 100 karakter (cukup untuk hash bcrypt/argon2).
  -- NOT NULL = wajib diisi.
  -- SENGAJA PLAINTEXT untuk lab — di produksi harus di-hash.
  password VARCHAR(100) NOT NULL,

  -- role: peran user (admin/user/dll).
  -- VARCHAR(20) = string max 20 karakter.
  -- DEFAULT 'user' = jika INSERT tidak menyebut role, otomatis 'user'.
  -- TIDAK ada constraint → role bisa diisi apa saja (target privilege escalation).
  role VARCHAR(20) DEFAULT 'user'
);

-- CREATE TABLE: buat tabel baru bernama "products".
-- Tabel ini untuk fitur search.
CREATE TABLE products (
  -- id: identifier unik, auto-increment, primary key.
  id INT AUTO_INCREMENT PRIMARY KEY,

  -- name: nama produk. String max 100, wajib diisi.
  -- Ini kolom yang di-search di search.php (WHERE name LIKE '%$q%').
  name VARCHAR(100) NOT NULL,

  -- description: deskripsi produk.
  -- TEXT = string panjang (max 65,535 karakter), fleksibel.
  -- Tidak NOT NULL → boleh kosong/NULL.
  -- Cocok untuk UNION-based SQLi (menampung string panjang).
  description TEXT,

  -- price: harga produk.
  -- DECIMAL(10,2) = angka desimal, max 10 digit total, 2 di belakang koma.
  -- Contoh valid: 999.99, 12345678.90.
  -- Contoh invalid: 123456789.00 (11 digit > 10).
  -- Presisi (tidak ada pembulatan aneh seperti FLOAT).
  -- Numerik → cocok untuk UNION-based SQLi (kolom ke-4).
  price DECIMAL(10,2)
);

-- INSERT INTO: tambah baris ke tabel users.
-- Kolom yang diisi: username, password, role.
-- Kolom id TIDAK disebut → AUTO_INCREMENT mengisi otomatis (1, 2, 3).
-- Password PLAINTEXT — target dump SQLi.
INSERT INTO users (username, password, role) VALUES
-- Baris 1: admin — target utama, role admin.
-- Penting: admin adalah baris PERTAMA → auth bypass dapat admin.
('admin', 'admin123', 'admin'),
-- Baris 2: user biasa.
('alice', 'alicepass', 'user'),
-- Baris 3: user biasa.
('bob', 'bobpass', 'user');

-- INSERT INTO: tambah baris ke tabel products.
-- Kolom yang diisi: name, description, price.
-- Kolom id TIDAK disebut → AUTO_INCREMENT mengisi otomatis.
INSERT INTO products (name, description, price) VALUES
('Laptop', 'A powerful laptop', 999.99),
('Mouse', 'Wireless mouse', 19.99),
('Keyboard', 'Mechanical keyboard', 79.99),
('Monitor', '27 inch 4K monitor', 299.99);