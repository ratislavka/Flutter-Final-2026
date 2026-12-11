import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onSignedIn;

  const LoginScreen({super.key, this.onSignedIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _buildFields(notifier),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields(AuthNotifier notifier) {
    final err = notifier.error;
    return [
      Text('Travel Planner', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text(
        'Explore countries offline-first and plan trips against your dates and budget.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 20),
      TextFormField(
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Email'),
        validator: (v) {
          final text = (v ?? '').trim();
          return (text.isEmpty || !text.contains('@'))
              ? 'Enter a valid email.'
              : null;
        },
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _passwordCtrl,
        obscureText: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => unawaited(_submit()),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(labelText: 'Password'),
        validator: (v) => (v ?? '').length < 6 ? 'Minimum 6 characters.' : null,
      ),
      if (err != null) ...[
        const SizedBox(height: 12),
        Text(
          _errorMessage(err),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
      const SizedBox(height: 20),
      FilledButton(
        onPressed: notifier.loading ? null : () => unawaited(_submit()),
        child: notifier.loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Sign In'),
      ),
    ];
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthNotifier>().signIn(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    if (!mounted || !ok) return;
    final onSignedIn = widget.onSignedIn;
    if (onSignedIn != null) {
      onSignedIn();
    } else {
      await Navigator.of(context).pushReplacementNamed(AppRoutes.catalogue);
    }
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'No internet connection.',
    UnauthorizedException(:final message) => message,
    NotFoundException() => 'This resource is gone — go back and retry.',
    ClientException(:final message) => message,
    ServerException(:final statusCode) => 'Server error ($statusCode).',
    BadResponseException() => 'Unexpected server response. Please try again.',
  };
}
