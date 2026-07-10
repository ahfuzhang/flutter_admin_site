import 'package:flutter/material.dart';

import 'browse_data_source_view.dart';
import 'generated/data_source_view.pb.dart' hide Column, View;
import 'generated/menu.pb.dart';
import 'link_tab_view.dart';
import 'menu.dart';
import 'route.dart';
import 'session.dart';
import 'tabs.dart';

// ─── Home page ────────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.session});

  final AppSession session;

  @override
  State<HomePage> createState() => _HomePageState();
}

// One entry in the tab strip. Menu tabs use menu_id; dynamically opened tabs
// use a namespaced ID so titles and numeric IDs cannot collide.
class _TabEntry {
  _TabEntry({
    required this.id,
    required this.title,
    required this.link,
    required this.isLink,
    this.target = '',
    this.child,
  });

  final String id;
  final String title;
  final String link;
  final bool isLink;
  final String target;
  final Widget? child;
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<MenuSidebarState> _menuSidebarKey =
      GlobalKey<MenuSidebarState>();
  double? _sidebarWidth;
  bool _sidebarVisible = true;
  final List<_TabEntry> _tabs = [];
  String? _activeTabId;

  static const double _minSidebarWidth = 120;
  static const double _dividerWidth = 5;

  bool _isHttpLink(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || uri.host.isEmpty) return false;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  bool _opensInNewWindow(String target) {
    final normalized = target.trim().toLowerCase();
    return normalized == 'blank' || normalized == '_blank';
  }

  void _handleMenuSelected(MenuTreeNode node) {
    final link = node.link.trim();
    final isLink = _isHttpLink(link);

    if (isLink && _opensInNewWindow(node.target)) {
      openInExternalBrowser(link);
      return;
    }

    final id = node.menuId.toString();
    setState(() {
      final exists = _tabs.any((t) => t.id == id);
      if (!exists) {
        _tabs.add(
          _TabEntry(
            id: id,
            title: node.menuName,
            link: link,
            isLink: isLink,
            target: node.target.trim(),
          ),
        );
      }
      _activeTabId = id;
    });
  }

  void _openDataSourceViewBrowser(DataSourceView view) {
    final id = 'browse-data-source-view:${view.viewId}';
    setState(() {
      final exists = _tabs.any((tab) => tab.id == id);
      if (!exists) {
        _tabs.add(
          _TabEntry(
            id: id,
            title: 'Browse "${view.viewName}"',
            link: '',
            isLink: false,
            child: BrowseDataSourceViewPage(
              session: widget.session,
              viewId: view.viewId,
            ),
          ),
        );
      }
      _activeTabId = id;
    });
  }

  void _closeTab(String id) {
    setState(() {
      final index = _tabs.indexWhere((t) => t.id == id);
      if (index == -1) return;
      _tabs.removeAt(index);
      if (_activeTabId != id) return;
      if (_tabs.isEmpty) {
        _activeTabId = null;
      } else {
        final newIndex = index < _tabs.length ? index : _tabs.length - 1;
        _activeTabId = _tabs[newIndex].id;
      }
    });
  }

  void _handleOpenExternal(String id) {
    final index = _tabs.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final tab = _tabs[index];
    if (tab.isLink) openInExternalBrowser(tab.link);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          _sidebarWidth ??= constraints.maxWidth * 0.2;
          final maxSidebar = constraints.maxWidth * 0.6;

          return Row(
            children: [
              if (_sidebarVisible) ...[
                SizedBox(width: _sidebarWidth, child: _buildSidebar()),
                _ResizeDivider(
                  width: _dividerWidth,
                  onDrag: (details) {
                    setState(() {
                      _sidebarWidth = (_sidebarWidth! + details.delta.dx).clamp(
                        _minSidebarWidth,
                        maxSidebar,
                      );
                    });
                  },
                ),
              ] else
                _CollapsedStrip(
                  onTap: () => setState(() => _sidebarVisible = true),
                ),
              Expanded(child: _buildContent()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSidebar() {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(right: BorderSide(color: theme.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSidebarHeader(theme),
          Expanded(
            child: MenuSidebar(
              key: _menuSidebarKey,
              session: widget.session,
              onSelected: _handleMenuSelected,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader(ThemeData theme) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_outlined, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Menu',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Tooltip(
            message: 'Refresh menu',
            child: InkWell(
              onTap: () => _menuSidebarKey.currentState?.reload(),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.refresh,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: 'Hide sidebar',
            child: InkWell(
              onTap: () => setState(() => _sidebarVisible = false),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  Icons.keyboard_double_arrow_left,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final theme = Theme.of(context);
    return TabbedContentArea(
      tabs: _tabs
          .map(
            (t) => OpenTab(
              id: t.id,
              title: t.title,
              isLink: t.isLink,
              child: _buildTabContent(t),
            ),
          )
          .toList(),
      activeId: _activeTabId,
      onActivate: (id) => setState(() => _activeTabId = id),
      onClose: _closeTab,
      onOpenExternal: _handleOpenExternal,
      emptyState: Container(
        color: theme.colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.touch_app_outlined,
                size: 48,
                color: theme.colorScheme.outlineVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Select a menu item',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(_TabEntry tab) {
    if (tab.child != null) return tab.child!;
    if (tab.isLink) return LinkTabView(url: tab.link);
    final page = buildRouteWidget(
      tab.link,
      widget.session,
      target: tab.target,
      onBrowseDataSourceView: _openDataSourceViewBrowser,
    );
    if (page != null) return page;
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      child: Center(
        child: Text('Content: ${tab.link}', style: theme.textTheme.bodyLarge),
      ),
    );
  }
}

// ─── Animated resize divider ──────────────────────────────────────────────────

class _ResizeDivider extends StatefulWidget {
  const _ResizeDivider({required this.width, required this.onDrag});

  final double width;
  final GestureDragUpdateCallback onDrag;

  @override
  State<_ResizeDivider> createState() => _ResizeDividerState();
}

class _ResizeDividerState extends State<_ResizeDivider> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onHorizontalDragUpdate: widget.onDrag,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width,
          color: _isHovered
              ? primary.withValues(alpha: 0.4)
              : Theme.of(context).dividerColor,
        ),
      ),
    );
  }
}

// ─── Collapsed sidebar strip ──────────────────────────────────────────────────

class _CollapsedStrip extends StatefulWidget {
  const _CollapsedStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CollapsedStrip> createState() => _CollapsedStripState();
}

class _CollapsedStripState extends State<_CollapsedStrip> {
  bool _isHovered = false;
  static const double _baseWidth = 10.0;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: 'Show sidebar',
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _isHovered ? _baseWidth * 2.4 : _baseWidth,
            decoration: BoxDecoration(
              color: _isHovered
                  ? primary.withValues(alpha: 0.15)
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              border: Border(
                right: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: AnimatedOpacity(
              opacity: _isHovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Center(
                child: Icon(
                  Icons.keyboard_double_arrow_right,
                  size: 16,
                  color: primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
