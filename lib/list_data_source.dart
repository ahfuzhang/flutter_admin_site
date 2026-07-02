import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'generated/data_source.pb.dart';
import 'session.dart';

class ListDataSourcePage extends StatefulWidget {
  const ListDataSourcePage({super.key, required this.session});

  final AppSession session;

  @override
  State<ListDataSourcePage> createState() => _ListDataSourcePageState();
}

class _ListDataSourcePageState extends State<ListDataSourcePage> {
  List<DataSource> _dataSources = [];
  List<DataSource> _sortedDataSources = [];
  bool _loading = false;
  String? _errorMessage;

  int _sortColumnIndex = -1;
  bool _sortAscending = true;

  static const List<String> _colLabels = [
    'ID', 'Name', 'Host', 'Port', 'User', 'Database', 'Charset',
    'Max Pool Size', 'Conn Reset', 'Conn Timeout(s)', 'Cmd Timeout(s)', 'Options', 'Actions',
  ];
  static const List<double> _minColWidths = [
    60.0, 120.0, 140.0, 70.0, 100.0, 120.0, 80.0, 90.0, 90.0, 110.0, 110.0, 140.0, 80.0,
  ];
  final List<double> _colWidths = [
    70.0, 140.0, 160.0, 80.0, 110.0, 140.0, 90.0, 100.0, 100.0, 120.0, 120.0, 160.0, 90.0,
  ];

  final _headerHorizCtrl = ScrollController();
  final _bodyHorizCtrl = ScrollController();
  bool _syncingScroll = false;

  @override
  void initState() {
    super.initState();
    _headerHorizCtrl.addListener(_onHeaderScroll);
    _bodyHorizCtrl.addListener(_onBodyScroll);
    _fetchDataSources();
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

  Future<void> _fetchDataSources() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final request = ListDataSourceRequest(sessionId: widget.session.sessionId);
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/list_data_source');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = ListDataSourceResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          setState(() {
            _dataSources = decoded.dataSources.toList();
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
    if (colIndex == _colLabels.length - 1) return; // Actions column is not sortable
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
    _sortedDataSources = List.from(_dataSources);
    if (_sortColumnIndex < 0) return;
    _sortedDataSources.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = a.dataSourceId.compareTo(b.dataSourceId);
        case 1:
          cmp = a.dataSourceName.compareTo(b.dataSourceName);
        case 2:
          cmp = a.dataSourceHost.compareTo(b.dataSourceHost);
        case 3:
          cmp = a.dataSourcePort.compareTo(b.dataSourcePort);
        case 4:
          cmp = a.dataSourceUser.compareTo(b.dataSourceUser);
        case 5:
          cmp = a.dataSourceDb.compareTo(b.dataSourceDb);
        case 6:
          cmp = a.charset.compareTo(b.charset);
        case 7:
          cmp = a.maxPoolSize.compareTo(b.maxPoolSize);
        case 8:
          cmp = a.connectionReset == b.connectionReset
              ? 0
              : (a.connectionReset ? 1 : -1);
        case 9:
          cmp = a.connectionTimeOutSeconds.compareTo(b.connectionTimeOutSeconds);
        case 10:
          cmp = a.commandTimeoutSeconds.compareTo(b.commandTimeoutSeconds);
        case 11:
          cmp = a.options.compareTo(b.options);
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
  }

  double get _totalWidth => _colWidths.fold(0.0, (s, w) => s + w);

