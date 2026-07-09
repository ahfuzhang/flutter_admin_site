import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/data_source_view.pb.dart' hide Column, View;
import 'generated/data_source_view.pb.dart' as dsv;
import 'session.dart';

class ListDataSourceViewPage extends StatefulWidget {
  const ListDataSourceViewPage({
    super.key,
    required this.session,
    required this.onBrowse,
  });

  final AppSession session;
  final ValueChanged<DataSourceView> onBrowse;

  @override
  State<ListDataSourceViewPage> createState() => _ListDataSourceViewPageState();
}

class _ListDataSourceViewPageState extends State<ListDataSourceViewPage> {
  List<DataSourceView> _views = [];
  List<DataSourceView> _sortedViews = [];
  bool _loading = false;
  String? _errorMessage;

  int _sortColumnIndex = -1;
  bool _sortAscending = true;

  static const List<String> _colLabels = [
    'View ID', 'View Name', 'Data Source ID', 'Role ID', 'Table', 'Columns', 'Actions',
  ];
  static const List<double> _minColWidths = [
    80.0, 120.0, 100.0, 80.0, 120.0, 200.0, 140.0,
  ];
  final List<double> _colWidths = [
    90.0, 160.0, 110.0, 90.0, 150.0, 320.0, 150.0,
  ];

  final _headerHorizCtrl = ScrollController();
  final _bodyHorizCtrl = ScrollController();
  bool _syncingScroll = false;

