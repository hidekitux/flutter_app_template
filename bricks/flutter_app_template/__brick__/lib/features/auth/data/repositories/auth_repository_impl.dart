import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:{{package_name}}/core/error/exceptions.dart';
import 'package:{{package_name}}/core/error/failures.dart';
import 'package:{{package_name}}/core/firebase/firebase_config.dart';
import 'package:{{package_name}}/features/auth/domain/entities/auth_user.dart';
import 'package:{{package_name}}/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseConfig.auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;
      return _mapFirebaseUserToAuthUser(user);
    });
  }

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Right(null);
      
      await user.reload();
      final refreshedUser = _firebaseAuth.currentUser;
      if (refreshedUser == null) return const Right(null);
      
      return Right(_mapFirebaseUserToAuthUser(refreshedUser));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user == null) {
        return const Left(AuthFailure('Sign in failed'));
      }
      
      // Log Analytics event
      await FirebaseConfig.logEvent(
        name: 'login',
        parameters: {'method': 'email'},
      );
      
      return Right(_mapFirebaseUserToAuthUser(credential.user!));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user == null) {
        return const Left(AuthFailure('Sign up failed'));
      }
      
      if (displayName != null) {
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
      }
      
      await credential.user!.sendEmailVerification();
      
      // Log Analytics event
      await FirebaseConfig.logEvent(
        name: 'sign_up',
        parameters: {'method': 'email'},
      );
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after sign up'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(AuthFailure('Google sign in was cancelled'));
      }
      
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      
      if (userCredential.user == null) {
        return const Left(AuthFailure('Google sign in failed'));
      }
      
      // Log Analytics event
      await FirebaseConfig.logEvent(
        name: 'login',
        parameters: {'method': 'google'},
      );
      
      return Right(_mapFirebaseUserToAuthUser(userCredential.user!));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      
      final userCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
      
      if (userCredential.user == null) {
        return const Left(AuthFailure('Apple sign in failed'));
      }
      
      // Update display name if provided by Apple
      if (appleCredential.givenName != null || appleCredential.familyName != null) {
        final displayName = '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'.trim();
        if (displayName.isNotEmpty) {
          await userCredential.user!.updateDisplayName(displayName);
          await userCredential.user!.reload();
        }
      }
      
      // Log Analytics event
      await FirebaseConfig.logEvent(
        name: 'login',
        parameters: {'method': 'apple'},
      );
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after Apple sign in'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Left(AuthFailure('Apple sign in was cancelled'));
      }
      return Left(AuthFailure(e.message));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInAnonymously() async {
    try {
      final credential = await _firebaseAuth.signInAnonymously();
      
      if (credential.user == null) {
        return const Left(AuthFailure('Anonymous sign in failed'));
      }
      
      // Log Analytics event
      await FirebaseConfig.logEvent(
        name: 'login',
        parameters: {'method': 'anonymous'},
      );
      
      return Right(_mapFirebaseUserToAuthUser(credential.user!));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'logout');
      
      return const Right(unit);
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'password_reset_request');
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      await user.sendEmailVerification();
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'email_verification_sent');
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      
      if (photoUrl != null) {
        await user.updatePhotoURL(photoUrl);
      }
      
      await user.reload();
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'profile_updated');
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateEmail(String newEmail) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      await user.verifyBeforeUpdateEmail(newEmail);
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'email_update_requested');
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updatePassword(String newPassword) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      await user.updatePassword(newPassword);
      
      // Log Analytics event
      await FirebaseConfig.logEvent(name: 'password_updated');
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      // Log Analytics event before deletion
      await FirebaseConfig.logEvent(name: 'account_deleted');
      
      await user.delete();
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reauthenticateWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      
      await user.reauthenticateWithCredential(credential);
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reauthenticateWithGoogle() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(AuthFailure('Google reauthentication was cancelled'));
      }
      
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      await user.reauthenticateWithCredential(credential);
      
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reauthenticateWithApple() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      
      await user.reauthenticateWithCredential(oauthCredential);
      
      return const Right(unit);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Left(AuthFailure('Apple reauthentication was cancelled'));
      }
      return Left(AuthFailure(e.message));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> linkWithGoogle() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return const Left(AuthFailure('Google linking was cancelled'));
      }
      
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      await user.linkWithCredential(credential);
      await user.reload();
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after linking'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> linkWithApple() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      
      await user.linkWithCredential(oauthCredential);
      await user.reload();
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after linking'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const Left(AuthFailure('Apple linking was cancelled'));
      }
      return Left(AuthFailure(e.message));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> linkWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      
      await user.linkWithCredential(credential);
      await user.reload();
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after linking'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> unlinkProvider(String providerId) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return const Left(AuthFailure('No user signed in'));
      }
      
      await user.unlink(providerId);
      await user.reload();
      
      final updatedUser = _firebaseAuth.currentUser;
      if (updatedUser == null) {
        return const Left(AuthFailure('Failed to get user after unlinking'));
      }
      
      return Right(_mapFirebaseUserToAuthUser(updatedUser));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapFirebaseAuthException(e)));
    } catch (e) {
      return Left(AuthFailure(e.toString()));
    }
  }

  AuthUser _mapFirebaseUserToAuthUser(User user) {
    return AuthUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      phoneNumber: user.phoneNumber,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
      lastSignInAt: user.metadata.lastSignInTime,
      providers: user.providerData.map((p) => p.providerId).toList(),
      customClaims: null, // Custom claims would need to be fetched from ID token
    );
  }

  String _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'Email is already registered';
      case 'operation-not-allowed':
        return 'This operation is not allowed';
      case 'weak-password':
        return 'Password is too weak';
      case 'requires-recent-login':
        return 'Please sign in again to complete this action';
      case 'credential-already-in-use':
        return 'This credential is already associated with another account';
      case 'invalid-credential':
        return 'Invalid credential provided';
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email but different sign-in credentials';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return e.message ?? 'An authentication error occurred';
    }
  }
}