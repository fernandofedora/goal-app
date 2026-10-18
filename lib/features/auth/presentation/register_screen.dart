import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/validators.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// Correo al que se envió la verificación; muestra la pantalla de éxito.
  String? _sentTo;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          );
      if (mounted) setState(() => _sentTo = _email.text.trim());
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (_sentTo != null) {
      return AuthScaffold(
        children: [
          EmptyState(
            icon: Icons.mark_email_read_outlined,
            title: l10n.authCheckEmailTitle,
            body: l10n.authCheckEmailBody(_sentTo!),
          ),
          PrimaryButton(
            label: l10n.authBackToLogin,
            onPressed: () => context.go('/login'),
          ),
        ],
      );
    }

    return AuthScaffold(
      showBack: true,
      children: [
        Text(l10n.authRegisterTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: Space.xl),
        Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: l10n.authName,
                controller: _name,
                prefixIcon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: Validators.required(l10n),
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: l10n.authEmail,
                controller: _email,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email(l10n),
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: l10n.authPassword,
                controller: _password,
                prefixIcon: Icons.lock_outline,
                password: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword(l10n),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.xl),
        PrimaryButton(
          label: l10n.authSignUp,
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: Space.lg),
        AuthSwitchLink(
          prompt: l10n.authHaveAccount,
          action: l10n.authSignInLink,
          onPressed: () => context.go('/login'),
        ),
      ],
    );
  }
}
