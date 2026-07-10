// This is a generated file - do not edit.
//
// Generated from data_source_view.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'data_source_view.pb.dart' as $0;
import 'data_source_view.pbjson.dart';

export 'data_source_view.pb.dart';

abstract class DataSourceViewServiceBase extends $pb.GeneratedService {
  $async.Future<$0.AddDataSourceViewResponse> addDataSourceView(
      $pb.ServerContext ctx, $0.AddDataSourceViewRequest request);
  $async.Future<$0.ListDataSourceViewResponse> listDataSourceView(
      $pb.ServerContext ctx, $0.ListDataSourceViewRequest request);
  $async.Future<$0.ModifyDataSourceViewResponse> modifyDataSourceView(
      $pb.ServerContext ctx, $0.ModifyDataSourceViewRequest request);
  $async.Future<$0.RemoveDataSourceViewResponse> removeDataSourceView(
      $pb.ServerContext ctx, $0.RemoveDataSourceViewRequest request);
  $async.Future<$0.QueryTableMetaResponse> queryTableMeta(
      $pb.ServerContext ctx, $0.QueryTableMetaRequest request);
  $async.Future<$0.QueryViewResponse> queryView(
      $pb.ServerContext ctx, $0.QueryViewRequest request);
  $async.Future<$0.InsertToViewResponse> insertToView(
      $pb.ServerContext ctx, $0.InsertToViewRequest request);
  $async.Future<$0.UpdateToViewResponse> updateToView(
      $pb.ServerContext ctx, $0.UpdateToViewRequest request);
  $async.Future<$0.DeleteToViewResponse> deleteToView(
      $pb.ServerContext ctx, $0.DeleteToViewRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'AddDataSourceView':
        return $0.AddDataSourceViewRequest();
      case 'ListDataSourceView':
        return $0.ListDataSourceViewRequest();
      case 'ModifyDataSourceView':
        return $0.ModifyDataSourceViewRequest();
      case 'RemoveDataSourceView':
        return $0.RemoveDataSourceViewRequest();
      case 'QueryTableMeta':
        return $0.QueryTableMetaRequest();
      case 'QueryView':
        return $0.QueryViewRequest();
      case 'InsertToView':
        return $0.InsertToViewRequest();
      case 'UpdateToView':
        return $0.UpdateToViewRequest();
      case 'DeleteToView':
        return $0.DeleteToViewRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'AddDataSourceView':
        return addDataSourceView(ctx, request as $0.AddDataSourceViewRequest);
      case 'ListDataSourceView':
        return listDataSourceView(ctx, request as $0.ListDataSourceViewRequest);
      case 'ModifyDataSourceView':
        return modifyDataSourceView(
            ctx, request as $0.ModifyDataSourceViewRequest);
      case 'RemoveDataSourceView':
        return removeDataSourceView(
            ctx, request as $0.RemoveDataSourceViewRequest);
      case 'QueryTableMeta':
        return queryTableMeta(ctx, request as $0.QueryTableMetaRequest);
      case 'QueryView':
        return queryView(ctx, request as $0.QueryViewRequest);
      case 'InsertToView':
        return insertToView(ctx, request as $0.InsertToViewRequest);
      case 'UpdateToView':
        return updateToView(ctx, request as $0.UpdateToViewRequest);
      case 'DeleteToView':
        return deleteToView(ctx, request as $0.DeleteToViewRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      DataSourceViewServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => DataSourceViewServiceBase$messageJson;
}
