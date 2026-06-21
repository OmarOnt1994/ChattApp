import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ✅ Subir imagen de chat
  Future<String> uploadChatImage({
    required String chatId,
    required File imageFile,
  }) async {
    try {
      final fileName = '${const Uuid().v4()}.jpg';
      final ref = _storage
          .ref()
          .child('chats')
          .child(chatId)
          .child('images')
          .child(fileName);

      // Comprimir imagen antes de subir (opcional)
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('❌ Error subiendo imagen: $e');
      rethrow;
    }
  }

  // ✅ Subir imagen de perfil (para usuarios)
  Future<String> uploadProfileImage({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final ref = _storage
          .ref()
          .child('profiles')
          .child(userId)
          .child('profile.jpg');

      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('❌ Error subiendo imagen de perfil: $e');
      rethrow;
    }
  }
}