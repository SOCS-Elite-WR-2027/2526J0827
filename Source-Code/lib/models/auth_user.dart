import 'dart:convert';

enum AuthProvider { email, google }

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAtIso,
    this.provider = AuthProvider.email,
    this.photoUrl,
    this.googleId,
  });

  final String name;
  final String email;
  final String passwordHash;
  final String createdAtIso;
  final AuthProvider provider;
  final String? photoUrl;
  final String? googleId;

  bool get isGoogleUser => provider == AuthProvider.google;

  String get displayName {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final localPart = email.split('@').first;
    return localPart.replaceAll(RegExp(r'[._-]+'), ' ').trim();
  }

  String get initials {
    final parts = displayName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final providerRaw = json['provider'] as String?;
    return AuthUser(
      name: (json['name'] as String? ?? '').trim(),
      email: (json['email'] as String? ?? '').trim().toLowerCase(),
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAtIso: json['createdAtIso'] as String? ?? '',
      provider: providerRaw == 'google' ? AuthProvider.google : AuthProvider.email,
      photoUrl: json['photoUrl'] as String?,
      googleId: json['googleId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'createdAtIso': createdAtIso,
      'provider': provider.name,
      'photoUrl': photoUrl,
      'googleId': googleId,
    };
  }

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String encodeUsers(List<AuthUser> users) =>
      jsonEncode(users.map((u) => u.toJson()).toList());

  static List<AuthUser> decodeUsers(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => AuthUser.fromJson(e.map((k, v) => MapEntry('$k', v))))
          .where(
            (u) =>
                u.email.isNotEmpty &&
                (u.passwordHash.isNotEmpty || u.isGoogleUser),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}
