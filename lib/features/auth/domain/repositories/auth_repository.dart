import '../../domain/entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<AppUser?> getCurrentUser();

  Stream<AppUser?> authStateChanges();

  Future<void> updateUserProfile({
    required String displayName,
    String? photoUrl,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> deleteAccount();
}
