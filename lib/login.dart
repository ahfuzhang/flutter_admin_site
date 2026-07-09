import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zstandard/zstandard.dart' deferred as zstandard show Zstandard;

import 'generated/login.pb.dart';
import 'home.dart';
import 'session.dart';

class _EncodedRequestBody {
  const _EncodedRequestBody({
    required this.bytes,
    required this.contentEncoding,
  });

  final Uint8List bytes;
  final String contentEncoding;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.httpClient});

  final http.Client? httpClient;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const _siteUrlKey = 'login.siteUrl';
  static const _userNameKey = 'login.userName';
  static const _passwordKey = 'login.password';
  static const _saveKey = 'login.save';
  static const _sessionKey = 'login.session';
  static const _globalConfigsApiPath = 'api/v1/get_global_configs';
  static const _loginApiPath = 'api/v1/login';
  static const _zstdCompressionLevel = 3;

  final _formKey = GlobalKey<FormState>();
  final _siteUrlController = TextEditingController();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  late final http.Client _httpClient;
  late final bool _ownsHttpClient;

  bool _save = false;
  bool _obscurePassword = true;
  bool _isLoggingIn = false;
  bool _isConnecting = false;
  bool _isConnected = false;
  String _salt = '';
  String _sessionId = '';

  // Web fields are always enabled; non-web requires a successful Connect first.
  bool get _fieldsEnabled => kIsWeb || _isConnected;

  @override
  void initState() {
    super.initState();
    _ownsHttpClient = widget.httpClient == null;
    _httpClient = widget.httpClient ?? http.Client();
    if (kIsWeb) {
      _siteUrlController.text = _webSiteUrlFromBase(Uri.base);
      _loadSavedLogin().then((_) {
        if (mounted) {
          _connect();
        }
      });
    } else {
      _loadSavedLogin();
    }
  }

  Future<void> _loadSavedLogin() async {
    final preferences = await SharedPreferences.getInstance();
    final shouldRestore = preferences.getBool(_saveKey) ?? false;
    final savedSessionId = preferences.getString(_sessionKey) ?? '';

    if (!mounted) {
      return;
    }
    if (!shouldRestore) {
      _sessionId = savedSessionId;
      return;
    }

    setState(() {
      _save = true;
      if (!kIsWeb) {
        _siteUrlController.text = preferences.getString(_siteUrlKey) ?? '';
      }
      _userNameController.text = preferences.getString(_userNameKey) ?? '';
      _passwordController.text = preferences.getString(_passwordKey) ?? '';
      _sessionId = savedSessionId;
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

  Future<void> _connect() async {
    if (_isConnecting) return;

    final baseUrl = _siteUrlController.text.trim();
    if (!kIsWeb && baseUrl.isEmpty) {
      _showError('Please enter site URL');
      return;
    }

    setState(() {
      _isConnecting = true;
      _isConnected = false;
      _salt = '';
      _sessionId = '';
    });
    try {
      await _recordSession('');
      final requestBytes = Uint8List.fromList(
        GetGlobalConfigsRequest(
          userAgent:
              'flutter_admin_site/${kIsWeb ? 'web' : defaultTargetPlatform.name}',
        ).writeToBuffer(),
      );
      final response = await _postProtobuf(_globalConfigsApiPath, requestBytes);

      if (!mounted) return;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        _showError('Connection failed: HTTP ${response.statusCode}');
        return;
      }

      final resp = GetGlobalConfigsResponse.fromBuffer(response.bodyBytes);
      if (resp.code != 0) {
        final message = resp.message.isEmpty ? 'Unknown error' : resp.message;
        _showError('Error ${resp.code}: $message');
        return;
      }

      setState(() {
        _salt = resp.salt;
        _isConnected = true;
      });
    } catch (e) {
      if (!mounted) return;
      _showError('Connection failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isConnecting = false);
      }
    }
  }

  Future<_EncodedRequestBody> _encodeRequestBody(Uint8List requestBytes) async {
    final zstdBytes = await _tryZstdCompress(requestBytes);
    if (zstdBytes != null) {
      return _EncodedRequestBody(bytes: zstdBytes, contentEncoding: 'zstd');
    }

    return _EncodedRequestBody(
      bytes: GZipEncoder().encodeBytes(requestBytes),
      contentEncoding: 'gzip',
    );
  }

  Future<http.Response> _postProtobuf(
    String apiPath,
    Uint8List requestBytes,
  ) async {
    final encodedRequestBody = await _encodeRequestBody(requestBytes);

    return _httpClient.post(
      _apiUri(apiPath),
      headers: {
        'Content-Type': 'application/protobuf',
        'Content-Encoding': encodedRequestBody.contentEncoding,
      },
      body: encodedRequestBody.bytes,
    );
  }

  Future<Uint8List?> _tryZstdCompress(Uint8List requestBytes) async {
    try {
      await zstandard.loadLibrary();
      final zstdBytes = await zstandard.Zstandard().compress(
        requestBytes,
        _zstdCompressionLevel,
      );
      if (zstdBytes == null || !_isZstdFrame(zstdBytes)) {
        return null;
      }
      return zstdBytes;
    } catch (_) {
      return null;
    }
  }

  bool _isZstdFrame(Uint8List bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x28 &&
        bytes[1] == 0xb5 &&
        bytes[2] == 0x2f &&
        bytes[3] == 0xfd;
  }

  Uri _apiUri(String apiPath) {
    final baseUrl = _siteUrlController.text.trim();
    final normalizedBaseUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return Uri.parse(normalizedBaseUrl).resolve(apiPath);
  }

  String _webSiteUrlFromBase(Uri baseUri) {
    var path = baseUri.path;
    if (path.isEmpty) {
      path = '/';
    } else if (!path.endsWith('/')) {
      final lastSlash = path.lastIndexOf('/');
      final lastSegment = path.substring(lastSlash + 1);
      path = lastSegment.contains('.')
          ? (lastSlash >= 0 ? path.substring(0, lastSlash + 1) : '/')
          : '$path/';
      if (path.isEmpty) {
        path = '/';
      }
    }

    return Uri(
      scheme: baseUri.scheme,
      userInfo: baseUri.userInfo,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
      path: path,
    ).toString();
  }

  void _showError(String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    if (_isLoggingIn ||
        !_fieldsEnabled ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (!_isConnected) {
      _showError('Please connect to the server first');
      return;
    }

    setState(() => _isLoggingIn = true);
    try {
      await _persistLogin();

      final requestBytes = Uint8List.fromList(
        LoginRequest(
          userName: _userNameController.text.trim(),
          passwd: _sha256Hex('$_salt${_passwordController.text}'),
        ).writeToBuffer(),
      );
      final response = await _postProtobuf(_loginApiPath, requestBytes);

      if (!mounted) return;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await _recordSession('');
        if (!mounted) return;
        _showError('Login failed: HTTP ${response.statusCode}');
        return;
      }

      final resp = LoginResponse.fromBuffer(response.bodyBytes);
      if (resp.code != 0) {
        await _recordSession('');
        if (!mounted) return;
        final message = resp.message.isEmpty ? 'Unknown error' : resp.message;
        _showError('Error ${resp.code}: $message');
        return;
      }
      if (resp.session.isEmpty) {
        await _recordSession('');
        if (!mounted) return;
        _showError('Login failed: missing session');
        return;
      }

      await _recordSession(resp.session);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HomePage(
            session: AppSession(
              siteUrl: _siteUrlController.text.trim(),
              sessionId: resp.session,
              userName: _userNameController.text.trim(),
              salt: _salt,
            ),
          ),
        ),
      );
    } catch (e) {
      await _recordSession('');
      if (!mounted) return;
      _showError('Login failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoggingIn = false);
      }
    }
  }

  Future<void> _recordSession(String sessionId) async {
    _sessionId = sessionId;
    final sessionIdForRequests = _sessionId;
    final preferences = await SharedPreferences.getInstance();
    if (sessionIdForRequests.isEmpty) {
      await preferences.remove(_sessionKey);
      return;
    }
    await preferences.setString(_sessionKey, sessionIdForRequests);
  }

  String _sha256Hex(String value) =>
      crypto.sha256.convert(utf8.encode(value)).toString();

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label';
    }
    return null;
  }

  @override
  void dispose() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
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
                                    onChanged: (_) {
                                      if (!_isConnected) return;
                                      setState(() {
                                        _isConnected = false;
                                        _salt = '';
                                        _sessionId = '';
                                      });
                                      unawaited(_recordSession(''));
                                    },
                                    validator: (value) =>
                                        _required(value, 'site URL'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 56,
                                  child: FilledButton.tonal(
                                    key: const Key('connectButton'),
                                    onPressed: _isConnecting ? null : _connect,
                                    child: _isConnecting
                                        ? const SizedBox.square(
                                            dimension: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text('Connect'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            key: const Key('userNameField'),
                            controller: _userNameController,
                            enabled: _fieldsEnabled,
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
                            enabled: _fieldsEnabled,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: _fieldsEnabled
                                    ? () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      )
                                    : null,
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
                            onChanged: (_isLoggingIn || !_fieldsEnabled)
                                ? null
                                : (value) =>
                                      setState(() => _save = value ?? false),
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            key: const Key('loginButton'),
                            onPressed: (_isLoggingIn || !_fieldsEnabled)
                                ? null
                                : _login,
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
