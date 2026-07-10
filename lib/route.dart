import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:flutter/material.dart';

import 'browse_data_source_view.dart';
import 'generated/data_source_view.pb.dart' hide Column, View;
import 'list_data_source.dart';
import 'list_data_source_view.dart';
import 'list_menu.dart';
import 'session.dart';
import 'user.dart';

// Returns the content widget for the given menu link, or null if not mapped.
// For link 'data_source_view', target carries the data_source_view_id.
Widget? buildRouteWidget(
  String link,
  AppSession session, {
  String target = '',
  required ValueChanged<DataSourceView> onBrowseDataSourceView,
}) {
  switch (link) {
    case 'menus':
      return ListMenuPage(session: session);
    case 'mysql_servers':
      return ListDataSourcePage(session: session);
    case 'users':
      return ListUserPage(session: session);
    case 'views':
      return ListDataSourceViewPage(
        session: session,
        onBrowse: onBrowseDataSourceView,
      );
    case 'data_source_view':
      return BrowseDataSourceViewPage(
        session: session,
        viewId: $fixnum.Int64(int.tryParse(target.trim()) ?? 0),
      );
    default:
      return null;
  }
}
