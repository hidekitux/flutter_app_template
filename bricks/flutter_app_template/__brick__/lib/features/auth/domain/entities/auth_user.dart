import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

@freezed
class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    required bool emailVerified,
    String? phoneNumber,
    required DateTime createdAt,
    DateTime? lastSignInAt,
    required List<String> providers,
    Map<String, dynamic>? customClaims,
  }) = _AuthUser;

  const AuthUser._();

  bool get isAnonymous => providers.contains('anonymous');
  bool get hasPassword => providers.contains('password');
  bool get hasGoogle => providers.contains('google.com');
  bool get hasApple => providers.contains('apple.com');
  bool get hasFacebook => providers.contains('facebook.com');
  
  String get initials {
    if (displayName == null || displayName!.isEmpty) {
      return email.substring(0, 1).toUpperCase();
    }
    final parts = displayName!.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName!.substring(0, 1).toUpperCase();
  }
}