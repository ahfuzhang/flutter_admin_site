import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'link_tab_view_web.dart'
    if (dart.library.io) 'link_tab_view_native.dart'
    as platform;

void openInExternalBrowser(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return;
  platform.openInExternalBrowser(uri.toString());
}

// Content of a tab whose menu link points at an external URL: embeds the
// page inside the tab (an <iframe> on Web, a native webview elsewhere), with
// a small toolbar that always offers a one-click escape hatch to the system
// browser.
//
// On the Web target this is a real <iframe>, so any site that sends
// X-Frame-Options / CSP frame-ancestors (google.com among them) will refuse
// to render inside it and the tab will look blank -- this is the target
// site's own policy, enforced by the browser before any of our code runs, so
// it cannot be detected or worked around from JS/Dart. Native builds
// (Android/iOS/macOS/Windows) load the URL as the WebView's own top-level
// navigation rather than a frame, so that restriction does not apply there.
class LinkTabView extends StatefulWidget {
  const LinkTabView({super.key, required this.url});

  final String url;

  @override
  State<LinkTabView> createState() => _LinkTabViewState();
}

class _LinkTabViewState extends State<LinkTabView> {
  String? _loadError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildToolbar(theme),
        Expanded(child: _buildBody(theme)),
      ],
    );
  }

  Widget _buildToolbar(ThemeData theme) {
    return GestureDetector(
      // Double-clicking the address bar is a second, more discoverable
      // trigger for "open in a new browser window" alongside double-clicking
      // the tab chip itself. No onTap is registered here, so there's no
      // tap/double-tap disambiguation delay -- it fires immediately.
      onDoubleTap: () => openInExternalBrowser(widget.url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Row(
          children: [
            Icon(Icons.public, size: 14, color: theme.colorScheme.outline),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.url,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Tooltip(
              message: kIsWeb
                  ? 'Open in system browser\n(use this if the page looks blank — some sites block being embedded)'
                  : 'Open in system browser',
              child: InkWell(
                onTap: () => openInExternalBrowser(widget.url),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.open_in_new,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (!platform.isEmbeddedBrowserSupported) {
      return _MessageView(
        url: widget.url,
        message: 'Embedded browser is not supported on this platform.',
      );
    }
    if (_loadError != null) {
      return _MessageView(url: widget.url, message: _loadError!);
    }
    return platform.EmbeddedWebView(
      url: widget.url,
      onLoadError: (message) => setState(() => _loadError = message),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.url, required this.message});

  final String url;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.open_in_new, size: 40, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              url,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openInExternalBrowser(url),
              icon: const Icon(Icons.launch, size: 16),
              label: const Text('Open in browser'),
            ),
          ],
        ),
      ),
    );
  }
}
