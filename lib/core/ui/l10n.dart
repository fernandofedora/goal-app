import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../features/auth/data/auth_repository.dart';
import '../network/api_exception.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Error de validación con un mensaje ya traducido, listo para mostrar.
class UserFacingException implements Exception {
  const UserFacingException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Texto para mostrar al usuario a partir de cualquier error.
String describeError(BuildContext context, Object error) {
  final l10n = context.l10n;
  if (error is UserFacingException) return error.message;
  if (error is AuthException) {
    return switch (error.error) {
      AuthError.invalidCredentials => l10n.errorInvalidCredentials,
      AuthError.emailNotVerified => l10n.errorEmailNotVerified,
      AuthError.accountDisabled => l10n.errorAccountDisabled,
      AuthError.emailTaken => l10n.errorEmailTaken,
    };
  }
  final api = ApiException.from(error);
  return switch (api.kind) {
    ApiErrorKind.network => l10n.errorNetwork,
    ApiErrorKind.timeout => l10n.errorTimeout,
    ApiErrorKind.server => l10n.errorServer,
    ApiErrorKind.badRequest ||
    ApiErrorKind.forbidden ||
    ApiErrorKind.notFound => api.message ?? l10n.errorUnknown,
    ApiErrorKind.unauthorized || ApiErrorKind.unknown => l10n.errorUnknown,
  };
}
