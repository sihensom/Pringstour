# Pringstour

Aplikasi pemesanan tiket pesawat dengan Flutter (mobile) dan Node.js (backend API) menggunakan MySQL.

## Struktur Proyek

- backend: REST API (Express + MySQL)
- lib: aplikasi Flutter
- database: skema dan seeder SQL
- assets: font dan gambar

## Quick Start

1) Siapkan database MySQL dan import schema
2) Jalankan backend API
3) Jalankan aplikasi Flutter

Panduan lengkap ada di SETUP.md

## Backend API

- Jalankan: npm run dev (di folder backend)
- Health check: http://localhost:3000/api/health
- Dokumentasi endpoint: http://localhost:3000/api

## Monitoring API

- Dashboard console: http://localhost:3000/api/monitor/dashboard
- Metrics JSON: http://localhost:3000/api/monitor/metrics

## Flutter App

- Jalankan: flutter pub get
- Run: flutter run

## Catatan

Jika testing di HP fisik, gunakan IP lokal atau ngrok sesuai SETUP.md
