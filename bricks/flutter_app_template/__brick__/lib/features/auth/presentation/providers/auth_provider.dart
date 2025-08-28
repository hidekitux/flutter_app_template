import 'package:{{package_name}}/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:{{package_name}}/features/auth/domain/entities/auth_user.dart';
import 'package:{{package_name}}/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl();
}

@riverpod
Stream<AuthUser?> authStateChanges(AuthStateChangesRef ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
}

@riverpod
Future<AuthUser?> currentUser(CurrentUserRef ref) async {
  final repository = ref.watch(authRepositoryProvider);
  final result = await repository.getCurrentUser();
  return result.fold(
    (failure) => null,
    (user) => user,
  );
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<AuthState> build() async {
    final repository = ref.watch(authRepositoryProvider);
    
    // Listen to auth state changes
    repository.authStateChanges.listen((user) {
      if (user != null) {
        state = AsyncData(AuthState.authenticated(user));
      } else {
        state = const AsyncData(AuthState.unauthenticated());
      }
    });
    
    // Get initial user
    final result = await repository.getCurrentUser();
    return result.fold(
      (failure) => const AuthState.unauthenticated(),
      (user) => user != null 
          ? AuthState.authenticated(user)
          : const AuthState.unauthenticated(),
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signInWithEmail(
      email: email,
      password: password,
    );
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (user) => state = AsyncData(AuthState.authenticated(user)),
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (user) => state = AsyncData(AuthState.authenticated(user)),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signInWithGoogle();
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (user) => state = AsyncData(AuthState.authenticated(user)),
    );
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signInWithApple();
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (user) => state = AsyncData(AuthState.authenticated(user)),
    );
  }

  Future<void> signInAnonymously() async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signInAnonymously();
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (user) => state = AsyncData(AuthState.authenticated(user)),
    );
  }

  Future<void> signOut() async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signOut();
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (_) => state = const AsyncData(AuthState.unauthenticated()),
    );
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.sendPasswordResetEmail(email);
    
    return result.fold(
      (failure) => false,
      (_) => true,
    );
  }

  Future<bool> sendEmailVerification() async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.sendEmailVerification();
    
    return result.fold(
      (failure) => false,
      (_) => true,
    );
  }

  Future<bool> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.updateProfile(
      displayName: displayName,
      photoUrl: photoUrl,
    );
    
    if (result.isRight()) {
      // Refresh user data
      final userResult = await repository.getCurrentUser();
      userResult.fold(
        (failure) => null,
        (user) {
          if (user != null) {
            state = AsyncData(AuthState.authenticated(user));
          }
        },
      );
    }
    
    return result.fold(
      (failure) => false,
      (_) => true,
    );
  }

  Future<bool> deleteAccount() async {
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.deleteAccount();
    
    result.fold(
      (failure) => state = AsyncError(failure, StackTrace.current),
      (_) => state = const AsyncData(AuthState.unauthenticated()),
    );
    
    return result.fold(
      (failure) => false,
      (_) => true,
    );
  }
}

/// Authentication state
sealed class AuthState {
  const AuthState();
  
  const factory AuthState.authenticated(AuthUser user) = AuthenticatedState;
  const factory AuthState.unauthenticated() = UnauthenticatedState;
}

class AuthenticatedState extends AuthState {
  final AuthUser user;
  
  const AuthenticatedState(this.user);
}

class UnauthenticatedState extends AuthState {
  const UnauthenticatedState();
}