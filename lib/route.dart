import 'package:flutter/material.dart';

import 'generated/data_source_view.pb.dart' hide Column, View;
import 'list_data_source.dart';
import 'list_data_source_view.dart';
import 'list_menu.dart';
import 'session.dart';
import 'user.dart';

// Returns the content widget for the given menu link, or null if not mapped.
Widget? buildRouteWidget(
  String link,
  AppSession session, {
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
    default:
      return null;
  }
}
