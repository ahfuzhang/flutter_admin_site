import 'package:flutter/material.dart';

// Describes one open tab in the content area. [id] is the menu_id and must be
// stable/unique so tabs with the same [title] never collide or overwrite
// each other.
class OpenTab {
  const OpenTab({
    required this.id,
    required this.title,
    required this.child,
    this.isLink = false,
  });

  final String id;
  final String title;
  final Widget child;
  final bool isLink;
}

// Renders a row of closable tab chips plus the active tab's content below.
// All tab contents are kept alive in an IndexedStack (rather than rebuilt on
// every switch) so scroll position, form state, and loaded web pages survive
// switching between tabs.
class TabbedContentArea extends StatelessWidget {
  const TabbedContentArea({
    super.key,
    required this.tabs,
    required this.activeId,
    required this.onActivate,
    required this.onClose,
    required this.onOpenExternal,
    required this.emptyState,
  });

  final List<OpenTab> tabs;
  final String? activeId;
  final ValueChanged<String> onActivate;
  final ValueChanged<String> onClose;
  final ValueChanged<String> onOpenExternal;
  final Widget emptyState;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return emptyState;

    final theme = Theme.of(context);
    final activeIndex = tabs.indexWhere((t) => t.id == activeId);
    final safeIndex = activeIndex >= 0 ? activeIndex : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: tabs.length,
            itemBuilder: (context, index) {
              final tab = tabs[index];
              return _TabChip(
                title: tab.title,
                selected: tab.id == activeId,
                onTap: () => onActivate(tab.id),
                onOpenExternal: tab.isLink
                    ? () => onOpenExternal(tab.id)
                    : null,
                onClose: () => onClose(tab.id),
              );
            },
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: safeIndex,
            children: [
              for (final tab in tabs)
                KeyedSubtree(key: ValueKey(tab.id), child: tab.child),
            ],
          ),
        ),
      ],
    );
  }
}

class _TabChip extends StatefulWidget {
  const _TabChip({
    required this.title,
    required this.selected,
    required this.onTap,
    required this.onOpenExternal,
    required this.onClose,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  // Non-null only for link tabs. Double-clicking the tab opens the URL in an
  // external browser window; the icon exposes the same action explicitly.
  final VoidCallback? onOpenExternal;
  final VoidCallback onClose;

  @override
  State<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends State<_TabChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onDoubleTap: widget.onOpenExternal,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: widget.selected
                ? colorScheme.surface
                : _isHovered
                ? colorScheme.onSurface.withValues(alpha: 0.06)
                : Colors.transparent,
            border: Border(
              right: BorderSide(color: theme.dividerColor),
              top: BorderSide(
                color: widget.selected
                    ? colorScheme.primary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  widget.title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13,
                    color: widget.selected
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: widget.selected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (widget.onOpenExternal != null) ...[
                const SizedBox(width: 4),
                Tooltip(
                  message: 'Open in browser window',
                  child: InkWell(
                    onTap: widget.onOpenExternal,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        Icons.open_in_new,
                        size: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              InkWell(
                onTap: widget.onClose,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.close,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
