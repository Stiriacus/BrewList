import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/theme.dart';
import '../../data/auth.dart';
import '../../data/settings_sync.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';

/// Lässt die App erst nach Anmeldung zu, wenn der Server ein Passwort hat.
class LoginGate extends ConsumerWidget {
  const LoginGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(accessProvider)) {
    AsyncData(value: Access.loginRequired) => Overlay.wrap(child: const LoginScreen()),
    AsyncData() => _Synced(child: child),
    _ => ColoredBox(color: KColors.background, child: const Center(child: CircularProgressIndicator())),
  };
}

/// Hält die gemeinsamen Einstellungen aktuell, sobald der Zugriff erlaubt ist.
class _Synced extends ConsumerWidget {
  const _Synced({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsSyncProvider);
    return child;
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _password = TextEditingController();
  bool _busy = false;
  bool _visible = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.isEmpty || _busy) return;
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accessProvider.notifier).login(_password.text);
    } catch (e) {
      final status = e is ClientException ? e.statusCode : 0;
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (status) {
          400 => l.loginWrongPassword,
          429 => l.loginTooManyAttempts,
          _ => l.loginFailed,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: KColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SvgPicture.asset(themedAsset('assets/images/logo_mark.svg'), height: 84),
                  const SizedBox(height: 16),
                  Text('BrewList', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _password,
                    autofocus: true,
                    obscureText: !_visible,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l.loginPassword,
                      errorText: _error,
                      errorMaxLines: 3,
                      suffixIcon: IconButton(
                        tooltip: _visible ? l.loginHidePassword : l.loginShowPassword,
                        icon: Icon(_visible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _visible = !_visible),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l.loginSubmit),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
