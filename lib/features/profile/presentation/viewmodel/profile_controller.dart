import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_my_profile.dart';
import '../../domain/usecases/update_my_profile.dart';
import '../../domain/usecases/search_users_use_case.dart'; // ✅ Agregar
import '../../domain/usecases/get_user_by_email_use_case.dart'; // ✅ Agregar

// Providers para inyección de dependencias
final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSourceImpl();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final dataSource = ref.watch(profileRemoteDataSourceProvider);
  return ProfileRepositoryImpl(remoteDataSource: dataSource);
});

final getMyProfileUseCaseProvider = Provider<GetMyProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetMyProfileUseCase(repository);
});

final updateMyProfileUseCaseProvider = Provider<UpdateMyProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return UpdateMyProfileUseCase(repository);
});

// ✅ Provider para SearchUsersUseCase
final searchUsersUseCaseProvider = Provider<SearchUsersUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return SearchUsersUseCase(repository);
});

// ✅ Provider para GetUserByEmailUseCase
final getUserByEmailUseCaseProvider = Provider<GetUserByEmailUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetUserByEmailUseCase(repository);
});

// ✅ Provider para resultados de búsqueda
final searchUsersProvider = FutureProvider.family<List<Profile>, String>((ref, query) {
  final useCase = ref.watch(searchUsersUseCaseProvider);
  return useCase(query);
});

// ✅ Provider para usuario por email
final getUserByEmailProvider = FutureProvider.family<Profile?, String>((ref, email) {
  final useCase = ref.watch(getUserByEmailUseCaseProvider);
  return useCase(email);
});

// Stream provider para ver el perfil del usuario
final myProfileProvider = StreamProvider.family<Profile, String>((ref, userId) {
  final repository = ref.watch(profileRepositoryProvider);
  return repository.watchUserProfile(userId);
});

// State para manejar la actualización del perfil
class ProfileState {
  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final Profile? profile;

  ProfileState({
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.profile,
  });

  ProfileState copyWith({
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    Profile? profile,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage,
      profile: profile ?? this.profile,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final GetMyProfileUseCase _getMyProfileUseCase;
  final UpdateMyProfileUseCase _updateMyProfileUseCase;

  ProfileNotifier({
    required GetMyProfileUseCase getMyProfileUseCase,
    required UpdateMyProfileUseCase updateMyProfileUseCase,
  })  : _getMyProfileUseCase = getMyProfileUseCase,
        _updateMyProfileUseCase = updateMyProfileUseCase,
        super(ProfileState());

  Future<void> getProfile(String userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final profile = await _getMyProfileUseCase(userId);
      state = state.copyWith(isLoading: false, profile: profile);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> updateProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    state = state.copyWith(isUpdating: true, errorMessage: null);
    try {
      await _updateMyProfileUseCase(userId: userId, data: data);
      state = state.copyWith(isUpdating: false);
    } catch (e) {
      state = state.copyWith(
        isUpdating: false,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  final getMyProfileUseCase = ref.watch(getMyProfileUseCaseProvider);
  final updateMyProfileUseCase = ref.watch(updateMyProfileUseCaseProvider);

  return ProfileNotifier(
    getMyProfileUseCase: getMyProfileUseCase,
    updateMyProfileUseCase: updateMyProfileUseCase,
  );
});