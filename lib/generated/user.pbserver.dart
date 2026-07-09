// This is a generated file - do not edit.
//
// Generated from user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'user.pb.dart' as $0;
import 'user.pbjson.dart';

export 'user.pb.dart';

abstract class UserServiceBase extends $pb.GeneratedService {
  $async.Future<$0.AddUserResponse> addUser(
      $pb.ServerContext ctx, $0.AddUserRequest request);
  $async.Future<$0.ListUserResponse> listUser(
      $pb.ServerContext ctx, $0.ListUserRequest request);
  $async.Future<$0.ModifyUserResponse> modifyUser(
      $pb.ServerContext ctx, $0.ModifyUserRequest request);
  $async.Future<$0.RemoveUserResponse> removeUser(
      $pb.ServerContext ctx, $0.RemoveUserRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'AddUser':
        return $0.AddUserRequest();
      case 'ListUser':
        return $0.ListUserRequest();
      case 'ModifyUser':
        return $0.ModifyUserRequest();
      case 'RemoveUser':
        return $0.RemoveUserRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'AddUser':
        return addUser(ctx, request as $0.AddUserRequest);
      case 'ListUser':
        return listUser(ctx, request as $0.ListUserRequest);
      case 'ModifyUser':
        return modifyUser(ctx, request as $0.ModifyUserRequest);
      case 'RemoveUser':
        return removeUser(ctx, request as $0.RemoveUserRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => UserServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => UserServiceBase$messageJson;
}
