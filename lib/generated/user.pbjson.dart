// This is a generated file - do not edit.
//
// Generated from user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 4, '10': 'userId'},
    {'1': 'user_name', '3': 2, '4': 1, '5': 9, '10': 'userName'},
    {'1': 'passwd', '3': 3, '4': 1, '5': 9, '10': 'passwd'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEhcKB3VzZXJfaWQYASABKARSBnVzZXJJZBIbCgl1c2VyX25hbWUYAiABKAlSCHVzZX'
    'JOYW1lEhYKBnBhc3N3ZBgDIAEoCVIGcGFzc3dk');

@$core.Deprecated('Use addUserRequestDescriptor instead')
const AddUserRequest$json = {
  '1': 'AddUserRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'user',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.User',
      '10': 'user'
    },
  ],
};

/// Descriptor for `AddUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addUserRequestDescriptor = $convert.base64Decode(
    'Cg5BZGRVc2VyUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSKAoEdXNlch'
    'gCIAEoCzIULmNzaGFycF9iYWNrZW5kLlVzZXJSBHVzZXI=');

@$core.Deprecated('Use addUserResponseDescriptor instead')
const AddUserResponse$json = {
  '1': 'AddUserResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `AddUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addUserResponseDescriptor = $convert.base64Decode(
    'Cg9BZGRVc2VyUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgASgJUg'
    'dtZXNzYWdl');

@$core.Deprecated('Use listUserRequestDescriptor instead')
const ListUserRequest$json = {
  '1': 'ListUserRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `ListUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUserRequestDescriptor = $convert.base64Decode(
    'Cg9MaXN0VXNlclJlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklk');

@$core.Deprecated('Use listUserResponseDescriptor instead')
const ListUserResponse$json = {
  '1': 'ListUserResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'users',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.User',
      '10': 'users'
    },
  ],
};

/// Descriptor for `ListUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listUserResponseDescriptor = $convert.base64Decode(
    'ChBMaXN0VXNlclJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZRgCIAEoCV'
    'IHbWVzc2FnZRIqCgV1c2VycxgDIAMoCzIULmNzaGFycF9iYWNrZW5kLlVzZXJSBXVzZXJz');

@$core.Deprecated('Use modifyUserRequestDescriptor instead')
const ModifyUserRequest$json = {
  '1': 'ModifyUserRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 4, '10': 'userId'},
    {'1': 'passwd', '3': 3, '4': 1, '5': 9, '10': 'passwd'},
  ],
};

/// Descriptor for `ModifyUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyUserRequestDescriptor = $convert.base64Decode(
    'ChFNb2RpZnlVc2VyUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSFwoHdX'
    'Nlcl9pZBgCIAEoBFIGdXNlcklkEhYKBnBhc3N3ZBgDIAEoCVIGcGFzc3dk');

@$core.Deprecated('Use modifyUserResponseDescriptor instead')
const ModifyUserResponse$json = {
  '1': 'ModifyUserResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ModifyUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyUserResponseDescriptor = $convert.base64Decode(
    'ChJNb2RpZnlVc2VyUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgAS'
    'gJUgdtZXNzYWdl');

@$core.Deprecated('Use removeUserRequestDescriptor instead')
const RemoveUserRequest$json = {
  '1': 'RemoveUserRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 4, '10': 'userId'},
  ],
};

/// Descriptor for `RemoveUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeUserRequestDescriptor = $convert.base64Decode(
    'ChFSZW1vdmVVc2VyUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSFwoHdX'
    'Nlcl9pZBgCIAEoBFIGdXNlcklk');

@$core.Deprecated('Use removeUserResponseDescriptor instead')
const RemoveUserResponse$json = {
  '1': 'RemoveUserResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `RemoveUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeUserResponseDescriptor = $convert.base64Decode(
    'ChJSZW1vdmVVc2VyUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgAS'
    'gJUgdtZXNzYWdl');

const $core.Map<$core.String, $core.dynamic> UserServiceBase$json = {
  '1': 'UserService',
  '2': [
    {
      '1': 'AddUser',
      '2': '.csharp_backend.AddUserRequest',
      '3': '.csharp_backend.AddUserResponse',
      '4': {}
    },
    {
      '1': 'ListUser',
      '2': '.csharp_backend.ListUserRequest',
      '3': '.csharp_backend.ListUserResponse',
      '4': {}
    },
    {
      '1': 'ModifyUser',
      '2': '.csharp_backend.ModifyUserRequest',
      '3': '.csharp_backend.ModifyUserResponse',
      '4': {}
    },
    {
      '1': 'RemoveUser',
      '2': '.csharp_backend.RemoveUserRequest',
      '3': '.csharp_backend.RemoveUserResponse',
      '4': {}
    },
  ],
};

@$core.Deprecated('Use userServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    UserServiceBase$messageJson = {
  '.csharp_backend.AddUserRequest': AddUserRequest$json,
  '.csharp_backend.User': User$json,
  '.csharp_backend.AddUserResponse': AddUserResponse$json,
  '.csharp_backend.ListUserRequest': ListUserRequest$json,
  '.csharp_backend.ListUserResponse': ListUserResponse$json,
  '.csharp_backend.ModifyUserRequest': ModifyUserRequest$json,
  '.csharp_backend.ModifyUserResponse': ModifyUserResponse$json,
  '.csharp_backend.RemoveUserRequest': RemoveUserRequest$json,
  '.csharp_backend.RemoveUserResponse': RemoveUserResponse$json,
};

/// Descriptor for `UserService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List userServiceDescriptor = $convert.base64Decode(
    'CgtVc2VyU2VydmljZRJMCgdBZGRVc2VyEh4uY3NoYXJwX2JhY2tlbmQuQWRkVXNlclJlcXVlc3'
    'QaHy5jc2hhcnBfYmFja2VuZC5BZGRVc2VyUmVzcG9uc2UiABJPCghMaXN0VXNlchIfLmNzaGFy'
    'cF9iYWNrZW5kLkxpc3RVc2VyUmVxdWVzdBogLmNzaGFycF9iYWNrZW5kLkxpc3RVc2VyUmVzcG'
    '9uc2UiABJVCgpNb2RpZnlVc2VyEiEuY3NoYXJwX2JhY2tlbmQuTW9kaWZ5VXNlclJlcXVlc3Qa'
    'Ii5jc2hhcnBfYmFja2VuZC5Nb2RpZnlVc2VyUmVzcG9uc2UiABJVCgpSZW1vdmVVc2VyEiEuY3'
    'NoYXJwX2JhY2tlbmQuUmVtb3ZlVXNlclJlcXVlc3QaIi5jc2hhcnBfYmFja2VuZC5SZW1vdmVV'
    'c2VyUmVzcG9uc2UiAA==');
