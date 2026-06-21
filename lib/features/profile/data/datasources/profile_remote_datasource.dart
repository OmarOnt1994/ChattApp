import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getUserProfile(String userId);
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  });
  Stream<ProfileModel> watchUserProfile(String userId);
  Future<void> updateOnlineStatus({
    required String userId,
    required bool isOnline,
  });
  Future<List<ProfileModel>> searchUsers(String query);
  Future<ProfileModel?> getUserByEmail(String email); // ✅ Agregar
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore _firestore;

  ProfileRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<ProfileModel> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        throw Exception('User profile not found');
      }
      return ProfileModel.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Stream<ProfileModel> watchUserProfile(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => ProfileModel.fromFirestore(doc));
  }

  @override
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateOnlineStatus({
    required String userId,
    required bool isOnline,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isOnline': isOnline,
        if (isOnline) 'lastSeenAt': null else 'lastSeenAt': Timestamp.now(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // ✅ Búsqueda por email (parcial)
  @override
  Future<List<ProfileModel>> searchUsers(String query) async {
    if (query.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .where('email', isGreaterThanOrEqualTo: query.toLowerCase())
          .where('email', isLessThan: query.toLowerCase() + '\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => ProfileModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error en searchUsers: $e');
      return [];
    }
  }

  // ✅ Búsqueda por email exacto
  @override
  Future<ProfileModel?> getUserByEmail(String email) async {
    if (email.isEmpty) return null;

    try {
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return ProfileModel.fromFirestore(snapshot.docs.first);
    } catch (e) {
      print('Error en getUserByEmail: $e');
      return null;
    }
  }
}