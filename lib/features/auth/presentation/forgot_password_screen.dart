import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/validators.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

/// Pide el correo y dispara `POST /auth/reset-start`. El enlace del correo
/// abre la web para elegir la nueva contraseña (deep links: backlog).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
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
      await ref.read(authRepositoryProvider).startPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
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

    if (_sent) {
      return AuthScaffold(
        children: [
          EmptyState(
            icon: Icons.mark_email_read_outlined,
            title: l10n.authCheckEmailTitle,
            body: l10n.authResetSent,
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
        Text(l10n.authResetTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: Space.sm),
        Text(
          l10n.authResetBody,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Space.xl),
        Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: AppTextField(
            label: l10n.authEmail,
            controller: _email,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            validator: Validators.email(l10n),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(height: Space.xl),
        PrimaryButton(
          label: l10n.authSendResetLink,
          loading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
