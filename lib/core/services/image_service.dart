import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  // ✅ Pedir permisos
  Future<bool> requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final storageStatus = await Permission.storage.request();
    return cameraStatus.isGranted && storageStatus.isGranted;
  }

  // ✅ Tomar foto con la cámara
  Future<File?> takePhoto() async {
    try {
      // Pedir permiso de cámara
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        print('❌ Permiso de cámara denegado');
        return null;
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('❌ Error al tomar foto: $e');
      return null;
    }
  }

  // ✅ Seleccionar imagen de la galería
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('❌ Error al seleccionar imagen: $e');
      return null;
    }
  }

  // ✅ Tomar foto con opciones (cámara o galería)
  Future<File?> pickImage({required ImageSource source}) async {
    switch (source) {
      case ImageSource.camera:
        return await takePhoto();
      case ImageSource.gallery:
        return await pickImageFromGallery();
      default:
        return null;
    }
  }
}