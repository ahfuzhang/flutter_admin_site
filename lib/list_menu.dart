import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/menu.pb.dart';
import 'session.dart';

class ListMenuPage extends StatefulWidget {
  const ListMenuPage({super.key, required this.session});

  final AppSession session;

  @override
  State<ListMenuPage> createState() => _ListMenuPageState();
}

class _ListMenuPageState extends State<ListMenuPage> {
  List<Menu> _menus = [];
  List<Menu> _sortedMenus = [];
  bool _loading = false;
  String? _errorMessage;

  int _sortColumnIndex = -1;
  bool _sortAscending = true;

  static const List<String> _colLabels = [
    'Menu ID',
    'Menu Name',
    'Parent ID',
    'Role ID',
    'Link',
    'Target',
    'Bit Flags',
    'Actions',
  ];
  static const List<double> _minColWidths = [
    80.0,
    120.0,
    80.0,
    80.0,
    160.0,
    100.0,
    80.0,
    80.0,
  ];
  final List<double> _colWidths = [
    90.0,
    160.0,
    90.0,
    80.0,
    200.0,
    100.0,
    90.0,
    90.0,
  ];

  final _headerHorizCtrl = ScrollController();
  final _bodyHorizCtrl = ScrollController();
  bool _syncingScroll = false;

  @override
  void initState() {
    super.initState();
    _headerHorizCtrl.addListener(_onHeaderScroll);
    _bodyHorizCtrl.addListener(_onBodyScroll);
    _fetchMenus();
  }

  @override
  void dispose() {
    _headerHorizCtrl.dispose();
    _bodyHorizCtrl.dispose();
    super.dispose();
  }

  void _onHeaderScroll() {
    if (_syncingScroll) return;
    _syncingScroll = true;
    if (_bodyHorizCtrl.hasClients) {
      _bodyHorizCtrl.jumpTo(_headerHorizCtrl.offset);
    }
    _syncingScroll = false;
  }

  void _onBodyScroll() {
    if (_syncingScroll) return;
    _syncingScroll = true;
    if (_headerHorizCtrl.hasClients) {
      _headerHorizCtrl.jumpTo(_bodyHorizCtrl.offset);
    }
    _syncingScroll = false;
  }

