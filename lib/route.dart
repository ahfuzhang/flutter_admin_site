import 'package:flutter/material.dart';

import 'list_data_source.dart';
import 'list_data_source_view.dart';
import 'list_menu.dart';
import 'session.dart';

// Returns the content widget for the given menu link, or null if not mapped.
Widget? buildRouteWidget(String link, AppSession session) {
  switch (link) {
    case 'menus':
      return ListMenuPage(session: session);
    case 'mysql_servers':
      return ListDataSourcePage(session: session);
    case 'views':
      return ListDataSourceViewPage(session: session);
    default:
      return null;
  }
}
