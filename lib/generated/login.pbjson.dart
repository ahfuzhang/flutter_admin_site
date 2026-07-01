// This is a generated file - do not edit.
//
// Generated from login.proto.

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

@$core.Deprecated('Use getGlobalConfigsRequestDescriptor instead')
const GetGlobalConfigsRequest$json = {
  '1': 'GetGlobalConfigsRequest',
  '2': [
    {'1': 'user_agent', '3': 1, '4': 1, '5': 9, '10': 'userAgent'},
  ],
};

/// Descriptor for `GetGlobalConfigsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGlobalConfigsRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRHbG9iYWxDb25maWdzUmVxdWVzdBIdCgp1c2VyX2FnZW50GAEgASgJUgl1c2VyQWdlbn'
        'Q=');

@$core.Deprecated('Use getGlobalConfigsResponseDescriptor instead')
const GetGlobalConfigsResponse$json = {
  '1': 'GetGlobalConfigsResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'salt', '3': 3, '4': 1, '5': 9, '10': 'salt'},
    {'1': 'api_path', '3': 4, '4': 1, '5': 9, '10': 'apiPath'},
  ],
};

/// Descriptor for `GetGlobalConfigsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGlobalConfigsResponseDescriptor = $convert.base64Decode(
    'ChhHZXRHbG9iYWxDb25maWdzUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYW'
    'dlGAIgASgJUgdtZXNzYWdlEhIKBHNhbHQYAyABKAlSBHNhbHQSGQoIYXBpX3BhdGgYBCABKAlS'
    'B2FwaVBhdGg=');

@$core.Deprecated('Use loginRequestDescriptor instead')
const LoginRequest$json = {
  '1': 'LoginRequest',
  '2': [
    {'1': 'user_name', '3': 1, '4': 1, '5': 9, '10': 'userName'},
    {'1': 'passwd', '3': 2, '4': 1, '5': 9, '10': 'passwd'},
  ],
};

/// Descriptor for `LoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginRequestDescriptor = $convert.base64Decode(
    'CgxMb2dpblJlcXVlc3QSGwoJdXNlcl9uYW1lGAEgASgJUgh1c2VyTmFtZRIWCgZwYXNzd2QYAi'
    'ABKAlSBnBhc3N3ZA==');

@$core.Deprecated('Use loginResponseDescriptor instead')
const LoginResponse$json = {
  '1': 'LoginResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'session', '3': 3, '4': 1, '5': 9, '10': 'session'},
  ],
};

/// Descriptor for `LoginResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginResponseDescriptor = $convert.base64Decode(
    'Cg1Mb2dpblJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZRgCIAEoCVIHbW'
    'Vzc2FnZRIYCgdzZXNzaW9uGAMgASgJUgdzZXNzaW9u');

@$core.Deprecated('Use logoutRequestDescriptor instead')
const LogoutRequest$json = {
  '1': 'LogoutRequest',
  '2': [
    {'1': 'session', '3': 1, '4': 1, '5': 9, '10': 'session'},
  ],
};

/// Descriptor for `LogoutRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logoutRequestDescriptor = $convert
    .base64Decode('Cg1Mb2dvdXRSZXF1ZXN0EhgKB3Nlc3Npb24YASABKAlSB3Nlc3Npb24=');

@$core.Deprecated('Use logoutResponseDescriptor instead')
const LogoutResponse$json = {
  '1': 'LogoutResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `LogoutResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List logoutResponseDescriptor = $convert.base64Decode(
    'Cg5Mb2dvdXRSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAiABKAlSB2'
    '1lc3NhZ2U=');

const $core.Map<$core.String, $core.dynamic> LoginServiceBase$json = {
  '1': 'LoginService',
  '2': [
    {
      '1': 'GetGlobalConfigs',
      '2': '.csharp_backend.GetGlobalConfigsRequest',
      '3': '.csharp_backend.GetGlobalConfigsResponse',
      '4': {}
    },
    {
      '1': 'Login',
      '2': '.csharp_backend.LoginRequest',
      '3': '.csharp_backend.LoginResponse',
      '4': {}
    },
    {
      '1': 'Logout',
      '2': '.csharp_backend.LogoutRequest',
      '3': '.csharp_backend.LogoutResponse',
      '4': {}
    },
  ],
};

@$core.Deprecated('Use loginServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    LoginServiceBase$messageJson = {
  '.csharp_backend.GetGlobalConfigsRequest': GetGlobalConfigsRequest$json,
  '.csharp_backend.GetGlobalConfigsResponse': GetGlobalConfigsResponse$json,
  '.csharp_backend.LoginRequest': LoginRequest$json,
  '.csharp_backend.LoginResponse': LoginResponse$json,
  '.csharp_backend.LogoutRequest': LogoutRequest$json,
  '.csharp_backend.LogoutResponse': LogoutResponse$json,
};

/// Descriptor for `LoginService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List loginServiceDescriptor = $convert.base64Decode(
    'CgxMb2dpblNlcnZpY2USZwoQR2V0R2xvYmFsQ29uZmlncxInLmNzaGFycF9iYWNrZW5kLkdldE'
    'dsb2JhbENvbmZpZ3NSZXF1ZXN0GiguY3NoYXJwX2JhY2tlbmQuR2V0R2xvYmFsQ29uZmlnc1Jl'
    'c3BvbnNlIgASRgoFTG9naW4SHC5jc2hhcnBfYmFja2VuZC5Mb2dpblJlcXVlc3QaHS5jc2hhcn'
    'BfYmFja2VuZC5Mb2dpblJlc3BvbnNlIgASSQoGTG9nb3V0Eh0uY3NoYXJwX2JhY2tlbmQuTG9n'
    'b3V0UmVxdWVzdBoeLmNzaGFycF9iYWNrZW5kLkxvZ291dFJlc3BvbnNlIgA=');
