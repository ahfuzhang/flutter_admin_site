import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

// flutter_inappwebview has no native implementation for Linux; every other
// native target (Android, iOS, macOS, Windows) is supported.
bool get isEmbeddedBrowserSupported => !Platform.isLinux;

void openInExternalBrowser(String url) {
  unawaited(launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication));
}

class EmbeddedWebView extends StatelessWidget {
  const EmbeddedWebView({super.key, required this.url, this.onLoadError});

  final String url;
  final ValueChanged<String>? onLoadError;

  @override
  Widget build(BuildContext context) {
    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(url)),
      onReceivedError: (controller, request, error) {
        if (request.isForMainFrame ?? true) {
          onLoadError?.call('Failed to load: ${error.description}');
        }
      },
    );
  }
}
