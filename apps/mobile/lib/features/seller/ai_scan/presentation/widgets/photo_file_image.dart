import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;

/// Shows a picked photo from its bytes. Works for camera and gallery files,
/// and for photos made in memory, which have no file path.
class PhotoFileImage extends StatefulWidget {
  const PhotoFileImage({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
  });

  final XFile file;
  final BoxFit fit;

  @override
  State<PhotoFileImage> createState() => _PhotoFileImageState();
}

class _PhotoFileImageState extends State<PhotoFileImage> {
  late Future<Uint8List> _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = widget.file.readAsBytes();
  }

  @override
  void didUpdateWidget(covariant PhotoFileImage old) {
    super.didUpdateWidget(old);
    if (old.file != widget.file) _bytes = widget.file.readAsBytes();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _bytes,
    builder: (context, snapshot) {
      final data = snapshot.data;
      if (data == null) return const ColoredBox(color: Color(0xFF211E31));
      return Image.memory(
        data,
        fit: widget.fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image_outlined, color: Colors.white54),
      );
    },
  );
}
