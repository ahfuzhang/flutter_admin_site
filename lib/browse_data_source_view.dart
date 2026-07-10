import 'dart:math' as math;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/data_source_view.pb.dart' hide Column, View;
import 'generated/data_source_view.pb.dart' as dsv;
import 'session.dart';

class BrowseDataSourceViewPage extends StatefulWidget {
  const BrowseDataSourceViewPage({
    super.key,
    required this.session,
    required this.viewId,
    this.client,
  });

  final AppSession session;
  final $fixnum.Int64 viewId;

  /// Can be supplied by tests or by a caller that manages a shared client.
  final http.Client? client;

  @override
  State<BrowseDataSourceViewPage> createState() =>
      _BrowseDataSourceViewPageState();
}

class _BrowseDataSourceViewPageState extends State<BrowseDataSourceViewPage> {
  static const int _defaultPageSize = 50;
  static const double _selectionColumnWidth = 48;
  static const double _minimumColumnWidth = 80;
  static const double _resizeHandleWidth = 10;

  late final http.Client _client;
  late final bool _ownsClient;
  final _pageSizeController = TextEditingController(text: '$_defaultPageSize');
  final _pageJumpController = TextEditingController(text: '1');
  final _horizontalController = ScrollController();
  final _verticalController = ScrollController();

  List<dsv.Column> _columns = const [];
  List<dsv.Column> _availableColumns = const [];
  final List<Filter> _filters = <Filter>[];
  String? _filterDraftColumnName;
  Operator? _filterDraftOp;
  final _filterValueController = TextEditingController();
  String? _filterError;
  List<List<String>> _rows = const [];
  List<String> _columnOrder = const [];
  List<String> _queryColumns = const [];
  Set<String> _selectedColumnNames = const {};
  Set<int> _selectedRowIndexes = <int>{};
  final Map<String, double> _columnWidths = <String, double>{};
  String _tableName = '';
  String? _columnSelectionError;
  String? _errorMessage;
  String? _pageSizeError;
  String? _sortColumnName;
  bool _sortAscending = true;
  bool _loading = false;
  int _pageIndex = 0;
  int _pageSize = _defaultPageSize;
  $fixnum.Int64 _totalCount = $fixnum.Int64.ZERO;

  @override
  void initState() {
    super.initState();
    _ownsClient = widget.client == null;
    _client = widget.client ?? http.Client();

    if (widget.viewId <= $fixnum.Int64.ZERO) {
      _errorMessage = 'view_id is required and must be greater than 0';
    } else {
      _fetchPage();
    }
  }

