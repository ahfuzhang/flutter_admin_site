import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

// Flutter Web has no native webview; embedding is done by registering a
// plain <iframe> as a platform view. This is the standard, dependency-free
// way to show an external page inside a Flutter Web app.
const bool isEmbeddedBrowserSupported = true;

void openInExternalBrowser(String url) {
  web.window.open(url, '_blank');
}

class EmbeddedWebView extends StatefulWidget {
  const EmbeddedWebView({super.key, required this.url, this.onLoadError});

  final String url;
  final ValueChanged<String>? onLoadError;

  @override
  State<EmbeddedWebView> createState() => _EmbeddedWebViewState();
}

class _EmbeddedWebViewState extends State<EmbeddedWebView> {
  static int _nextViewId = 0;
  late final String _viewType = 'link-tab-iframe-${_nextViewId++}';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return web.HTMLIFrameElement()
        ..src = widget.url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
