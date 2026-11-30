import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n_ext.dart';
import '../state/session_store.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key, this.onSignedIn});

  final VoidCallback? onSignedIn;

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _token = TextEditingController();
  bool _codeSent = false;
  String? _error;
  int _tab = 0;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _token.dispose();
    super.dispose();
  }

  bool get _emailValid =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim());

  Future<void> _sendCode(SessionStore session) async {
    setState(() => _error = null);
    try {
      await session.requestCode(_email.text.trim());
      if (mounted) setState(() => _codeSent = true);
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.signInFailed);
    }
  }

  Future<void> _verify(SessionStore session) async {
    setState(() => _error = null);
    try {
      await session.verifyCode(_code.text.trim());
      widget.onSignedIn?.call();
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.signInFailed);
    }
  }

  Future<void> _signInToken(SessionStore session) async {
    setState(() => _error = null);
    try {
      await session.signInWithToken(_token.text);
      widget.onSignedIn?.call();
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.signInFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionStore>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 0, label: Text(l10n.signInEmailTab)),
            ButtonSegment(value: 1, label: Text(l10n.signInTokenTab)),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: 16),
        if (_tab == 0) ...[
          TextField(
            controller: _email,
            enabled: !_codeSent && !session.busy,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l10n.emailLabel,
              hintText: l10n.emailHint,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_emailValid && !session.busy) _sendCode(session);
            },
          ),
          const SizedBox(height: 12),
          if (!_codeSent)
            FilledButton(
              onPressed: session.busy || !_emailValid
                  ? null
                  : () => _sendCode(session),
              child: Text(l10n.sendCode),
            )
          else ...[
            Text(
              l10n.codeSentTo(_email.text.trim()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _code,
              decoration: InputDecoration(
                labelText: l10n.codeLabel,
                hintText: l10n.codeHint,
              ),
              onSubmitted: (_) {
                if (!session.busy) _verify(session);
              },
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: session.busy ? null : () => _verify(session),
              child: Text(l10n.verifyCode),
            ),
          ],
        ] else ...[
          Text(l10n.tokenHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          TextField(
            controller: _token,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.tokenLabel,
              hintText: l10n.tokenHint,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: session.busy || _token.text.trim().isEmpty
                ? null
                : () => _signInToken(session),
            child: Text(l10n.signIn),
          ),
        ],
        if (session.busy) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