  @override
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
    _pageSizeController.dispose();
    _pageJumpController.dispose();
    _filterValueController.dispose();
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  Future<void> _fetchPage({int? pageIndex}) async {
    final requestedPage = pageIndex ?? _pageIndex;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final request = QueryViewRequest(
        sessionId: widget.session.sessionId,
        viewId: widget.viewId,
        columns: _queryColumnsWithPrimaryKeys,
        filters: _filters,
        start: $fixnum.Int64(requestedPage * _pageSize),
        limit: $fixnum.Int64(_pageSize),
        orderBy: _sortColumnName == null
            ? const []
            : [OrderBy(columnName: _sortColumnName, asc: _sortAscending)],
      );
      final decoded = await _queryView(request);

      final decodedGrid = _decodeGrid(decoded);
      final availableColumns = decoded.defines.columns.toList(growable: false);
      _mergeColumnOrder(availableColumns);
      final grid = _applyColumnOrder(decodedGrid);
      final returnedColumnNames = <String>{
        for (final column in availableColumns)
          if (decoded.data.containsKey(column.name)) column.name,
        for (final column in availableColumns)
          if (_isPrimaryKey(column)) column.name,
      };
      if (!mounted) return;
      setState(() {
        _availableColumns = availableColumns;
        _selectedColumnNames = returnedColumnNames;
        _columns = grid.columns;
        _rows = grid.rows;
        _selectedRowIndexes = <int>{};
        _tableName = decoded.defines.table;
        _pageIndex = requestedPage;
        _totalCount = decoded.totalCount;
        _columnSelectionError = null;
      });
      _pageJumpController.text = '${requestedPage + 1}';
      if (_verticalController.hasClients) {
        _verticalController.jumpTo(0);
      }
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Invalid query_view response: ${error.message}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error is _QueryViewException
            ? error.message
            : 'Unable to query view: $error';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Uri _apiUri(String path) {
    final baseUrl = widget.session.siteUrl;
    final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return Uri.parse(normalizedUrl).resolve(path);
  }

  Future<QueryViewResponse> _queryView(QueryViewRequest request) async {
    final uri = _apiUri('api/v1/query_view');
    final response = await _client.post(
      uri,
      headers: const {
        'Content-Type': 'application/protobuf',
        'Accept': 'application/protobuf',
      },
      body: request.writeToBuffer(),
    );

    if (response.statusCode != 200) {
      throw _QueryViewException(
        'HTTP ${response.statusCode} while querying $uri',
      );
    }

    final decoded = QueryViewResponse.fromBuffer(response.bodyBytes);
    if (decoded.code != 0) {
      throw _QueryViewException(
        decoded.message.isNotEmpty
            ? decoded.message
            : 'query_view failed with code ${decoded.code}',
      );
    }
    return decoded;
  }

  _GridData _decodeGrid(QueryViewResponse response) {
    if (!response.hasDefines() || response.defines.columns.isEmpty) {
      throw const FormatException('defines.columns is empty');
    }

    final columns = response.defines.columns
        .where((column) => response.data.containsKey(column.name))
        .toList(growable: false);
    int? rowCount;
    for (final column in columns) {
      final store = response.data[column.name];
      final count = _valueCount(column, store);
      if (rowCount == null) {
        rowCount = count;
      } else if (rowCount != count) {
        throw FormatException(
          'column "${column.name}" has $count values; expected $rowCount',
        );
      }
    }

    final rows = List<List<String>>.generate(
      rowCount ?? 0,
      (rowIndex) => [
        for (final column in columns)
          _valueAt(column, response.data[column.name]!, rowIndex),
      ],
      growable: false,
    );
    return _GridData(columns: columns, rows: rows);
  }

  void _mergeColumnOrder(List<dsv.Column> availableColumns) {
    final availableNames = {for (final column in availableColumns) column.name};
    _columnOrder = [
      for (final name in _columnOrder)
        if (availableNames.contains(name)) name,
      for (final column in availableColumns)
        if (!_columnOrder.contains(column.name)) column.name,
    ];
  }

  _GridData _applyColumnOrder(_GridData grid) {
    final sourceIndexes = <String, int>{
      for (var index = 0; index < grid.columns.length; index++)
        grid.columns[index].name: index,
    };
    final orderedNames = <String>[
      for (final name in _columnOrder)
        if (sourceIndexes.containsKey(name)) name,
      for (final column in grid.columns)
        if (!_columnOrder.contains(column.name)) column.name,
    ];
    final orderedIndexes = [
      for (final name in orderedNames) sourceIndexes[name]!,
    ];

    return _GridData(
      columns: [for (final index in orderedIndexes) grid.columns[index]],
      rows: [
        for (final row in grid.rows)
          [for (final index in orderedIndexes) row[index]],
      ],
    );
  }

  int _valueCount(dsv.Column column, StoreByDataType? store) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_STRING:
      case ColumnType.COLUMN_TYPE_BASE64:
      case ColumnType.COLUMN_TYPE_JSON:
      case ColumnType.COLUMN_TYPE_YAML:
        return store?.stringValues.length ?? 0;
      case ColumnType.COLUMN_TYPE_INT64:
      case ColumnType.COLUMN_TYPE_DATE:
      case ColumnType.COLUMN_TYPE_DATETIME:
        return store?.int64Values.length ?? 0;
      case ColumnType.COLUMN_TYPE_UINT64:
        return store?.uint64Values.length ?? 0;
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return store?.float64Values.length ?? 0;
      case ColumnType.COLUMN_TYPE_BOOL:
        return store?.boolValues.length ?? 0;
      case ColumnType.COLUMN_TYPE_UNSPECIFIED:
        throw FormatException(
          'column "${column.name}" has an unspecified data type',
        );
    }
    throw FormatException(
      'column "${column.name}" has unsupported type ${column.columnType}',
    );
  }

  String _valueAt(dsv.Column column, StoreByDataType store, int rowIndex) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_STRING:
      case ColumnType.COLUMN_TYPE_BASE64:
      case ColumnType.COLUMN_TYPE_JSON:
      case ColumnType.COLUMN_TYPE_YAML:
        return store.stringValues[rowIndex];
      case ColumnType.COLUMN_TYPE_INT64:
        return store.int64Values[rowIndex].toString();
      case ColumnType.COLUMN_TYPE_DATE:
        return _formatUnixSeconds(
          store.int64Values[rowIndex],
          includeTime: false,
        );
      case ColumnType.COLUMN_TYPE_DATETIME:
        return _formatUnixSeconds(
          store.int64Values[rowIndex],
          includeTime: true,
        );
      case ColumnType.COLUMN_TYPE_UINT64:
        return store.uint64Values[rowIndex].toString();
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return store.float64Values[rowIndex].toString();
      case ColumnType.COLUMN_TYPE_BOOL:
        return store.boolValues[rowIndex].toString();
      case ColumnType.COLUMN_TYPE_UNSPECIFIED:
        throw FormatException(
          'column "${column.name}" has an unspecified data type',
        );
    }
    throw FormatException(
      'column "${column.name}" has unsupported type ${column.columnType}',
    );
  }

  String _formatUnixSeconds(
    $fixnum.Int64 unixSeconds, {
    required bool includeTime,
  }) {
    final value = DateTime.fromMillisecondsSinceEpoch(
      unixSeconds.toInt() * Duration.millisecondsPerSecond,
      isUtc: true,
    );
    final date =
        '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
    if (!includeTime) return date;

    return '$date '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}:'
        '${value.second.toString().padLeft(2, '0')}';
  }

  void _sortBy(dsv.Column column) {
    if (_loading) return;
    setState(() {
      if (_sortColumnName == column.name) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumnName = column.name;
        _sortAscending = true;
      }
    });
    _fetchPage(pageIndex: 0);
  }

  void _reorderColumns(int oldIndex, int newIndex) {
    if (_loading) return;
    if (newIndex == oldIndex) return;

    setState(() {
      final columns = List<dsv.Column>.of(_columns);
      final movedColumn = columns.removeAt(oldIndex);
      columns.insert(newIndex, movedColumn);
      _columns = columns;

      _rows = [
        for (final currentRow in _rows)
          () {
            final row = List<String>.of(currentRow);
            final movedValue = row.removeAt(oldIndex);
            row.insert(newIndex, movedValue);
            return row;
          }(),
      ];
      final visibleNames = {for (final column in _columns) column.name};
      final reorderedVisibleNames = _columns.map((column) => column.name);
      final reorderedIterator = reorderedVisibleNames.iterator;
      _columnOrder = [
        for (final name in _columnOrder)
          if (visibleNames.contains(name))
            (reorderedIterator..moveNext()).current
          else
            name,
      ];
      if (_queryColumns.isNotEmpty) {
        _queryColumns = [
          for (final name in _columnOrder)
            if (_queryColumns.contains(name)) name,
        ];
      }
    });
  }

  void _resizeColumn(dsv.Column column, double delta) {
    if (_loading || delta == 0) return;
    setState(() {
      _columnWidths[column.name] = math.max(
        _minimumColumnWidth,
        _columnWidth(column) + delta,
      );
    });
  }

  void _toggleColumn(String columnName, bool selected) {
    if (_loading) return;
    if (_primaryKeyColumnNames.contains(columnName)) return;
    setState(() {
      final selectedNames = Set<String>.of(_selectedColumnNames);
      if (selected) {
        selectedNames.add(columnName);
      } else {
        selectedNames.remove(columnName);
      }
      _selectedColumnNames = selectedNames;
      _columnSelectionError = null;
    });
  }

  void _applySelectedColumns() {
    final selectedNames = {..._selectedColumnNames, ..._primaryKeyColumnNames};
    if (selectedNames.isEmpty) {
      setState(() {
        _columnSelectionError = 'Select at least one column';
      });
      return;
    }

    setState(() {
      _queryColumns = [
        for (final name in _columnOrder)
          if (selectedNames.contains(name)) name,
      ];
      if (_sortColumnName != null && !selectedNames.contains(_sortColumnName)) {
        _sortColumnName = null;
        _sortAscending = true;
      }
      _selectedColumnNames = selectedNames;
      _columnSelectionError = null;
    });
    _fetchPage(pageIndex: 0);
  }

  Set<String> get _primaryKeyColumnNames => {
    for (final column in _availableColumns)
      if (_isPrimaryKey(column)) column.name,
  };

  List<String> get _queryColumnsWithPrimaryKeys {
    if (_queryColumns.isEmpty) return const [];

    final selectedNames = {..._queryColumns, ..._primaryKeyColumnNames};
    return [
      for (final name in _columnOrder)
        if (selectedNames.contains(name)) name,
    ];
  }

  bool _isPrimaryKey(dsv.Column column) => _isPrimaryKeyColumn(column);

  Future<void> _openAddRowForm() async {
    final insertedCount = await showDialog<$fixnum.Int64>(
      context: context,
      builder: (context) => _RowFormDialog(
        mode: _RowFormMode.add,
        columns: List<dsv.Column>.of(_availableColumns),
        onSubmit: _insertRow,
      ),
    );
    if (!mounted || insertedCount == null) return;

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Inserted $insertedCount '
          'row${insertedCount == $fixnum.Int64.ONE ? '' : 's'}',
        ),
      ),
    );
    await _fetchPage();
  }

  Future<$fixnum.Int64> _insertRow(Map<String, StoreByDataType> data) async {
    final bytes = await _postProtobuf(
      'api/v1/insert_to_view',
      InsertToViewRequest(
        sessionId: widget.session.sessionId,
        viewId: widget.viewId,
        data: data.entries,
      ).writeToBuffer(),
    );
    final decoded = InsertToViewResponse.fromBuffer(bytes);
    if (decoded.code != 0) {
      throw _QueryViewException(
        decoded.message.isNotEmpty
            ? decoded.message
            : 'insert_to_view failed with code ${decoded.code}',
      );
    }
    return decoded.insertedCount;
  }

  Future<$fixnum.Int64> _updateRow(Map<String, StoreByDataType> data) async {
    final bytes = await _postProtobuf(
      'api/v1/update_to_view',
      UpdateToViewRequest(
        sessionId: widget.session.sessionId,
        viewId: widget.viewId,
        data: data.entries,
      ).writeToBuffer(),
    );
    final decoded = UpdateToViewResponse.fromBuffer(bytes);
    if (decoded.code != 0) {
      throw _QueryViewException(
        decoded.message.isNotEmpty
            ? decoded.message
            : 'update_to_view failed with code ${decoded.code}',
      );
    }
    return decoded.updatedCount;
  }

  Future<List<int>> _postProtobuf(String path, List<int> body) async {
    final uri = _apiUri(path);
    final response = await _client.post(
      uri,
      headers: const {
        'Content-Type': 'application/protobuf',
        'Accept': 'application/protobuf',
      },
      body: body,
    );
    if (response.statusCode != 200) {
      throw _QueryViewException('HTTP ${response.statusCode} while calling $uri');
    }
    return response.bodyBytes;
  }

  Future<void> _openModifyRowForm(int rowIndex) async {
    final availableColumns = List<dsv.Column>.of(_availableColumns);
    final valuesFuture = _gridContainsAllColumns
        ? Future.value(_currentRowValues(rowIndex))
        : _queryCompleteRow(rowIndex);
    final updatedCount = await showDialog<$fixnum.Int64>(
      context: context,
      builder: (context) => _RowFormDialog(
        mode: _RowFormMode.modify,
        columns: availableColumns,
        valuesFuture: valuesFuture,
        onSubmit: _updateRow,
      ),
    );
    if (!mounted || updatedCount == null) return;

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Updated $updatedCount '
          'row${updatedCount == $fixnum.Int64.ONE ? '' : 's'}',
        ),
      ),
    );
    await _fetchPage();
  }

  Future<void> _deleteSelectedRows() async {
    if (_loading || _selectedRowIndexes.isEmpty) return;

    final rowIndexes = _selectedRowIndexes.toList()..sort();
    final data = _buildDeleteData(rowIndexes);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (data.isEmpty) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Cannot delete: the view has no primary key column'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete rows'),
        content: Text(
          'Delete ${rowIndexes.length} '
          'selected row${rowIndexes.length == 1 ? '' : 's'}? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-rows'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final deletedCount = await _deleteRows(data);
      if (!mounted) return;
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            'Deleted $deletedCount '
            'row${deletedCount == $fixnum.Int64.ONE ? '' : 's'}',
          ),
        ),
      );
      await _fetchPage();
    } catch (error) {
      if (!mounted) return;
      final message = error is _QueryViewException
          ? error.message
          : 'Unable to delete rows: $error';
      messenger?.showSnackBar(SnackBar(content: Text(message)));
      setState(() => _loading = false);
    }
  }

  Map<String, StoreByDataType> _buildDeleteData(List<int> rowIndexes) {
    final data = <String, StoreByDataType>{};
    for (var columnIndex = 0; columnIndex < _columns.length; columnIndex++) {
      final column = _columns[columnIndex];
      if (!_isPrimaryKey(column)) continue;
      final values = [for (final rowIndex in rowIndexes) _rows[rowIndex][columnIndex]];
      data[column.name] = _storeForGridValues(column, values);
    }
    return data;
  }

  StoreByDataType _storeForGridValues(dsv.Column column, List<String> values) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_STRING:
      case ColumnType.COLUMN_TYPE_BASE64:
      case ColumnType.COLUMN_TYPE_JSON:
      case ColumnType.COLUMN_TYPE_YAML:
        return StoreByDataType(stringValues: values);
      case ColumnType.COLUMN_TYPE_INT64:
        return StoreByDataType(
          int64Values: [for (final value in values) $fixnum.Int64.parseInt(value)],
        );
      case ColumnType.COLUMN_TYPE_UINT64:
        return StoreByDataType(
          uint64Values: [for (final value in values) $fixnum.Int64.parseInt(value)],
        );
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return StoreByDataType(
          float64Values: [for (final value in values) double.parse(value)],
        );
      case ColumnType.COLUMN_TYPE_BOOL:
        return StoreByDataType(
          boolValues: [for (final value in values) value == 'true'],
        );
      case ColumnType.COLUMN_TYPE_DATE:
      case ColumnType.COLUMN_TYPE_DATETIME:
        return StoreByDataType(
          int64Values: [for (final value in values) _gridDateToSeconds(value)],
        );
      case ColumnType.COLUMN_TYPE_UNSPECIFIED:
        return StoreByDataType();
    }
    return StoreByDataType();
  }

  $fixnum.Int64 _gridDateToSeconds(String text) {
    final parsed = DateTime.parse(text.trim());
    final utc = DateTime.utc(
      parsed.year,
      parsed.month,
      parsed.day,
      parsed.hour,
      parsed.minute,
      parsed.second,
    );
    return $fixnum.Int64(
      utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond,
    );
  }

  Future<$fixnum.Int64> _deleteRows(Map<String, StoreByDataType> data) async {
    final bytes = await _postProtobuf(
      'api/v1/delete_to_view',
      DeleteToViewRequest(
        sessionId: widget.session.sessionId,
        viewId: widget.viewId,
        data: data.entries,
      ).writeToBuffer(),
    );
    final decoded = DeleteToViewResponse.fromBuffer(bytes);
    if (decoded.code != 0) {
      throw _QueryViewException(
        decoded.message.isNotEmpty
            ? decoded.message
            : 'delete_to_view failed with code ${decoded.code}',
      );
    }
    return decoded.deletedCount;
  }

  bool get _gridContainsAllColumns {
    if (_columns.length != _availableColumns.length) return false;
    final visibleNames = {for (final column in _columns) column.name};
    return _availableColumns.every(
      (column) => visibleNames.contains(column.name),
    );
  }

  Map<String, String> _currentRowValues(int rowIndex) {
    return {
      for (var columnIndex = 0; columnIndex < _columns.length; columnIndex++)
        _columns[columnIndex].name: _rows[rowIndex][columnIndex],
    };
  }

  Future<Map<String, String>> _queryCompleteRow(int rowIndex) async {
    final request = QueryViewRequest(
      sessionId: widget.session.sessionId,
      viewId: widget.viewId,
      filters: _filters,
      start: $fixnum.Int64(_pageIndex * _pageSize + rowIndex),
      limit: $fixnum.Int64.ONE,
      orderBy: _sortColumnName == null
          ? const []
          : [OrderBy(columnName: _sortColumnName, asc: _sortAscending)],
    );
    final response = await _queryView(request);
    final grid = _decodeGrid(response);
    if (grid.rows.isEmpty) {
      throw const _QueryViewException('The selected row no longer exists');
    }

    final values = <String, String>{
      for (final column in _availableColumns) column.name: '',
    };
    for (var index = 0; index < grid.columns.length; index++) {
      values[grid.columns[index].name] = grid.rows.first[index];
    }
    return values;
  }

  void _applyPageSize() {
    final parsed = int.tryParse(_pageSizeController.text.trim());
    if (parsed == null || parsed <= 0) {
      setState(() {
        _pageSizeError = 'Page size must be a positive integer';
      });
      return;
    }

    setState(() {
      _pageSize = parsed;
      _pageSizeError = null;
    });
    _fetchPage(pageIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildToolbar(theme),
          const Divider(height: 1),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (widget.viewId > $fixnum.Int64.ZERO) ...[
            _buildColumnsSection(theme),
            const Divider(height: 1),
            _buildFiltersSection(theme),
            const Divider(height: 1),
          ],
          Expanded(child: _buildContent()),
          const Divider(height: 1),
          _buildPagination(theme),
        ],
      ),
    );
  }

  Widget _buildToolbar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tableName.isEmpty ? 'Browse data source view' : _tableName,
                  style: theme.textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'View ID: ${widget.viewId}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('add-row-button'),
            tooltip: 'Add row',
            onPressed: _loading || _availableColumns.isEmpty
                ? null
                : _openAddRowForm,
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading || widget.viewId <= $fixnum.Int64.ZERO
                ? null
                : _fetchPage,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SelectableText(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }
    if (_columns.isEmpty) {
      return _loading
          ? const Center(child: CircularProgressIndicator())
          : const Center(child: Text('No columns returned'));
    }
    return _buildGrid();
  }

  Widget _buildColumnsSection(ThemeData theme) {
    return Material(
      color: theme.colorScheme.surface,
      child: ExpansionTile(
        maintainState: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: const Text(
          'Columns',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${_selectedColumnNames.length} of '
          '${_availableColumns.length} selected',
          style: theme.textTheme.bodySmall,
        ),
        children: [
          if (_availableColumns.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _loading ? 'Loading columns…' : 'No columns available',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final column in _availableColumns)
                        SizedBox(
                          width: 260,
                          child: CheckboxListTile(
                            key: ValueKey(
                              'view-column-checkbox-${column.name}',
                            ),
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              _columnSelectionPrimaryLabel(column),
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: _columnSelectionSecondaryLabel(column),
                            value:
                                _isPrimaryKey(column) ||
                                _selectedColumnNames.contains(column.name),
                            enabled: !_loading && !_isPrimaryKey(column),
                            onChanged: _loading || _isPrimaryKey(column)
                                ? null
                                : (selected) => _toggleColumn(
                                    column.name,
                                    selected ?? false,
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: _columnSelectionError == null
                    ? const SizedBox.shrink()
                    : Text(
                        _columnSelectionError!,
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                key: const ValueKey('apply-view-columns'),
                onPressed: _loading || _availableColumns.isEmpty
                    ? null
                    : _applySelectedColumns,
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  dsv.Column? get _filterDraftColumn {
    for (final column in _availableColumns) {
      if (column.name == _filterDraftColumnName) return column;
    }
    return null;
  }

  String _filterColumnLabel(dsv.Column column) {
    final englishName = column.englishName.trim().isEmpty
        ? column.name
        : column.englishName.trim();
    final cnName = column.cnName.trim();
    if (cnName.isNotEmpty && cnName != englishName) {
      return '$englishName($cnName)';
    }
    return englishName;
  }

  String _operatorSymbol(Operator op) {
    switch (op) {
      case Operator.OPERATOR_EQUAL:
        return '=';
      case Operator.OPERATOR_NOT_EQUAL:
        return '!=';
      case Operator.OPERATOR_GREATER_THAN:
        return '>';
      case Operator.OPERATOR_LESS_THAN:
        return '<';
      case Operator.OPERATOR_GREATER_THAN_OR_EQUAL:
        return '>=';
      case Operator.OPERATOR_LESS_THAN_OR_EQUAL:
        return '<=';
      case Operator.OPERATOR_LIKE:
        return 'LIKE';
      case Operator.OPERATOR_NOT_LIKE:
        return 'NOT LIKE';
      case Operator.OPERATOR_IN:
        return 'IN';
      case Operator.OPERATOR_NOT_IN:
        return 'NOT IN';
      case Operator.OPERATOR_UNSPECIFIED:
        return '?';
    }
    return '?';
  }

  bool _isMultiValueOperator(Operator op) {
    return op == Operator.OPERATOR_IN || op == Operator.OPERATOR_NOT_IN;
  }

  bool _isNumericColumn(dsv.Column column) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_INT64:
      case ColumnType.COLUMN_TYPE_UINT64:
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return true;
      default:
        return false;
    }
  }

  bool _isTemporalColumn(dsv.Column column) {
    return column.columnType == ColumnType.COLUMN_TYPE_DATE ||
        column.columnType == ColumnType.COLUMN_TYPE_DATETIME;
  }

  List<Operator> _operatorsForColumn(dsv.Column column) {
    if (_isNumericColumn(column) || _isTemporalColumn(column)) {
      return const [
        Operator.OPERATOR_EQUAL,
        Operator.OPERATOR_NOT_EQUAL,
        Operator.OPERATOR_GREATER_THAN,
        Operator.OPERATOR_GREATER_THAN_OR_EQUAL,
        Operator.OPERATOR_LESS_THAN,
        Operator.OPERATOR_LESS_THAN_OR_EQUAL,
        Operator.OPERATOR_IN,
        Operator.OPERATOR_NOT_IN,
      ];
    }
    if (column.columnType == ColumnType.COLUMN_TYPE_BOOL) {
      return const [Operator.OPERATOR_EQUAL, Operator.OPERATOR_NOT_EQUAL];
    }
    return const [
      Operator.OPERATOR_EQUAL,
      Operator.OPERATOR_NOT_EQUAL,
      Operator.OPERATOR_LIKE,
      Operator.OPERATOR_NOT_LIKE,
      Operator.OPERATOR_IN,
      Operator.OPERATOR_NOT_IN,
    ];
  }

  static const int _maxDisplayedFilterValues = 10;

  String _filterDisplayText(Filter filter) {
    final String value;
    if (!_isMultiValueOperator(filter.op)) {
      value = filter.value;
    } else if (filter.values.length > _maxDisplayedFilterValues) {
      value =
          '${filter.values.take(_maxDisplayedFilterValues).join(', ')}, '
          '… (${filter.values.length} values in total)';
    } else {
      value = filter.values.join(', ');
    }
    return '${filter.columnName} ${_operatorSymbol(filter.op)} $value';
  }

  String? _validateFilterValue(dsv.Column column, String value) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_INT64:
      case ColumnType.COLUMN_TYPE_UINT64:
        return int.tryParse(value) == null
            ? '"$value" must be an integer'
            : null;
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return double.tryParse(value) == null
            ? '"$value" must be a number'
            : null;
      default:
        return null;
    }
  }

  void _addFilter() {
    final column = _filterDraftColumn;
    final op = _filterDraftOp;
    if (column == null || op == null) return;

    final text = _filterValueController.text.trim();
    if (text.isEmpty) {
      setState(() => _filterError = 'Filter value is required');
      return;
    }

    final filter = Filter(columnName: column.name, op: op);
    if (_isMultiValueOperator(op)) {
      final values = text
          .split(RegExp(r'[,\r\n]+'))
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList();
      if (values.isEmpty) {
        setState(() => _filterError = 'Filter value is required');
        return;
      }
      for (final value in values) {
        final error = _validateFilterValue(column, value);
        if (error != null) {
          setState(() => _filterError = error);
          return;
        }
      }
      filter.values.addAll(values);
    } else {
      final error = _validateFilterValue(column, text);
      if (error != null) {
        setState(() => _filterError = error);
        return;
      }
      filter.value = text;
    }

    setState(() {
      _filters.add(filter);
      _filterDraftColumnName = null;
      _filterDraftOp = null;
      _filterValueController.clear();
      _filterError = null;
    });
  }

  void _removeFilter(int index) {
    setState(() {
      _filters.removeAt(index);
      _filterError = null;
    });
  }

  void _applyFilters() {
    setState(() => _filterError = null);
    _fetchPage(pageIndex: 0);
  }

  Future<void> _pickFilterTemporalValue(dsv.Column column) async {
    final includeTime = column.columnType == ColumnType.COLUMN_TYPE_DATETIME;
    final parsedValue = DateTime.tryParse(_filterValueController.text.trim());
    final initialValue = parsedValue ?? DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialValue,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (selectedDate == null || !mounted) return;

    final date =
        '${selectedDate.year.toString().padLeft(4, '0')}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';
    if (!includeTime) {
      _filterValueController.text = date;
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialValue),
    );
    if (selectedTime == null || !mounted) return;
    _filterValueController.text =
        '$date '
        '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}:00';
  }

  Widget _buildFiltersSection(ThemeData theme) {
    final draftColumn = _filterDraftColumn;
    final draftOperators = draftColumn == null
        ? const <Operator>[]
        : _operatorsForColumn(draftColumn);
    final draftOp =
        _filterDraftOp != null && draftOperators.contains(_filterDraftOp)
        ? _filterDraftOp
        : null;
    return Material(
      color: theme.colorScheme.surface,
      child: ExpansionTile(
        maintainState: true,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: const Text(
          'Filters',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${_filters.length} filter${_filters.length == 1 ? '' : 's'}',
          style: theme.textTheme.bodySmall,
        ),
        children: [
          if (_filters.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var index = 0; index < _filters.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Chip(
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        label: Text(
                          _filterDisplayText(_filters[index]),
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          key: ValueKey('remove-filter-$index'),
                          size: 18,
                        ),
                        deleteIconColor: theme.colorScheme.onSecondaryContainer,
                        deleteButtonTooltipMessage: 'Remove filter',
                        onDeleted: _loading ? null : () => _removeFilter(index),
                      ),
                    ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String>(
                    key: const ValueKey('filter-column-dropdown'),
                    initialValue: _filterDraftColumnName,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Choose column',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final column in _availableColumns)
                        DropdownMenuItem(
                          value: column.name,
                          child: Text(
                            _filterColumnLabel(column),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _loading
                        ? null
                        : (name) => setState(() {
                            _filterDraftColumnName = name;
                            _filterDraftOp = null;
                            _filterValueController.clear();
                            _filterError = null;
                          }),
                  ),
                ),
                if (draftColumn != null)
                  SizedBox(
                    width: 170,
                    child: DropdownButtonFormField<Operator>(
                      key: const ValueKey('filter-operator-dropdown'),
                      initialValue: draftOp,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Operator',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final op in draftOperators)
                          DropdownMenuItem(
                            value: op,
                            child: Text(_operatorSymbol(op)),
                          ),
                      ],
                      onChanged: _loading
                          ? null
                          : (op) => setState(() {
                              _filterDraftOp = op;
                              _filterError = null;
                            }),
                    ),
                  ),
                if (draftColumn != null && draftOp != null)
                  _buildFilterValueField(draftColumn, draftOp),
                if (draftColumn != null && draftOp != null)
                  OutlinedButton.icon(
                    key: const ValueKey('add-filter'),
                    onPressed: _loading ? null : _addFilter,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _filterError == null
                    ? const SizedBox.shrink()
                    : Text(
                        _filterError!,
                        style: TextStyle(
                          color: theme.colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                key: const ValueKey('apply-filters'),
                onPressed: _loading ? null : _applyFilters,
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterValueField(dsv.Column column, Operator op) {
    if (_isMultiValueOperator(op)) {
      return SizedBox(
        width: 320,
        child: TextField(
          key: const ValueKey('filter-value-field'),
          controller: _filterValueController,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(
            labelText: 'Filter values',
            hintText: 'Separate values with commas or new lines',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
      );
    }
    if (_isTemporalColumn(column)) {
      final isDate = column.columnType == ColumnType.COLUMN_TYPE_DATE;
      return SizedBox(
        width: 260,
        child: TextField(
          key: const ValueKey('filter-value-field'),
          controller: _filterValueController,
          keyboardType: TextInputType.datetime,
          decoration: InputDecoration(
            labelText: 'Filter value',
            hintText: isDate ? 'YYYY-MM-DD' : 'YYYY-MM-DD HH:MI:SS',
            isDense: true,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              key: const ValueKey('filter-value-picker'),
              tooltip: isDate ? 'Choose date' : 'Choose date and time',
              onPressed: () => _pickFilterTemporalValue(column),
              icon: Icon(isDate ? Icons.calendar_today : Icons.calendar_month),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      width: 220,
      child: TextField(
        key: const ValueKey('filter-value-field'),
        controller: _filterValueController,
        keyboardType: _isNumericColumn(column)
            ? const TextInputType.numberWithOptions(signed: true, decimal: true)
            : TextInputType.text,
        onSubmitted: (_) => _addFilter(),
        decoration: const InputDecoration(
          labelText: 'Filter value',
          isDense: true,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gridWidth = math.max(
          constraints.maxWidth,
          _columns.fold<double>(
            _selectionColumnWidth,
            (width, column) => width + _columnWidth(column),
          ),
        );
        return Scrollbar(
          controller: _horizontalController,
          thumbVisibility: true,
          scrollbarOrientation: ScrollbarOrientation.bottom,
          notificationPredicate: (notification) =>
              notification.metrics.axis == Axis.horizontal,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: gridWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  _buildHeaderRow(),
                  Expanded(
                    child: Scrollbar(
                      controller: _verticalController,
                      thumbVisibility: true,
                      child: _rows.isEmpty
                          ? const Center(child: Text('No rows returned'))
                          : ListView.separated(
                              controller: _verticalController,
                              itemCount: _rows.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) =>
                                  _buildDataRow(index),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow() {
    final theme = Theme.of(context);
    final allRowsSelected =
        _rows.isNotEmpty && _selectedRowIndexes.length == _rows.length;
    final bool? selectAllValue = _selectedRowIndexes.isEmpty
        ? false
        : allRowsSelected
        ? true
        : null;
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _selectionColumnWidth,
            height: 46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: theme.dividerColor)),
              ),
              child: Tooltip(
                message: allRowsSelected
                    ? 'Deselect all rows'
                    : 'Select all rows',
                child: Checkbox(
                  key: const ValueKey('browse-grid-select-all'),
                  tristate: true,
                  value: selectAllValue,
                  onChanged: _loading || _rows.isEmpty
                      ? null
                      : (_) => _toggleAllRows(),
                ),
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _columns.length,
              onReorderItem: _reorderColumns,
              itemBuilder: (context, index) {
                final column = _columns[index];
                return SizedBox(
                  key: ValueKey('browse-column-${column.name}'),
                  width: _columnWidth(column),
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: theme.dividerColor),
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: Row(
                        children: [
                          Expanded(
                            child: Tooltip(
                              message: _columnDescription(column),
                              child: InkWell(
                                onTap: _loading ? null : () => _sortBy(column),
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    right: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _columnLabel(column),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (_sortColumnName == column.name)
                                        Icon(
                                          _sortAscending
                                              ? Icons.arrow_upward
                                              : Icons.arrow_downward,
                                          size: 15,
                                          color: theme.colorScheme.primary,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Tooltip(
                            message: 'Drag to reorder ${column.name}',
                            child: ReorderableDragStartListener(
                              key: ValueKey(
                                'browse-column-drag-${column.name}',
                              ),
                              index: index,
                              enabled: !_loading,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 14,
                                ),
                                child: Icon(Icons.drag_indicator, size: 16),
                              ),
                            ),
                          ),
                          Tooltip(
                            message: 'Drag to resize ${column.name}',
                            child: MouseRegion(
                              cursor: SystemMouseCursors.resizeColumn,
                              child: GestureDetector(
                                key: ValueKey(
                                  'browse-column-resize-${column.name}',
                                ),
                                behavior: HitTestBehavior.opaque,
                                dragStartBehavior: DragStartBehavior.down,
                                onHorizontalDragUpdate: _loading
                                    ? null
                                    : (details) => _resizeColumn(
                                        column,
                                        details.delta.dx,
                                      ),
                                child: SizedBox(
                                  width: _resizeHandleWidth,
                                  height: 46,
                                  child: Center(
                                    child: Container(
                                      width: 1,
                                      height: 30,
                                      color: theme.dividerColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _toggleAllRows() {
    setState(() {
      if (_selectedRowIndexes.length == _rows.length) {
        _selectedRowIndexes = <int>{};
      } else {
        _selectedRowIndexes = {
          for (var rowIndex = 0; rowIndex < _rows.length; rowIndex++) rowIndex,
        };
      }
    });
  }

  void _toggleRow(int rowIndex, bool selected) {
    setState(() {
      final selectedRows = Set<int>.of(_selectedRowIndexes);
      if (selected) {
        selectedRows.add(rowIndex);
      } else {
        selectedRows.remove(rowIndex);
      }
      _selectedRowIndexes = selectedRows;
    });
  }

  Widget _buildDataRow(int rowIndex) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: rowIndex.isEven
          ? theme.colorScheme.surface
          : theme.colorScheme.surfaceContainerLowest,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            SizedBox(
              width: _selectionColumnWidth,
              height: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: theme.dividerColor)),
                ),
                child: Checkbox(
                  key: ValueKey('browse-grid-row-checkbox-$rowIndex'),
                  value: _selectedRowIndexes.contains(rowIndex),
                  onChanged: _loading
                      ? null
                      : (selected) => _toggleRow(rowIndex, selected ?? false),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                key: ValueKey('browse-grid-row-$rowIndex'),
                behavior: HitTestBehavior.opaque,
                onDoubleTap: _loading
                    ? null
                    : () => _openModifyRowForm(rowIndex),
                child: Row(
                  children: [
                    for (
                      var columnIndex = 0;
                      columnIndex < _columns.length;
                      columnIndex++
                    )
                      SizedBox(
                        key: ValueKey(
                          'browse-grid-cell-$rowIndex-'
                          '${_columns[columnIndex].name}',
                        ),
                        width: _columnWidth(_columns[columnIndex]),
                        height: 40,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(color: theme.dividerColor),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            child: SelectableText(
                              _rows[rowIndex][columnIndex],
                              maxLines: 1,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int get _totalPages {
    final total = _totalCount.toInt();
    if (total <= 0) return 1;
    return (total + _pageSize - 1) ~/ _pageSize;
  }

  void _jumpToPage() {
    final parsed = int.tryParse(_pageJumpController.text.trim());
    if (parsed == null || parsed < 1) {
      _pageJumpController.text = '${_pageIndex + 1}';
      return;
    }
    var target = parsed - 1;
    if (_totalCount > $fixnum.Int64.ZERO) {
      target = target.clamp(0, _totalPages - 1);
    }
    if (target == _pageIndex) {
      _pageJumpController.text = '${_pageIndex + 1}';
      return;
    }
    _fetchPage(pageIndex: target);
  }

  Widget _buildPagination(ThemeData theme) {
    final hasValidViewId = widget.viewId > $fixnum.Int64.ZERO;
    final canGoBack = !_loading && _errorMessage == null && _pageIndex > 0;
    final canGoForward =
        !_loading &&
        _errorMessage == null &&
        _columns.isNotEmpty &&
        _rows.length == _pageSize;
    final canJump = !_loading && _errorMessage == null && hasValidViewId;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
          IconButton(
            tooltip: 'Previous page',
            visualDensity: VisualDensity.compact,
            onPressed: canGoBack
                ? () => _fetchPage(pageIndex: _pageIndex - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          SizedBox(
            width: 56,
            child: TextField(
              key: const ValueKey('page-jump-field'),
              controller: _pageJumpController,
              enabled: canJump,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _jumpToPage(),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 8,
                ),
                border: OutlineInputBorder(),
                hintText: 'Page',
              ),
            ),
          ),
          Text('/ $_totalPages'),
          IconButton(
            tooltip: 'Next page',
            visualDensity: VisualDensity.compact,
            onPressed: canGoForward
                ? () => _fetchPage(pageIndex: _pageIndex + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
          const Text('Page size'),
          SizedBox(
            width: 110,
            child: TextField(
              key: const ValueKey('page-size-field'),
              controller: _pageSizeController,
              enabled: !_loading && hasValidViewId,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _applyPageSize(),
              decoration: InputDecoration(
                isDense: true,
                errorText: _pageSizeError,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          OutlinedButton(
            onPressed: _loading || !hasValidViewId ? null : _applyPageSize,
            child: const Text('Apply'),
          ),
          Text(
            '${_rows.length} row${_rows.length == 1 ? '' : 's'} '
            '${_pageIndex * _pageSize + 1}-${_pageIndex * _pageSize + _rows.length} '
            '/ Total: $_totalCount',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          FilledButton.tonalIcon(
            key: const ValueKey('delete-selected-rows'),
            onPressed:
                _loading ||
                    _errorMessage != null ||
                    !hasValidViewId ||
                    _selectedRowIndexes.isEmpty
                ? null
                : _deleteSelectedRows,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.errorContainer,
              foregroundColor: theme.colorScheme.onErrorContainer,
            ),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text('Delete (${_selectedRowIndexes.length})'),
          ),
          ],
        ),
      ),
    );
  }

  double _columnWidth(dsv.Column column) {
    return _columnWidths[column.name] ?? _defaultColumnWidth(column);
  }

  double _defaultColumnWidth(dsv.Column column) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_BOOL:
        return 130;
      case ColumnType.COLUMN_TYPE_INT64:
      case ColumnType.COLUMN_TYPE_UINT64:
      case ColumnType.COLUMN_TYPE_FLOAT64:
      case ColumnType.COLUMN_TYPE_DATE:
      case ColumnType.COLUMN_TYPE_DATETIME:
        return 180;
      case ColumnType.COLUMN_TYPE_STRING:
      case ColumnType.COLUMN_TYPE_BASE64:
      case ColumnType.COLUMN_TYPE_JSON:
      case ColumnType.COLUMN_TYPE_YAML:
      case ColumnType.COLUMN_TYPE_UNSPECIFIED:
        return 240;
    }
    return 240;
  }

  String _columnLabel(dsv.Column column) {
    if (column.englishName.trim().isNotEmpty &&
        column.englishName != column.name) {
      return '${column.englishName} (${column.name})';
    }
    if (column.cnName.trim().isNotEmpty && column.cnName != column.name) {
      return '${column.cnName} (${column.name})';
    }
    return column.name;
  }

  String _columnSelectionPrimaryLabel(dsv.Column column) {
    return column.englishName.trim().isEmpty
        ? column.name
        : column.englishName.trim();
  }

  Widget? _columnSelectionSecondaryLabel(dsv.Column column) {
    final primaryLabel = _columnSelectionPrimaryLabel(column);
    final cnName = column.cnName.trim();
    if (cnName.isEmpty || cnName == primaryLabel) return null;
    return Text(cnName, overflow: TextOverflow.ellipsis);
  }

  String _columnDescription(dsv.Column column) {
    final parts = <String>[
      column.name,
      column.columnType.name,
      if (column.cnName.trim().isNotEmpty) column.cnName,
      if (column.comment.trim().isNotEmpty) column.comment,
    ];
    return parts.join('\n');
  }
}

class _GridData {
  const _GridData({required this.columns, required this.rows});

  final List<dsv.Column> columns;
  final List<List<String>> rows;
}

bool _hasColumnBitFlag(dsv.Column column, ColumnBitFlag flag) {
  return (column.bitFlags & $fixnum.Int64(flag.value)) != $fixnum.Int64.ZERO;
}

bool _isPrimaryKeyColumn(dsv.Column column) =>
    _hasColumnBitFlag(column, ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY);

bool _isAutoIncrementColumn(dsv.Column column) =>
    _hasColumnBitFlag(column, ColumnBitFlag.COLUMN_BIT_FLAG_AUTO_INCREMENT);

enum _RowFormMode { add, modify }

class _RowFormDialog extends StatefulWidget {
  const _RowFormDialog({
    required this.mode,
    required this.columns,
    this.valuesFuture,
    this.onSubmit,
  });

  final _RowFormMode mode;
  final List<dsv.Column> columns;
  final Future<Map<String, String>>? valuesFuture;

  /// Persists the collected row and resolves to the number of inserted rows.
  final Future<$fixnum.Int64> Function(Map<String, StoreByDataType> data)?
  onSubmit;

  @override
  State<_RowFormDialog> createState() => _RowFormDialogState();
}

class _RowFormDialogState extends State<_RowFormDialog> {
  final GlobalKey<_RowFormState> _formKey = GlobalKey<_RowFormState>();
  bool _submitting = false;
  String? _submitError;

  bool get _isAdd => widget.mode == _RowFormMode.add;

  Future<void> _handleSubmit() async {
    final onSubmit = widget.onSubmit;
    final formState = _formKey.currentState;
    if (onSubmit == null || formState == null) return;

    final collected = formState.collectRowData();
    if (collected.error != null) {
      setState(() => _submitError = collected.error);
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final insertedCount = await onSubmit(collected.data!);
      if (!mounted) return;
      Navigator.of(context).pop(insertedCount);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = error is _QueryViewException
            ? error.message
            : 'Unable to ${_isAdd ? 'insert' : 'update'} row: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaSize = MediaQuery.sizeOf(context);
    final isAdd = _isAdd;
    return AlertDialog(
      title: Text(isAdd ? 'Add row' : 'Modify row'),
      content: SizedBox(
        width: math.min(mediaSize.width * 0.8, 680),
        height: math.min(mediaSize.height * 0.7, 620),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildFormContent()),
            if (_submitError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _submitError!,
                  style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton(
          key: ValueKey(isAdd ? 'add-row-submit' : 'modify-row-submit'),
          onPressed: widget.onSubmit == null
              ? () {}
              : (_submitting ? null : _handleSubmit),
          child: _submitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isAdd ? 'Add' : 'Modify'),
        ),
      ],
    );
  }

  Widget _buildFormContent() {
    if (widget.valuesFuture == null) {
      return _RowForm(
        key: _formKey,
        mode: widget.mode,
        columns: widget.columns,
        values: const {},
      );
    }
    return FutureBuilder<Map<String, String>>(
      future: widget.valuesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading complete row…'),
              ],
            ),
          );
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is _QueryViewException
              ? error.message
              : 'Unable to load row: $error';
          return Center(
            child: SelectableText(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }
        return _RowForm(
          key: _formKey,
          mode: widget.mode,
          columns: widget.columns,
          values: snapshot.requireData,
        );
      },
    );
  }
}

class _RowForm extends StatefulWidget {
  const _RowForm({
    super.key,
    required this.mode,
    required this.columns,
    required this.values,
  });

  final _RowFormMode mode;
  final List<dsv.Column> columns;
  final Map<String, String> values;

  @override
  State<_RowForm> createState() => _RowFormState();
}

class _RowFormState extends State<_RowForm> {
  late final List<dsv.Column> _formColumns = [
    for (final column in widget.columns)
      if (widget.mode == _RowFormMode.modify ||
          !(_isPrimaryKeyColumn(column) && _isAutoIncrementColumn(column)))
        column,
  ];
  late final Map<String, TextEditingController> _controllers = {
    for (final column in _formColumns)
      column.name: TextEditingController(
        text: widget.values[column.name] ?? '',
      ),
  };
  late final Map<String, bool> _boolValues = {
    for (final column in _formColumns)
      if (column.columnType == ColumnType.COLUMN_TYPE_BOOL)
        column.name: widget.values[column.name] == 'true',
  };

  String get _keyPrefix =>
      widget.mode == _RowFormMode.add ? 'add-row' : 'modify-row';

  bool _isFieldEnabled(dsv.Column column) =>
      widget.mode == _RowFormMode.add || !_isPrimaryKeyColumn(column);

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Collects the form fields into the `data` map of an [InsertToViewRequest]
  /// or [UpdateToViewRequest].
  ///
  /// Each column contributes a single value. Empty text fields are omitted so
  /// the backend can apply column defaults, except for primary keys which are
  /// always submitted so an update can locate the row. Booleans always
  /// contribute their switch state. Returns the validation error of the first
  /// invalid field instead of the data when a value cannot be parsed to its
  /// column type.
  ({Map<String, StoreByDataType>? data, String? error}) collectRowData() {
    final data = <String, StoreByDataType>{};
    for (final column in _formColumns) {
      if (column.columnType == ColumnType.COLUMN_TYPE_BOOL) {
        data[column.name] = StoreByDataType(
          boolValues: [_boolValues[column.name] ?? false],
        );
        continue;
      }

      final text = (_controllers[column.name]?.text ?? '').trim();
      final keepEmpty = _isPrimaryKeyColumn(column);
      switch (column.columnType) {
        case ColumnType.COLUMN_TYPE_STRING:
        case ColumnType.COLUMN_TYPE_BASE64:
        case ColumnType.COLUMN_TYPE_JSON:
        case ColumnType.COLUMN_TYPE_YAML:
          if (text.isEmpty && !keepEmpty) continue;
          data[column.name] = StoreByDataType(stringValues: [text]);
        case ColumnType.COLUMN_TYPE_INT64:
          if (text.isEmpty && !keepEmpty) continue;
          final value = _tryParseInt64(text);
          if (value == null) {
            return (data: null, error: _invalidValue(column, text, 'an integer'));
          }
          data[column.name] = StoreByDataType(int64Values: [value]);
        case ColumnType.COLUMN_TYPE_UINT64:
          if (text.isEmpty && !keepEmpty) continue;
          final value = text.startsWith('-') ? null : _tryParseInt64(text);
          if (value == null) {
            return (
              data: null,
              error: _invalidValue(column, text, 'a non-negative integer'),
            );
          }
          data[column.name] = StoreByDataType(uint64Values: [value]);
        case ColumnType.COLUMN_TYPE_FLOAT64:
          if (text.isEmpty && !keepEmpty) continue;
          final value = double.tryParse(text);
          if (value == null) {
            return (data: null, error: _invalidValue(column, text, 'a number'));
          }
          data[column.name] = StoreByDataType(float64Values: [value]);
        case ColumnType.COLUMN_TYPE_DATE:
        case ColumnType.COLUMN_TYPE_DATETIME:
          if (text.isEmpty && !keepEmpty) continue;
          final includeTime =
              column.columnType == ColumnType.COLUMN_TYPE_DATETIME;
          final seconds = _tryParseUnixSeconds(text, includeTime: includeTime);
          if (seconds == null) {
            return (
              data: null,
              error: _invalidValue(
                column,
                text,
                includeTime ? 'a valid date and time' : 'a valid date',
              ),
            );
          }
          data[column.name] = StoreByDataType(int64Values: [seconds]);
        case ColumnType.COLUMN_TYPE_BOOL:
        case ColumnType.COLUMN_TYPE_UNSPECIFIED:
          break;
      }
    }
    return (data: data, error: null);
  }

  String _invalidValue(dsv.Column column, String value, String requirement) {
    return '${_rowFormColumnLabel(column)}: "$value" must be $requirement';
  }

  $fixnum.Int64? _tryParseInt64(String text) {
    try {
      return $fixnum.Int64.parseInt(text);
    } on FormatException {
      return null;
    }
  }

  $fixnum.Int64? _tryParseUnixSeconds(String text, {required bool includeTime}) {
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return null;
    final utc = includeTime
        ? DateTime.utc(
            parsed.year,
            parsed.month,
            parsed.day,
            parsed.hour,
            parsed.minute,
            parsed.second,
          )
        : DateTime.utc(parsed.year, parsed.month, parsed.day);
    return $fixnum.Int64(
      utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          children: [
            for (var index = 0; index < _formColumns.length; index++) ...[
              if (index > 0) const SizedBox(height: 16),
              _buildColumnField(_formColumns[index]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildColumnField(dsv.Column column) {
    final enabled = _isFieldEnabled(column);

    if (column.columnType == ColumnType.COLUMN_TYPE_BOOL) {
      return SwitchListTile(
        key: ValueKey('$_keyPrefix-field-${column.name}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        title: Text(_rowFormColumnLabel(column)),
        value: _boolValues[column.name] ?? false,
        onChanged: enabled
            ? (value) => setState(() => _boolValues[column.name] = value)
            : null,
      );
    }

    final isDate = column.columnType == ColumnType.COLUMN_TYPE_DATE;
    final isDateTime = column.columnType == ColumnType.COLUMN_TYPE_DATETIME;
    if (isDate || isDateTime) {
      return TextFormField(
        key: ValueKey('$_keyPrefix-field-${column.name}'),
        controller: _controllers[column.name],
        enabled: enabled,
        keyboardType: TextInputType.datetime,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: _rowFormColumnLabel(column),
          hintText: isDate ? 'YYYY-MM-DD' : 'YYYY-MM-DD HH:MI:SS',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            key: ValueKey('$_keyPrefix-picker-${column.name}'),
            tooltip: isDate ? 'Choose date' : 'Choose date and time',
            onPressed: enabled
                ? () => _pickTemporalValue(column, includeTime: isDateTime)
                : null,
            icon: Icon(isDate ? Icons.calendar_today : Icons.calendar_month),
          ),
        ),
      );
    }

    final isMultiline = _isMultilineTextColumn(column);
    if (isMultiline) {
      return SizedBox(
        height: 180,
        child: TextFormField(
          key: ValueKey('$_keyPrefix-field-${column.name}'),
          controller: _controllers[column.name],
          enabled: enabled,
          expands: true,
          minLines: null,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textAlignVertical: TextAlignVertical.top,
          decoration: InputDecoration(
            labelText: _rowFormColumnLabel(column),
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
      );
    }

    return TextFormField(
      key: ValueKey('$_keyPrefix-field-${column.name}'),
      controller: _controllers[column.name],
      enabled: enabled,
      maxLines: 1,
      keyboardType: _numericKeyboardType(column),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: _rowFormColumnLabel(column),
        border: const OutlineInputBorder(),
      ),
    );
  }

  TextInputType? _numericKeyboardType(dsv.Column column) {
    switch (column.columnType) {
      case ColumnType.COLUMN_TYPE_INT64:
        return const TextInputType.numberWithOptions(signed: true);
      case ColumnType.COLUMN_TYPE_UINT64:
        return TextInputType.number;
      case ColumnType.COLUMN_TYPE_FLOAT64:
        return const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        );
      default:
        return null;
    }
  }

  bool _isMultilineTextColumn(dsv.Column column) {
    if (column.columnType == ColumnType.COLUMN_TYPE_JSON ||
        column.columnType == ColumnType.COLUMN_TYPE_YAML) {
      return true;
    }

    final value = _controllers[column.name]?.text ?? '';
    if (value.contains('\n') || value.contains('\r')) return true;

    final metadata = [
      column.name,
      column.englishName,
      column.cnName,
      column.comment,
    ].join(' ').toLowerCase();
    final tokens = metadata.split(RegExp('[^a-z0-9]+'));
    return tokens.contains('json') ||
        tokens.contains('yaml') ||
        tokens.contains('yml');
  }

  Future<void> _pickTemporalValue(
    dsv.Column column, {
    required bool includeTime,
  }) async {
    final controller = _controllers[column.name]!;
    final parsedValue = DateTime.tryParse(controller.text.trim());
    final now = DateTime.now();
    final initialValue = parsedValue ?? now;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialValue,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (selectedDate == null || !mounted) return;

    if (!includeTime) {
      controller.text = _formatDate(selectedDate);
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialValue),
    );
    if (selectedTime == null || !mounted) return;
    final seconds = parsedValue?.second ?? 0;
    controller.text =
        '${_formatDate(selectedDate)} '
        '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  String _rowFormColumnLabel(dsv.Column column) {
    final englishName = column.englishName.trim().isEmpty
        ? column.name
        : column.englishName.trim();
    final cnName = column.cnName.trim();
    final displayName = cnName.isEmpty || cnName == englishName
        ? englishName
        : '$englishName ($cnName)';
    return displayName == column.name
        ? displayName
        : '$displayName [${column.name}]';
  }
}

class _QueryViewException implements Exception {
  const _QueryViewException(this.message);

  final String message;

  @override
  String toString() => message;
}
