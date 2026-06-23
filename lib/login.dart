import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _siteUrlKey = 'login.siteUrl';
  static const _userNameKey = 'login.userName';
  static const _passwordKey = 'login.password';
  static const _saveKey = 'login.save';

  final _formKey = GlobalKey<FormState>();
  final _siteUrlController = TextEditingController();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _save = false;
  bool _obscurePassword = true;
  bool _isLoggingIn = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _siteUrlController.text = Uri.base.origin;
    }
    _loadSavedLogin();
  }

  Future<void> _loadSavedLogin() async {
    final preferences = await SharedPreferences.getInstance();
    final shouldRestore = preferences.getBool(_saveKey) ?? false;

    if (!mounted || !shouldRestore) {
      return;
    }

    setState(() {
      _save = true;
      if (!kIsWeb) {
        _siteUrlController.text = preferences.getString(_siteUrlKey) ?? '';
      }
      _userNameController.text = preferences.getString(_userNameKey) ?? '';
      _passwordController.text = preferences.getString(_passwordKey) ?? '';
    });
  }

  Future<void> _persistLogin() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_saveKey, _save);

    if (_save) {
      await Future.wait([
        preferences.setString(_siteUrlKey, _siteUrlController.text.trim()),
        preferences.setString(_userNameKey, _userNameController.text.trim()),
        preferences.setString(_passwordKey, _passwordController.text),
      ]);
      return;
    }

    await Future.wait([
      preferences.remove(_siteUrlKey),
      preferences.remove(_userNameKey),
      preferences.remove(_passwordKey),
    ]);
  }

  Future<void> _login() async {
    if (_isLoggingIn || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isLoggingIn = true);
    try {
      await _persistLogin();

      // TODO: Send the login request to _siteUrlController.text here.
      // Username: _userNameController.text.trim()
      // Password: _passwordController.text
    } finally {
      if (mounted) {
        setState(() => _isLoggingIn = false);
      }
    }
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label';
    }
    return null;
  }

  @override
  void dispose() {
    _siteUrlController.dispose();
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 56,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Flutter Admin',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 32),
                          if (!kIsWeb) ...[
                            TextFormField(
                              key: const Key('siteUrlField'),
                              controller: _siteUrlController,
                              decoration: const InputDecoration(
                                labelText: 'Site URL',
                                hintText: 'https://example.com',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.link),
                              ),
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.url],
                              validator: (value) =>
                                  _required(value, 'site URL'),
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            key: const Key('userNameField'),
                            controller: _userNameController,
                            decoration: const InputDecoration(
                              labelText: 'User Name',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.username],
                            validator: (value) => _required(value, 'user name'),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('passwordField'),
                            controller: _passwordController,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: (value) => _required(value, 'password'),
                            onFieldSubmitted: (_) => _login(),
                          ),
                          const SizedBox(height: 8),
                          CheckboxListTile(
                            key: const Key('saveCheckbox'),
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text('Save'),
                            value: _save,
                            onChanged: _isLoggingIn
                                ? null
                                : (value) =>
                                      setState(() => _save = value ?? false),
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            key: const Key('loginButton'),
                            onPressed: _isLoggingIn ? null : _login,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: _isLoggingIn
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Login'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
