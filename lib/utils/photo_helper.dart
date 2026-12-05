// lib/utils/photo_helper.dart
// Picks photos (camera or gallery) and copies them into the app's own folder.
// Why copy? The camera/gallery file is temporary. The copy stays forever.

import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

int _counter = 0; // makes file names unique when we save many photos at once

// Copies one picked file into <app documents>/photos and returns the new path.
Future<String> _copyToAppFolder(String sourcePath) async {
  final docs = await getApplicationDocumentsDirectory();
  final folder = Directory(p.join(docs.path, 'photos'));
  if (!await folder.exists()) await folder.create(recursive: true);

  _counter++;
  final fileName =
      '${DateTime.now().microsecondsSinceEpoch}_$_counter${p.extension(sourcePath)}';
  final saved = await File(sourcePath).copy(p.join(folder.path, fileName));
  return saved.path;
}

/// ONE photo (used for the camera). Returns null if the user cancelled.
Future<String?> pickAndSavePhoto(ImageSource source) async {
  final picked = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1600, // shrink big photos to save space
    imageQuality: 80,
  );
  if (picked == null) return null;
  return _copyToAppFolder(picked.path);
}

/// MANY photos from the gallery. Returns an empty list if cancelled.
Future<List<String>> pickAndSaveMultiplePhotos() async {
  final picked = await ImagePicker().pickMultiImage(
    maxWidth: 1600,
    imageQuality: 80,
  );
  final paths = <String>[];
  for (final file in picked) {
    paths.add(await _copyToAppFolder(file.path));
  }
  return paths;
}