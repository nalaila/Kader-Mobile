import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kader_plus_offline.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textNull = 'TEXT';
    const doubleType = 'REAL';
    const boolType = 'INTEGER NOT NULL DEFAULT 0';

    await db.execute('''
    CREATE TABLE pasien (
      id $idType,
      nik $textNull,
      nama $textType,
      kategori $textType, 
      gender $textNull,
      umur $textNull,
      sub $textNull,
      detail $textNull,
      status $textNull,
      alamat $textNull,
      latitude $doubleType,
      longitude $doubleType,
      created_at $textNull,
      is_hari_ini $boolType,
      is_synced $boolType 
    )
    ''');

    await db.execute('''
    CREATE TABLE pemeriksaan (
      id $idType,
      pasien_id INTEGER NOT NULL,
      berat_badan $doubleType,
      tinggi_badan $doubleType,
      tanggal $textType,
      is_synced $boolType
    )
    ''');

    await _seedPatients(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final columns = [
        'gender TEXT',
        'umur TEXT',
        'sub TEXT',
        'detail TEXT',
        'status TEXT',
        'created_at TEXT',
        'is_hari_ini INTEGER NOT NULL DEFAULT 1',
      ];
      for (final col in columns) {
        try {
          await db.execute('ALTER TABLE pasien ADD COLUMN $col');
        } catch (_) {}
      }
      await seedInitialPatientsIfEmpty(dbOverride: db);
    }

    if (oldVersion < 3) {
      final geoColumns = [
        'latitude REAL',
        'longitude REAL',
      ];
      for (final col in geoColumns) {
        try {
          await db.execute('ALTER TABLE pasien ADD COLUMN $col');
        } catch (_) {}
      }
    }
  }

  Future<void> _seedPatients(Database db) async {
    final now = DateTime.now();
    final List<dynamic> seeds = [
      {
        'nama': 'Arka Pratama',
        'kategori': 'Balita',
        'gender': 'L',
        'umur': '9 Bulan',
        'sub': 'Ibu Ningsih',
        'detail': 'BB: 10.2 kg • TB: 82 cm',
        'status': 'Selesai',
        'alamat': 'Wlahar Wetan, Desa Sidogede',
        'latitude': -7.7185,
        'longitude': 109.7910,
        'nik': '3305121510250001',
        'created_at':
            now.subtract(const Duration(minutes: 25)).toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Ny. Siti Rahma',
        'kategori': 'Ibu Hamil',
        'gender': 'P',
        'umur': '28 Tahun',
        'sub': 'Hamil 24 Mgg • Bpk. Ridwan',
        'detail': 'TD: 115/75 • LiLA: 24.5 cm',
        'status': 'Selesai',
        'alamat': 'Sidogede, Kec. Prembun',
        'latitude': -7.7192,
        'longitude': 109.7895,
        'nik': '3305124409220001',
        'created_at':
            now.subtract(const Duration(minutes: 40)).toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Bpk. Supardi',
        'kategori': 'Lansia',
        'gender': 'L',
        'umur': '65 Tahun',
        'sub': 'RT 03 / RW 02',
        'detail': 'TD: 125/80 mmHg • GDS: 110 mg',
        'status': 'Selesai',
        'alamat': 'RT 03 / RW 02, Prembun',
        'latitude': -7.7242,
        'longitude': 109.7996,
        'nik': '3305121102580004',
        'created_at':
            now.subtract(const Duration(minutes: 55)).toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Aisyah Putri',
        'kategori': 'Balita',
        'gender': 'P',
        'umur': '14 Bulan',
        'sub': 'Ibu Dewi',
        'detail': 'BB: 9.1 kg • TB: 78.5 cm',
        'status': 'Selesai',
        'alamat': 'RT 01 / RW 02, Prembun',
        'latitude': -7.7250,
        'longitude': 109.7952,
        'nik': '3305125208240002',
        'created_at': now
            .subtract(const Duration(hours: 1, minutes: 10))
            .toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Ny. Fitri Handayani',
        'kategori': 'Ibu Hamil',
        'gender': 'P',
        'umur': '25 Tahun',
        'sub': 'Hamil 12 Mgg • Bpk. Dedi',
        'detail': 'TD: 120/80 • LiLA: 23.8 cm',
        'status': 'Menunggu',
        'alamat': 'RT 05 / RW 02, Prembun',
        'latitude': -7.7262,
        'longitude': 109.7985,
        'nik': '3305126801990003',
        'created_at': now
            .subtract(const Duration(hours: 1, minutes: 25))
            .toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Kenzie Alfarezel',
        'kategori': 'Balita',
        'gender': 'L',
        'umur': '4 Bulan',
        'sub': 'Ibu Maya',
        'detail': 'BB: 6.5 kg • TB: 63 cm',
        'status': 'Menunggu',
        'alamat': 'RT 02 / RW 02, Prembun',
        'latitude': -7.7229,
        'longitude': 109.7971,
        'nik': '3305121406250005',
        'created_at': now
            .subtract(const Duration(hours: 1, minutes: 40))
            .toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 0,
      },
      {
        'nama': 'Ibu Sumarni',
        'kategori': 'Lansia',
        'gender': 'P',
        'umur': '62 Tahun',
        'sub': 'RT 01 / RW 02',
        'detail': 'TD: 135/85 mmHg • GDS: 125 mg',
        'status': 'Menunggu',
        'alamat': 'RT 01 / RW 02, Prembun',
        'latitude': -7.7202,
        'longitude': 109.7968,
        'nik': '3305124905620002',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'is_hari_ini': 1,
        'is_synced': 1,
      },
      {
        'nama': 'Danendra Arya Sena',
        'kategori': 'Balita',
        'gender': 'L',
        'umur': '18 Bulan',
        'sub': 'Ibu Retno Lestari',
        'detail': 'BB: 11.4 kg • TB: 84 cm',
        'status': 'Selesai',
        'alamat': 'RT 03 / RW 04, Prembun',
        'latitude': -7.7248,
        'longitude': 109.7935,
        'nik': '3302011203230005',
        'created_at':
            now.subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
        'is_hari_ini': 0,
        'is_synced': 1,
      },
      {
        'nama': 'Ibu Endang Lestari',
        'kategori': 'Lansia',
        'gender': 'P',
        'umur': '60 Tahun',
        'sub': 'RT 04 / RW 02',
        'detail': 'TD: 120/80 mmHg • GDS: 105 mg',
        'status': 'Selesai',
        'alamat': 'RT 04 / RW 02, Prembun',
        'latitude': -7.7231,
        'longitude': 109.7989,
        'nik': '3305124107640001',
        'created_at':
            now.subtract(const Duration(days: 2, hours: 3)).toIso8601String(),
        'is_hari_ini': 0,
        'is_synced': 1,
      },
      {
        'nama': 'Zayan Arkana',
        'kategori': 'Balita',
        'gender': 'L',
        'umur': '6 Bulan',
        'sub': 'Ibu Ratih',
        'detail': 'BB: 7.9 kg • TB: 68 cm',
        'status': 'Selesai',
        'alamat': 'RT 02 / RW 02, Prembun',
        'latitude': -7.7215,
        'longitude': 109.7959,
        'nik': '3305120804250007',
        'created_at':
            now.subtract(const Duration(days: 3, hours: 1)).toIso8601String(),
        'is_hari_ini': 0,
        'is_synced': 1,
      },
      {
        'nama': 'Bpk. Harun Al-Rasyid',
        'kategori': 'Lansia',
        'gender': 'L',
        'umur': '71 Tahun',
        'sub': 'RT 05 / RW 02',
        'detail': 'TD: 140/90 mmHg • GDS: 130 mg',
        'status': 'Selesai',
        'alamat': 'RT 05 / RW 02, Prembun',
        'latitude': -7.7256,
        'longitude': 109.7974,
        'nik': '3305121903530002',
        'created_at':
            now.subtract(const Duration(days: 5, hours: 4)).toIso8601String(),
        'is_hari_ini': 0,
        'is_synced': 1,
      },
    ];

    for (final p in seeds) {
      await db.insert('pasien', p as Map<String, dynamic>);
    }
  }

  Future<void> seedInitialPatientsIfEmpty({Database? dbOverride}) async {
    final db = dbOverride ?? await instance.database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM pasien'),
    );
    if (count == null || count == 0) {
      await _seedPatients(db);
    }
  }

  Future<int> insertPasien(Map<String, dynamic> row) async {
    final db = await instance.database;
    final Map<String, dynamic> data = Map<String, dynamic>.from(row);
    if (!data.containsKey('created_at') || data['created_at'] == null) {
      data['created_at'] = DateTime.now().toIso8601String();
    }
    if (!data.containsKey('is_hari_ini') || data['is_hari_ini'] == null) {
      data['is_hari_ini'] = 1;
    }
    return await db.insert('pasien', data);
  }

  Future<int> insertPemeriksaan(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('pemeriksaan', row);
  }

  Future<int> updatePasien({
    int? id,
    String? nik,
    String? originalNama,
    required Map<String, dynamic> data,
  }) async {
    final db = await instance.database;
    final Map<String, dynamic> updateData = Map<String, dynamic>.from(data);
    updateData['is_synced'] = 0;

    if (id != null) {
      return await db
          .update('pasien', updateData, where: 'id = ?', whereArgs: [id]);
    } else if (nik != null && nik.isNotEmpty) {
      return await db
          .update('pasien', updateData, where: 'nik = ?', whereArgs: [nik]);
    } else if (originalNama != null && originalNama.isNotEmpty) {
      return await db.update('pasien', updateData,
          where: 'nama = ?', whereArgs: [originalNama]);
    } else if (updateData.containsKey('nama')) {
      return await db.update('pasien', updateData,
          where: 'nama = ?', whereArgs: [updateData['nama']]);
    }
    return 0;
  }

  Future<List<dynamic>> getAllPasien({String? orderBy}) async {
    final db = await instance.database;
    await seedInitialPatientsIfEmpty(dbOverride: db);
    return await db.query('pasien', orderBy: orderBy ?? 'id DESC');
  }

  Future<List<dynamic>> getUnsyncedData(String table) async {
    final db = await instance.database;
    return await db.query(table, where: 'is_synced = ?', whereArgs: [0]);
  }

  Future<int> markAsSynced(String table, int id) async {
    final db = await instance.database;
    return await db.update(
      table,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
