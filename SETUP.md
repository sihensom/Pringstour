# 📱 PringsTour - Setup Guide (Lengkap)

Panduan lengkap untuk setup dan development aplikasi PringsTour dari awal sampai bisa dijalankan di HP Android fisik.

---

## 📋 Prerequisites (Yang Harus Diinstall Dulu)

| Software | Versi | Download |
|----------|-------|----------|
| Flutter SDK | 3.6.0+ | https://flutter.dev/docs/get-started/install |
| Node.js | 18.0+ | https://nodejs.org/ |
| MySQL | 8.0+ | Via XAMPP https://www.apachefriends.org/ atau Laragon https://laragon.org/ |
| Android Studio | Latest | https://developer.android.com/studio |
| VS Code | Latest | https://code.visualstudio.com/ |
| Ngrok | Latest | https://ngrok.com/ |
| Git | Latest | https://git-scm.com/ (optional) |

---

## 🗄️ STEP 1: Database Setup

### 1.1 Start MySQL
1. Buka **XAMPP Control Panel** (atau Laragon)
2. Klik **Start** pada module **Apache** dan **MySQL**
3. Pastikan status MySQL **running** (warna hijau)

### 1.2 Buat Database

**Cara 1 - Via phpMyAdmin (Mudah):**
1. Buka browser → ketik `http://localhost/phpmyadmin`
2. Klik tab **"Databases"** di atas
3. Ketik nama database: `pringstour_db`
4. Klik **"Create"**

**Cara 2 - Via Terminal:**
```bash
mysql -u root -p
```
```sql
CREATE DATABASE pringstour_db;
```

### 1.3 Import Tabel (Migration)

**Via phpMyAdmin:**
1. Pilih database `pringstour_db` di sidebar kiri
2. Klik tab **"Import"**
3. Klik **"Choose File"** → pilih file `database/migration.sql`
4. Scroll ke bawah, klik **"Go"**
5. Tunggu sampai muncul pesan "Import has been successfully finished"

**Via Terminal:**
```bash
mysql -u root -p pringstour_db < database/migration.sql
```

### 1.4 Verifikasi Database
1. Di phpMyAdmin, klik database `pringstour_db`
2. Pastikan ada tabel-tabel berikut:
   - `users`
   - `flights`
   - `bookings`
   - `passengers`
   - `payments`
   - `seats`
   - `transactions`
   - `notifications`

---

## 🖥️ STEP 2: Backend API Setup

### 2.1 Konfigurasi Environment

Edit file `backend/.env` sesuai konfigurasi MySQL Anda:

```env
# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=          # Kosong jika XAMPP default, atau password MySQL Anda
DB_NAME=pringstour_db
DB_PORT=3306

# Server Configuration  
PORT=3000
```

> **⚠️ PENTING:** Jika menggunakan Laragon, password default biasanya kosong. Jika menggunakan XAMPP, password default juga kosong kecuali Anda sudah mengubahnya.

### 2.2 Install Dependencies Backend

Buka terminal/CMD, jalankan:
```bash
cd backend
npm install
```

Tunggu sampai selesai (muncul "added X packages").

### 2.3 Jalankan Backend Server

```bash
npm run dev
```

Jika berhasil, server aktif di:
- Health check: http://localhost:3000/api/health
- Dokumentasi endpoint: http://localhost:3000/api
- Monitoring dashboard: http://localhost:3000/api/monitor/dashboard
- Monitoring metrics: http://localhost:3000/api/monitor/metrics

### 2.4 Test API

Buka browser, ketik: `http://localhost:3000/api`

Jika muncul daftar API endpoints, berarti backend sudah berjalan! ✅

> **💡 Tips:** Jangan tutup terminal ini! Backend harus tetap running selama Anda menggunakan aplikasi.

---

## 📱 STEP 3: Flutter App Setup

### 3.1 Install Dependencies Flutter

Buka terminal **BARU** (jangan tutup terminal backend), jalankan:
```bash
cd Pringstour
flutter pub get
```

### 3.2 Cek Devices yang Tersedia

```bash
flutter devices
```

Anda akan melihat device yang tersedia (emulator atau HP fisik).

### 3.3 Jalankan di Emulator

```bash
flutter run
```

### 3.4 Jalankan di HP Android Fisik

```bash
flutter run -d <device_id>
```

> **📌 Catatan:** Untuk testing di HP fisik, lanjut ke **STEP 4** untuk setup jaringan!

---

## 🌐 STEP 4: Setup Jaringan untuk HP Fisik (PENTING!)

Saat testing di HP Android fisik, HP tidak bisa akses `localhost` komputer Anda. Ada **2 cara** untuk mengatasi ini:

