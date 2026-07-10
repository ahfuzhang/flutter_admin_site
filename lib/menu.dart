import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/menu.pb.dart';
import 'session.dart';

// Loads the menu tree from api/v1/load_menu_tree and renders it as a sidebar.
// The root node returned by the API is not shown; only its children are rendered.
class MenuSidebar extends StatefulWidget {
  const MenuSidebar({
    super.key,
    required this.session,
    required this.onSelected,
  });

  final AppSession session;

  // Called when a leaf node is tapped, with the full menu node (id, name, link, target).
  final void Function(MenuTreeNode node) onSelected;

  @override
  State<MenuSidebar> createState() => MenuSidebarState();
}

class MenuSidebarState extends State<MenuSidebar> {
  MenuTreeNode? _root;
  bool _loading = false;
  String? _error;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _loadTree();
  }

  // Reloads the menu tree from the server and re-renders it.
  Future<void> reload() => _loadTree();

  Future<void> _loadTree() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final request = LoadMenuTreeRequest(sessionId: widget.session.sessionId);
      final baseUrl = widget.session.siteUrl;
      final normalized = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalized).resolve('api/v1/load_menu_tree');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );
      if (response.statusCode == 200) {
        final decoded = LoadMenuTreeResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() => _root = decoded.menus);
        } else {
          setState(() => _error = decoded.message.isNotEmpty
              ? decoded.message
              : 'Error (code: ${decoded.code})');
        }
      } else {
        setState(() => _error = 'HTTP ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.error, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: _loadTree, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_root == null) return const SizedBox.shrink();

    final topChildren = _root!.children;
    if (topChildren.isEmpty) {
      return Center(
        child: Text(
          'No menu items',
          style: TextStyle(
              color: Theme.of(context).colorScheme.outline, fontSize: 13),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: topChildren
            .map((node) => _MenuTreeNode(
                  node: node,
                  selectedId: _selectedId,
                  onSelected: (selected) {
                    setState(() => _selectedId = selected.menuId.toString());
                    widget.onSelected(selected);
                  },
                  depth: 0,
                ))
            .toList(),
      ),
    );
  }
}

class _MenuTreeNode extends StatefulWidget {
  const _MenuTreeNode({
    required this.node,
    required this.selectedId,
    required this.onSelected,
    required this.depth,
  });

  final MenuTreeNode node;
  final String? selectedId;
  final void Function(MenuTreeNode node) onSelected;
  final int depth;

  @override
  State<_MenuTreeNode> createState() => _MenuTreeNodeState();
}

class _MenuTreeNodeState extends State<_MenuTreeNode>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  bool _isHovered = false;

  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }

  bool _containsSelected(MenuTreeNode node, String? selectedId) {
    if (selectedId == null) return false;
    if (node.menuId.toString() == selectedId) return true;
    for (final child in node.children) {
      if (_containsSelected(child, selectedId)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isLeaf = widget.node.children.isEmpty;
    final nodeId = widget.node.menuId.toString();
    final isSelected = isLeaf && nodeId == widget.selectedId;
    final hasSelectedChild =
        !isLeaf && _containsSelected(widget.node, widget.selectedId);
    final leftPadding = 12.0 + widget.depth * 16.0;

    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final mutedColor = colorScheme.onSurfaceVariant;
    final textColor = colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTap: isLeaf ? () => widget.onSelected(widget.node) : _toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.only(
                left: leftPadding,
                right: 12,
                top: 7,
                bottom: 7,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.12)
                    : _isHovered
                        ? colorScheme.onSurface.withValues(alpha: 0.08)
                        : Colors.transparent,
                border: isSelected
                    ? Border(
                        left: BorderSide(color: primaryColor, width: 3),
                      )
                    : const Border(
                        left: BorderSide(color: Colors.transparent, width: 3),
                      ),
              ),
              child: Row(
                children: [
                  if (!isLeaf) ...[
                    AnimatedRotation(
                      turns: _isExpanded ? 0.25 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: hasSelectedChild ? primaryColor : mutedColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ] else
                    const SizedBox(width: 20),
                  Icon(
                    isLeaf ? Icons.article_outlined : Icons.folder_outlined,
                    size: 15,
                    color: isSelected
                        ? primaryColor
                        : hasSelectedChild
                            ? primaryColor.withValues(alpha: 0.7)
                            : mutedColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.node.menuName,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: isSelected
                            ? primaryColor
                            : hasSelectedChild
                                ? primaryColor.withValues(alpha: 0.85)
                                : textColor,
                        fontWeight:
                            (isSelected || (hasSelectedChild && !isLeaf))
                                ? FontWeight.w600
                                : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!isLeaf)
          SizeTransition(
            sizeFactor: _expandAnimation,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.node.children
                  .map((child) => _MenuTreeNode(
                        node: child,
                        selectedId: widget.selectedId,
                        onSelected: widget.onSelected,
                        depth: widget.depth + 1,
                      ))
                  .toList(),
            ),
          ),
      ],
    );
  }
}