  int _pageIndex = 0;
  static const int _pageSize = 50;
  final _pageJumpCtrl = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    _headerHorizCtrl.addListener(_onHeaderScroll);
    _bodyHorizCtrl.addListener(_onBodyScroll);
    _fetchViews();
  }

  @override
  void dispose() {
    _headerHorizCtrl.dispose();
    _bodyHorizCtrl.dispose();
    _pageJumpCtrl.dispose();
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

  Future<void> _fetchViews() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final request = ListDataSourceViewRequest(sessionId: widget.session.sessionId);
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/list_data_source_view');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = ListDataSourceViewResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() {
            _views = decoded.dataSourceViews.toList();
            _pageIndex = 0;
            _applySorting();
          });
          _pageJumpCtrl.text = '1';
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

  Future<void> _removeView($fixnum.Int64 viewId) async {
    try {
      final request = RemoveDataSourceViewRequest(
        sessionId: widget.session.sessionId,
        viewId: viewId,
      );
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/remove_data_source_view');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = RemoveDataSourceViewResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          _fetchViews();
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

  void _onSortColumn(int colIndex) {
    if (colIndex == 5 || colIndex == _colLabels.length - 1) {
      return; // Columns and Actions cells are not sortable
    }
    setState(() {
      if (_sortColumnIndex == colIndex) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumnIndex = colIndex;
        _sortAscending = true;
      }
      _pageIndex = 0;
      _applySorting();
    });
    _pageJumpCtrl.text = '1';
  }

  void _applySorting() {
    _sortedViews = List.from(_views);
    if (_sortColumnIndex < 0) return;
    _sortedViews.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.viewId.compareTo(b.viewId);
        case 1:
          cmp = a.viewName.compareTo(b.viewName);
        case 2:
          cmp = a.dataSourceId.compareTo(b.dataSourceId);
        case 3:
          cmp = a.roleId.compareTo(b.roleId);
        case 4:
          cmp = a.defines.table.compareTo(b.defines.table);
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
  }

  int get _totalPages =>
      ((_sortedViews.length + _pageSize - 1) ~/ _pageSize).clamp(1, 1 << 30);

  List<DataSourceView> get _currentPageViews =>
      _sortedViews.skip(_pageIndex * _pageSize).take(_pageSize).toList();

  void _goToPage(int page) {
    final clamped = page.clamp(0, _totalPages - 1);
    setState(() => _pageIndex = clamped);
    _pageJumpCtrl.text = '${clamped + 1}';
  }

  void _jumpToPage() {
    final val = int.tryParse(_pageJumpCtrl.text.trim());
    if (val == null) return;
    _goToPage(val - 1);
  }

  double get _totalWidth => _colWidths.fold(0.0, (s, w) => s + w);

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

  void _showAddViewDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _DataSourceViewFormDialog(
        session: widget.session,
        onSuccess: _fetchViews,
      ),
    );
  }

  void _showModifyViewDialog(DataSourceView view) {
    showDialog(
      context: context,
      builder: (ctx) => _DataSourceViewFormDialog(
        session: widget.session,
        onSuccess: _fetchViews,
        existing: view,
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text('Data Source Views', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add View'),
            onPressed: _loading ? null : _showAddViewDialog,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loading ? null : _fetchViews,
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
    if (_sortedViews.isEmpty) {
      return Center(
        child: Text(
          'No data source views found',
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
            itemCount: _currentPageViews.length,
            separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
            itemBuilder: (context, i) => _buildDataRow(_currentPageViews[i], i),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(DataSourceView view, int rowIndex) {
    final isEven = rowIndex % 2 == 0;
    final theme = Theme.of(context);
    final columnNames = view.defines.columns.map((c) => c.name).join(', ');
    return GestureDetector(
      onDoubleTap: () => _showModifyViewDialog(view),
      child: Container(
        height: 36,
        color: isEven ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerLow,
        child: Row(
          children: [
            _cell(view.viewId.toString(), 0),
            _cell(view.viewName, 1),
            _cell(view.dataSourceId.toString(), 2),
            _cell(view.roleId.toString(), 3),
            _cell(view.defines.table, 4),
            _cell(columnNames, 5),
            SizedBox(
              width: _colWidths[6],
              height: 36,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 26,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => widget.onBrowse(view),
                      child: const Text('Browse', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  SizedBox(
                    height: 26,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _removeView(view.viewId),
                      child: const Text('Remove', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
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
    final totalPages = _totalPages;
    final canBack = !_loading && _pageIndex > 0;
    final canForward = !_loading && _pageIndex < totalPages - 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Text(
            'Total: ${_views.length} record${_views.length == 1 ? '' : 's'}',
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.outline),
          ),
          const Spacer(),
          SizedBox(
            width: 64,
            child: TextField(
              controller: _pageJumpCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _jumpToPage(),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                border: OutlineInputBorder(),
                hintText: 'Page',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('/ $totalPages', style: const TextStyle(fontSize: 13)),
          ),
          IconButton(
            tooltip: 'Previous page',
            onPressed: canBack ? () => _goToPage(_pageIndex - 1) : null,
            icon: const Icon(Icons.chevron_left),
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: 'Next page',
            onPressed: canForward ? () => _goToPage(_pageIndex + 1) : null,
            icon: const Icon(Icons.chevron_right),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _ColumnFormRow {
  _ColumnFormRow({
    String name = '',
    String englishName = '',
    String cnName = '',
    this.columnType = ColumnType.COLUMN_TYPE_STRING,
    String comment = '',
    $fixnum.Int64? bitFlags,
  })  : nameCtrl = TextEditingController(text: name),
        englishNameCtrl = TextEditingController(text: englishName),
        cnNameCtrl = TextEditingController(text: cnName),
        commentCtrl = TextEditingController(text: comment),
        bitFlags = bitFlags ?? $fixnum.Int64.ZERO;

  final TextEditingController nameCtrl;
  final TextEditingController englishNameCtrl;
  final TextEditingController cnNameCtrl;
  ColumnType columnType;
  final TextEditingController commentCtrl;
  $fixnum.Int64 bitFlags;

  bool hasBitFlag(ColumnBitFlag flag) {
    return (bitFlags & $fixnum.Int64(flag.value)) != $fixnum.Int64.ZERO;
  }

  void setBitFlag(ColumnBitFlag flag, bool enabled) {
    final mask = $fixnum.Int64(flag.value);
    bitFlags = enabled ? bitFlags | mask : bitFlags & ~mask;
  }

  void dispose() {
    nameCtrl.dispose();
    englishNameCtrl.dispose();
    cnNameCtrl.dispose();
    commentCtrl.dispose();
  }
}

class _DataSourceViewFormDialog extends StatefulWidget {
  const _DataSourceViewFormDialog({
    required this.session,
    required this.onSuccess,
    this.existing,
  });

  final AppSession session;
  final VoidCallback onSuccess;
  final DataSourceView? existing;

  bool get isModify => existing != null;

  @override
  State<_DataSourceViewFormDialog> createState() => _DataSourceViewFormDialogState();
}

class _DataSourceViewFormDialogState extends State<_DataSourceViewFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _viewNameCtrl = TextEditingController(text: widget.existing?.viewName);
  late final _dataSourceIdCtrl = TextEditingController(
      text: widget.existing != null ? widget.existing!.dataSourceId.toString() : '0');
  late final _roleIdCtrl = TextEditingController(
      text: widget.existing != null ? widget.existing!.roleId.toString() : '0');
  late final _tableCtrl = TextEditingController(text: widget.existing?.defines.table);
  late final List<_ColumnFormRow> _columns = widget.existing != null
      ? widget.existing!.defines.columns
          .map((c) => _ColumnFormRow(
                name: c.name,
                englishName: c.englishName,
                cnName: c.cnName,
                columnType: c.columnType,
                comment: c.comment,
                bitFlags: c.bitFlags,
              ))
          .toList()
      : [];

  bool _submitting = false;
  String? _errorMessage;

  bool _queryingMeta = false;
  String? _queryMetaError;

  @override
  void dispose() {
    _viewNameCtrl.dispose();
    _dataSourceIdCtrl.dispose();
    _roleIdCtrl.dispose();
    _tableCtrl.dispose();
    for (final col in _columns) {
      col.dispose();
    }
    super.dispose();
  }

  String? _validateInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (int.tryParse(v.trim()) == null) return 'Must be an integer';
    return null;
  }

  void _addColumnRow() {
    setState(() => _columns.add(_ColumnFormRow()));
  }

  void _removeColumnRow(int index) {
    setState(() => _columns.removeAt(index).dispose());
  }

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _queryTableMeta() async {
    final dataSourceIdInt = int.tryParse(_dataSourceIdCtrl.text.trim());
    final tableName = _tableCtrl.text.trim();
    if (dataSourceIdInt == null || dataSourceIdInt == 0) {
      _showAlertDialog('Please fill in Data Source ID first');
      return;
    }
    if (tableName.isEmpty) {
      _showAlertDialog('Please fill in Table first');
      return;
    }

    setState(() {
      _queryingMeta = true;
      _queryMetaError = null;
    });

    try {
      final request = QueryTableMetaRequest(
        sessionId: widget.session.sessionId,
        dataSourceId: $fixnum.Int64(dataSourceIdInt),
        tableName: tableName,
      );
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/query_table_meta');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = QueryTableMetaResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() {
            for (final col in _columns) {
              col.dispose();
            }
            _columns
              ..clear()
              ..addAll(decoded.columns.map((c) => _ColumnFormRow(
                    name: c.name,
                    englishName: c.englishName,
                    cnName: c.cnName,
                    columnType: c.columnType,
                    comment: c.comment,
                    bitFlags: c.bitFlags,
                  )));
          });
        } else {
          setState(() {
            _queryMetaError = decoded.message.isNotEmpty
                ? decoded.message
                : 'Error (code: ${decoded.code})';
          });
        }
      } else {
        setState(() {
          _queryMetaError = 'HTTP ${response.statusCode}: ${response.body}';
        });
      }
    } catch (e) {
      setState(() => _queryMetaError = 'Error: $e');
    } finally {
      if (mounted) setState(() => _queryingMeta = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final columns = _columns
          .map((c) => dsv.Column(
                name: c.nameCtrl.text.trim(),
                englishName: c.englishNameCtrl.text.trim(),
                cnName: c.cnNameCtrl.text.trim(),
                columnType: c.columnType,
                comment: c.commentCtrl.text.trim(),
                bitFlags: c.bitFlags,
              ))
          .toList();

      final dataSourceView = DataSourceView(
        viewId: widget.existing?.viewId,
        viewName: _viewNameCtrl.text.trim(),
        dataSourceId: $fixnum.Int64(int.parse(_dataSourceIdCtrl.text.trim())),
        roleId: $fixnum.Int64(int.parse(_roleIdCtrl.text.trim())),
        defines: dsv.View(table: _tableCtrl.text.trim(), columns: columns),
      );

      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve(
          widget.isModify ? 'api/v1/modify_data_source_view' : 'api/v1/add_data_source_view');

      final List<int> body;
      if (widget.isModify) {
        body = ModifyDataSourceViewRequest(
          sessionId: widget.session.sessionId,
          dataSourceView: dataSourceView,
        ).writeToBuffer();
      } else {
        body = AddDataSourceViewRequest(
          sessionId: widget.session.sessionId,
          dataSourceView: dataSourceView,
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
          final decoded = ModifyDataSourceViewResponse.fromBuffer(response.bodyBytes);
          code = decoded.code;
          message = decoded.message;
        } else {
          final decoded = AddDataSourceViewResponse.fromBuffer(response.bodyBytes);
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
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        keyboardType: keyboardType,
        validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  static const double _columnFieldWidth = 380;

  static const double _commentFieldWidth = 200;

  static const List<(ColumnBitFlag, String)> _columnBitFlagOptions = [
    (ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY, 'Primary Key'),
    (ColumnBitFlag.COLUMN_BIT_FLAG_AUTO_INCREMENT, 'Auto Increment'),
    (ColumnBitFlag.COLUMN_BIT_FLAG_UNIQUE_INDEX, 'Unique Index'),
    (ColumnBitFlag.COLUMN_BIT_FLAG_INDEX, 'Index'),
  ];

  Widget _columnTextField(
    String label,
    TextEditingController ctrl, {
    String? Function(String?)? validator,
    double width = _columnFieldWidth,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: width,
        child: TextFormField(
          controller: ctrl,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: validator,
        ),
      ),
    );
  }

  Widget _columnTypeField(_ColumnFormRow col) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: _columnFieldWidth,
        child: DropdownButtonFormField<ColumnType>(
          initialValue: col.columnType,
          decoration:
              const InputDecoration(labelText: 'Column Type', border: OutlineInputBorder()),
          items: ColumnType.values
              .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => col.columnType = v);
          },
        ),
      ),
    );
  }

  Widget _columnBitFlagsField(_ColumnFormRow col) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Bit Flags',
          border: OutlineInputBorder(),
        ),
        child: Wrap(
          spacing: 16,
          children: [
            for (final option in _columnBitFlagOptions)
              SizedBox(
                width: 170,
                child: CheckboxListTile(
                  value: col.hasBitFlag(option.$1),
                  title: Text(option.$2),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  onChanged: (checked) {
                    if (checked != null) {
                      setState(() => col.setBitFlag(option.$1, checked));
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _columnRow(int index) {
    final col = _columns[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Column ${index + 1}', style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove column',
                onPressed: () => _removeColumnRow(index),
              ),
            ],
          ),
          _columnTextField('Name', col.nameCtrl,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
          _columnTextField('English Name', col.englishNameCtrl),
          _columnTextField('CN Name', col.cnNameCtrl),
          _columnTypeField(col),
          _columnTextField('Comment', col.commentCtrl, width: _commentFieldWidth),
          if (widget.isModify) _columnBitFlagsField(col),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isModify ? 'Modify Data Source View' : 'Add Data Source View'),
      content: SizedBox(
        width: 900,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                _field('View Name', _viewNameCtrl),
                _field('Data Source ID', _dataSourceIdCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('Role ID', _roleIdCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('Table', _tableCtrl),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: _queryingMeta
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search, size: 18),
                    label: const Text('Query Metadata'),
                    onPressed: _queryingMeta ? null : _queryTableMeta,
                  ),
                ),
                if (_queryMetaError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _queryMetaError!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                const SizedBox(height: 12),
                Text('Columns', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                for (var i = 0; i < _columns.length; i++) _columnRow(i),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Column'),
                    onPressed: _addColumnRow,
                  ),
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
              : Text(widget.isModify ? 'Modify' : 'Add'),
        ),
      ],
    );
  }
}
