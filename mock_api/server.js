/**
 * Kader Plus Mobile - Local Mock REST API Server
 * 
 * Server ini menyediakan endpoint REST API untuk:
 * 1. Autentikasi Kader (Login NIK)
 * 2. Manajemen Data Pasien (Balita, Bumil, Lansia)
 * 3. Pencatatan Pemeriksaan & Sinkronisasi Offline-First (Batch Sync)
 * 4. Interoperabilitas SATU SEHAT Kemenkes RI (Pencarian NIK Lintas Wilayah)
 * 
 * Dibuat menggunakan Node.js core library (Zero External Dependencies)
 * Cara menjalankan: node server.js (atau npm start)
 */

const http = require('http');
const url = require('url');

const PORT = process.env.PORT || 3000;

// ===================== DATA STORE (IN-MEMORY MOCK DB) =====================

let patients = [
  {
    id: 'p-001',
    nik: '3305123456789012',
    nama: 'Arka Pratama',
    kategori: 'Balita',
    jenisKelamin: 'L',
    usiaBulan: 9,
    namaIbu: 'Ibu Ningsih',
    tanggalLahir: '2025-10-15',
    alamat: 'RT 04 / RW 02, Kel. Sukamaju, Kebumen',
    posyanduAsal: 'Posyandu Kenanga',
    riwayatTerakhir: {
      bb: 10.2,
      tb: 82.0,
      lk: 46.0,
      status: 'BB Naik (N)',
      jam: '08:45 WIB'
    }
  },
  {
    id: 'p-002',
    nik: '3305124409220001',
    nama: 'Ny. Siti Rahma',
    kategori: 'Ibu Hamil',
    jenisKelamin: 'P',
    usiaBulan: 336, // 28 tahun
    namaIbu: 'Suami: Bpk. Ridwan',
    tanggalLahir: '1998-05-12',
    alamat: 'RT 02 / RW 02, Sukamaju',
    posyanduAsal: 'Posyandu Kenanga',
    riwayatTerakhir: {
      bb: 58.0,
      td: '115/75',
      lila: 24.5,
      status: 'ANC Normal',
      jam: '08:30 WIB'
    }
  },
  {
    id: 'p-003',
    nik: '3305121102580004',
    nama: 'Bpk. Supardi',
    kategori: 'Lansia',
    jenisKelamin: 'L',
    usiaBulan: 780, // 65 tahun
    namaIbu: 'Keluarga: Bpk. Joko',
    tanggalLahir: '1961-02-11',
    alamat: 'RT 03 / RW 02, Sukamaju',
    posyanduAsal: 'Posyandu Kenanga',
    riwayatTerakhir: {
      bb: 62.0,
      td: '125/80',
      gds: 110,
      status: 'PTM Normal',
      jam: '08:15 WIB'
    }
  },
  {
    id: 'p-004',
    nik: '3305126804220003',
    nama: 'Clarissa Aurelia',
    kategori: 'Balita',
    jenisKelamin: 'P',
    usiaBulan: 11,
    namaIbu: 'Ibu Anita Wijaya',
    tanggalLahir: '2025-08-20',
    alamat: 'RT 05 / RW 01, Desa Kedawung, Pejagoan',
    posyanduAsal: 'Posyandu Dahlia 02, Pejagoan',
    riwayatTerakhir: {
      bb: 8.7,
      tb: 75.0,
      lk: 44.5,
      status: 'BB Normal',
      jam: '08:50 WIB'
    }
  }
];

let examinations = [
  {
    id: 'ex-001',
    idPasien: 'p-001',
    beratBadan: 10.2,
    tinggiBadan: 82.0,
    lingkarKepala: 46.0,
    tanggalPeriksa: new Date().toISOString(),
    idKader: 'kader-01',
    catatan: 'Pertumbuhan optimal, vitamin A sudah diberikan'
  }
];

