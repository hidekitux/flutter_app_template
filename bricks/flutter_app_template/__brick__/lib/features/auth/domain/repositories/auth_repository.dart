import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/features/auth/domain/entities/auth_user.dart';
import 'package:fpdart/fpdart.dart';

abstract class AuthRepository {
  // Authentication state
  Stream<AuthUser?> get authStateChanges;
  Future<Either<Failure, AuthUser?>> getCurrentUser();
  
  // Email/Password authentication
  Future<Either<Failure, AuthUser>> signInWithEmail({
    required String email,
    required String password,
  });
  
  Future<Either<Failure, AuthUser>> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });
  
  // Social authentication
  Future<Either<Failure, AuthUser>> signInWithGoogle();
  Future<Either<Failure, AuthUser>> signInWithApple();
  Future<Either<Failure, AuthUser>> signInAnonymously();
  
  // Account management
  Future<Either<Failure, Unit>> signOut();
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email);
  Future<Either<Failure, Unit>> sendEmailVerification();
  Future<Either<Failure, Unit>> updateProfile({
    String? displayName,
    String? photoUrl,
  });
  Future<Either<Failure, Unit>> updateEmail(String newEmail);
  Future<Either<Failure, Unit>> updatePassword(String newPassword);
  Future<Either<Failure, Unit>> deleteAccount();
  
  // Reauthentication
  Future<Either<Failure, Unit>> reauthenticateWithEmail({
    required String email,
    required String password,
  });
  Future<Either<Failure, Unit>> reauthenticateWithGoogle();
  Future<Either<Failure, Unit>> reauthenticateWithApple();
  
  // Link providers
  Future<Either<Failure, AuthUser>> linkWithGoogle();
  Future<Either<Failure, AuthUser>> linkWithApple();
  Future<Either<Failure, AuthUser>> linkWithEmailPassword({
    required String email,
    required String password,
  });
  
  // Unlink providers
  Future<Either<Failure, AuthUser>> unlinkProvider(String providerId);
}