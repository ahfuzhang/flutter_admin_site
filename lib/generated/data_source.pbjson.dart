// This is a generated file - do not edit.
//
// Generated from data_source.proto.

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

@$core.Deprecated('Use dataSourceDescriptor instead')
const DataSource$json = {
  '1': 'DataSource',
  '2': [
    {'1': 'data_source_id', '3': 1, '4': 1, '5': 4, '10': 'dataSourceId'},
    {'1': 'data_source_name', '3': 2, '4': 1, '5': 9, '10': 'dataSourceName'},
    {'1': 'data_source_host', '3': 3, '4': 1, '5': 9, '10': 'dataSourceHost'},
    {'1': 'data_source_port', '3': 4, '4': 1, '5': 5, '10': 'dataSourcePort'},
    {'1': 'data_source_user', '3': 5, '4': 1, '5': 9, '10': 'dataSourceUser'},
    {'1': 'data_source_pwd', '3': 6, '4': 1, '5': 9, '10': 'dataSourcePwd'},
    {'1': 'data_source_db', '3': 7, '4': 1, '5': 9, '10': 'dataSourceDb'},
    {'1': 'charset', '3': 8, '4': 1, '5': 9, '10': 'charset'},
    {'1': 'max_pool_size', '3': 9, '4': 1, '5': 5, '10': 'maxPoolSize'},
    {'1': 'connection_reset', '3': 10, '4': 1, '5': 8, '10': 'connectionReset'},
    {
      '1': 'connection_time_out_seconds',
      '3': 11,
      '4': 1,
      '5': 5,
      '10': 'connectionTimeOutSeconds'
    },
    {
      '1': 'command_timeout_seconds',
      '3': 12,
      '4': 1,
      '5': 5,
      '10': 'commandTimeoutSeconds'
    },
    {'1': 'options', '3': 13, '4': 1, '5': 9, '10': 'options'},
  ],
};

/// Descriptor for `DataSource`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dataSourceDescriptor = $convert.base64Decode(
    'CgpEYXRhU291cmNlEiQKDmRhdGFfc291cmNlX2lkGAEgASgEUgxkYXRhU291cmNlSWQSKAoQZG'
    'F0YV9zb3VyY2VfbmFtZRgCIAEoCVIOZGF0YVNvdXJjZU5hbWUSKAoQZGF0YV9zb3VyY2VfaG9z'
    'dBgDIAEoCVIOZGF0YVNvdXJjZUhvc3QSKAoQZGF0YV9zb3VyY2VfcG9ydBgEIAEoBVIOZGF0YV'
    'NvdXJjZVBvcnQSKAoQZGF0YV9zb3VyY2VfdXNlchgFIAEoCVIOZGF0YVNvdXJjZVVzZXISJgoP'
    'ZGF0YV9zb3VyY2VfcHdkGAYgASgJUg1kYXRhU291cmNlUHdkEiQKDmRhdGFfc291cmNlX2RiGA'
    'cgASgJUgxkYXRhU291cmNlRGISGAoHY2hhcnNldBgIIAEoCVIHY2hhcnNldBIiCg1tYXhfcG9v'
    'bF9zaXplGAkgASgFUgttYXhQb29sU2l6ZRIpChBjb25uZWN0aW9uX3Jlc2V0GAogASgIUg9jb2'
    '5uZWN0aW9uUmVzZXQSPQobY29ubmVjdGlvbl90aW1lX291dF9zZWNvbmRzGAsgASgFUhhjb25u'
    'ZWN0aW9uVGltZU91dFNlY29uZHMSNgoXY29tbWFuZF90aW1lb3V0X3NlY29uZHMYDCABKAVSFW'
    'NvbW1hbmRUaW1lb3V0U2Vjb25kcxIYCgdvcHRpb25zGA0gASgJUgdvcHRpb25z');

@$core.Deprecated('Use addDataSourceRequestDescriptor instead')
const AddDataSourceRequest$json = {
  '1': 'AddDataSourceRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'data_source',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.DataSource',
      '10': 'dataSource'
    },
  ],
};

/// Descriptor for `AddDataSourceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addDataSourceRequestDescriptor = $convert.base64Decode(
    'ChRBZGREYXRhU291cmNlUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSOw'
    'oLZGF0YV9zb3VyY2UYAiABKAsyGi5jc2hhcnBfYmFja2VuZC5EYXRhU291cmNlUgpkYXRhU291'
    'cmNl');

