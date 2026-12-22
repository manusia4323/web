# ============================================================
# Dockerfile
# Resep membangun image untuk service "web".
# Dibaca oleh Docker saat "docker compose up --build".
# Setiap instruksi menghasilkan satu layer yang di-cache.
# ============================================================

# FROM: image dasar. Wajib baris pertama (kecuali komentar).
# php:8.2-apache = image resmi PHP 8.2 + Apache.
# Isinya sudah termasuk:
#   - Apache listen di port 80
#   - DocumentRoot: /var/www/html/
#   - PHP 8.2 sebagai modul Apache (mod_php)
#   - Konfigurasi Apache untuk mengeksekusi file .php
# Tidak perlu Nginx — Apache sudah menjadi web server.
FROM php:8.2-apache

# RUN: jalankan perintah saat BUILD TIME (bukan saat container start).
# Hasilnya dibekukan ke dalam image.
# docker-php-ext-install = helper script dari image resmi PHP.
# mysqli = ekstensi PHP untuk konek ke MySQL.
# Tanpa ini: new mysqli(...) error "Class mysqli not found".
RUN docker-php-ext-install mysqli

# COPY: salin file dari build context (host) ke dalam image.
# Format: COPY <sumber di host> <tujuan di container>
# app/ = direktori app/ di host (berisi index.php, login.php, search.php).
# /var/www/html/ = DocumentRoot Apache di container.
# Hanya isi app/ yang masuk — docker-compose.yml, Dockerfile, init.sql
# TIDAK ikut. Ini praktik yang benar (mencegah information disclosure).
COPY app/ /var/www/html/