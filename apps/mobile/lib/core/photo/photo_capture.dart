import 'package:image_picker/image_picker.dart';

/// Photo capture: gallery first, camera after (permission-gated).
class PhotoCapture {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickGallery() async {
    try {
      final f = await _picker.pickImage(
          source: ImageSource.gallery, maxWidth: 1600);
      return f?.path;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> takePhoto() async {
    try {
      final f = await _picker.pickImage(
          source: ImageSource.camera, maxWidth: 1600);
      return f?.path;
    } catch (_) {
      return null;
    }
  }
}