@$core.Deprecated('Use addDataSourceResponseDescriptor instead')
const AddDataSourceResponse$json = {
  '1': 'AddDataSourceResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `AddDataSourceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addDataSourceResponseDescriptor = $convert.base64Decode(
    'ChVBZGREYXRhU291cmNlUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGA'
    'IgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use listDataSourceRequestDescriptor instead')
const ListDataSourceRequest$json = {
  '1': 'ListDataSourceRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `ListDataSourceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDataSourceRequestDescriptor = $convert.base64Decode(
    'ChVMaXN0RGF0YVNvdXJjZVJlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklk');

@$core.Deprecated('Use listDataSourceResponseDescriptor instead')
const ListDataSourceResponse$json = {
  '1': 'ListDataSourceResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'data_sources',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.DataSource',
      '10': 'dataSources'
    },
  ],
};

/// Descriptor for `ListDataSourceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDataSourceResponseDescriptor = $convert.base64Decode(
    'ChZMaXN0RGF0YVNvdXJjZVJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZR'
    'gCIAEoCVIHbWVzc2FnZRI9CgxkYXRhX3NvdXJjZXMYAyADKAsyGi5jc2hhcnBfYmFja2VuZC5E'
    'YXRhU291cmNlUgtkYXRhU291cmNlcw==');

@$core.Deprecated('Use modifyDataSourceRequestDescriptor instead')
const ModifyDataSourceRequest$json = {
  '1': 'ModifyDataSourceRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'data_source',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.DataSource',
      '10': 'dataSource'
    },
  ],
};

/// Descriptor for `ModifyDataSourceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyDataSourceRequestDescriptor = $convert.base64Decode(
    'ChdNb2RpZnlEYXRhU291cmNlUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSW'
    'QSOwoLZGF0YV9zb3VyY2UYAiABKAsyGi5jc2hhcnBfYmFja2VuZC5EYXRhU291cmNlUgpkYXRh'
    'U291cmNl');

@$core.Deprecated('Use modifyDataSourceResponseDescriptor instead')
const ModifyDataSourceResponse$json = {
  '1': 'ModifyDataSourceResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ModifyDataSourceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyDataSourceResponseDescriptor =
    $convert.base64Decode(
        'ChhNb2RpZnlEYXRhU291cmNlUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYW'
        'dlGAIgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use removeDataSourceRequestDescriptor instead')
const RemoveDataSourceRequest$json = {
  '1': 'RemoveDataSourceRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'data_source_id', '3': 2, '4': 1, '5': 4, '10': 'dataSourceId'},
  ],
};

/// Descriptor for `RemoveDataSourceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDataSourceRequestDescriptor =
    $convert.base64Decode(
        'ChdSZW1vdmVEYXRhU291cmNlUmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSW'
        'QSJAoOZGF0YV9zb3VyY2VfaWQYAiABKARSDGRhdGFTb3VyY2VJZA==');

@$core.Deprecated('Use removeDataSourceResponseDescriptor instead')
const RemoveDataSourceResponse$json = {
  '1': 'RemoveDataSourceResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `RemoveDataSourceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDataSourceResponseDescriptor =
    $convert.base64Decode(
        'ChhSZW1vdmVEYXRhU291cmNlUmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYW'
        'dlGAIgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use testDataSourceRequestDescriptor instead')
const TestDataSourceRequest$json = {
  '1': 'TestDataSourceRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'data_source',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.DataSource',
      '10': 'dataSource'
    },
  ],
};

/// Descriptor for `TestDataSourceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testDataSourceRequestDescriptor = $convert.base64Decode(
    'ChVUZXN0RGF0YVNvdXJjZVJlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklkEj'
    'sKC2RhdGFfc291cmNlGAIgASgLMhouY3NoYXJwX2JhY2tlbmQuRGF0YVNvdXJjZVIKZGF0YVNv'
    'dXJjZQ==');

