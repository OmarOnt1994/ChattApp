import '../../domain/repositories/profile_repository.dart';

class UpdateMyProfileUseCase {
  final ProfileRepository _repository;

  UpdateMyProfileUseCase(this._repository);

  Future<void> call({
    required String userId,
    required Map<String, dynamic> data,
  }) {
    return _repository.updateUserProfile(userId: userId, data: data);
  }
}
