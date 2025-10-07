import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/measurement_data.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'mecatronica.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE measurements(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lateral_level REAL NOT NULL,
        frontal_level REAL NOT NULL,
        distance REAL NOT NULL,
        timestamp INTEGER NOT NULL,
        is_stable INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE events(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertMeasurement(MeasurementData measurement) async {
    final db = await database;
    return await db.insert('measurements', {
      'lateral_level': measurement.lateralLevel,
      'frontal_level': measurement.frontalLevel,
      'distance': measurement.distance,
      'timestamp': measurement.timestamp.millisecondsSinceEpoch,
      'is_stable': measurement.isStable ? 1 : 0,
    });
  }

  Future<List<MeasurementData>> getRecentMeasurements({int limit = 100}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'measurements',
      orderBy: 'timestamp DESC',
      limit: limit,
    );

    return List.generate(maps.length, (i) {
      return MeasurementData(
        lateralLevel: maps[i]['lateral_level'],
        frontalLevel: maps[i]['frontal_level'],
        distance: maps[i]['distance'],
        timestamp: DateTime.fromMillisecondsSinceEpoch(maps[i]['timestamp']),
        isStable: maps[i]['is_stable'] == 1,
      );
    });
  }

  Future<int> insertEvent(String type, String message) async {
    final db = await database;
    return await db.insert('events', {
      'type': type,
      'message': message,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> getRecentEvents({int limit = 50}) async {
    final db = await database;
    return await db.query(
      'events',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
  }

  Future<void> clearOldData() async {
    final db = await database;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch;
    
    await db.delete(
      'measurements',
      where: 'timestamp < ?',
      whereArgs: [weekAgo],
    );
    
    await db.delete(
      'events',
      where: 'timestamp < ?',
      whereArgs: [weekAgo],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
    }
  }
}