### 🔴 Metode A: Menggunakan IP Address Lokal (WiFi Sama)

Metode ini paling sederhana tapi **HP dan komputer harus terhubung ke WiFi yang sama**.

#### A.1 Cek IP Address Komputer

**Buka CMD/PowerShell di Windows:**
```bash
ipconfig
```

**Hasilnya akan seperti ini:**
```
Windows IP Configuration

Ethernet adapter Ethernet:
   Media State . . . . . . . . . . . : Media disconnected

Wireless LAN adapter Wi-Fi:
   Connection-specific DNS Suffix  . :
   Link-local IPv6 Address . . . . . : fe80::xxxx:xxxx:xxxx:xxxx
   IPv4 Address. . . . . . . . . . . : 192.168.1.100     ← 🔥 INI IP ANDA!
   Subnet Mask . . . . . . . . . . . : 255.255.255.0
   Default Gateway . . . . . . . . . : 192.168.1.1
```

> **🎯 Yang dicari:** Angka di sebelah `IPv4 Address` pada bagian **Wireless LAN adapter Wi-Fi** (contoh: `192.168.1.100`)

#### A.2 Update IP di Flutter App

Edit file `lib/services/api_service.dart`:

```dart
class ApiService {
  // ⚠️ GANTI DENGAN IP ANDA DARI ipconfig!
  static const String IP_ADDRESS = '192.168.1.100';
  static const int PORT = 3000;
  static const Duration timeout = Duration(seconds: 30);

  static String get baseUrl {
    return 'http://$IP_ADDRESS:$PORT/api';
  }
  // ...
}
```

#### A.3 Matikan Firewall (Jika Perlu)

Jika HP tetap tidak bisa konek, buka **Windows Defender Firewall**:
1. Buka **Settings** → **Privacy & security** → **Windows Security** → **Firewall & network protection**
2. Klik pada jaringan yang aktif (Private/Public)
3. **Matikan** firewall sementara, **ATAU**
4. Tambahkan rule untuk allow port 3000:
   - Klik **Advanced settings**
   - Pilih **Inbound Rules** → **New Rule**
   - Pilih **Port** → Next
   - Pilih **TCP**, ketik: `3000` → Next
   - Pilih **Allow the connection** → Next → Next
   - Beri nama: `PringsTour Backend` → Finish

#### A.4 Checklist Koneksi IP Lokal
- [ ] HP dan komputer terhubung ke **WiFi yang sama**
- [ ] IP Address di `api_service.dart` sudah sesuai hasil `ipconfig`
- [ ] Backend running (`npm run dev`)
- [ ] Firewall tidak memblokir port 3000

---

### 🟢 Metode B: Menggunakan Ngrok (RECOMMENDED!)

Ngrok membuat tunnel dari internet ke localhost Anda. **HP tidak perlu WiFi yang sama dengan komputer**, bahkan bisa pakai data seluler!

#### B.1 Install Ngrok

