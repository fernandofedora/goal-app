import '../../l10n/app_localizations.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

abstract final class Validators {
  static String? Function(String?) required(AppLocalizations l10n) =>
      (value) => (value == null || value.trim().isEmpty)
      ? l10n.validationRequired
      : null;

  static String? Function(String?) email(AppLocalizations l10n) => (value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.validationRequired;
    return _emailPattern.hasMatch(v) ? null : l10n.validationEmail;
  };

  /// Mínimo 8 caracteres (mismo criterio que el reset de la web).
  static String? Function(String?) newPassword(AppLocalizations l10n) =>
      (value) {
        final v = value ?? '';
        if (v.isEmpty) return l10n.validationRequired;
        return v.length < 8 ? l10n.validationPasswordLength : null;
      };

  /// Regla del servidor para `change-password`: 8+ caracteres con minúscula,
  /// mayúscula y número.
  static String? Function(String?) strongPassword(AppLocalizations l10n) =>
      (value) {
        final v = value ?? '';
        if (v.isEmpty) return l10n.validationRequired;
        final ok =
            v.length >= 8 &&
            RegExp('[a-z]').hasMatch(v) &&
            RegExp('[A-Z]').hasMatch(v) &&
            RegExp(r'\d').hasMatch(v);
        return ok ? null : l10n.profilePasswordRule;
      };
}
