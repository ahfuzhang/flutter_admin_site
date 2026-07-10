import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_admin_site/browse_data_source_view.dart';
import 'package:flutter_admin_site/generated/data_source_view.pb.dart' as dsv;
import 'package:flutter_admin_site/session.dart';

void main() {
  const session = AppSession(
    siteUrl: 'https://example.test/admin',
    sessionId: 'session-123',
    userName: 'tester',
  );

  testWidgets('requires a positive view_id', (tester) async {
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      return http.Response('', 500);
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrowseDataSourceViewPage(
            session: session,
            viewId: $fixnum.Int64.ZERO,
            client: client,
          ),
        ),
      ),
    );

    expect(
      find.text('view_id is required and must be greater than 0'),
      findsOneWidget,
    );
    expect(requestCount, 0);
  });

  testWidgets('queries, renders, sorts, and paginates view data', (
    tester,
  ) async {
    final requests = <dsv.QueryViewRequest>[];
    final client = MockClient((request) async {
      expect(request.url.path, '/admin/api/v1/query_view');
      final query = dsv.QueryViewRequest.fromBuffer(request.bodyBytes);
      requests.add(query);

      const names = ['Alice', 'Bob'];
      final ids = [$fixnum.Int64(11), $fixnum.Int64(12)];
      final dates = [
        $fixnum.Int64(
          DateTime.utc(2026, 7, 3).millisecondsSinceEpoch ~/
              Duration.millisecondsPerSecond,
        ),
        $fixnum.Int64(
          DateTime.utc(2026, 7, 4).millisecondsSinceEpoch ~/
              Duration.millisecondsPerSecond,
        ),
      ];
      final dateTimes = [
        $fixnum.Int64(
          DateTime.utc(2026, 7, 3, 14, 5, 6).millisecondsSinceEpoch ~/
              Duration.millisecondsPerSecond,
        ),
        $fixnum.Int64(
          DateTime.utc(2026, 7, 4, 15, 6, 7).millisecondsSinceEpoch ~/
              Duration.millisecondsPerSecond,
        ),
      ];
      const jsonValues = ['{"name":"Alice"}', '{"name":"Bob"}'];
      const yamlValues = ['name: Alice', 'name: Bob'];
      final start = query.start.toInt();
      final end = (start + query.limit.toInt()).clamp(0, names.length);
      final safeStart = start.clamp(0, names.length);
      final allData = <String, dsv.StoreByDataType>{
        'id': dsv.StoreByDataType(uint64Values: ids.sublist(safeStart, end)),
        'name': dsv.StoreByDataType(
          stringValues: names.sublist(safeStart, end),
        ),
        'birthday': dsv.StoreByDataType(
          int64Values: dates.sublist(safeStart, end),
        ),
        'created_at': dsv.StoreByDataType(
          int64Values: dateTimes.sublist(safeStart, end),
        ),
        'profile_json': dsv.StoreByDataType(
          stringValues: jsonValues.sublist(safeStart, end),
        ),
        'profile_yaml': dsv.StoreByDataType(
          stringValues: yamlValues.sublist(safeStart, end),
        ),
      };
      final selectedNames = query.columns.isEmpty
          ? allData.keys.toSet()
          : query.columns.toSet();
      final response = dsv.QueryViewResponse(
        totalCount: $fixnum.Int64(names.length),
        data: allData.entries.where(
          (entry) => selectedNames.contains(entry.key),
        ),
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              cnName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              cnName: '姓名',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
            dsv.Column(
              name: 'birthday',
              columnType: dsv.ColumnType.COLUMN_TYPE_DATE,
            ),
            dsv.Column(
              name: 'created_at',
              columnType: dsv.ColumnType.COLUMN_TYPE_DATETIME,
            ),
            dsv.Column(
              name: 'profile_json',
              englishName: 'Profile JSON',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
            dsv.Column(
              name: 'profile_yaml',
              englishName: 'Profile YAML',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 600,
            child: BrowseDataSourceViewPage(
              session: session,
              viewId: $fixnum.Int64(42),
              client: client,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.sessionId, 'session-123');
    expect(requests.single.viewId, $fixnum.Int64(42));
    expect(requests.single.start, $fixnum.Int64.ZERO);
    expect(requests.single.limit, $fixnum.Int64(50));
    expect(requests.single.columns, isEmpty);
    expect(find.text('users'), findsOneWidget);
    expect(find.text('ID (id)'), findsOneWidget);
    expect(find.text('Name (name)'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('2026-07-03'), findsOneWidget);
    expect(find.text('2026-07-03 14:05:06'), findsOneWidget);

    final selectAllCheckbox = find.byKey(
      const ValueKey('browse-grid-select-all'),
    );
    final firstRowCheckbox = find.byKey(
      const ValueKey('browse-grid-row-checkbox-0'),
    );
    final secondRowCheckbox = find.byKey(
      const ValueKey('browse-grid-row-checkbox-1'),
    );
    expect(tester.widget<Checkbox>(selectAllCheckbox).value, isFalse);
    expect(tester.widget<Checkbox>(firstRowCheckbox).value, isFalse);
    expect(tester.widget<Checkbox>(secondRowCheckbox).value, isFalse);

    await tester.tap(firstRowCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(selectAllCheckbox).value, isNull);
    expect(tester.widget<Checkbox>(firstRowCheckbox).value, isTrue);
    expect(tester.widget<Checkbox>(secondRowCheckbox).value, isFalse);

    await tester.tap(selectAllCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(selectAllCheckbox).value, isTrue);
    expect(tester.widget<Checkbox>(firstRowCheckbox).value, isTrue);
    expect(tester.widget<Checkbox>(secondRowCheckbox).value, isTrue);

    await tester.tap(selectAllCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(selectAllCheckbox).value, isFalse);
    expect(tester.widget<Checkbox>(firstRowCheckbox).value, isFalse);
    expect(tester.widget<Checkbox>(secondRowCheckbox).value, isFalse);

    final idColumn = find.byKey(const ValueKey('browse-column-id'));
    final firstIdCell = find.byKey(const ValueKey('browse-grid-cell-0-id'));
    final initialIdWidth = tester.getSize(idColumn).width;
    final resizeHandle = find.byKey(const ValueKey('browse-column-resize-id'));
    await tester.drag(resizeHandle, const Offset(60, 0));
    await tester.pumpAndSettle();

    final resizedIdWidth = tester.getSize(idColumn).width;
    expect(resizedIdWidth, closeTo(initialIdWidth + 60, 1));
    expect(tester.getSize(firstIdCell).width, resizedIdWidth);

    final dragHandle = find.byKey(const ValueKey('browse-column-drag-id'));
    final dragGesture = await tester.startGesture(tester.getCenter(dragHandle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var step = 0; step < 6; step++) {
      await dragGesture.moveBy(const Offset(50, 0));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await dragGesture.up();
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Name (name)')).dx,
      lessThan(tester.getTopLeft(find.text('ID (id)')).dx),
    );
    expect(
      tester.getTopLeft(find.text('Alice')).dx,
      lessThan(tester.getTopLeft(find.text('11')).dx),
    );

    await tester.tap(find.text('ID (id)'));
    await tester.pumpAndSettle();

    expect(requests, hasLength(2));
    expect(requests.last.orderBy, hasLength(1));
    expect(requests.last.orderBy.single.columnName, 'id');
    expect(requests.last.orderBy.single.asc, isTrue);
    expect(tester.getSize(idColumn).width, resizedIdWidth);
    expect(
      tester.getTopLeft(find.text('Name (name)')).dx,
      lessThan(tester.getTopLeft(find.text('ID (id)')).dx),
    );

    await tester.enterText(find.byKey(const ValueKey('page-size-field')), '1');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(requests.last.start, $fixnum.Int64.ZERO);
    expect(requests.last.limit, $fixnum.Int64.ONE);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();

    expect(requests.last.start, $fixnum.Int64.ONE);
    expect(requests.last.limit, $fixnum.Int64.ONE);
    final pageJumpField = find.byKey(const ValueKey('page-jump-field'));
    expect(tester.widget<TextField>(pageJumpField).controller?.text, '2');
    expect(find.text('/ 2'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);

    await tester.enterText(pageJumpField, '1');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();

    expect(requests.last.start, $fixnum.Int64.ZERO);
    expect(requests.last.limit, $fixnum.Int64.ONE);
    expect(tester.widget<TextField>(pageJumpField).controller?.text, '1');
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);

    await tester.enterText(pageJumpField, '99');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();

    expect(requests.last.start, $fixnum.Int64.ONE);
    expect(tester.widget<TextField>(pageJumpField).controller?.text, '2');
    expect(find.text('Bob'), findsOneWidget);

    await tester.enterText(pageJumpField, '1');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);

    await tester.tap(find.text('Columns'));
    await tester.pumpAndSettle();

    final nameCheckbox = find.byKey(
      const ValueKey('view-column-checkbox-name'),
    );
    final idCheckbox = find.byKey(const ValueKey('view-column-checkbox-id'));
    expect(find.text('ID'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('姓名'), findsOneWidget);
    expect(tester.widget<CheckboxListTile>(idCheckbox).value, isTrue);
    expect(tester.widget<CheckboxListTile>(idCheckbox).enabled, isFalse);
    expect(tester.widget<CheckboxListTile>(idCheckbox).onChanged, isNull);
    expect(tester.widget<CheckboxListTile>(nameCheckbox).value, isTrue);

    await tester.tap(idCheckbox);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(idCheckbox).value, isTrue);

    await tester.tap(nameCheckbox);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(nameCheckbox).value, isFalse);

    await tester.tap(find.byKey(const ValueKey('apply-view-columns')));
    await tester.pumpAndSettle();

    expect(
      requests.last.columns,
      orderedEquals([
        'id',
        'birthday',
        'created_at',
        'profile_json',
        'profile_yaml',
      ]),
    );
    expect(requests.last.start, $fixnum.Int64.ZERO);
    expect(find.text('Name (name)'), findsNothing);
    expect(find.text('Alice'), findsNothing);
    expect(tester.widget<CheckboxListTile>(nameCheckbox).value, isFalse);

    await tester.tap(find.text('Columns'));
    await tester.pumpAndSettle();

    final requestCountBeforeDoubleClick = requests.length;
    final firstRow = find.byKey(const ValueKey('browse-grid-row-0'));
    await tester.tap(firstRow);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(firstRow);
    await tester.pumpAndSettle();

    expect(requests, hasLength(requestCountBeforeDoubleClick + 1));
    expect(requests.last.columns, isEmpty);
    expect(requests.last.start, $fixnum.Int64.ZERO);
    expect(requests.last.limit, $fixnum.Int64.ONE);
    expect(find.text('Modify row'), findsOneWidget);

    final nameField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('modify-row-field-name')),
    );
    expect(nameField.controller!.text, 'Alice');

    final dateFieldFinder = find.byKey(
      const ValueKey('modify-row-field-birthday'),
    );
    final dateField = tester.widget<TextFormField>(dateFieldFinder);
    expect(dateField.controller!.text, '2026-07-03');
    await tester.enterText(dateFieldFinder, '2027-08-09');
    expect(dateField.controller!.text, '2027-08-09');

    final datePicker = find.byKey(const ValueKey('modify-row-picker-birthday'));
    await tester.ensureVisible(datePicker);
    await tester.tap(datePicker);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dateField.controller!.text, '2027-08-09');

    final dateTimeFieldFinder = find.byKey(
      const ValueKey('modify-row-field-created_at'),
    );
    final dateTimeField = tester.widget<TextFormField>(dateTimeFieldFinder);
    expect(dateTimeField.controller!.text, '2026-07-03 14:05:06');

    final dateTimePicker = find.byKey(
      const ValueKey('modify-row-picker-created_at'),
    );
    await tester.ensureVisible(dateTimePicker);
    await tester.tap(dateTimePicker);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dateTimeField.controller!.text, '2026-07-03 14:05:06');

    final jsonFieldFinder = find.byKey(
      const ValueKey('modify-row-field-profile_json'),
    );
    final jsonField = tester.widget<TextFormField>(jsonFieldFinder);
    final jsonTextField = tester.widget<TextField>(
      find.descendant(of: jsonFieldFinder, matching: find.byType(TextField)),
    );
    expect(jsonField.controller!.text, '{"name":"Alice"}');
    expect(jsonTextField.expands, isTrue);
    expect(jsonTextField.maxLines, isNull);
    expect(tester.getSize(jsonFieldFinder).height, 180);

    final yamlFieldFinder = find.byKey(
      const ValueKey('modify-row-field-profile_yaml'),
    );
    final yamlField = tester.widget<TextFormField>(yamlFieldFinder);
    final yamlTextField = tester.widget<TextField>(
      find.descendant(of: yamlFieldFinder, matching: find.byType(TextField)),
    );
    expect(yamlField.controller!.text, 'name: Alice');
    expect(yamlTextField.expands, isTrue);
    expect(yamlTextField.maxLines, isNull);
    expect(tester.getSize(yamlFieldFinder).height, 180);
  });

  testWidgets('adds, applies, and removes filters', (tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final requests = <dsv.QueryViewRequest>[];
    final client = MockClient((request) async {
      requests.add(dsv.QueryViewRequest.fromBuffer(request.bodyBytes));
      final response = dsv.QueryViewResponse(
        data: {
          'id': dsv.StoreByDataType(uint64Values: [$fixnum.Int64(11)]),
          'name': dsv.StoreByDataType(stringValues: const ['Alice']),
        }.entries,
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              cnName: '姓名',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 700,
            child: BrowseDataSourceViewPage(
              session: session,
              viewId: $fixnum.Int64(42),
              client: client,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    // String column: column label follows english_name(cn_name).
    await tester.tap(find.byKey(const ValueKey('filter-column-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name(姓名)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('filter-operator-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LIKE').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('filter-value-field')),
      'Ali',
    );
    await tester.tap(find.byKey(const ValueKey('add-filter')));
    await tester.pumpAndSettle();
    expect(find.text('name LIKE Ali'), findsOneWidget);

    // Numeric column with IN: values entered on multiple lines.
    await tester.tap(find.byKey(const ValueKey('filter-column-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ID').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-operator-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IN').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('filter-value-field')),
      '11,\n12',
    );
    await tester.tap(find.byKey(const ValueKey('add-filter')));
    await tester.pumpAndSettle();
    expect(find.text('id IN 11, 12'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('apply-filters')));
    await tester.pumpAndSettle();
    expect(requests, hasLength(2));
    expect(requests.last.filters, [
      dsv.Filter(
        columnName: 'name',
        op: dsv.Operator.OPERATOR_LIKE,
        value: 'Ali',
      ),
      dsv.Filter(
        columnName: 'id',
        op: dsv.Operator.OPERATOR_IN,
        values: const ['11', '12'],
      ),
    ]);

    await tester.tap(find.byKey(const ValueKey('remove-filter-0')));
    await tester.pumpAndSettle();
    expect(find.text('name LIKE Ali'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('apply-filters')));
    await tester.pumpAndSettle();
    expect(requests, hasLength(3));
    expect(requests.last.filters, [
      dsv.Filter(
        columnName: 'id',
        op: dsv.Operator.OPERATOR_IN,
        values: const ['11', '12'],
      ),
    ]);

    // IN filters with more than 10 values show a truncated summary.
    await tester.tap(find.byKey(const ValueKey('filter-column-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ID').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-operator-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IN').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('filter-value-field')),
      List.generate(12, (index) => '${index + 1}').join(','),
    );
    await tester.tap(find.byKey(const ValueKey('add-filter')));
    await tester.pumpAndSettle();
    expect(
      find.text('id IN 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, … (12 values in total)'),
      findsOneWidget,
    );
  });

  testWidgets('add and modify forms follow column definitions', (tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final client = MockClient((request) async {
      final response = dsv.QueryViewResponse(
        totalCount: $fixnum.Int64.ONE,
        data: {
          'id': dsv.StoreByDataType(uint64Values: [$fixnum.Int64(11)]),
          'name': dsv.StoreByDataType(stringValues: const ['Alice']),
          'is_active': dsv.StoreByDataType(boolValues: const [true]),
        }.entries,
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value |
                    dsv.ColumnBitFlag.COLUMN_BIT_FLAG_AUTO_INCREMENT.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
            dsv.Column(
              name: 'is_active',
              englishName: 'Active',
              columnType: dsv.ColumnType.COLUMN_TYPE_BOOL,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrowseDataSourceViewPage(
            session: session,
            viewId: $fixnum.Int64(42),
            client: client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Add form: the auto-increment primary key has no input field.
    await tester.tap(find.byKey(const ValueKey('add-row-button')));
    await tester.pumpAndSettle();
    expect(find.text('Add row'), findsOneWidget);
    expect(find.byKey(const ValueKey('add-row-field-id')), findsNothing);
    expect(find.byKey(const ValueKey('add-row-field-name')), findsOneWidget);
    final addBoolField = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('add-row-field-is_active')),
    );
    expect(addBoolField.value, isFalse);
    expect(addBoolField.onChanged, isNotNull);
    expect(find.byKey(const ValueKey('add-row-submit')), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Add row'), findsNothing);

    // Modify form: the primary key is shown but disabled.
    final firstRow = find.byKey(const ValueKey('browse-grid-row-0'));
    await tester.tap(firstRow);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(firstRow);
    await tester.pumpAndSettle();
    expect(find.text('Modify row'), findsOneWidget);

    final idField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('modify-row-field-id')),
    );
    expect(idField.enabled, isFalse);
    expect(idField.controller!.text, '11');

    final nameField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('modify-row-field-name')),
    );
    expect(nameField.enabled, isTrue);
    expect(nameField.controller!.text, 'Alice');

    final modifyBoolField = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('modify-row-field-is_active')),
    );
    expect(modifyBoolField.value, isTrue);
    expect(modifyBoolField.onChanged, isNotNull);
    expect(find.byKey(const ValueKey('modify-row-submit')), findsOneWidget);
  });

  testWidgets('inserts a row, reports the count, and refreshes', (tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    var queryCount = 0;
    final inserts = <dsv.InsertToViewRequest>[];
    final client = MockClient((request) async {
      if (request.url.path == '/admin/api/v1/insert_to_view') {
        inserts.add(dsv.InsertToViewRequest.fromBuffer(request.bodyBytes));
        final response = dsv.InsertToViewResponse(
          insertedCount: $fixnum.Int64.ONE,
        );
        return http.Response.bytes(
          response.writeToBuffer(),
          200,
          headers: const {'content-type': 'application/protobuf'},
        );
      }

      expect(request.url.path, '/admin/api/v1/query_view');
      queryCount++;
      final response = dsv.QueryViewResponse(
        totalCount: $fixnum.Int64.ONE,
        data: {
          'id': dsv.StoreByDataType(uint64Values: [$fixnum.Int64(11)]),
          'name': dsv.StoreByDataType(stringValues: const ['Alice']),
          'is_active': dsv.StoreByDataType(boolValues: const [true]),
        }.entries,
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value |
                    dsv.ColumnBitFlag.COLUMN_BIT_FLAG_AUTO_INCREMENT.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
            dsv.Column(
              name: 'is_active',
              englishName: 'Active',
              columnType: dsv.ColumnType.COLUMN_TYPE_BOOL,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrowseDataSourceViewPage(
            session: session,
            viewId: $fixnum.Int64(42),
            client: client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(queryCount, 1);

    await tester.tap(find.byKey(const ValueKey('add-row-button')));
    await tester.pumpAndSettle();
    expect(find.text('Add row'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('add-row-field-name')),
      'Bob',
    );
    await tester.tap(find.byKey(const ValueKey('add-row-field-is_active')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-row-submit')));
    await tester.pumpAndSettle();

    // Dialog closes, the count is surfaced, and the grid re-queries.
    expect(find.text('Add row'), findsNothing);
    expect(inserts, hasLength(1));
    expect(inserts.single.sessionId, 'session-123');
    expect(inserts.single.viewId, $fixnum.Int64(42));
    // Auto-increment primary key is not part of the submitted data.
    expect(inserts.single.data.containsKey('id'), isFalse);
    expect(inserts.single.data['name']!.stringValues, const ['Bob']);
    expect(inserts.single.data['is_active']!.boolValues, const [true]);
    expect(find.text('Inserted 1 row'), findsOneWidget);
    expect(queryCount, 2);
  });

  testWidgets('updates a row with its primary key and refreshes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    var queryCount = 0;
    final updates = <dsv.UpdateToViewRequest>[];
    final client = MockClient((request) async {
      if (request.url.path == '/admin/api/v1/update_to_view') {
        updates.add(dsv.UpdateToViewRequest.fromBuffer(request.bodyBytes));
        final response = dsv.UpdateToViewResponse(
          updatedCount: $fixnum.Int64.ONE,
        );
        return http.Response.bytes(
          response.writeToBuffer(),
          200,
          headers: const {'content-type': 'application/protobuf'},
        );
      }

      expect(request.url.path, '/admin/api/v1/query_view');
      queryCount++;
      final response = dsv.QueryViewResponse(
        totalCount: $fixnum.Int64.ONE,
        data: {
          'id': dsv.StoreByDataType(uint64Values: [$fixnum.Int64(11)]),
          'name': dsv.StoreByDataType(stringValues: const ['Alice']),
          'is_active': dsv.StoreByDataType(boolValues: const [true]),
        }.entries,
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
            dsv.Column(
              name: 'is_active',
              englishName: 'Active',
              columnType: dsv.ColumnType.COLUMN_TYPE_BOOL,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrowseDataSourceViewPage(
            session: session,
            viewId: $fixnum.Int64(42),
            client: client,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(queryCount, 1);

    // The grid already holds every column, so opening the form needs no query.
    final firstRow = find.byKey(const ValueKey('browse-grid-row-0'));
    await tester.tap(firstRow);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(firstRow);
    await tester.pumpAndSettle();
    expect(find.text('Modify row'), findsOneWidget);
    expect(queryCount, 1);

    await tester.enterText(
      find.byKey(const ValueKey('modify-row-field-name')),
      'Alice II',
    );
    await tester.tap(find.byKey(const ValueKey('modify-row-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Modify row'), findsNothing);
    expect(updates, hasLength(1));
    expect(updates.single.sessionId, 'session-123');
    expect(updates.single.viewId, $fixnum.Int64(42));
    // The primary key must be submitted so the backend can locate the row.
    expect(updates.single.data['id']!.uint64Values, [$fixnum.Int64(11)]);
    expect(updates.single.data['name']!.stringValues, const ['Alice II']);
    expect(updates.single.data['is_active']!.boolValues, const [true]);
    expect(find.text('Updated 1 row'), findsOneWidget);
    expect(queryCount, 2);
  });

  testWidgets('deletes selected rows by primary key and refreshes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    var queryCount = 0;
    final deletes = <dsv.DeleteToViewRequest>[];
    final client = MockClient((request) async {
      if (request.url.path == '/admin/api/v1/delete_to_view') {
        deletes.add(dsv.DeleteToViewRequest.fromBuffer(request.bodyBytes));
        final response = dsv.DeleteToViewResponse(
          deletedCount: $fixnum.Int64(2),
        );
        return http.Response.bytes(
          response.writeToBuffer(),
          200,
          headers: const {'content-type': 'application/protobuf'},
        );
      }

      expect(request.url.path, '/admin/api/v1/query_view');
      queryCount++;
      final response = dsv.QueryViewResponse(
        totalCount: $fixnum.Int64(2),
        data: {
          'id': dsv.StoreByDataType(
            uint64Values: [$fixnum.Int64(11), $fixnum.Int64(12)],
          ),
          'name': dsv.StoreByDataType(stringValues: const ['Alice', 'Bob']),
        }.entries,
        defines: dsv.View(
          table: 'users',
          columns: [
            dsv.Column(
              name: 'id',
              englishName: 'ID',
              columnType: dsv.ColumnType.COLUMN_TYPE_UINT64,
              bitFlags: $fixnum.Int64(
                dsv.ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY.value,
              ),
            ),
            dsv.Column(
              name: 'name',
              englishName: 'Name',
              columnType: dsv.ColumnType.COLUMN_TYPE_STRING,
            ),
          ],
        ),
      );
      return http.Response.bytes(
        response.writeToBuffer(),
        200,
        headers: const {'content-type': 'application/protobuf'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 900,
            height: 700,
            child: BrowseDataSourceViewPage(
              session: session,
              viewId: $fixnum.Int64(42),
              client: client,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(queryCount, 1);

    // No selection yet: the delete button is disabled.
    final deleteButton = find.byKey(const ValueKey('delete-selected-rows'));
    expect(
      tester.widget<FilledButton>(deleteButton).onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('browse-grid-select-all')));
    await tester.pump();
    expect(find.text('Delete (2)'), findsOneWidget);

    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Delete rows'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-delete-rows')));
    await tester.pumpAndSettle();

    expect(deletes, hasLength(1));
    expect(deletes.single.sessionId, 'session-123');
    expect(deletes.single.viewId, $fixnum.Int64(42));
    expect(deletes.single.data.containsKey('name'), isFalse);
    expect(deletes.single.data['id']!.uint64Values, [
      $fixnum.Int64(11),
      $fixnum.Int64(12),
    ]);
    expect(find.text('Deleted 2 rows'), findsOneWidget);
    expect(queryCount, 2);
  });
}