@$core.Deprecated('Use testDataSourceResponseDescriptor instead')
const TestDataSourceResponse$json = {
  '1': 'TestDataSourceResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `TestDataSourceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List testDataSourceResponseDescriptor =
    $convert.base64Decode(
        'ChZUZXN0RGF0YVNvdXJjZVJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZR'
        'gCIAEoCVIHbWVzc2FnZQ==');

const $core.Map<$core.String, $core.dynamic> DataSourceServiceBase$json = {
  '1': 'DataSourceService',
  '2': [
    {
      '1': 'AddDataSource',
      '2': '.csharp_backend.AddDataSourceRequest',
      '3': '.csharp_backend.AddDataSourceResponse',
      '4': {}
    },
    {
      '1': 'ListDataSource',
      '2': '.csharp_backend.ListDataSourceRequest',
      '3': '.csharp_backend.ListDataSourceResponse',
      '4': {}
    },
    {
      '1': 'ModifyDataSource',
      '2': '.csharp_backend.ModifyDataSourceRequest',
      '3': '.csharp_backend.ModifyDataSourceResponse',
      '4': {}
    },
    {
      '1': 'RemoveDataSource',
      '2': '.csharp_backend.RemoveDataSourceRequest',
      '3': '.csharp_backend.RemoveDataSourceResponse',
      '4': {}
    },
    {
      '1': 'TestDataSource',
      '2': '.csharp_backend.TestDataSourceRequest',
      '3': '.csharp_backend.TestDataSourceResponse',
      '4': {}
    },
  ],
};

@$core.Deprecated('Use dataSourceServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DataSourceServiceBase$messageJson = {
  '.csharp_backend.AddDataSourceRequest': AddDataSourceRequest$json,
  '.csharp_backend.DataSource': DataSource$json,
  '.csharp_backend.AddDataSourceResponse': AddDataSourceResponse$json,
  '.csharp_backend.ListDataSourceRequest': ListDataSourceRequest$json,
  '.csharp_backend.ListDataSourceResponse': ListDataSourceResponse$json,
  '.csharp_backend.ModifyDataSourceRequest': ModifyDataSourceRequest$json,
  '.csharp_backend.ModifyDataSourceResponse': ModifyDataSourceResponse$json,
  '.csharp_backend.RemoveDataSourceRequest': RemoveDataSourceRequest$json,
  '.csharp_backend.RemoveDataSourceResponse': RemoveDataSourceResponse$json,
  '.csharp_backend.TestDataSourceRequest': TestDataSourceRequest$json,
  '.csharp_backend.TestDataSourceResponse': TestDataSourceResponse$json,
};

/// Descriptor for `DataSourceService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List dataSourceServiceDescriptor = $convert.base64Decode(
    'ChFEYXRhU291cmNlU2VydmljZRJeCg1BZGREYXRhU291cmNlEiQuY3NoYXJwX2JhY2tlbmQuQW'
    'RkRGF0YVNvdXJjZVJlcXVlc3QaJS5jc2hhcnBfYmFja2VuZC5BZGREYXRhU291cmNlUmVzcG9u'
    'c2UiABJhCg5MaXN0RGF0YVNvdXJjZRIlLmNzaGFycF9iYWNrZW5kLkxpc3REYXRhU291cmNlUm'
    'VxdWVzdBomLmNzaGFycF9iYWNrZW5kLkxpc3REYXRhU291cmNlUmVzcG9uc2UiABJnChBNb2Rp'
    'ZnlEYXRhU291cmNlEicuY3NoYXJwX2JhY2tlbmQuTW9kaWZ5RGF0YVNvdXJjZVJlcXVlc3QaKC'
    '5jc2hhcnBfYmFja2VuZC5Nb2RpZnlEYXRhU291cmNlUmVzcG9uc2UiABJnChBSZW1vdmVEYXRh'
    'U291cmNlEicuY3NoYXJwX2JhY2tlbmQuUmVtb3ZlRGF0YVNvdXJjZVJlcXVlc3QaKC5jc2hhcn'
    'BfYmFja2VuZC5SZW1vdmVEYXRhU291cmNlUmVzcG9uc2UiABJhCg5UZXN0RGF0YVNvdXJjZRIl'
    'LmNzaGFycF9iYWNrZW5kLlRlc3REYXRhU291cmNlUmVxdWVzdBomLmNzaGFycF9iYWNrZW5kLl'
    'Rlc3REYXRhU291cmNlUmVzcG9uc2UiAA==');
