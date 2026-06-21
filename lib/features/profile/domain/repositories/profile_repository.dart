import '../entities/profile.dart';

abstract class ProfileRepository {
  Future<Profile> getUserProfile(String userId);
  Stream<Profile> watchUserProfile(String userId);
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  });
  Future<void> updateOnlineStatus({
    required String userId,
    required bool isOnline,
  });
  Future<List<Profile>> searchUsers(String query);
  Future<Profile?> getUserByEmail(String email); // ✅ Agregar
}
