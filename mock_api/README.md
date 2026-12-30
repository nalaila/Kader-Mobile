# Kader Plus - Mock REST API Server

Server REST API lokal untuk mendukung pengembangan dan demonstrasi aplikasi **Kader Plus Mobile**, mencakup sistem operasional Posyandu serta interoperabilitas **SATU SEHAT Kemenkes RI**.

---

## 🚀 Cara Menjalankan Server

Pastikan Node.js sudah terpasang di komputer (versi 16 ke atas). Server ini **Zero-Dependency** (hanya menggunakan pustaka bawaan Node.js, tidak memerlukan `npm install` panjang).

```bash
# Jalankan dari folder root project:
node mock_api/server.js

# Atau masuk ke folder mock_api:
cd mock_api
node server.js
```

Server akan aktif di:
* **Host Lokal:** `http://localhost:3000`
* **Android Emulator:** `http://10.0.2.2:3000`
* **Health Check:** `http://localhost:3000/api/health`

---

## 📡 Daftar Endpoint REST API

| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Status kesehatan server & daftar endpoint aktif |
| `POST` | `/api/auth/login` | Login kader via 16-digit NIK dan password |
| `GET` | `/api/pasien` | Mengambil data pasien (bisa query `?kategori=Balita` atau `?search=arka`) |
| `POST` | `/api/pasien` | Menambahkan pasien baru ke database posyandu |
| `POST` | `/api/pemeriksaan` | Mencatat hasil penimbangan/pemeriksaan (BB, TB, LK) |
| `POST` | `/api/pemeriksaan/sync` | **Offline-First Sync**: Menerima batch data pemeriksaan dari HP |
| `GET` | `/api/satusehat/search?nik={16_digit_nik}` | **Interoperabilitas Kemenkes**: Cari pasien lintas faskes berdasarkan NIK |
| `GET` | `/api/rekap/today` | Rekap kehadiran, indikasi risiko, dan target balita hari ini |

---

## 📦 Contoh Request & Response

### 1. Pencarian SATU SEHAT Lintas Wilayah
```bash
curl -s "http://localhost:3000/api/satusehat/search?nik=3302011203230005"
```
**Response (200 OK):**
```json
{
  "success": true,
  "source": "Kemenkes RI - SATU SEHAT (HL7 FHIR Gateway)",
  "data": {
    "nik": "3302011203230005",
    "ihsNumber": "IHS-ID-P-09281241",
    "nama": "Danendra Arya Sena",
    "kategori": "Balita",
    "gender": "L",
    "umur": "18 Bulan",
    "namaPendamping": "Ibu Retno Lestari",
    "faskesAsal": "Posyandu Mawar 3, Puskesmas Purwokerto Timur, Kab. Banyumas",
    "isLintasWilayah": true
  }
}
```

### 2. Batch Sync Offline-First
```bash
curl -X POST http://localhost:3000/api/pemeriksaan/sync \
  -H "Content-Type: application/json" \
  -d '{"items": [{"id_pasien": "p-001", "berat_badan": 10.2, "tinggi_badan": 82.0}]}'
```
**Response (200 OK):**
```json
{
  "success": true,
  "message": "Sinkronisasi offline-first berhasil",
  "syncedCount": 1
}
```
