import 'package:flutter/foundation.dart' show compute;
import 'package:sqflite/sqflite.dart';

import '../local/app_database.dart';
import '../models/kampus.dart';
import '../sources/kampus_dataset.dart';

/// Kampus dari dataset yang diunduh sekali, di-parse di isolate, lalu disimpan di SQLite.
class KampusRepository {
  KampusRepository(this._dataset, this._db);

  final KampusDataset _dataset;
  final AppDatabase _db;

  static const _kunciSiap = 'kampus_siap';

  Future<void>? _proses;

  Future<bool> get siap async => await _db.getMeta(_kunciSiap) == '1';

  /// Unduh dan simpan dataset kalau belum ada. Pemanggil yang bersamaan menunggu
  /// proses yang sama; kalau gagal, panggilan berikutnya mencoba lagi.
  Future<void> pastikanDataset() {
    return _proses ??= _pastikan().catchError((Object e) {
      _proses = null;
      throw e;
    });
  }

  Future<void> _pastikan() async {
    if (await siap) return;
    final body = await _dataset.download();
    final kampus = await compute(parseKampus, body);

    final db = await _db.db;
    await db.transaction((txn) async {
      await txn.delete('kampus');
      final batch = txn.batch();
      for (final k in kampus) {
        // Ada beberapa domain dobel di dataset; entri pertama yang dipakai.
        batch.insert('kampus', k.toRow(), conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      await batch.commit(noResult: true);
    });
    await _db.setMeta(_kunciSiap, '1');
  }

  Future<Map<String, int>> jumlahPerNegara() async {
    final rows = await (await _db.db).rawQuery(
      'SELECT kode_negara, COUNT(*) AS n FROM kampus GROUP BY kode_negara',
    );
    return {for (final r in rows) r['kode_negara']! as String: r['n']! as int};
  }

  Future<List<Kampus>> byNegara(String kodeNegara, {String query = ''}) async {
    final q = query.trim();
    final rows = await (await _db.db).query(
      'kampus',
      where: q.isEmpty ? 'kode_negara = ?' : 'kode_negara = ? AND (nama LIKE ? OR id LIKE ?)',
      whereArgs: q.isEmpty ? [kodeNegara] : [kodeNegara, '%$q%', '%$q%'],
      orderBy: 'nama COLLATE NOCASE',
    );
    return rows.map(Kampus.fromRow).toList();
  }

  Future<List<Kampus>> cari(String query, {int limit = 30}) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final rows = await (await _db.db).query(
      'kampus',
      where: 'nama LIKE ? OR id LIKE ?',
      whereArgs: ['%$q%', '%$q%'],
      orderBy: 'nama COLLATE NOCASE',
      limit: limit,
    );
    return rows.map(Kampus.fromRow).toList();
  }

  Future<Kampus?> byId(String id) async {
    final rows = await (await _db.db).query('kampus', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Kampus.fromRow(rows.first);
  }
}
