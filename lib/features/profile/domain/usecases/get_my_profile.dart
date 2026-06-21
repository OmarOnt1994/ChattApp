import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

class GetMyProfileUseCase {
  final ProfileRepository _repository;

  GetMyProfileUseCase(this._repository);

  Future<Profile> call(String userId) {
    return _repository.getUserProfile(userId);
  }
}
