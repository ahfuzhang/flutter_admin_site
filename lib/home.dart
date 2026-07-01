import 'package:flutter/material.dart';

import 'menu.dart';
import 'route.dart';
import 'session.dart';

// ─── Home page ────────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.session});

  final AppSession session;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double? _sidebarWidth;
  bool _sidebarVisible = true;
  String? _selectedLink;

  static const double _minSidebarWidth = 120;
  static const double _dividerWidth = 5;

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
                SizedBox(
                  width: _sidebarWidth,
                  child: _buildSidebar(),
                ),
                _ResizeDivider(
                  width: _dividerWidth,
                  onDrag: (details) {
                    setState(() {
                      _sidebarWidth = (_sidebarWidth! + details.delta.dx)
                          .clamp(_minSidebarWidth, maxSidebar);
                    });
                  },
                ),
              ] else
                _CollapsedStrip(
                  onTap: () => setState(() => _sidebarVisible = true),
                ),
              Expanded(
                child: _buildContent(),
              ),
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
              session: widget.session,
              onSelected: (id, link) => setState(() => _selectedLink = link),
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
          Icon(
            Icons.menu_outlined,
            size: 18,
            color: theme.colorScheme.primary,
          ),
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
    if (_selectedLink != null) {
      final page = buildRouteWidget(_selectedLink!, widget.session);
      if (page != null) return page;
      return Container(
        color: theme.colorScheme.surface,
        child: Center(
          child: Text(
            'Content: $_selectedLink',
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }
    return Container(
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