// Database Simulasi SATU SEHAT Kemenkes RI (Lintas Faskes/Kabupaten)
const satuSehatMaster = [
  {
    nik: '3302011203230005',
    ihsNumber: 'IHS-ID-P-09281241',
    nama: 'Danendra Arya Sena',
    kategori: 'Balita',
    gender: 'L',
    umur: '18 Bulan',
    namaPendamping: 'Ibu Retno Lestari',
    faskesAsal: 'Posyandu Mawar 3, Puskesmas Purwokerto Timur, Kab. Banyumas',
    alamatKtp: 'RT 03 / RW 04, Kel. Kranji, Kec. Purwokerto Timur, Banyumas',
    detailMedisTerakhir: 'BB Terakhir: 10.8 kg • TB: 82.5 cm • Imunisasi Campak MR Selesai',
    isLintasWilayah: true
  },
  {
    nik: '3305144508980002',
    ihsNumber: 'IHS-ID-P-18274011',
    nama: 'Ny. Wardah Halimah',
    kategori: 'Ibu Hamil',
    gender: 'P',
    umur: '29 Tahun (Hamil 30 Mgg)',
    namaPendamping: 'Bpk. Fajar Nugroho (Suami)',
    faskesAsal: 'Posyandu Melati, Puskesmas Gombong II, Kec. Gombong, Kab. Kebumen',
    alamatKtp: 'RT 02 / RW 01, Desa Wero, Kec. Gombong',
    detailMedisTerakhir: 'TD Terakhir: 118/76 mmHg • LiLA: 25.2 cm • Suplemen Fe: Teratur',
    isLintasWilayah: true
  },
  {
    nik: '3301041505580001',
    ihsNumber: 'IHS-ID-P-77491022',
    nama: 'Bpk. Marto Wiyono',
    kategori: 'Lansia',
    gender: 'L',
    umur: '66 Tahun',
    namaPendamping: 'Keluarga / Anak (Bpk. Agus)',
    faskesAsal: 'Posbindu Kenari, Puskesmas Kroya I, Kab. Cilacap',
    alamatKtp: 'RT 01 / RW 03, Desa Karangmangu, Kec. Kroya, Cilacap',
    detailMedisTerakhir: 'TD Terakhir: 130/80 mmHg • Gula Darah: 115 mg/dL • Kolesterol: Normal',
    isLintasWilayah: true
  },
  {
    nik: '3305123456789012',
    ihsNumber: 'IHS-ID-P-33050011',
    nama: 'Arka Pratama',
    kategori: 'Balita',
    gender: 'L',
    umur: '9 Bulan',
    namaPendamping: 'Ibu Ningsih',
    faskesAsal: 'Posyandu Kenanga (RW 02), Wilayah Binaan',
    alamatKtp: 'RT 04 / RW 02, Kel. Sukamaju, Kebumen',
    detailMedisTerakhir: 'BB Terakhir: 10.2 kg • TB: 82.0 cm • KMS Jalur Hijau',
    isLintasWilayah: false
  }
];

// ===================== HELPER FUNCTIONS =====================

function sendJson(res, statusCode, data) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization'
  });
  res.end(JSON.stringify(data, null, 2));
}

function parseJsonBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        if (!body) return resolve({});
        const parsed = JSON.parse(body);
        resolve(parsed);
      } catch (err) {
        reject(err);
      }
    });
  });
}

// ===================== HTTP SERVER =====================

