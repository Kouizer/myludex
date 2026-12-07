import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('myludex.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Windows ve Android için doğru yolu bulma
    final dbPath = await _getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<String> _getDatabasesPath() async {
    if (Platform.isWindows || Platform.isLinux) {
      final appSupportDir = await getApplicationSupportDirectory();
      return appSupportDir.path;
    } else {
      return await getDatabasesPath();
    }
  }

  Future _createDB(Database db, int version) async {
    // Koleksiyonlar Tablosu
    await db.execute('''
      CREATE TABLE collections (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        posterFileName TEXT,
        userScore REAL NOT NULL,
        description TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // Oyunlar Tablosu
    // collectionId NULL olabilir (tekil oyunlar için)
    // Koleksiyon silinirse, içindeki oyunların collectionId'si NULL olur (tekil oyuna dönüşür)
    await db.execute('''
      CREATE TABLE games (
        id TEXT PRIMARY KEY,
        collectionId TEXT,
        title TEXT NOT NULL,
        posterFileName TEXT,
        userScore REAL NOT NULL,
        platform TEXT NOT NULL,
        status TEXT NOT NULL,
        playTimeHours REAL,
        notes TEXT,
        releaseYear INTEGER,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (collectionId) REFERENCES collections (id) ON DELETE SET NULL
      )
    ''');

    // Arama ve filtreleme performansını artırmak için indeksler
    await db.execute(
      'CREATE INDEX idx_games_collectionId ON games(collectionId)',
    );
    await db.execute('CREATE INDEX idx_games_title ON games(title)');
  }

  // Uygulama kapatılırken veya testlerde veritabanını kapatmak için
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
