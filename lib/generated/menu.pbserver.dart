// This is a generated file - do not edit.
//
// Generated from menu.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'menu.pb.dart' as $0;
import 'menu.pbjson.dart';

export 'menu.pb.dart';

abstract class MenuServiceBase extends $pb.GeneratedService {
  $async.Future<$0.AddMenuResponse> addMenu(
      $pb.ServerContext ctx, $0.AddMenuRequest request);
  $async.Future<$0.ListMenuResponse> listMenu(
      $pb.ServerContext ctx, $0.ListMenuRequest request);
  $async.Future<$0.RemoveMenuResponse> removeMenu(
      $pb.ServerContext ctx, $0.RemoveMenuRequest request);
  $async.Future<$0.ModifyMenuResponse> modifyMenu(
      $pb.ServerContext ctx, $0.ModifyMenuRequest request);
  $async.Future<$0.LoadMenuTreeResponse> loadMenuTree(
      $pb.ServerContext ctx, $0.LoadMenuTreeRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'AddMenu':
        return $0.AddMenuRequest();
      case 'ListMenu':
        return $0.ListMenuRequest();
      case 'RemoveMenu':
        return $0.RemoveMenuRequest();
      case 'ModifyMenu':
        return $0.ModifyMenuRequest();
      case 'LoadMenuTree':
        return $0.LoadMenuTreeRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'AddMenu':
        return addMenu(ctx, request as $0.AddMenuRequest);
      case 'ListMenu':
        return listMenu(ctx, request as $0.ListMenuRequest);
      case 'RemoveMenu':
        return removeMenu(ctx, request as $0.RemoveMenuRequest);
      case 'ModifyMenu':
        return modifyMenu(ctx, request as $0.ModifyMenuRequest);
      case 'LoadMenuTree':
        return loadMenuTree(ctx, request as $0.LoadMenuTreeRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => MenuServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MenuServiceBase$messageJson;
}
