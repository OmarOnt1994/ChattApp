import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.uid,
    required super.displayName,
    required super.email,
    super.photoUrl,
    super.bio,
    super.phone,
    super.isOnline = false,
    super.lastSeenAt,
    required super.createdAt,
    super.updatedAt,
  });

  Profile toEntity() {
    return Profile(
      uid: uid,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      bio: bio,
      phone: phone,
      isOnline: isOnline,
      lastSeenAt: lastSeenAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory ProfileModel.fromEntity(Profile profile) {
    return ProfileModel(
      uid: profile.uid,
      displayName: profile.displayName,
      email: profile.email,
      photoUrl: profile.photoUrl,
      bio: profile.bio,
      phone: profile.phone,
      isOnline: profile.isOnline,
      lastSeenAt: profile.lastSeenAt,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );
  }

  factory ProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return ProfileModel(
      uid: doc.id,
      // ✅ Usar valores por defecto si son null
      displayName: data['displayName'] as String? ?? 'Usuario',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      bio: data['bio'] as String?,
      phone: data['phone'] as String?,
      isOnline: data['isOnline'] as bool? ?? false,
      lastSeenAt: data['lastSeenAt'] != null 
          ? (data['lastSeenAt'] as Timestamp).toDate() 
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'phone': phone,
      'isOnline': isOnline,
      'lastSeenAt': lastSeenAt != null ? Timestamp.fromDate(lastSeenAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}