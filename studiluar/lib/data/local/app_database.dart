import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Database lokal: dataset kampus dan cache kecil (key-value).
class AppDatabase {
  AppDatabase([this._nama = 'studiluar.db']);

  final String _nama;
  late final Future<Database> db = _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _nama);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE kampus(
            id TEXT PRIMARY KEY,
            nama TEXT NOT NULL,
            kode_negara TEXT NOT NULL,
            negara TEXT NOT NULL,
            situs TEXT,
            provinsi TEXT
          )''');
        await db.execute('CREATE INDEX idx_kampus_negara ON kampus(kode_negara, nama)');
        await db.execute('CREATE TABLE meta(kunci TEXT PRIMARY KEY, nilai TEXT NOT NULL)');
      },
    );
  }

  Future<String?> getMeta(String kunci) async {
    final rows = await (await db).query('meta', where: 'kunci = ?', whereArgs: [kunci], limit: 1);
    return rows.isEmpty ? null : rows.first['nilai'] as String;
  }

  Future<void> setMeta(String kunci, String nilai) async {
    await (await db).insert('meta', {
      'kunci': kunci,
      'nilai': nilai,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
