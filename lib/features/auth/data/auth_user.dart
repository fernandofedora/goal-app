/// Usuario autenticado. Lo devuelven `POST /auth/login` (sin `currency` ni
/// `language`) y `GET /user/me` (completo).
class AuthUser {
  const AuthUser({
    required this.publicId,
    required this.name,
    required this.email,
    this.isSuperAdmin = false,
    this.canAccessInvestments = false,
    this.currency,
    this.language,
  });

  final String publicId;
  final String name;
  final String email;
  final bool isSuperAdmin;
  final bool canAccessInvestments;
  final String? currency;
  final String? language;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    publicId: json['publicId'] as String,
    name: (json['name'] as String?) ?? '',
    email: (json['email'] as String?) ?? '',
    isSuperAdmin: json['isSuperAdmin'] == true,
    canAccessInvestments: json['canAccessInvestments'] == true,
    currency: json['currency'] as String?,
    language: json['language'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'publicId': publicId,
    'name': name,
    'email': email,
    'isSuperAdmin': isSuperAdmin,
    'canAccessInvestments': canAccessInvestments,
    'currency': currency,
    'language': language,
  };

  /// Combina con datos más recientes del servidor sin perder los que
  /// la respuesta no trae.
  AuthUser merge(AuthUser other) => AuthUser(
    publicId: other.publicId,
    name: other.name.isNotEmpty ? other.name : name,
    email: other.email.isNotEmpty ? other.email : email,
    isSuperAdmin: other.isSuperAdmin,
    canAccessInvestments: other.canAccessInvestments,
    currency: other.currency ?? currency,
    language: other.language ?? language,
  );

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}
