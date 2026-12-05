// lib/models/place_photo.dart
// One PlacePhoto = one row in the "place_photos" table.

class PlacePhoto {
  final int? id;
  final int placeId; // which place this photo belongs to
  final String photoPath; // file path inside the app's own folder

  const PlacePhoto({this.id, required this.placeId, required this.photoPath});

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'place_id': placeId,
      'photo_path': photoPath,
    };
  }

  factory PlacePhoto.fromMap(Map<String, dynamic> map) {
    return PlacePhoto(
      id: map['id'] as int?,
      placeId: map['place_id'] as int,
      photoPath: map['photo_path'] as String,
    );
  }
}