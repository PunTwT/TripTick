// lib/widgets/photo_strip.dart
// A horizontal row of photo thumbnails. Tap a photo to see it bigger.
// If onRemove is given, each photo shows an X button (used in the form).

import 'dart:io';

import 'package:flutter/material.dart';

class PhotoStrip extends StatelessWidget {
  final List<String> paths;
  final double height;
  final void Function(String path)? onRemove;

  const PhotoStrip({
    super.key,
    required this.paths,
    this.height = 110,
    this.onRemove,
  });

  void _view(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        child: InteractiveViewer(
          child: Image.file(
            File(path),
            errorBuilder: (_, __, ___) => const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Photo file not found'),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final path = paths[i];
          return Stack(
            children: [
              GestureDetector(
                onTap: () => _view(context, path),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(path),
                    height: height,
                    width: height * 1.3,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: height,
                      width: height * 1.3,
                      color: Colors.black12,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
              if (onRemove != null)
                Positioned(
                  top: 4,
                  right: 4,
                  child: InkWell(
                    onTap: () => onRemove!(path),
                    child: const CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}