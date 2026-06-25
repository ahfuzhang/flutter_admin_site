import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zstandard/zstandard.dart' deferred as zstandard show Zstandard;

import 'package:flutter_admin_site/generated/login.pb.dart';
import 'package:flutter_admin_site/login.dart';
import 'package:flutter_admin_site/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('non-web login controls start disabled', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byKey(const Key('siteUrlField')), findsOneWidget);
    expect(find.byKey(const Key('connectButton')), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('userNameField')))
          .enabled,
      isFalse,
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('passwordField')))
          .enabled,
      isFalse,
    );
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('saveCheckbox')))
          .onChanged,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('loginButton')))
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'connect posts global config protobuf and enables login controls',
    (tester) async {
      http.Request? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response.bytes(
          GetGlobalConfigsResponse(code: 0, salt: 'pepper').writeToBuffer(),
          200,
          headers: {'Content-Type': 'application/protobuf'},
        );
      });

      await tester.pumpWidget(MaterialApp(home: LoginPage(httpClient: client)));
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('siteUrlField')),
        'https://example.test/flutter_admin_web/',
      );
      await tester.tap(find.byKey(const Key('connectButton')));
      await tester.pumpAndSettle();

      final request = capturedRequest;
      expect(request, isNotNull);
      expect(request!.method, 'POST');
      expect(
        request.url.toString(),
        'https://example.test/flutter_admin_web/api/v1/get_global_configs',
      );
      expect(_header(request, 'Content-Type'), 'application/protobuf');
      expect(_header(request, 'Content-Encoding'), anyOf('zstd', 'gzip'));
      expect(_header(request, 'Accept-Encoding'), isNull);
      final requestBodyBytes = await _decodeRequestBody(request);
      expect(
        GetGlobalConfigsRequest.fromBuffer(requestBodyBytes).userAgent,
        isNotEmpty,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('userNameField')))
            .enabled,
        isTrue,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('passwordField')))
            .enabled,
        isTrue,
      );
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const Key('saveCheckbox')))
            .onChanged,
        isNotNull,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('loginButton')))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('login posts hashed password and records session', (
    tester,
  ) async {
    final capturedRequests = <http.Request>[];
    final client = MockClient((request) async {
      capturedRequests.add(request);
      switch (request.url.path) {
        case '/flutter_admin_web/api/v1/get_global_configs':
          return http.Response.bytes(
            GetGlobalConfigsResponse(code: 0, salt: 'pepper').writeToBuffer(),
            200,
            headers: {'Content-Type': 'application/protobuf'},
          );
        case '/flutter_admin_web/api/v1/login':
          return http.Response.bytes(
            LoginResponse(code: 0, session: 'session-123').writeToBuffer(),
            200,
            headers: {'Content-Type': 'application/protobuf'},
          );
      }
      return http.Response('not found', 404);
    });

    await tester.pumpWidget(MaterialApp(home: LoginPage(httpClient: client)));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('siteUrlField')),
      'https://example.test/flutter_admin_web/',
    );
    await tester.tap(find.byKey(const Key('connectButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('userNameField')), 'admin');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(capturedRequests, hasLength(2));
    final loginRequest = capturedRequests.last;
    expect(
      loginRequest.url.toString(),
      'https://example.test/flutter_admin_web/api/v1/login',
    );
    expect(_header(loginRequest, 'Content-Type'), 'application/protobuf');
    expect(_header(loginRequest, 'Content-Encoding'), anyOf('zstd', 'gzip'));

    final loginBodyBytes = await _decodeRequestBody(loginRequest);
    final loginBody = LoginRequest.fromBuffer(loginBodyBytes);
    expect(loginBody.userName, 'admin');
    expect(
      loginBody.passwd,
      crypto.sha256.convert(utf8.encode('peppersecret')).toString(),
    );

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('login.session'), 'session-123');
    expect(find.text('Login successful'), findsOneWidget);
  });

  testWidgets('login failure shows server error', (tester) async {
    final client = MockClient((request) async {
      switch (request.url.path) {
        case '/flutter_admin_web/api/v1/get_global_configs':
          return http.Response.bytes(
            GetGlobalConfigsResponse(code: 0, salt: 'pepper').writeToBuffer(),
            200,
            headers: {'Content-Type': 'application/protobuf'},
          );
        case '/flutter_admin_web/api/v1/login':
          return http.Response.bytes(
            LoginResponse(code: 1, message: 'bad login').writeToBuffer(),
            200,
            headers: {'Content-Type': 'application/protobuf'},
          );
      }
      return http.Response('not found', 404);
    });

    await tester.pumpWidget(MaterialApp(home: LoginPage(httpClient: client)));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('siteUrlField')),
      'https://example.test/flutter_admin_web/',
    );
    await tester.tap(find.byKey(const Key('connectButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('userNameField')), 'admin');
    await tester.enterText(find.byKey(const Key('passwordField')), 'bad');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Error 1: bad login'), findsOneWidget);
  });
}

Future<List<int>> _decodeRequestBody(http.Request request) async {
  switch (_header(request, 'Content-Encoding')) {
    case 'gzip':
      return GZipDecoder().decodeBytes(request.bodyBytes);
    case 'zstd':
      await zstandard.loadLibrary();
      final decompressed = await zstandard.Zstandard().decompress(
        Uint8List.fromList(request.bodyBytes),
      );
      if (decompressed == null) {
        fail('Could not decompress zstd request body');
      }
      return decompressed;
    default:
      fail('Unexpected request body content encoding');
  }
}

String? _header(http.Request request, String name) {
  for (final entry in request.headers.entries) {
    if (entry.key.toLowerCase() == name.toLowerCase()) {
      return entry.value;
    }
  }
  return null;
}
