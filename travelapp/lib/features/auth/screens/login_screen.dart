import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';

/// Sign-in screen storing the user's session token in secure storage.
class LoginScreen extends StatefulWidget {
  /// Optional callback invoked after a successful sign-in.
  final VoidCallback? onSignedIn;

  /// Creates a [LoginScreen].
  const LoginScreen({super.key, this.onSignedIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<AuthNotifier>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Sign In'),
      ),
      body: _buildForm(notifier),
    );
  }

  Widget _buildForm(AuthNotifier notifier) {
    final error = notifier.error;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ..._buildFields(),
            if (error != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                _errorMessage(error),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            _buildSubmitButton(notifier.loading),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    return <Widget>[
      TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Email',
          border: OutlineInputBorder(),
        ),
        validator: _validateEmail,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _passwordController,
        obscureText: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => unawaited(_submit()),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          labelText: 'Password',
          border: OutlineInputBorder(),
        ),
        validator: _validatePassword,
      ),
    ];
  }

  Widget _buildSubmitButton(bool loading) {
    return FilledButton(
      onPressed: loading ? null : () => unawaited(_submit()),
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Sign In'),
    );
  }

  String? _validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final ok = await context.read<AuthNotifier>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted || !ok) {
      return;
    }
    final callback = widget.onSignedIn;
    if (callback != null) {
      callback();
    } else {
      await Navigator.of(context).pushReplacementNamed('/catalogue');
    }
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'No internet connection. Please try again.',
    UnauthorizedException(:final message) => message,
    NotFoundException() => 'Authentication service was not found.',
    ClientException(:final message) => message,
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Try again later.',
    BadResponseException(:final message) => 'Invalid response: $message',
  };
}
