import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/validators.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Nombre, correo y cambio de contraseña. Idioma, tema y moneda se cambian
/// desde la pestaña "Más".
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _profileKey = GlobalKey<FormState>();
  final _passwordKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: ref.read(currentUserProvider)?.name,
  );
  late final _email = TextEditingController(
    text: ref.read(currentUserProvider)?.email,
  );
  final _emailPassword = TextEditingController();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  bool _savingProfile = false;
  bool _savingPassword = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _emailPassword,
      _currentPassword,
      _newPassword,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _emailChanged =>
      _email.text.trim() != (ref.read(currentUserProvider)?.email ?? '');

  Future<void> _saveProfile() async {
    if (!_profileKey.currentState!.validate()) return;
    setState(() => _savingProfile = true);
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateProfile(
            name: _name.text,
            email: _email.text,
            currentPassword: _emailChanged ? _emailPassword.text : null,
          );
      await ref.read(sessionControllerProvider.notifier).updateUser(updated);
      _emailPassword.clear();
      if (mounted) showInfoSnackBar(context, context.l10n.profileSaved);
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_passwordKey.currentState!.validate()) return;
    setState(() => _savingPassword = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: _currentPassword.text,
            newPassword: _newPassword.text,
          );
      _currentPassword.clear();
      _newPassword.clear();
      if (mounted) {
        showInfoSnackBar(context, context.l10n.profilePasswordChanged);
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moreProfile)),
      body: ListView(
        padding: const EdgeInsets.all(Space.gutter),
        children: [
          Form(
            key: _profileKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.profileName,
                  controller: _name,
                  prefixIcon: Icons.person_outline,
                  validator: Validators.required(l10n),
                ),
                const SizedBox(height: Space.md),
                StatefulBuilder(
                  builder: (context, setLocal) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: l10n.profileEmail,
                          prefixIcon: const Icon(Icons.mail_outline),
                        ),
                        validator: Validators.email(l10n),
                        onChanged: (_) => setLocal(() {}),
                      ),
                      if (_emailChanged) ...[
                        const SizedBox(height: Space.md),
                        AppTextField(
                          label: l10n.profileCurrentPassword,
                          controller: _emailPassword,
                          prefixIcon: Icons.lock_outline,
                          password: true,
                          validator: Validators.required(l10n),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: Space.xs,
                            left: Space.md,
                          ),
                          child: Text(
                            l10n.profileCurrentPasswordHint,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: Space.lg),
                PrimaryButton(
                  label: l10n.commonSave,
                  loading: _savingProfile,
                  onPressed: _saveProfile,
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.xxl),
          Text(l10n.profileChangePassword, style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.md),
          Form(
            key: _passwordKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.profileCurrentPassword,
                  controller: _currentPassword,
                  prefixIcon: Icons.lock_outline,
                  password: true,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.required(l10n),
                ),
                const SizedBox(height: Space.md),
                AppTextField(
                  label: l10n.profileNewPassword,
                  controller: _newPassword,
                  prefixIcon: Icons.key_outlined,
                  password: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.strongPassword(l10n),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: Space.xs, left: Space.md),
                  child: Text(
                    l10n.profilePasswordRule,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: Space.lg),
                OutlinedButton(
                  onPressed: _savingPassword ? null : _changePassword,
                  child: _savingPassword
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.profileChangePassword),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
