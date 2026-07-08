import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_admin_site/tabs.dart';

void main() {
  testWidgets('single click activates a tab', (tester) async {
    String? activatedId;

    await tester.pumpWidget(
      _testApp(
        tabs: const [
          OpenTab(id: 'one', title: 'One', child: Text('First page')),
          OpenTab(id: 'two', title: 'Two', child: Text('Second page')),
        ],
        activeId: 'one',
        onActivate: (id) => activatedId = id,
      ),
    );

    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();

    expect(activatedId, 'two');
  });

  testWidgets('double click on a link tab opens it externally', (tester) async {
    final openedIds = <String>[];

    await tester.pumpWidget(
      _testApp(
        tabs: const [
          OpenTab(
            id: 'external',
            title: 'External',
            isLink: true,
            child: Text('External page'),
          ),
        ],
        activeId: 'external',
        onOpenExternal: openedIds.add,
      ),
    );

    await tester.tap(find.text('External'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('External'));
    await tester.pumpAndSettle();

    expect(openedIds, ['external']);
  });

  testWidgets('double click on a regular tab does not open externally', (
    tester,
  ) async {
    final openedIds = <String>[];

    await tester.pumpWidget(
      _testApp(
        tabs: const [
          OpenTab(id: 'local', title: 'Local', child: Text('Local page')),
        ],
        activeId: 'local',
        onOpenExternal: openedIds.add,
      ),
    );

    await tester.tap(find.text('Local'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();

    expect(openedIds, isEmpty);
  });

  testWidgets('close button closes the corresponding tab', (tester) async {
    String? closedId;

    await tester.pumpWidget(
      _testApp(
        tabs: const [
          OpenTab(id: 'one', title: 'One', child: Text('First page')),
        ],
        activeId: 'one',
        onClose: (id) => closedId = id,
      ),
    );

    await tester.tap(find.byIcon(Icons.close));

    expect(closedId, 'one');
  });
}

Widget _testApp({
  required List<OpenTab> tabs,
  required String? activeId,
  ValueChanged<String>? onActivate,
  ValueChanged<String>? onClose,
  ValueChanged<String>? onOpenExternal,
}) {
  return MaterialApp(
    home: Scaffold(
      body: TabbedContentArea(
        tabs: tabs,
        activeId: activeId,
        onActivate: onActivate ?? (_) {},
        onClose: onClose ?? (_) {},
        onOpenExternal: onOpenExternal ?? (_) {},
        emptyState: const Text('Empty'),
      ),
    ),
  );
}
