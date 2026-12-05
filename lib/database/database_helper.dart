// lib/database/database_helper.dart
// Opens the SQLite database and creates the tables.
// Version 2 adds the "place_photos" table (many photos per place).

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'triptick.db';
  static const int _dbVersion = 2; // was 1; raised because we added a table

  static const String tableTrips = 'trips';
  static const String tablePlaces = 'places';
  static const String tablePlacePhotos = 'place_photos'; // NEW
  static const String tableExpenses = 'expenses';
  static const String tablePackingItems = 'packing_items';
  static const String tableItineraryDays = 'itinerary_days';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String folder = await getDatabasesPath();
    final String path = join(folder, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // SQLite ignores foreign keys by default, so we turn them on.
  // Without this line, ON DELETE CASCADE would NOT work.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  // Runs only once, when a brand new database file is created.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableTrips (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT NOT NULL,
        country    TEXT NOT NULL,
        status     TEXT NOT NULL DEFAULT 'Wishlist'
                   CHECK (status IN ('Wishlist', 'Planned', 'Completed')),
        budget_min REAL,
        budget_max REAL,
        currency   TEXT NOT NULL DEFAULT 'THB',
        start_date TEXT,
        end_date   TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableItineraryDays (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id    INTEGER NOT NULL,
        day_number INTEGER NOT NULL,
        date       TEXT,
        title      TEXT,
        FOREIGN KEY (trip_id) REFERENCES $tableTrips (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tablePlaces (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id       INTEGER NOT NULL,
        name          TEXT NOT NULL,
        city          TEXT,
        category      TEXT,
        is_must_visit INTEGER NOT NULL DEFAULT 0,
        is_visited    INTEGER NOT NULL DEFAULT 0,
        note          TEXT,
        photo_path    TEXT,
        map_link      TEXT,
        day_id        INTEGER,
        FOREIGN KEY (trip_id) REFERENCES $tableTrips (id)
          ON DELETE CASCADE,
        FOREIGN KEY (day_id) REFERENCES $tableItineraryDays (id)
          ON DELETE SET NULL
      )
    ''');

    // The photos table is created after "places" because it points to it.
    await _createPlacePhotosTable(db);

    await db.execute('''
      CREATE TABLE $tableExpenses (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id  INTEGER NOT NULL,
        category TEXT NOT NULL,
        amount   REAL NOT NULL,
        note     TEXT,
        date     TEXT NOT NULL,
        FOREIGN KEY (trip_id) REFERENCES $tableTrips (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tablePackingItems (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id   INTEGER NOT NULL,
        name      TEXT NOT NULL,
        is_packed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES $tableTrips (id)
          ON DELETE CASCADE
      )
    ''');
  }

  // One photo = one row. Many rows can have the same place_id,
  // so one place can have many photos.
  Future<void> _createPlacePhotosTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE $tablePlacePhotos (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        place_id   INTEGER NOT NULL,
        photo_path TEXT NOT NULL,
        FOREIGN KEY (place_id) REFERENCES $tablePlaces (id)
          ON DELETE CASCADE
      )
    ''');
  }

  // Runs when the phone has an OLDER database than _dbVersion.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createPlacePhotosTable(db);

      // Move the old single photo of each place into the new table.
      await db.execute('''
        INSERT INTO $tablePlacePhotos (place_id, photo_path)
        SELECT id, photo_path FROM $tablePlaces
        WHERE photo_path IS NOT NULL AND photo_path != ''
      ''');
      await db.execute('UPDATE $tablePlaces SET photo_path = NULL');
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}