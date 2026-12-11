import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/grievance_model.dart';

class PhotoService {
  PhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const int maxBytes = 300 * 1024;
  static const List<int> _qualities = [85, 70, 55, 40, 25];

  Future<List<GrievancePhoto>> pick(ImageSource source, int limit) async {
    final List<XFile> files;
    if (source == ImageSource.camera || limit < 2) {
      final file = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
      );
      files = file == null ? const [] : [file];
    } else {
      files = await _picker.pickMultiImage(limit: limit);
    }

    final photos = <GrievancePhoto>[];
    for (final file in files.take(limit)) {
      final photo = await _compress(file.path);
      if (photo != null) photos.add(photo);
    }
    return photos;
  }

  Future<void> delete(GrievancePhoto photo) async {
    final file = File(photo.path);
    if (await file.exists()) await file.delete();
  }

  Future<GrievancePhoto?> _compress(String source) async {
    final folder = await _folder();
    final target = p.join(
      folder.path,
      'IMG_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );

    var bytes = 0;
    for (final quality in _qualities) {
      final result = await FlutterImageCompress.compressAndGetFile(
        source,
        target,
        quality: quality,
        minWidth: 1280,
        minHeight: 1280,
      );
      if (result == null) return null;
      bytes = await result.length();
      if (bytes <= maxBytes) break;
    }
    return GrievancePhoto(path: target, bytes: bytes);
  }

  Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory(
      p.join(documents.path, 'grievance_photos'),
    ).create(recursive: true);
  }
}
