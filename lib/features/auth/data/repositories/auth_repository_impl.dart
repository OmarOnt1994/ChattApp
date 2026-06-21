import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/app_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    FirebaseFirestore? firestore,
  })  : _remoteDataSource = remoteDataSource,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<AppUser?> authStateChanges() {
    return _remoteDataSource.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          return AppUserModel.fromFirestore(userDoc);
        }
      } catch (e) {
        // Fallback a datos de Firebase Auth
      }
      return AppUserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        createdAt: user.metadata.creationTime ?? DateTime.now(),
        isOnline: true,
      );
    });
  }

  @override
  Future<void> deleteAccount() {
    return _remoteDataSource.deleteAccount();
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final remoteUser = await _remoteDataSource.getCurrentUser();
    if (remoteUser == null) return null;

    try {
      final userDoc = await _firestore.collection('users').doc(remoteUser.uid).get();
      if (userDoc.exists) {
        return AppUserModel.fromFirestore(userDoc);
      }
    } catch (e) {
      // Fallback a remoteUser
    }
    return remoteUser;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _remoteDataSource.sendPasswordResetEmail(email);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final appUser = await _remoteDataSource.signIn(
      email: email,
      password: password,
    );

    // Guardar/actualizar usuario en Firestore
    await _firestore.collection('users').doc(appUser.uid).set(
          appUser.toFirestore(),
          SetOptions(merge: true),
        );

    return appUser;
  }

  @override
  Future<void> signOut() {
    return _remoteDataSource.signOut();
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final appUser = await _remoteDataSource.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );

    // Guardar usuario en Firestore
    await _firestore.collection('users').doc(appUser.uid).set(
          appUser.toFirestore(),
        );

    return appUser;
  }

  @override
  Future<void> updateUserProfile({
    required String displayName,
    String? photoUrl,
  }) async {
    await _remoteDataSource.updateUserProfile(
      displayName: displayName,
      photoUrl: photoUrl,
    );

    // Actualizar en Firestore
    final user = await _remoteDataSource.getCurrentUser();
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'displayName': displayName,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });
    }
  }
}
