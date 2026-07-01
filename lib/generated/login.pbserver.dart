// This is a generated file - do not edit.
//
// Generated from login.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'login.pb.dart' as $0;
import 'login.pbjson.dart';

export 'login.pb.dart';

abstract class LoginServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetGlobalConfigsResponse> getGlobalConfigs(
      $pb.ServerContext ctx, $0.GetGlobalConfigsRequest request);
  $async.Future<$0.LoginResponse> login(
      $pb.ServerContext ctx, $0.LoginRequest request);
  $async.Future<$0.LogoutResponse> logout(
      $pb.ServerContext ctx, $0.LogoutRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetGlobalConfigs':
        return $0.GetGlobalConfigsRequest();
      case 'Login':
        return $0.LoginRequest();
      case 'Logout':
        return $0.LogoutRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetGlobalConfigs':
        return getGlobalConfigs(ctx, request as $0.GetGlobalConfigsRequest);
      case 'Login':
        return login(ctx, request as $0.LoginRequest);
      case 'Logout':
        return logout(ctx, request as $0.LogoutRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => LoginServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => LoginServiceBase$messageJson;
}
