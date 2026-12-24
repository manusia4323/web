🧪 SQLi Lab — README
Lab latihan SQL Injection dari nol: Docker + Apache + PHP + MySQL
Dibuat untuk pentester yang mau paham alur data — bukan cuma jalanin tool.

https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white
https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white
https://img.shields.io/badge/PHP-8.2-777BB4?style=for-the-badge&logo=php&logoColor=white
https://img.shields.io/badge/Apache-Web_Server-D22128?style=for-the-badge&logo=apache&logoColor=white
https://img.shields.io/badge/Vulnerability-SQL_Injection-FF0000?style=for-the-badge&logo=owasp&logoColor=white

🗺️ Peta Besar
text
┌─────────────────────────────────────────────────────────────┐
│  🖥️  BROWSER                                                │
│     http://localhost:8080                                   │
└─────────────────────────────────────────────────────────────┘
                          │ HTTP
                          ▼
┌─────────────────────────────────────────────────────────────┐
│  🐳 CONTAINER "web" (Apache + PHP)                          │
│     ┌─────────────────────────────────────────────────┐     │
│     │  Apache (port 80)                               │     │
│     │    ├─ file statis → kirim langsung              │     │
│     │    └─ file .php   → panggil PHP                 │     │
│     │  PHP (mod_php)                                  │     │
│     │    └─ new mysqli("db", "labuser", "labpass")    │     │
│     └─────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                          │ TCP 3306
                          ▼
┌─────────────────────────────────────────────────────────────┐
│  🐳 CONTAINER "db" (MySQL)                                  │
│     ┌─────────────────────────────────────────────────┐     │
│     │  Database: labdb                                │     │
│     │    ├─ tabel users    (admin, alice, bob)        │     │
│     │    └─ tabel products (Laptop, Mouse, ...)       │     │
│     └─────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
📁 Struktur Proyek
text
sqli-lab/
├── 🐳 docker-compose.yml   ← resep infrastruktur (2 container)
├── 📦 Dockerfile           ← resep image web (Apache+PHP)
├── 🗄️  init.sql             ← seed database (tabel + data)
└── 📂 app/
    ├── 🏠 index.php        ← halaman depan (link ke login/search)
    ├── 🔐 login.php        ← form login  ⚠️ RENTAN SQLi
    └── 🔍 search.php       ← form search ⚠️ RENTAN SQLi + error leak
🚀 Quick Start
bash
# 1. Buat folder & file
mkdir -p sqli-lab/app && cd sqli-lab

# 2. Isi file (lihat bagian di bawah)

# 3. Jalankan
docker compose up --build -d

# 4. Buka browser
http://localhost:8080

# 5. Reset total (hapus volume + data)
docker compose down -v
🧩 1. docker-compose.yml — Resep Infrastruktur
Fungsi: mendefinisikan 2 container: db (MySQL) dan web (Apache+PHP).
Nama service = hostname di network Docker.

yaml
services:
  db:
    image: mysql:8.0                    # image siap pakai dari Docker Hub
    environment:
      MYSQL_ROOT_PASSWORD: rootpass     # password root (wajib)
      MYSQL_DATABASE: labdb             # database otomatis dibuat
      MYSQL_USER: labuser               # user biasa (bukan root)
      MYSQL_PASSWORD: labpass           # password labuser
    volumes:
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql  # auto-run SQL
    ports:
      - "3306:3306"                     # ⚠️ DB terekspos ke host

  web:
    build: .                            # bangun dari Dockerfile
    ports:
      - "8080:80"                       # browser → localhost:8080
    depends_on:
      - db                              # start db dulu
    environment:
      DB_HOST: db                       # hostname MySQL = nama service
      DB_USER: labuser                  # harus sama dengan MYSQL_USER
      DB_PASS: labpass                  # harus sama dengan MYSQL_PASSWORD
      DB_NAME: labdb                    # harus sama dengan MYSQL_DATABASE
🔑 Konsep Kunci
Konsep	Arti	Analogi
Service	nama container di network	nama orang di kantor
Image	cetakan container	resep kue
Container	instance image yang jalan	kue jadi
Volume	folder bersama host↔container	lemari sewaan di lobi
Ports	pintu host→container	nomor telepon publik
Environment	variabel untuk container	catatan tempel di dinding
⚠️ Celah di File Ini
Baris	Celah	Kenapa
ports: "3306:3306"	DB terekspos ke semua interface	Bind 0.0.0.0 → bisa diakses dari LAN
MYSQL_PASSWORD: labpass	Password lemah, hardcoded	Bisa dibaca dari file / docker inspect
DB_PASS: labpass	Kredensial di environment	Bisa dibaca via docker compose exec web env
image: mysql:8.0	Versi tidak di-pin ke patch	Potensi CVE
🧩 2. Dockerfile — Resep Image Web
Fungsi: membangun image untuk service web.
Setiap instruksi = satu layer yang di-cache.

