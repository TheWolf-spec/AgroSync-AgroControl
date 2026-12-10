import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Administrador singleton de la base de datos SQLite local para AgroControl.
class AgroDatabase {
  AgroDatabase._();

  static final AgroDatabase instance = AgroDatabase._();
  static const String tableLotes = 'lotes_uva';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = join(dbPath, 'agrocontrol_uriondo.db');

    return openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableLotes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            productor TEXT NOT NULL,
            parcela TEXT NOT NULL,
            variedad TEXT NOT NULL,
            kilos_cosechados REAL NOT NULL,
            grados_brix REAL NOT NULL,
            estado_calidad TEXT NOT NULL,
            estado_sync TEXT NOT NULL DEFAULT 'PENDIENTE',
            fecha_registro TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}