import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_state_changes.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up.dart';
// ✅ Ruta corregida para el servicio de biometría
import '../../../../core/services/biometric_service.dart';

// Providers para inyección de dependencias
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: dataSource);
});

// ✅ Provider para el servicio de biometría
final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignInUseCase(repository);
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignUpUseCase(repository);
});

final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignOutUseCase(repository);
});

final authStateChangesUseCaseProvider = Provider<AuthStateChangesUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthStateChangesUseCase(repository);
});

// Stream provider para el estado de autenticación
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final useCase = ref.watch(authStateChangesUseCaseProvider);
  return useCase();
});

// Future provider para sign in
final signInProvider = FutureProvider.family<AppUser, ({String email, String password})>((ref, params) async {
  final useCase = ref.watch(signInUseCaseProvider);
  return await useCase(email: params.email, password: params.password);
});

// Future provider para sign up
final signUpProvider = FutureProvider.family<AppUser, ({String email, String password, String displayName})>((ref, params) async {
  final useCase = ref.watch(signUpUseCaseProvider);
  return await useCase(
    email: params.email,
    password: params.password,
    displayName: params.displayName,
  );
});

// State notifier para manejar el estado del formulario de login
class AuthFormState {
  final bool isLoading;
  final String? errorMessage;
  final AppUser? user;
  final bool isBiometricAvailable;

  AuthFormState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
    this.isBiometricAvailable = false,
  });

  AuthFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppUser? user,
    bool? isBiometricAvailable,
  }) {
    return AuthFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      user: user ?? this.user,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
    );
  }
}

class AuthFormNotifier extends StateNotifier<AuthFormState> {
  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final SignOutUseCase _signOutUseCase;
  final BiometricService _biometricService;

  AuthFormNotifier({
    required SignInUseCase signInUseCase,
    required SignUpUseCase signUpUseCase,
    required SignOutUseCase signOutUseCase,
    required BiometricService biometricService,
  })  : _signInUseCase = signInUseCase,
        _signUpUseCase = signUpUseCase,
        _signOutUseCase = signOutUseCase,
        _biometricService = biometricService,
        super(AuthFormState());

  // ✅ Verificar disponibilidad de biometría al iniciar (CON PRINTS)
  Future<void> checkBiometricAvailability() async {
    final isAvailable = await _biometricService.isBiometricAvailable();
    final credentials = await _biometricService.getCredentials();
    final hasCredentials = credentials['email'] != null && credentials['password'] != null;
    
    // ✅ Prints para depuración
    print('🔍 Biometría disponible: $isAvailable');
    print('🔍 Credenciales guardadas: $hasCredentials');
    print('🔍 Email: ${credentials['email']}');
    
    state = state.copyWith(
      isBiometricAvailable: isAvailable && hasCredentials,
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
    bool saveCredentials = false,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _signInUseCase(email: email, password: password);
      
      // ✅ Si el usuario quiere guardar credenciales
      if (saveCredentials) {
        await _biometricService.saveCredentials(email, password);
        print('✅ Credenciales guardadas para: $email');
        // Actualizar disponibilidad de biometría
        await checkBiometricAvailability();
      }
      
      state = state.copyWith(isLoading: false, user: user);
    } catch (e) {
      print('❌ Error al iniciar sesión: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await _signUpUseCase(
        email: email,
        password: password,
        displayName: displayName,
      );
      state = state.copyWith(isLoading: false, user: user);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      await _signOutUseCase();
      // ✅ Eliminar credenciales guardadas al cerrar sesión
      await _biometricService.clearCredentials();
      print('🔓 Credenciales eliminadas');
      state = AuthFormState();
      // ✅ Verificar disponibilidad nuevamente
      await checkBiometricAvailability();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  // ✅ NUEVO: Iniciar sesión con huella
  Future<void> signInWithBiometrics() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      // 1. Verificar que la biometría está disponible
      final isAvailable = await _biometricService.isBiometricAvailable();
      if (!isAvailable) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Biometría no disponible',
        );
        return;
      }

      // 2. Solicitar autenticación biométrica
      final isAuthenticated = await _biometricService.authenticateWithBiometrics();
      if (!isAuthenticated) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Autenticación fallida',
        );
        return;
      }

      // 3. Obtener las credenciales guardadas
      final credentials = await _biometricService.getCredentials();
      final email = credentials['email'];
      final password = credentials['password'];
      
      if (email == null || password == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No se encontraron credenciales guardadas',
        );
        return;
      }

      // 4. Iniciar sesión con Firebase
      final user = await _signInUseCase(email: email, password: password);
      state = state.copyWith(user: user, isLoading: false);
      
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final authFormProvider = StateNotifierProvider<AuthFormNotifier, AuthFormState>((ref) {
  final signInUseCase = ref.watch(signInUseCaseProvider);
  final signUpUseCase = ref.watch(signUpUseCaseProvider);
  final signOutUseCase = ref.watch(signOutUseCaseProvider);
  final biometricService = ref.watch(biometricServiceProvider);

  return AuthFormNotifier(
    signInUseCase: signInUseCase,
    signUpUseCase: signUpUseCase,
    signOutUseCase: signOutUseCase,
    biometricService: biometricService,
  );
});