dockerfile
FROM php:8.2-apache
# ↑ image dasar: PHP 8.2 + Apache (mod_php)
#   Apache listen port 80, DocumentRoot /var/www/html/
#   Tidak perlu Nginx — Apache sudah web server

RUN docker-php-ext-install mysqli
# ↑ install ekstensi mysqli (untuk konek MySQL)
#   dijalankan saat BUILD, hasilnya dibekukan ke image
#   tanpa ini: new mysqli() → "Class mysqli not found"

COPY app/ /var/www/html/
# ↑ copy isi app/ ke DocumentRoot Apache
#   HANYA app/ — docker-compose.yml, Dockerfile, init.sql TIDAK ikut
#   ini praktik benar (mencegah information disclosure)
🔑 Konsep Kunci
Instruksi	Kapan jalan	Fungsi
FROM	build	image dasar (wajib baris pertama)
RUN	build	jalankan perintah, hasil dibekukan
COPY	build	salin file host → image
⚠️ Celah di File Ini
Baris	Celah	Kenapa
FROM php:8.2-apache	Versi minor tidak di-pin ke patch	Potensi CVE PHP
COPY app/ /var/www/html/	✅ Tidak ada celah	Hanya app/ yang masuk — praktik benar
🚨 Red flag di produksi: COPY . /var/www/html/ → .env, .git, Dockerfile ikut masuk web root → bisa diakses via HTTP.

🧩 3. init.sql — Seed Database
Fungsi: buat tabel + isi data awal.
Dijalankan OTOMATIS saat MySQL pertama kali inisialisasi (volume kosong).

sql
USE labdb;
-- ↑ pilih database (dibuat oleh MYSQL_DATABASE)

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,   -- identifier unik, auto-increment
  username VARCHAR(50) NOT NULL,       -- string max 50, wajib
  password VARCHAR(100) NOT NULL,      -- string max 100, ⚠️ PLAINTEXT
  role VARCHAR(20) DEFAULT 'user'      -- default 'user', ⚠️ tanpa constraint
);

CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,          -- kolom yang di-search
  description TEXT,                    -- string panjang (cocok UNION SQLi)
  price DECIMAL(10,2)                  -- numerik (cocok UNION SQLi)
);

INSERT INTO users (username, password, role) VALUES
('admin', 'admin123', 'admin'),        -- ⚠️ target utama, baris PERTAMA
('alice', 'alicepass', 'user'),
('bob',   'bobpass',   'user');

INSERT INTO products (name, description, price) VALUES
('Laptop',   'A powerful laptop',     999.99),
('Mouse',    'Wireless mouse',         19.99),
('Keyboard', 'Mechanical keyboard',    79.99),
('Monitor',  '27 inch 4K monitor',    299.99);
🔑 Konsep Kunci
Tipe	Arti	Catatan
INT AUTO_INCREMENT	bilangan bulat, otomatis naik	1, 2, 3, ...
VARCHAR(n)	string max n karakter	fleksibel, tidak boros
TEXT	string panjang (65k)	cocok untuk UNION SQLi
DECIMAL(10,2)	angka desimal presisi	10 digit total, 2 di belakang koma
PRIMARY KEY	unik + tidak NULL + index	identifier baris
NOT NULL	wajib diisi	cegah nilai kosong
DEFAULT 'user'	nilai default jika tidak disebut	cegah NULL
⚠️ Celah di File Ini
Baris	Celah	Kenapa
password plaintext	Password tidak di-hash	DB bocor → semua password terbaca
username tanpa UNIQUE	Duplikat username mungkin	Bug logika, login ambigu
role tanpa constraint	Role bisa diisi apa saja	Privilege escalation
admin baris pertama	Auth bypass dapat admin	' OR '1'='1' -- - ambil baris pertama
Seed password lemah	admin123, dll	Bisa ditebak
🔄 Alur Data: Register User Baru
text
┌─────────────────────────────────────────────────────────────┐
│ 1. BROWSER                                                  │
│    Form: username=charlie, password=charliepass             │
│    POST /register.php                                       │
│    Body: username=charlie&password=charliepass              │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ 2. APACHE (container web, port 80)                          │
│    Terima POST → temukan register.php → panggil PHP         │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ 3. PHP                                                      │
│    new mysqli("db", "labuser", "labpass", "labdb")          │
│    → buka koneksi, password labpass "ditanya"               │
│    → MySQL cek mysql.user: labuser/labpass cocok?           │
│                                                             │
│    $username = $_POST['username']  → "charlie"              │
│    $password = $_POST['password']  → "charliepass"          │
│    $sql = "INSERT INTO users ... VALUES ('$username', ...)" │
│    → ⚠️ query rentan, input langsung digabung               │
│    $conn->query($sql)                                       │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ 4. MYSQL (container db, port 3306)                          │
│    Terima query INSERT                                      │
│    Eksekusi: insert charlie/charliepass/role=user           │
│    ⚠️ password disimpan PLAINTEXT                           │
│    Kembalikan "1 row affected"                              │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│ 5. PHP → HTML → BROWSER                                     │
│    echo "User charlie registered!"                          │
└─────────────────────────────────────────────────────────────┘
🔐 Password: Siapa yang "Ditanya"?
Password	Ditanya kapan	Oleh siapa	Ke mana
labpass	Saat PHP buka koneksi	PHP → MySQL	TCP ke db:3306
charliepass	❌ Tidak "ditanya" — ini data	—	Browser → PHP → MySQL → tabel users
rootpass	Tidak dipakai di alur ini	—	—
💡 Bedakan: labpass = kredensial koneksi. charliepass = data aplikasi.

