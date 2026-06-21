import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class SearchUsersUseCase {
  final ProfileRepository _repository;

  SearchUsersUseCase(this._repository);

  Future<List<Profile>> call(String query) {
    return _repository.searchUsers(query);
  }
}