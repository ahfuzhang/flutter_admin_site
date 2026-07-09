import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/user.pb.dart';
import 'session.dart';

class ListUserPage extends StatefulWidget {
  const ListUserPage({super.key, required this.session});

  final AppSession session;

  @override
  State<ListUserPage> createState() => _ListUserPageState();
}

class _ListUserPageState extends State<ListUserPage> {
  List<User> _users = [];
  List<User> _sortedUsers = [];
  bool _loading = false;
  String? _errorMessage;

  int _sortColumnIndex = -1;
  bool _sortAscending = true;

  static const List<String> _colLabels = ['ID', 'Username', 'Actions'];
  static const List<double> _minColWidths = [70.0, 160.0, 100.0];
  final List<double> _colWidths = [80.0, 200.0, 110.0];

  final _headerHorizCtrl = ScrollController();
  final _bodyHorizCtrl = ScrollController();
  bool _syncingScroll = false;

  @override
  void initState() {
    super.initState();
    _headerHorizCtrl.addListener(_onHeaderScroll);
    _bodyHorizCtrl.addListener(_onBodyScroll);
    _fetchUsers();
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
    if (_bodyHorizCtrl.hasClients) _bodyHorizCtrl.jumpTo(_headerHorizCtrl.offset);
    _syncingScroll = false;
  }

  void _onBodyScroll() {
    if (_syncingScroll) return;
    _syncingScroll = true;
    if (_headerHorizCtrl.hasClients) _headerHorizCtrl.jumpTo(_bodyHorizCtrl.offset);
    _syncingScroll = false;
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final request = ListUserRequest(sessionId: widget.session.sessionId);
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/list_user');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = ListUserResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() {
            _users = decoded.users.toList();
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
    if (colIndex == _colLabels.length - 1) return;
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
    _sortedUsers = List.from(_users);
    if (_sortColumnIndex < 0) return;
    _sortedUsers.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.userId.compareTo(b.userId);
        case 1:
          cmp = a.userName.compareTo(b.userName);
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
  }

  double get _totalWidth => _colWidths.fold(0.0, (s, w) => s + w);

  Future<void> _removeUser($fixnum.Int64 userId) async {
    try {
      final request = RemoveUserRequest(
        sessionId: widget.session.sessionId,
        userId: userId,
      );
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/remove_user');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = RemoveUserResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          _fetchUsers();
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(decoded.message.isNotEmpty
                  ? decoded.message
                  : 'Error (code: ${decoded.code})'),
              backgroundColor: Colors.red,
            ));
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('HTTP ${response.statusCode}: ${response.body}'),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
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
                style: const TextStyle(color: Colors.red, fontFamily: 'monospace'),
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

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _UserFormDialog(
        session: widget.session,
        onSuccess: _fetchUsers,
      ),
    );
  }

  void _showModifyUserDialog(User user) {
    showDialog(
      context: context,
      builder: (ctx) => _UserFormDialog(
        session: widget.session,
        onSuccess: _fetchUsers,
        existing: user,
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text('Users', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          ElevatedButton.icon(
            icon: const Icon(Icons.person_add, size: 18),
            label: const Text('Add User'),
            onPressed: _loading ? null : _showAddUserDialog,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loading ? null : _fetchUsers,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Scrollbar(
      controller: _headerHorizCtrl,
      thumbVisibility: true,
      notificationPredicate: (_) => true,
      child: SingleChildScrollView(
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
                          _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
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
    if (_sortedUsers.isEmpty) {
      return Center(
        child: Text(
          'No users found',
          style: TextStyle(color: Theme.of(context).colorScheme.outline),
        ),
      );
    }

    return Scrollbar(
      controller: _bodyHorizCtrl,
      thumbVisibility: true,
      notificationPredicate: (_) => true,
      child: SingleChildScrollView(
        controller: _bodyHorizCtrl,
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: SizedBox(
          width: _totalWidth,
          child: ListView.separated(
            itemCount: _sortedUsers.length,
            separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
            itemBuilder: (context, i) => _buildDataRow(_sortedUsers[i], i),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(User user, int rowIndex) {
    final isEven = rowIndex % 2 == 0;
    final theme = Theme.of(context);
    return GestureDetector(
      onDoubleTap: () => _showModifyUserDialog(user),
      child: Container(
        height: 36,
        color: isEven ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerLow,
        child: Row(
          children: [
            _cell(user.userId.toString(), 0),
            _cell(user.userName, 1),
            SizedBox(
              width: _colWidths[2],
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
                    onPressed: () => _removeUser(user.userId),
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
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Total: ${_users.length} record${_users.length == 1 ? '' : 's'}',
        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.outline),
      ),
    );
  }
}

class _UserFormDialog extends StatefulWidget {
  const _UserFormDialog({
    required this.session,
    required this.onSuccess,
    this.existing,
  });

  final AppSession session;
  final VoidCallback onSuccess;
  final User? existing;

  bool get isModify => existing != null;

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _userNameCtrl = TextEditingController(
      text: widget.existing?.userName);
  late final _passwdCtrl = TextEditingController();

  bool _submitting = false;
  String? _errorMessage;

  String _sha256Hex(String value) =>
      crypto.sha256.convert(utf8.encode(value)).toString();

  @override
  void dispose() {
    _userNameCtrl.dispose();
    _passwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';

      final List<int> body;
      final Uri uri;
      if (widget.isModify) {
        uri = Uri.parse(normalizedUrl).resolve('api/v1/modify_user');
        body = ModifyUserRequest(
          sessionId: widget.session.sessionId,
          userId: widget.existing!.userId,
          passwd: _sha256Hex('${widget.session.salt}${_passwdCtrl.text}'),
        ).writeToBuffer();
      } else {
        uri = Uri.parse(normalizedUrl).resolve('api/v1/add_user');
        body = AddUserRequest(
          sessionId: widget.session.sessionId,
          user: User(
            userName: _userNameCtrl.text.trim(),
            passwd: _sha256Hex('${widget.session.salt}${_passwdCtrl.text}'),
          ),
        ).writeToBuffer();
      }

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: body,
      );

      if (response.statusCode == 200) {
        final int code;
        final String message;
        if (widget.isModify) {
          final decoded = ModifyUserResponse.fromBuffer(response.bodyBytes);
          code = decoded.code;
          message = decoded.message;
        } else {
          final decoded = AddUserResponse.fromBuffer(response.bodyBytes);
          code = decoded.code;
          message = decoded.message;
        }
        if (code == 0) {
          if (mounted) Navigator.of(context).pop();
          widget.onSuccess();
        } else {
          setState(() {
            _errorMessage = message.isNotEmpty ? message : 'Error (code: $code)';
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
    bool obscureText = false,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        obscureText: obscureText,
        readOnly: readOnly,
        validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isModify ? 'Change Password' : 'Add User'),
      content: SizedBox(
        width: 360,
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
                // 修改时用只读展示用户名，不允许修改
                _field(
                  'Username',
                  _userNameCtrl,
                  readOnly: widget.isModify,
                  validator: widget.isModify ? (_) => null : null,
                ),
                _field('Password', _passwdCtrl, obscureText: true),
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
              : Text(widget.isModify ? 'Change Password' : 'Add'),
        ),
      ],
    );
  }
}
