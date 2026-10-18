import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/ui/l10n.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/validators.dart';
import 'auth_widgets.dart';
import 'session_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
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
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .login(_email.text, _password.text);
      // El router lleva al inicio al cambiar la sesión.
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = describeError(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionControllerProvider);
    final expired = session is SignedOut && session.expired;
    final message = _error ?? (expired ? l10n.authSessionExpired : null);

    return AuthScaffold(
      children: [
        const BrandMark(),
        const SizedBox(height: Space.xxl),
        if (message != null) ...[
          _Banner(message: message, isError: _error != null),
          const SizedBox(height: Space.lg),
        ],
        Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                autofillHints: const [AutofillHints.password],
                validator: Validators.required(l10n),
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.push('/forgot-password'),
            child: Text(l10n.authForgotPassword),
          ),
        ),
        const SizedBox(height: Space.sm),
        PrimaryButton(
          label: l10n.authSignIn,
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: Space.lg),
        AuthSwitchLink(
          prompt: l10n.authNoAccount,
          action: l10n.authCreateOne,
          onPressed: () => context.push('/register'),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isError ? scheme.errorContainer : scheme.secondaryContainer;
    final fg = isError ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.input),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: fg,
            size: 20,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(message, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }
}
