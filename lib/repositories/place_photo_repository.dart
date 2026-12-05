// lib/repositories/place_photo_repository.dart
// All database work for the "place_photos" table.

import '../database/database_helper.dart';
import '../models/place_photo.dart';

class PlacePhotoRepository {
  final DatabaseHelper _helper = DatabaseHelper.instance;

  Future<int> insert(PlacePhoto photo) async {
    final db = await _helper.database;
    return db.insert(DatabaseHelper.tablePlacePhotos, photo.toMap());
  }

  // Photos of ONE place, in the order they were added.
  Future<List<PlacePhoto>> getByPlaceId(int placeId) async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseHelper.tablePlacePhotos,
      where: 'place_id = ?',
      whereArgs: [placeId],
      orderBy: 'id ASC',
    );
    return rows.map((r) => PlacePhoto.fromMap(r)).toList();
  }

  // Photos of ALL places of one trip, in one query (JOIN with places).
  Future<List<PlacePhoto>> getByTripId(int tripId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery('''
      SELECT pp.*
      FROM ${DatabaseHelper.tablePlacePhotos} pp
      JOIN ${DatabaseHelper.tablePlaces} p ON p.id = pp.place_id
      WHERE p.trip_id = ?
      ORDER BY pp.id ASC
    ''', [tripId]);
    return rows.map((r) => PlacePhoto.fromMap(r)).toList();
  }

  Future<int> delete(int id) async {
    final db = await _helper.database;
    return db.delete(
      DatabaseHelper.tablePlacePhotos,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Replace ALL photos of a place with a new list of paths.
  // A transaction means "all or nothing": if one insert fails,
  // the old photos stay as they were.
  Future<void> replaceForPlace(int placeId, List<String> paths) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await txn.delete(
        DatabaseHelper.tablePlacePhotos,
        where: 'place_id = ?',
        whereArgs: [placeId],
      );
      for (final path in paths) {
        await txn.insert(
          DatabaseHelper.tablePlacePhotos,
          PlacePhoto(placeId: placeId, photoPath: path).toMap(),
        );
      }
    });
  }
}