1. Buka https://ngrok.com/
2. **Buat akun** (gratis) → Login
3. Download ngrok untuk Windows
4. Extract file zip yang didownload
5. Copy file `ngrok.exe` ke folder yang mudah diakses (contoh: `C:\ngrok\`)

#### B.2 Setup Auth Token Ngrok

1. Login ke https://dashboard.ngrok.com/
2. Di sidebar kiri, klik **"Your Authtoken"**
3. Copy authtoken yang tersedia
4. Buka CMD/PowerShell, jalankan:

```bash
ngrok config add-authtoken PASTE_TOKEN_DISINI
```

Contoh:
```bash
ngrok config add-authtoken 2abc123def456ghi789jkl_xxxxxxxxxxxxxxxxxxxxxxxxxx
```

Anda akan melihat: `Authtoken saved to configuration file`

#### B.3 Jalankan Ngrok

**Pastikan backend sudah running dulu** (`npm run dev` di terminal lain), lalu:

```bash
ngrok http 3000
```

**Hasilnya akan seperti ini:**
```
ngrok                                                     (Ctrl+C to quit)

Session Status                online
Account                       your-email@gmail.com (Plan: Free)
Version                       3.x.x
Region                        Asia Pacific (ap)
Latency                       -
Web Interface                 http://127.0.0.1:4040
Forwarding                    https://abcd-123-456-789-10.ngrok-free.app → http://localhost:3000

Connections                   ttl     opn     rt1     rt5     p50     p90
                              0       0       0.00    0.00    0.00    0.00
```

> **🎯 Yang dicari:** URL di sebelah `Forwarding` → contoh: `https://abcd-123-456-789-10.ngrok-free.app`

> **⚠️ PENTING:** URL ngrok **berubah setiap kali** Anda restart ngrok! Jadi catat URL baru setiap kali.

#### B.4 Test Ngrok di Browser

Buka browser, ketik URL ngrok + `/api`:
```
https://abcd-123-456-789-10.ngrok-free.app/api
```

Jika muncul halaman ngrok warning, klik **"Visit Site"**. Setelah itu akan muncul daftar API endpoints.

#### B.5 Update URL di Flutter App

Edit file `lib/services/api_service.dart`:

```dart
class ApiService {
  // ============================================================
  // ⚠️ KONFIGURASI API - NGROK MODE
  // ============================================================
  // Ganti URL ini setiap kali ngrok di-restart!
  // Copy URL dari terminal ngrok (tanpa https://)
  // ============================================================
  static const String ngrokUrl = 'abcd-123-456-789-10.ngrok-free.app';
  static const Duration timeout = Duration(seconds: 30);

  static String get baseUrl {
    return 'https://$ngrokUrl/api';
  }
  // ...
}
```

> **📌 Catatan:** Copy URL ngrok **tanpa** `https://` di depannya!

#### B.6 Hot Restart Flutter

Setelah mengubah URL di `api_service.dart`:
- Tekan `R` (huruf besar) di terminal Flutter untuk hot restart
- Atau stop dan run ulang: `flutter run`

#### B.7 Checklist Koneksi Ngrok
- [ ] Backend running (`npm run dev`)
- [ ] Ngrok running (`ngrok http 3000`)
- [ ] URL ngrok sudah dicopy ke `api_service.dart`
- [ ] Sudah di hot restart (`R`) atau run ulang

---

## 🔄 STEP 5: Saat Ganti Jaringan / Restart

### Jika Pakai IP Lokal (Metode A):

Setiap kali pindah WiFi, IP address berubah:

1. **Cek IP baru:**
   ```bash
   ipconfig
   ```
2. **Update IP di `lib/services/api_service.dart`**
3. **Hot restart** (tekan `R`)

### Jika Pakai Ngrok (Metode B):

Setiap kali restart ngrok, URL berubah:

1. **Jalankan ngrok ulang:**
   ```bash
   ngrok http 3000
   ```
2. **Copy URL baru** dari terminal ngrok
3. **Update URL di `lib/services/api_service.dart`**
4. **Hot restart** (tekan `R`)

---

## 🔄 STEP 6: Quick Start (Setelah Setup Awal Selesai)

Setiap kali mau development, jalankan dalam urutan ini:

### Terminal 1 - Start MySQL:
```
Buka XAMPP → Start MySQL
```

### Terminal 2 - Start Backend:
```bash
cd backend
npm run dev
```

### Terminal 3 - Start Ngrok (jika testing di HP):
```bash
ngrok http 3000
```
> Copy URL dari output ngrok ke `api_service.dart`

### Terminal 4 - Start Flutter:
```bash
flutter run
```

---

## 🔌 STEP 7: API Endpoints Reference

Base URL: `https://[NGROK_URL]/api` atau `http://[IP_ADDRESS]:3000/api`

## 📊 STEP 7.1: Monitoring API

Gunakan endpoint berikut untuk memantau performa dan error:

- Dashboard console: `GET /api/monitor/dashboard`
- Metrics JSON: `GET /api/monitor/metrics`

### Users
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/users` | Get all users |
| GET | `/users/:id` | Get user by ID |
| POST | `/users/register` | Register new user |
| POST | `/users/login` | Login user |
| PUT | `/users/:id` | Update user |
| DELETE | `/users/:id` | Delete user |

### Flights
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/flights` | Get all flights (with filters) |
| GET | `/flights/:id` | Get flight by ID |
| GET | `/flights/routes` | Get unique routes |
| POST | `/flights` | Create new flight |
| POST | `/flights/bulk` | Create multiple flights |
| PUT | `/flights/:id` | Update flight |
| DELETE | `/flights/:id` | Delete flight |

**Filter:** `?origin=Jakarta&destination=Bali&date=2024-01-15&min_price=500000&max_price=2000000&sort=price_asc`

### Bookings
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/bookings` | Get all bookings |
| GET | `/bookings/:id` | Get booking by ID |
| GET | `/bookings/user/:userId` | Get bookings by user |
| POST | `/bookings` | Create new booking |
| PUT | `/bookings/:id` | Update booking |
| PUT | `/bookings/:id/status` | Update booking status |
| DELETE | `/bookings/:id` | Delete booking |

### Passengers
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/passengers` | Get all passengers |
| GET | `/passengers/:id` | Get passenger by ID |
| GET | `/passengers/booking/:bookingId` | Get by booking |
| POST | `/passengers` | Create new passenger |
| POST | `/passengers/bulk` | Create multiple |
| PUT | `/passengers/:id` | Update passenger |
| DELETE | `/passengers/:id` | Delete passenger |

### Payments
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/payments` | Get all payments |
| GET | `/payments/:id` | Get payment by ID |
| GET | `/payments/booking/:bookingId` | Get by booking |
| POST | `/payments` | Create new payment |
| PUT | `/payments/:id` | Update payment |
| PUT | `/payments/:id/status` | Update status |
| DELETE | `/payments/:id` | Delete payment |

**Payment Methods:** `Bank Transfer`, `Debit Card`, `Credit Card`, `E-Wallet`
**Payment Status:** `Pending`, `Paid`, `Failed`, `Refunded`

### Seats
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/seats/flight/:flightId` | Get seats by flight |
| PUT | `/seats/:id` | Update seat status |

### Transactions
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/transactions/user/:userId` | Get user transactions |
| GET | `/transactions/:id` | Get transaction detail |
| POST | `/transactions` | Create transaction |

### Notifications
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/notifications/user/:userId` | Get user notifications |
| PUT | `/notifications/:id/read` | Mark as read |
| PUT | `/notifications/user/:userId/read-all` | Mark all as read |
| DELETE | `/notifications/:id` | Delete notification |

---

## 🐛 STEP 8: Troubleshooting

### ❌ "Tidak dapat terhubung ke server"
1. Pastikan backend running: `npm run dev`
2. Jika pakai ngrok: pastikan ngrok juga running dan URL sudah di-update
3. Jika pakai IP lokal: pastikan HP dan komputer di WiFi yang sama
4. Cek firewall tidak memblokir port 3000
5. Coba akses URL di browser HP dulu untuk test

### ❌ "Database connection failed"
1. Pastikan MySQL sudah Start di XAMPP/Laragon
2. Cek kredensial di `backend/.env` (user, password, nama database)
3. Pastikan database `pringstour_db` sudah dibuat
4. Pastikan migration sudah di-import

### ❌ Flutter build error
```bash
flutter clean
flutter pub get
flutter run
```

### ❌ Gradle version error
Update file `android/settings.gradle`:
```gradle
id "com.android.application" version "8.7.3" apply false
id "org.jetbrains.kotlin.android" version "2.1.0" apply false
```

Update file `android/gradle/wrapper/gradle-wrapper.properties`:
```
distributionUrl=https\://services.gradle.org/distributions/gradle-8.9-all.zip
```

### ❌ Ngrok "ERR_NGROK_6024" / "tunnel not found"
- Ngrok URL sudah expired → Restart ngrok dan copy URL baru

### ❌ Ngrok warning page muncul terus
- Ini normal untuk akun gratis ngrok
- Klik **"Visit Site"** untuk melanjutkan
- Di HP, warning page juga muncul saat pertama kali → klik Visit Site

### ❌ HP tidak bisa install APK / USB Debugging
1. Di HP, buka **Settings** → **About Phone**
2. Ketuk **Build Number** 7 kali → "Developer mode enabled"
3. Kembali ke **Settings** → **Developer Options**
4. Aktifkan **USB Debugging**
5. Colokkan USB → Accept permission di HP

---

## 📊 Struktur Project

```
Pringstour/
├── backend/                    # Node.js API Server
│   ├── routes/                 # API route handlers
│   │   ├── users.js
│   │   ├── flights.js
│   │   ├── bookings.js
│   │   ├── passengers.js
│   │   ├── payments.js
│   │   ├── seats.js
│   │   ├── transactions.js
│   │   └── notifications.js
│   ├── server.js               # Entry point
│   ├── .env                    # Environment variables
│   └── package.json
├── database/
│   └── migration.sql           # Database schema
├── lib/                        # Flutter App
│   ├── main.dart               # App entry point
│   ├── services/               # API communication
│   │   ├── api_service.dart    # ⚠️ Config IP/ngrok disini!
│   │   ├── user_service.dart
│   │   ├── seat_service.dart
│   │   └── transaction_service.dart
│   └── screen/                 # UI Screens
│       ├── onboarding/
│       ├── login/
│       ├── register/
│       ├── dashboard/
│       ├── seat/
│       ├── payment/
│       ├── transaction/
│       └── notification/
├── assets/
│   └── image/
│       └── logo.jpeg
├── pubspec.yaml
└── SETUP.md                    # ← Anda disini!
```

---

## 📞 Support

Jika mengalami masalah, cek troubleshooting di atas atau hubungi developer.

**Happy Coding! ✈️**
