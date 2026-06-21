import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl({required ProfileRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Profile> getUserProfile(String userId) {
    return _remoteDataSource.getUserProfile(userId);
  }

  @override
  Stream<Profile> watchUserProfile(String userId) {
    return _remoteDataSource.watchUserProfile(userId);
  }

  @override
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) {
    return _remoteDataSource.updateUserProfile(userId: userId, data: data);
  }

  @override
  Future<void> updateOnlineStatus({
    required String userId,
    required bool isOnline,
  }) {
    return _remoteDataSource.updateOnlineStatus(userId: userId, isOnline: isOnline);
  }

  @override
  Future<List<Profile>> searchUsers(String query) {
    return _remoteDataSource.searchUsers(query);
  }

  // ✅ Implementar getUserByEmail
  @override
  Future<Profile?> getUserByEmail(String email) async {
    final model = await _remoteDataSource.getUserByEmail(email);
    return model?.toEntity();
  }
}