  Future<void> _fetchMenus() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final request = ListMenuRequest(sessionId: widget.session.sessionId);
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/list_menu');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = ListMenuResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() {
            _menus = decoded.menus.toList();
            _applySorting();
          });
        } else {
          setState(() {
            _errorMessage = decoded.message.isNotEmpty
                ? decoded.message
                : 'Error (code: ${decoded.code})';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSortColumn(int colIndex) {
    if (colIndex == _colLabels.length - 1) {
      return; // Actions column is not sortable
    }
    setState(() {
      if (_sortColumnIndex == colIndex) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumnIndex = colIndex;
        _sortAscending = true;
      }
      _applySorting();
    });
  }

  void _applySorting() {
    _sortedMenus = List.from(_menus);
    if (_sortColumnIndex < 0) return;
    _sortedMenus.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.menuId.compareTo(b.menuId);
        case 1:
          cmp = a.menuName.compareTo(b.menuName);
        case 2:
          cmp = a.parentId.compareTo(b.parentId);
        case 3:
          cmp = a.roleId.compareTo(b.roleId);
        case 4:
          cmp = a.link.compareTo(b.link);
        case 5:
          cmp = a.target.compareTo(b.target);
        case 6:
          cmp = a.bitFlags.compareTo(b.bitFlags);
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
  }

  double get _totalWidth => _colWidths.fold(0.0, (s, w) => s + w);

  Future<void> _removeMenu($fixnum.Int64 menuId) async {
    try {
      final request = RemoveMenuRequest(
        sessionId: widget.session.sessionId,
        menuId: menuId,
      );
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/remove_menu');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = RemoveMenuResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          _fetchMenus();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  decoded.message.isNotEmpty
                      ? decoded.message
                      : 'Error (code: ${decoded.code})',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('HTTP ${response.statusCode}: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildToolbar(),
        const Divider(height: 1, thickness: 1),
        if (_loading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_errorMessage != null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          )
        else ...[
          _buildHeaderRow(),
          const Divider(height: 1, thickness: 1),
          Expanded(child: _buildBodyRows()),
          const Divider(height: 1, thickness: 1),
          _buildFooter(),
        ],
      ],
    );
  }

  void _showAddMenuDialog() {
    showDialog(
      context: context,
      builder: (ctx) =>
          _AddMenuDialog(session: widget.session, onSuccess: _fetchMenus),
    );
  }

  void _showModifyMenuDialog(Menu menu) {
    showDialog(
      context: context,
      builder: (ctx) => _ModifyMenuDialog(
        session: widget.session,
        menu: menu,
        onSuccess: _fetchMenus,
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text('Menus', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Menu'),
            onPressed: _loading ? null : _showAddMenuDialog,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loading ? null : _fetchMenus,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow() {
    return SingleChildScrollView(
      controller: _headerHorizCtrl,
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(),
      child: SizedBox(
        width: _totalWidth,
        height: 40,
        child: Row(
          children: List.generate(_colLabels.length, _buildHeaderCell),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(int colIndex) {
    final isSorted = _sortColumnIndex == colIndex;
    final theme = Theme.of(context);
    final headerBg = theme.colorScheme.surfaceContainerHigh;
    final headerFg = theme.colorScheme.primary;
    return SizedBox(
      width: _colWidths[colIndex],
      height: 40,
      child: Stack(
        children: [
          Positioned.fill(
            child: Material(
              color: headerBg,
              child: InkWell(
                onTap: () => _onSortColumn(colIndex),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          _colLabels[colIndex],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: headerFg,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSorted)
                        Icon(
                          _sortAscending
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          size: 13,
                          color: headerFg,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 7,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeColumn,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) {
                  setState(() {
                    _colWidths[colIndex] = (_colWidths[colIndex] + d.delta.dx)
                        .clamp(_minColWidths[colIndex], double.infinity);
                  });
                },
                child: Container(color: theme.dividerColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyRows() {
    if (_sortedMenus.isEmpty) {
      return Center(
        child: Text(
          'No menus found',
          style: TextStyle(color: Theme.of(context).colorScheme.outline),
        ),
      );
    }

    return SingleChildScrollView(
      controller: _bodyHorizCtrl,
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(),
      child: SizedBox(
        width: _totalWidth,
        child: ListView.separated(
          itemCount: _sortedMenus.length,
          separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
          itemBuilder: (context, i) => _buildDataRow(_sortedMenus[i], i),
        ),
      ),
    );
  }

  Widget _buildDataRow(Menu menu, int rowIndex) {
    final isEven = rowIndex % 2 == 0;
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: _loading ? null : () => _showModifyMenuDialog(menu),
      child: Container(
        height: 36,
        color: isEven
            ? theme.colorScheme.surface
            : theme.colorScheme.surfaceContainerLow,
        child: Row(
          children: [
            _cell(menu.menuId.toString(), 0),
            _cell(menu.menuName, 1),
            _cell(menu.parentId.toString(), 2),
            _cell(menu.roleId.toString(), 3),
            _cell(menu.link, 4),
            _cell(menu.target, 5),
            _cell(menu.bitFlags.toString(), 6),
            SizedBox(
              width: _colWidths[7],
              height: 36,
              child: Center(
                child: SizedBox(
                  height: 26,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _removeMenu(menu.menuId),
                    child: const Text('Remove', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(String text, int colIndex) {
    return SizedBox(
      width: _colWidths[colIndex],
      height: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: SelectableText(
          text,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Total: ${_menus.length} record${_menus.length == 1 ? '' : 's'}',
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

class _AddMenuDialog extends StatefulWidget {
  const _AddMenuDialog({required this.session, required this.onSuccess});

  final AppSession session;
  final VoidCallback onSuccess;

  @override
  State<_AddMenuDialog> createState() => _AddMenuDialogState();
}

class _AddMenuDialogState extends State<_AddMenuDialog> {
  final _formKey = GlobalKey<FormState>();
  final _menuNameCtrl = TextEditingController();
  final _parentIdCtrl = TextEditingController(text: '0');
  final _roleIdCtrl = TextEditingController(text: '0');
  final _linkCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _bitFlagsCtrl = TextEditingController(text: '0');

  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _menuNameCtrl.dispose();
    _parentIdCtrl.dispose();
    _roleIdCtrl.dispose();
    _linkCtrl.dispose();
    _targetCtrl.dispose();
    _bitFlagsCtrl.dispose();
    super.dispose();
  }

  String? _validateInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (int.tryParse(v.trim()) == null) return 'Must be an integer';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final menu = Menu(
        menuName: _menuNameCtrl.text.trim(),
        parentId: $fixnum.Int64(int.parse(_parentIdCtrl.text.trim())),
        roleId: $fixnum.Int64(int.parse(_roleIdCtrl.text.trim())),
        link: _linkCtrl.text.trim(),
        target: _targetCtrl.text.trim(),
        bitFlags: $fixnum.Int64(int.parse(_bitFlagsCtrl.text.trim())),
      );

      final request = AddMenuRequest(
        sessionId: widget.session.sessionId,
        menu: menu,
      );

      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/add_menu');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = AddMenuResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          if (mounted) Navigator.of(context).pop();
          widget.onSuccess();
        } else {
          setState(() {
            _errorMessage = decoded.message.isNotEmpty
                ? decoded.message
                : 'Error (code: ${decoded.code})';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        validator:
            validator ??
            (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Menu'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                _field('Menu Name', _menuNameCtrl),
                _field(
                  'Parent ID',
                  _parentIdCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
                _field(
                  'Role ID',
                  _roleIdCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
                _field('Link', _linkCtrl, validator: (v) => null),
                _field('Target', _targetCtrl, validator: (v) => null),
                _field(
                  'Bit Flags',
                  _bitFlagsCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add'),
        ),
      ],
    );
  }
}

class _ModifyMenuDialog extends StatefulWidget {
  const _ModifyMenuDialog({
    required this.session,
    required this.menu,
    required this.onSuccess,
  });

  final AppSession session;
  final Menu menu;
  final VoidCallback onSuccess;

  @override
  State<_ModifyMenuDialog> createState() => _ModifyMenuDialogState();
}

class _ModifyMenuDialogState extends State<_ModifyMenuDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _menuNameCtrl;
  late final TextEditingController _parentIdCtrl;
  late final TextEditingController _roleIdCtrl;
  late final TextEditingController _linkCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _bitFlagsCtrl;

  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _menuNameCtrl = TextEditingController(text: widget.menu.menuName);
    _parentIdCtrl = TextEditingController(
      text: widget.menu.parentId.toString(),
    );
    _roleIdCtrl = TextEditingController(text: widget.menu.roleId.toString());
    _linkCtrl = TextEditingController(text: widget.menu.link);
    _targetCtrl = TextEditingController(text: widget.menu.target);
    _bitFlagsCtrl = TextEditingController(
      text: widget.menu.bitFlags.toString(),
    );
  }

  @override
  void dispose() {
    _menuNameCtrl.dispose();
    _parentIdCtrl.dispose();
    _roleIdCtrl.dispose();
    _linkCtrl.dispose();
    _targetCtrl.dispose();
    _bitFlagsCtrl.dispose();
    super.dispose();
  }

  String? _validateInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (int.tryParse(v.trim()) == null) return 'Must be an integer';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final menu = Menu(
        menuId: widget.menu.menuId,
        menuName: _menuNameCtrl.text.trim(),
        parentId: $fixnum.Int64(int.parse(_parentIdCtrl.text.trim())),
        roleId: $fixnum.Int64(int.parse(_roleIdCtrl.text.trim())),
        link: _linkCtrl.text.trim(),
        target: _targetCtrl.text.trim(),
        bitFlags: $fixnum.Int64(int.parse(_bitFlagsCtrl.text.trim())),
      );

      final request = ModifyMenuRequest(
        sessionId: widget.session.sessionId,
        menu: menu,
      );

      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/modify_menu');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = ModifyMenuResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          if (mounted) Navigator.of(context).pop();
          widget.onSuccess();
        } else {
          setState(() {
            _errorMessage = decoded.message.isNotEmpty
                ? decoded.message
                : 'Error (code: ${decoded.code})';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        validator:
            validator ??
            (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modify Menu'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    initialValue: widget.menu.menuId.toString(),
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Menu ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                _field('Menu Name', _menuNameCtrl),
                _field(
                  'Parent ID',
                  _parentIdCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
                _field(
                  'Role ID',
                  _roleIdCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
                _field('Link', _linkCtrl, validator: (v) => null),
                _field('Target', _targetCtrl, validator: (v) => null),
                _field(
                  'Bit Flags',
                  _bitFlagsCtrl,
                  validator: _validateInt,
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Modify'),
        ),
      ],
    );
  }
}