  Future<void> _removeDataSource($fixnum.Int64 dataSourceId) async {
    try {
      final request = RemoveDataSourceRequest(
        sessionId: widget.session.sessionId,
        dataSourceId: dataSourceId,
      );
      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/remove_data_source');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = RemoveDataSourceResponse.fromBuffer(response.bodyBytes);
        if (decoded.code == 0) {
          _fetchDataSources();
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

  void _showAddDataSourceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _DataSourceFormDialog(
        session: widget.session,
        onSuccess: _fetchDataSources,
      ),
    );
  }

  void _showModifyDataSourceDialog(DataSource dataSource) {
    showDialog(
      context: context,
      builder: (ctx) => _DataSourceFormDialog(
        session: widget.session,
        onSuccess: _fetchDataSources,
        existing: dataSource,
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text('Data Sources', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Mysql Server'),
            onPressed: _loading ? null : _showAddDataSourceDialog,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loading ? null : _fetchDataSources,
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
    if (_sortedDataSources.isEmpty) {
      return Center(
        child: Text(
          'No data sources found',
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
            itemCount: _sortedDataSources.length,
            separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1),
            itemBuilder: (context, i) => _buildDataRow(_sortedDataSources[i], i),
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(DataSource dataSource, int rowIndex) {
    final isEven = rowIndex % 2 == 0;
    final theme = Theme.of(context);
    return GestureDetector(
      onDoubleTap: () => _showModifyDataSourceDialog(dataSource),
      child: Container(
        height: 36,
        color: isEven ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerLow,
        child: Row(
          children: [
            _cell(dataSource.dataSourceId.toString(), 0),
            _cell(dataSource.dataSourceName, 1),
            _cell(dataSource.dataSourceHost, 2),
            _cell(dataSource.dataSourcePort.toString(), 3),
            _cell(dataSource.dataSourceUser, 4),
            _cell(dataSource.dataSourceDb, 5),
            _cell(dataSource.charset, 6),
            _cell(dataSource.maxPoolSize.toString(), 7),
            _cell(dataSource.connectionReset.toString(), 8),
            _cell(dataSource.connectionTimeOutSeconds.toString(), 9),
            _cell(dataSource.commandTimeoutSeconds.toString(), 10),
            _cell(dataSource.options, 11),
            SizedBox(
              width: _colWidths[12],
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
                    onPressed: () => _removeDataSource(dataSource.dataSourceId),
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
        'Total: ${_dataSources.length} record${_dataSources.length == 1 ? '' : 's'}',
        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.outline),
      ),
    );
  }
}

class _DataSourceFormDialog extends StatefulWidget {
  const _DataSourceFormDialog({
    required this.session,
    required this.onSuccess,
    this.existing,
  });

  final AppSession session;
  final VoidCallback onSuccess;
  final DataSource? existing;

  bool get isModify => existing != null;

  @override
  State<_DataSourceFormDialog> createState() => _DataSourceFormDialogState();
}

class _DataSourceFormDialogState extends State<_DataSourceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.existing?.dataSourceName);
  late final _hostCtrl = TextEditingController(text: widget.existing?.dataSourceHost);
  late final _portCtrl = TextEditingController(
      text: widget.existing != null ? widget.existing!.dataSourcePort.toString() : '3306');
  late final _userCtrl = TextEditingController(text: widget.existing?.dataSourceUser);
  late final _pwdCtrl = TextEditingController(text: widget.existing?.dataSourcePwd);
  late final _dbCtrl = TextEditingController(text: widget.existing?.dataSourceDb);
  late final _charsetCtrl =
      TextEditingController(text: widget.existing?.charset ?? 'utf8mb4');
  late final _maxPoolSizeCtrl = TextEditingController(
      text: widget.existing != null ? widget.existing!.maxPoolSize.toString() : '10');
  late final _connTimeoutCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.connectionTimeOutSeconds.toString()
          : '15');
  late final _cmdTimeoutCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.commandTimeoutSeconds.toString()
          : '30');
  late final _optionsCtrl = TextEditingController(text: widget.existing?.options);
  late bool _connectionReset = widget.existing?.connectionReset ?? true;

  bool _submitting = false;
  String? _errorMessage;

  bool _testing = false;
  String? _testResultMessage;
  bool _testSucceeded = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _userCtrl.dispose();
    _pwdCtrl.dispose();
    _dbCtrl.dispose();
    _charsetCtrl.dispose();
    _maxPoolSizeCtrl.dispose();
    _connTimeoutCtrl.dispose();
    _cmdTimeoutCtrl.dispose();
    _optionsCtrl.dispose();
    super.dispose();
  }

  String? _validateInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (int.tryParse(v.trim()) == null) return 'Must be an integer';
    return null;
  }

  DataSource _buildDataSource() {
    return DataSource(
      dataSourceId: widget.existing?.dataSourceId,
      dataSourceName: _nameCtrl.text.trim(),
      dataSourceHost: _hostCtrl.text.trim(),
      dataSourcePort: int.parse(_portCtrl.text.trim()),
      dataSourceUser: _userCtrl.text.trim(),
      dataSourcePwd: _pwdCtrl.text,
      dataSourceDb: _dbCtrl.text.trim(),
      charset: _charsetCtrl.text.trim(),
      maxPoolSize: int.parse(_maxPoolSizeCtrl.text.trim()),
      connectionReset: _connectionReset,
      connectionTimeOutSeconds: int.parse(_connTimeoutCtrl.text.trim()),
      commandTimeoutSeconds: int.parse(_cmdTimeoutCtrl.text.trim()),
      options: _optionsCtrl.text.trim(),
    );
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _testing = true;
      _testResultMessage = null;
    });

    try {
      final request = TestDataSourceRequest(
        sessionId: widget.session.sessionId,
        dataSource: _buildDataSource(),
      );

      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl).resolve('api/v1/test_data_source');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/protobuf'},
        body: request.writeToBuffer(),
      );

      if (response.statusCode == 200) {
        final decoded = TestDataSourceResponse.fromBuffer(response.bodyBytes);
        setState(() {
          _testSucceeded = decoded.code == 0;
          _testResultMessage = decoded.message.isNotEmpty
              ? decoded.message
              : (_testSucceeded ? 'Connection succeeded' : 'Error (code: ${decoded.code})');
        });
      } else {
        setState(() {
          _testSucceeded = false;
          _testResultMessage = 'HTTP ${response.statusCode}: ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        _testSucceeded = false;
        _testResultMessage = 'Error: $e';
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final dataSource = _buildDataSource();

      final baseUrl = widget.session.siteUrl;
      final normalizedUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
      final uri = Uri.parse(normalizedUrl)
          .resolve(widget.isModify ? 'api/v1/modify_data_source' : 'api/v1/add_data_source');

      final List<int> body;
      if (widget.isModify) {
        body = ModifyDataSourceRequest(
          sessionId: widget.session.sessionId,
          dataSource: dataSource,
        ).writeToBuffer();
      } else {
        body = AddDataSourceRequest(
          sessionId: widget.session.sessionId,
          dataSource: dataSource,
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
          final decoded = ModifyDataSourceResponse.fromBuffer(response.bodyBytes);
          code = decoded.code;
          message = decoded.message;
        } else {
          final decoded = AddDataSourceResponse.fromBuffer(response.bodyBytes);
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
    bool obscureText = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isModify ? 'Modify Mysql Server' : 'Add Mysql Server'),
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
                _field('Name', _nameCtrl),
                _field('Host', _hostCtrl),
                _field('Port', _portCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('User', _userCtrl),
                _field('Password', _pwdCtrl, obscureText: true),
                _field('Database', _dbCtrl),
                _field('Charset', _charsetCtrl),
                _field('Max Pool Size', _maxPoolSizeCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('Connection Timeout (s)', _connTimeoutCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('Command Timeout (s)', _cmdTimeoutCtrl,
                    validator: _validateInt,
                    keyboardType: TextInputType.number),
                _field('Options', _optionsCtrl, validator: (v) => null),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Connection Reset'),
                    value: _connectionReset,
                    onChanged: (v) => setState(() => _connectionReset = v ?? false),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: _testing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cable, size: 18),
                    label: const Text('Test Connection'),
                    onPressed: _testing ? null : _testConnection,
                  ),
                ),
                if (_testResultMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _testResultMessage!,
                      style: TextStyle(
                        color: _testSucceeded ? Colors.green : Colors.red,
                        fontSize: 13,
                      ),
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
