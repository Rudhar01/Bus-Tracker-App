import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Buffered GPS point stored locally during poor/offline connectivity.
class BufferedGpsPoint {
  const BufferedGpsPoint({
    this.id,
    required this.tripId,
    required this.lat,
    required this.lng,
    required this.speed,
    required this.heading,
    required this.accuracy,
    required this.occupancy,
    required this.ts,
  });

  final int? id;
  final String tripId;
  final double lat;
  final double lng;
  final double speed;
  final double heading;
  final double accuracy;
  final String occupancy;
  final int ts;

  Map<String, dynamic> toApiJson() => {
    'lat': lat,
    'lng': lng,
    'speed': speed,
    'heading': heading,
    'accuracy': accuracy,
    'occupancy': occupancy,
    'ts': ts,
  };

  Map<String, Object?> toDbRow() => {
    'trip_id': tripId,
    'lat': lat,
    'lng': lng,
    'speed': speed,
    'heading': heading,
    'accuracy': accuracy,
    'occupancy': occupancy,
    'ts': ts,
  };

  factory BufferedGpsPoint.fromDbRow(Map<String, Object?> row) =>
      BufferedGpsPoint(
        id: row['id'] as int?,
        tripId: row['trip_id'].toString(),
        lat: (row['lat'] as num).toDouble(),
        lng: (row['lng'] as num).toDouble(),
        speed: (row['speed'] as num).toDouble(),
        heading: (row['heading'] as num).toDouble(),
        accuracy: (row['accuracy'] as num).toDouble(),
        occupancy: row['occupancy'].toString(),
        ts: (row['ts'] as num).toInt(),
      );
}

/// Persistent SQLite queue for offline GPS buffering.
class GpsOfflineQueue {
  Database? _db;

  Future<Database> _open() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'bustrack_gps_buffer.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE gps_buffer (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            trip_id TEXT NOT NULL,
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            speed REAL NOT NULL,
            heading REAL NOT NULL,
            accuracy REAL NOT NULL,
            occupancy TEXT NOT NULL,
            ts INTEGER NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> enqueue(BufferedGpsPoint point) async {
    final db = await _open();
    await db.insert('gps_buffer', point.toDbRow());
  }

  Future<List<BufferedGpsPoint>> pendingForTrip(
    String tripId, {
    int limit = 200,
  }) async {
    final db = await _open();
    final rows = await db.query(
      'gps_buffer',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'ts ASC',
      limit: limit,
    );
    return rows.map(BufferedGpsPoint.fromDbRow).toList();
  }

  Future<int> countForTrip(String tripId) async {
    final db = await _open();
    final res = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM gps_buffer WHERE trip_id = ?',
      [tripId],
    );
    return (res.first['cnt'] as num?)?.toInt() ?? 0;
  }

  Future<void> deleteByIds(List<int> ids) async {
    if (ids.isEmpty) return;
    final db = await _open();
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.delete(
      'gps_buffer',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }
}
