import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class GetUserByEmailUseCase {
  final ProfileRepository _repository;

  GetUserByEmailUseCase(this._repository);

  Future<Profile?> call(String email) {
    return _repository.getUserByEmail(email);
  }
}