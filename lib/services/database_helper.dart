import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/medication.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('medi_remind.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE dose_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicationId INTEGER NOT NULL,
        medicationName TEXT NOT NULL,
        scheduledFor TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertMedication(Medication med) async {
    final db = await instance.database;
    return await db.insert('medications', med.toMap()..remove('id'));
  }

  Future<int> updateMedication(Medication med) async {
    final db = await instance.database;
    return await db.update(
      'medications',
      med.toMap(),
      where: 'id = ?',
      whereArgs: [med.id],
    );
  }

  Future<List<Medication>> getAllMedications() async {
    final db = await instance.database;
    final result = await db.query('medications', orderBy: 'hour, minute');
    return result.map((row) => Medication.fromMap(row)).toList();
    
  }
Future<Medication?> getMedicationById(int id) async {
    final db = await instance.database;
    final result =
        await db.query('medications', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Medication.fromMap(result.first);
  }
  Future<int> deleteMedication(int id) async {
    final db = await instance.database;
    return await db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertDoseLog(DoseLog log) async {
    final db = await instance.database;
    return await db.insert('dose_logs', log.toMap()..remove('id'));
  }

  Future<void> updateDoseStatus(int logId, String status) async {
    final db = await instance.database;
    await db.update(
      'dose_logs',
      {'status': status},
      where: 'id = ?',
      whereArgs: [logId],
    );
  }

  Future<List<DoseLog>> getTodaysLogs() async {
    final db = await instance.database;
    final todayStart = DateTime.now().toIso8601String().substring(0, 10);
    final result = await db.query(
      'dose_logs',
      where: 'scheduledFor LIKE ?',
      whereArgs: ['$todayStart%'],
      orderBy: 'scheduledFor',
    );
    return result.map((row) => DoseLog.fromMap(row)).toList();
  }

  Future<List<DoseLog>> getPendingLogsOlderThan(DateTime cutoff) async {
    final db = await instance.database;
    final result = await db.query(
      'dose_logs',
      where: 'status = ? AND scheduledFor < ?',
      whereArgs: ['pending', cutoff.toIso8601String()],
    );
    return result.map((row) => DoseLog.fromMap(row)).toList();
  }
}