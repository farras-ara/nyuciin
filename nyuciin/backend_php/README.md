# Backend Nyuciin - Setup Guide

Backend PHP untuk aplikasi Nyuciin Laundry Management System.

## Setup Instructions

### 1. Copy Files to XAMPP

```bash
# Copy semua file dari c:\nyuciin\backend_php ke C:\xampp\htdocs\backend\public

# Struktur akhir harus seperti ini:
C:\xampp\htdocs\backend\
├── config.php
├── db_laundry_setup.sql
├── README.md
├── public\
│   └── index.php
└── controllers\
    ├── AuthController.php
    ├── LaundryController.php
    ├── LayananController.php
    └── PesananController.php
```

### 2. Setup Database di phpMyAdmin

1. Buka phpMyAdmin: `http://localhost/phpmyadmin`
2. Klik "SQL" di tab atas
3. Copy & paste isi file `db_laundry_setup.sql`
4. Klik "Go" atau "Execute"
5. Database `db_laundry` sudah siap dengan semua tabel dan data sample

### 3. Verify Backend is Running

Test endpoints:

```bash
# Login (POST)
curl -X POST http://localhost/backend/public/index.php?route=login \
  -H "Content-Type: application/json" \
  -d '{"email":"customer@example.com","password":"password123"}'

# Get Laundry List (GET)
curl http://localhost/backend/public/index.php?route=laundry

# Get Layanan by Laundry (GET)
curl "http://localhost/backend/public/index.php?route=layanan&laundry_id=1"
```

## API Endpoints

### 1. Login
- **URL:** `POST /backend/public/index.php?route=login`
- **Body:** `{"email":"...", "password":"..."}`
- **Response:** `{status: true, data: {user: {...}, token: "..."}}`

### 2. Get Laundry List
- **URL:** `GET /backend/public/index.php?route=laundry`
- **Response:** `{status: true, data: [{id, nama_laundry, alamat, ...}]}`

### 3. Get Layanan by Laundry
- **URL:** `GET /backend/public/index.php?route=layanan?laundry_id=1`
- **Response:** `{status: true, data: [{id, nama_layanan, harga}]}`

### 4. Create Order
- **URL:** `POST /backend/public/index.php?route=pesanan`
- **Body:** `{user_id, laundry_id, layanan_id, jumlah, payment_method}`
- **Response:** `{status: true, data: {id: ..., ...}}`

### 5. Get Order Status
- **URL:** `GET /backend/public/index.php?route=status?user_id=1`
- **Response:** `{status: true, data: [{id, user_id, status, is_paid, ...}]}`

### 6. Pay Order
- **URL:** `POST /backend/public/index.php?route=bayar`
- **Body:** `{order_id, method}`
- **Response:** `{status: true, data: {order_id, status, is_paid}}`

## Database Tables

### users
- id, email, password, name, role, nomor_telp, alamat

### laundries
- id, nama_laundry, alamat, nomor_telp, jam_buka, jam_tutup

### layanan
- id, laundry_id, nama_layanan, harga, deskripsi

### pesanan
- id, user_id, laundry_id, layanan_id, jumlah, total_harga, status, is_paid, payment_method

### pembayaran
- id, pesanan_id, jumlah, metode, status, tanggal_pembayaran

## Sample Test Data

**User Login:**
- Email: `customer@example.com`, Password: `password123`
- Email: `admin@example.com`, Password: `admin123`

**Laundries:**
- Laundry Kuwok
- Laundry Express
- Laundry Premium

**Services:**
- Cuci Biasa (5000-7000)
- Cuci Baju (2000)
- Cuci Karpet (15000-25000)
- Cuci Kering (10000)
- Cuci Express (12000)

## Troubleshooting

### Error: "Database connection failed"
- Pastikan XAMPP MySQL sudah running
- Check username/password di `config.php`
- Pastikan database `db_laundry` sudah dibuat

### Error: "Method not allowed"
- Pastikan menggunakan HTTP method yang benar (GET/POST)

### Error: "Route not found"
- Pastikan URL parameter `route` benar
- Cek typo di nama route

## Flutter API Configuration

Flutter app sudah dikonfigurasi untuk connect ke:
```
http://localhost/backend/public/index.php?route=
```

Jika perlu ubah, edit `lib/config/api.dart`:
```dart
static const String baseUrl = "http://YOUR_IP/backend/public/index.php?route=";
```