const server = http.createServer(async (req, res) => {
  const parsedUrl = url.parse(req.url, true);
  const pathname = parsedUrl.pathname;
  const method = req.method;

  // Handle CORS preflight
  if (method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization'
    });
    return res.end();
  }

  // Logger
  console.log(`[${new Date().toLocaleTimeString()}] ${method} ${pathname}`);

  try {
    // 1. Health Check
    if (method === 'GET' && (pathname === '/' || pathname === '/api/health')) {
      return sendJson(res, 200, {
        status: 'online',
        service: 'Kader Plus Mobile REST API Server',
        version: '1.0.0',
        platform: 'Posyandu Digital & SATU SEHAT Interoperability',
        endpoints: [
          'POST /api/auth/login',
          'GET  /api/pasien',
          'POST /api/pasien',
          'POST /api/pemeriksaan',
          'POST /api/pemeriksaan/sync',
          'GET  /api/satusehat/search?nik={16_digit_nik}',
          'GET  /api/rekap/today'
        ]
      });
    }

    // 2. Auth: Login
    if (method === 'POST' && pathname === '/api/auth/login') {
      const body = await parseJsonBody(req);
      const { nik, password } = body;

      if (!nik || nik.length < 16) {
        return sendJson(res, 400, {
          success: false,
          message: 'NIK wajib 16 digit angka'
        });
      }

      return sendJson(res, 200, {
        success: true,
        message: 'Login kader berhasil',
        token: 'token-kader-plus-' + Buffer.from(nik).toString('base64'),
        user: {
          id: 'kader-01',
          nik: nik,
          nama: 'Kader Maya',
          posyandu: 'Posyandu Kenanga (RW 02)',
          role: 'kader'
        }
      });
    }

    // 3. Pasien: List & Filter
    if (method === 'GET' && pathname === '/api/pasien') {
      const query = parsedUrl.query;
      let result = [...patients];

      if (query.kategori && query.kategori !== 'Semua') {
        result = result.filter(p => p.kategori.toLowerCase() === query.kategori.toLowerCase());
      }

      if (query.search) {
        const s = query.search.toLowerCase();
        result = result.filter(p => p.nama.toLowerCase().includes(s) || p.nik.includes(s));
      }

      return sendJson(res, 200, {
        success: true,
        count: result.length,
        data: result
      });
    }

    // 4. Pasien: Create Baru
    if (method === 'POST' && pathname === '/api/pasien') {
      const body = await parseJsonBody(req);
      if (!body.nama || !body.nik) {
        return sendJson(res, 400, {
          success: false,
          message: 'Nama dan NIK wajib diisi'
        });
      }

      const newPatient = {
        id: 'p-' + Date.now().toString().slice(-4),
        nik: body.nik,
        nama: body.nama,
        kategori: body.kategori || 'Balita',
        jenisKelamin: body.jenisKelamin || 'L',
        usiaBulan: parseInt(body.usiaBulan, 10) || 0,
        namaIbu: body.namaIbu || '-',
        tanggalLahir: body.tanggalLahir || new Date().toISOString().split('T')[0],
        alamat: body.alamat || 'Wilayah Binaan',
        posyanduAsal: body.posyanduAsal || 'Posyandu Kenanga'
      };

      patients.unshift(newPatient);

      return sendJson(res, 201, {
        success: true,
        message: 'Pasien berhasil didaftarkan ke sistem Posyandu',
        data: newPatient
      });
    }

    // 5. Pemeriksaan: Catat Satuan
    if (method === 'POST' && pathname === '/api/pemeriksaan') {
      const body = await parseJsonBody(req);
      const newExam = {
        id: 'ex-' + Date.now().toString().slice(-4),
        idPasien: body.idPasien || 'p-001',
        beratBadan: parseFloat(body.beratBadan) || 0,
        tinggiBadan: parseFloat(body.tinggiBadan) || 0,
        lingkarKepala: parseFloat(body.lingkarKepala) || 0,
        tanggalPeriksa: body.tanggalPeriksa || new Date().toISOString(),
        idKader: body.idKader || 'kader-01',
        catatan: body.catatan || 'Pemeriksaan rutin posyandu'
      };

      examinations.push(newExam);

      return sendJson(res, 201, {
        success: true,
        message: 'Data pemeriksaan berhasil disimpan ke server',
        data: newExam
      });
    }

    // 6. Offline-First: Batch Sync Data Pemeriksaan
    if (method === 'POST' && pathname === '/api/pemeriksaan/sync') {
      const body = await parseJsonBody(req);
      const items = Array.isArray(body.items) ? body.items : (Array.isArray(body) ? body : []);

      items.forEach(item => {
        examinations.push({
          id: 'ex-sync-' + Date.now().toString().slice(-4) + '-' + Math.floor(Math.random() * 100),
          idPasien: item.idPasien || item.id_pasien || 'p-sync',
          beratBadan: parseFloat(item.beratBadan || item.berat_badan) || 0,
          tinggiBadan: parseFloat(item.tinggiBadan || item.tinggi_badan) || 0,
          lingkarKepala: parseFloat(item.lingkarKepala || item.lingkar_kepala) || 0,
          tanggalPeriksa: item.tanggalPeriksa || item.tanggal_periksa || new Date().toISOString(),
          idKader: item.idKader || item.id_kader || 'kader-01',
          syncedAt: new Date().toISOString()
        });
      });

      return sendJson(res, 200, {
        success: true,
        message: 'Sinkronisasi offline-first berhasil',
        syncedCount: items.length,
        timestamp: new Date().toISOString()
      });
    }

    // 7. SATU SEHAT Kemenkes RI: Interoperabilitas Pencarian NIK
    if (method === 'GET' && pathname === '/api/satusehat/search') {
      const nik = parsedUrl.query.nik;
      if (!nik || nik.length < 16) {
        return sendJson(res, 400, {
          success: false,
          message: 'Parameter NIK 16 digit wajib disertakan (?nik=3305...)'
        });
      }

      const cleanNik = nik.trim().replace(/\D/g, '');
      const match = satuSehatMaster.find(p => p.nik === cleanNik);

      if (match) {
        return sendJson(res, 200, {
          success: true,
          source: 'Kemenkes RI - SATU SEHAT (HL7 FHIR Gateway)',
          data: match
        });
      }

      // Interoperabilitas dinamis jika NIK valid 16 digit
      return sendJson(res, 200, {
        success: true,
        source: 'Kemenkes RI - SATU SEHAT (HL7 FHIR Gateway)',
        data: {
          nik: cleanNik,
          ihsNumber: 'IHS-ID-P-' + cleanNik.slice(10),
          nama: 'Pasien Terdaftar SATU SEHAT',
          kategori: 'Balita',
          gender: cleanNik.endsWith('1') || cleanNik.endsWith('3') ? 'L' : 'P',
          umur: '12 Bulan',
          namaPendamping: 'Keluarga Pasien',
          faskesAsal: 'Puskesmas / Faskes Luar Wilayah (SATU SEHAT)',
          alamatKtp: 'Domisili Lintas Wilayah Kemenkes SATU SEHAT',
          detailMedisTerakhir: 'Data Kunjungan Sebelumnya Tersimpan di SATU SEHAT',
          isLintasWilayah: true
        }
      });
    }

    // 8. Rekap Hari Ini
    if (method === 'GET' && pathname === '/api/rekap/today') {
      return sendJson(res, 200, {
        success: true,
        tanggal: 'Kamis, 24 Okt 2026',
        posyandu: 'Posyandu Kenanga (RW 02)',
        rekap: {
          hadirHariIni: 45,
          indikasiRisiko: 2,
          targetBalita: 50,
          persenTercapai: 90,
          catatanBaru: examinations.length
        }
      });
    }

    // 404 Route Not Found
    return sendJson(res, 404, {
      success: false,
      message: `Endpoint ${method} ${pathname} tidak ditemukan di server`
    });

  } catch (err) {
    console.error('Server error:', err);
    return sendJson(res, 500, {
      success: false,
      message: 'Internal server error: ' + err.message
    });
  }
});

server.listen(PORT, '0.0.0.0', () => {
  console.log('========================================================');
  console.log(`🚀 Kader Plus Mock API Server aktif di port ${PORT}`);
  console.log(`🌐 URL Lokal:       http://localhost:${PORT}`);
  console.log(`📱 Android Emu:     http://10.0.2.2:${PORT}`);
  console.log(`📡 Health Check:    http://localhost:${PORT}/api/health`);
  console.log('========================================================');
});
