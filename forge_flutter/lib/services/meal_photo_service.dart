import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local-only meal photo storage.
///
/// Photos are saved under `<app docs>/meal_photos/<timestamp>.jpg`. We never
/// upload them anywhere — there is no backend. The path returned by
/// [pickAndSave] is what gets stored on the [MealModel.photoPath] field.
class MealPhotoService {
  MealPhotoService();

  final _picker = ImagePicker();

  /// Pick an image (camera or gallery based on [fromCamera]) and copy it
  /// into the app's documents directory. Returns the absolute path of the
  /// saved file, or null if the user cancelled.
  Future<String?> pickAndSave({required bool fromCamera}) async {
    final xFile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (xFile == null) return null;
    return _persist(xFile);
  }

  /// Persist a temporary [XFile] into the app's documents directory and
  /// return the new absolute path.
  Future<String> _persist(XFile xFile) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'meal_photos'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext = p.extension(xFile.path).toLowerCase();
    final ext_ =
        (ext == '.jpg' || ext == '.jpeg' || ext == '.png') ? ext : '.jpg';
    final dest = p.join(dir.path, 'meal_$timestamp$ext_');
    await File(xFile.path).copy(dest);
    return dest;
  }

  /// Delete a previously-saved photo file. Silently ignores missing files.
  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (file.existsSync()) {
      try {
        await file.delete();
      } catch (_) {
        // Best-effort cleanup — ignore errors.
      }
    }
  }
}

final mealPhotoServiceProvider =
    Provider<MealPhotoService>((ref) => MealPhotoService());
