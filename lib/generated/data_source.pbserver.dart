// This is a generated file - do not edit.
//
// Generated from data_source.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'data_source.pb.dart' as $0;
import 'data_source.pbjson.dart';

export 'data_source.pb.dart';

abstract class DataSourceServiceBase extends $pb.GeneratedService {
  $async.Future<$0.AddDataSourceResponse> addDataSource(
      $pb.ServerContext ctx, $0.AddDataSourceRequest request);
  $async.Future<$0.ListDataSourceResponse> listDataSource(
      $pb.ServerContext ctx, $0.ListDataSourceRequest request);
  $async.Future<$0.ModifyDataSourceResponse> modifyDataSource(
      $pb.ServerContext ctx, $0.ModifyDataSourceRequest request);
  $async.Future<$0.RemoveDataSourceResponse> removeDataSource(
      $pb.ServerContext ctx, $0.RemoveDataSourceRequest request);
  $async.Future<$0.TestDataSourceResponse> testDataSource(
      $pb.ServerContext ctx, $0.TestDataSourceRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'AddDataSource':
        return $0.AddDataSourceRequest();
      case 'ListDataSource':
        return $0.ListDataSourceRequest();
      case 'ModifyDataSource':
        return $0.ModifyDataSourceRequest();
      case 'RemoveDataSource':
        return $0.RemoveDataSourceRequest();
      case 'TestDataSource':
        return $0.TestDataSourceRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'AddDataSource':
        return addDataSource(ctx, request as $0.AddDataSourceRequest);
      case 'ListDataSource':
        return listDataSource(ctx, request as $0.ListDataSourceRequest);
      case 'ModifyDataSource':
        return modifyDataSource(ctx, request as $0.ModifyDataSourceRequest);
      case 'RemoveDataSource':
        return removeDataSource(ctx, request as $0.RemoveDataSourceRequest);
      case 'TestDataSource':
        return testDataSource(ctx, request as $0.TestDataSourceRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      DataSourceServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => DataSourceServiceBase$messageJson;
}