🎯 Peta Celah Lengkap
#	File	Baris	Celah	Tipe
1	login.php	"SELECT ... '$username' ... '$password'"	Input langsung ke SQL	🔴 SQLi (auth bypass, UNION)
2	search.php	"SELECT ... LIKE '%$q%'"	Input langsung ke SQL	🔴 SQLi (UNION-based)
3	search.php	echo "Query error: " . $conn->error	Error SQL ditampilkan	🟠 Information disclosure
4	init.sql	password VARCHAR(100) + plaintext	Password tidak di-hash	🔴 Insecure storage
5	docker-compose.yml	ports: "3306:3306"	DB terekspos ke host	🟠 Network exposure
6	docker-compose.yml	environment: DB_PASS: labpass	Kredensial di env	🟠 Secret in env
7	init.sql	username tanpa UNIQUE	Duplikat username	🟡 Logic bug
8	init.sql	role tanpa constraint	Role bisa diisi apa saja	🟠 Privilege escalation
9	Dockerfile	FROM php:8.2-apache	Versi tidak di-pin ke patch	🟡 Potential CVE
Legenda: 🔴 Kritis · 🟠 Tinggi · 🟡 Sedang

🧠 Mental Model: Aliran Data
text
INPUT (tidak tepercaya)
  │
  │  $_GET['q']  /  $_POST['username']
  ▼
VALIDASI?  ← ❌ TIDAK ADA di lab ini
  │
  ▼
QUERY BUILDING
  │
  │  $sql = "SELECT ... '$input' ..."  ← ⚠️ CONCATENATION
  ▼
EKSEKUSI
  │
  │  $conn->query($sql)
  ▼
DATABASE
  │
  ▼
OUTPUT
  │
  │  echo htmlspecialchars(...)  ← ✅ anti-XSS
  │  echo $conn->error           ← ⚠️ info disclosure
  ▼
BROWSER
🎯 Inti SQLi: input user menjadi bagian dari perintah SQL, bukan sekadar nilai.
Prepared statement mencegah ini karena query dan data dikirim terpisah ke MySQL.

🛠️ Perintah Penting
bash
# 🚀 Jalankan lab
docker compose up --build -d

# 🛑 Hentikan (data tetap ada)
docker compose down

# 💣 Reset total (hapus volume + data)
docker compose down -v

# 📋 Cek container
docker compose ps

# 🗄️ Cek isi database
docker compose exec db mysql -u labuser -plabpass labdb -e "SELECT * FROM users;"

# 🔍 Cek struktur tabel
docker compose exec db mysql -u labuser -plabpass labdb -e "DESCRIBE users;"

# 📂 Cek isi web root (harusnya hanya file app/)
docker compose exec web ls -la /var/www/html/

# 🔌 Cek ekstensi mysqli
docker compose exec web php -m | grep mysqli

# 🔐 Cek environment container (lihat kredensial)
docker compose exec web env
🎓 Yang Sudah Dipelajari
✅ Docker Compose: service, image, container, volume, ports, environment

✅ Dockerfile: FROM, RUN, COPY, build time vs runtime

✅ MySQL: CREATE TABLE, INSERT, tipe data, constraint, AUTO_INCREMENT

✅ Alur data: browser → Apache → PHP → MySQL → response

✅ Password: kredensial koneksi vs data aplikasi

✅ Peta celah: SQLi, plaintext password, network exposure, info disclosure

✅ Mental model: input tidak tepercaya → query building → eksekusi

🔜 Selanjutnya
□ Bedah app/index.php — halaman depan
□ Bedah app/login.php — form login ⚠️ SQLi
□ Bedah app/search.php — form search ⚠️ SQLi
□ Serangan manual: auth bypass (admin' -- -)
□ Serangan manual: UNION-based (' UNION SELECT ...)
□ Otomatisasi dengan sqlmap
□ Perbaiki dengan prepared statement
□ Serang ulang → verifikasi fixed
🧪 SQLi Lab — "Pahami alur data, maka celah akan terlihat."

Dibuat untuk pentester yang mau naik level dari script kiddie ke analis.
