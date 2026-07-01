// This is a generated file - do not edit.
//
// Generated from data_source_view.proto.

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

@$core.Deprecated('Use columnDescriptor instead')
const Column$json = {
  '1': 'Column',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'english_name', '3': 2, '4': 1, '5': 9, '10': 'englishName'},
    {'1': 'cn_name', '3': 3, '4': 1, '5': 9, '10': 'cnName'},
    {'1': 'db_data_type', '3': 4, '4': 1, '5': 9, '10': 'dbDataType'},
  ],
};

/// Descriptor for `Column`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List columnDescriptor = $convert.base64Decode(
    'CgZDb2x1bW4SEgoEbmFtZRgBIAEoCVIEbmFtZRIhCgxlbmdsaXNoX25hbWUYAiABKAlSC2VuZ2'
    'xpc2hOYW1lEhcKB2NuX25hbWUYAyABKAlSBmNuTmFtZRIgCgxkYl9kYXRhX3R5cGUYBCABKAlS'
    'CmRiRGF0YVR5cGU=');

@$core.Deprecated('Use viewDescriptor instead')
const View$json = {
  '1': 'View',
  '2': [
    {'1': 'table', '3': 1, '4': 1, '5': 9, '10': 'table'},
    {
      '1': 'columns',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.Column',
      '10': 'columns'
    },
  ],
};

/// Descriptor for `View`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List viewDescriptor = $convert.base64Decode(
    'CgRWaWV3EhQKBXRhYmxlGAEgASgJUgV0YWJsZRIwCgdjb2x1bW5zGAIgAygLMhYuY3NoYXJwX2'
    'JhY2tlbmQuQ29sdW1uUgdjb2x1bW5z');

@$core.Deprecated('Use dataSourceViewDescriptor instead')
const DataSourceView$json = {
  '1': 'DataSourceView',
  '2': [
    {'1': 'view_id', '3': 1, '4': 1, '5': 4, '10': 'viewId'},
    {'1': 'view_name', '3': 2, '4': 1, '5': 9, '10': 'viewName'},
    {'1': 'data_source_id', '3': 3, '4': 1, '5': 4, '10': 'dataSourceId'},
    {'1': 'role_id', '3': 4, '4': 1, '5': 4, '10': 'roleId'},
    {
      '1': 'defines',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.View',
      '10': 'defines'
    },
  ],
};

/// Descriptor for `DataSourceView`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dataSourceViewDescriptor = $convert.base64Decode(
    'Cg5EYXRhU291cmNlVmlldxIXCgd2aWV3X2lkGAEgASgEUgZ2aWV3SWQSGwoJdmlld19uYW1lGA'
    'IgASgJUgh2aWV3TmFtZRIkCg5kYXRhX3NvdXJjZV9pZBgDIAEoBFIMZGF0YVNvdXJjZUlkEhcK'
    'B3JvbGVfaWQYBCABKARSBnJvbGVJZBIuCgdkZWZpbmVzGAUgASgLMhQuY3NoYXJwX2JhY2tlbm'
    'QuVmlld1IHZGVmaW5lcw==');

@$core.Deprecated('Use addDataSourceViewRequestDescriptor instead')
const AddDataSourceViewRequest$json = {
  '1': 'AddDataSourceViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'data_source_view',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.DataSourceView',
      '10': 'dataSourceView'
    },
  ],
};

/// Descriptor for `AddDataSourceViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addDataSourceViewRequestDescriptor = $convert.base64Decode(
    'ChhBZGREYXRhU291cmNlVmlld1JlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbk'
    'lkEkgKEGRhdGFfc291cmNlX3ZpZXcYAiABKAsyHi5jc2hhcnBfYmFja2VuZC5EYXRhU291cmNl'
    'Vmlld1IOZGF0YVNvdXJjZVZpZXc=');

@$core.Deprecated('Use addDataSourceViewResponseDescriptor instead')
const AddDataSourceViewResponse$json = {
  '1': 'AddDataSourceViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `AddDataSourceViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addDataSourceViewResponseDescriptor =
    $convert.base64Decode(
        'ChlBZGREYXRhU291cmNlVmlld1Jlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2'
        'FnZRgCIAEoCVIHbWVzc2FnZQ==');

@$core.Deprecated('Use listDataSourceViewRequestDescriptor instead')
const ListDataSourceViewRequest$json = {
  '1': 'ListDataSourceViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'data_source_id', '3': 2, '4': 1, '5': 4, '10': 'dataSourceId'},
  ],
};

/// Descriptor for `ListDataSourceViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDataSourceViewRequestDescriptor =
    $convert.base64Decode(
        'ChlMaXN0RGF0YVNvdXJjZVZpZXdSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb2'
        '5JZBIkCg5kYXRhX3NvdXJjZV9pZBgCIAEoBFIMZGF0YVNvdXJjZUlk');

@$core.Deprecated('Use listDataSourceViewResponseDescriptor instead')
const ListDataSourceViewResponse$json = {
  '1': 'ListDataSourceViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'data_source_views',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.DataSourceView',
      '10': 'dataSourceViews'
    },
  ],
};

/// Descriptor for `ListDataSourceViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDataSourceViewResponseDescriptor =
    $convert.base64Decode(
        'ChpMaXN0RGF0YVNvdXJjZVZpZXdSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3'
        'NhZ2UYAiABKAlSB21lc3NhZ2USSgoRZGF0YV9zb3VyY2Vfdmlld3MYAyADKAsyHi5jc2hhcnBf'
        'YmFja2VuZC5EYXRhU291cmNlVmlld1IPZGF0YVNvdXJjZVZpZXdz');

@$core.Deprecated('Use modifyDataSourceViewRequestDescriptor instead')
const ModifyDataSourceViewRequest$json = {
  '1': 'ModifyDataSourceViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'data_source_view',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.DataSourceView',
      '10': 'dataSourceView'
    },
  ],
};

/// Descriptor for `ModifyDataSourceViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyDataSourceViewRequestDescriptor =
    $convert.base64Decode(
        'ChtNb2RpZnlEYXRhU291cmNlVmlld1JlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2'
        'lvbklkEkgKEGRhdGFfc291cmNlX3ZpZXcYAiABKAsyHi5jc2hhcnBfYmFja2VuZC5EYXRhU291'
        'cmNlVmlld1IOZGF0YVNvdXJjZVZpZXc=');

@$core.Deprecated('Use modifyDataSourceViewResponseDescriptor instead')
const ModifyDataSourceViewResponse$json = {
  '1': 'ModifyDataSourceViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ModifyDataSourceViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyDataSourceViewResponseDescriptor =
    $convert.base64Decode(
        'ChxNb2RpZnlEYXRhU291cmNlVmlld1Jlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbW'
        'Vzc2FnZRgCIAEoCVIHbWVzc2FnZQ==');

@$core.Deprecated('Use removeDataSourceViewRequestDescriptor instead')
const RemoveDataSourceViewRequest$json = {
  '1': 'RemoveDataSourceViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'view_id', '3': 2, '4': 1, '5': 4, '10': 'viewId'},
  ],
};

/// Descriptor for `RemoveDataSourceViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDataSourceViewRequestDescriptor =
    $convert.base64Decode(
        'ChtSZW1vdmVEYXRhU291cmNlVmlld1JlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2'
        'lvbklkEhcKB3ZpZXdfaWQYAiABKARSBnZpZXdJZA==');

@$core.Deprecated('Use removeDataSourceViewResponseDescriptor instead')
const RemoveDataSourceViewResponse$json = {
  '1': 'RemoveDataSourceViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `RemoveDataSourceViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeDataSourceViewResponseDescriptor =
    $convert.base64Decode(
        'ChxSZW1vdmVEYXRhU291cmNlVmlld1Jlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbW'
        'Vzc2FnZRgCIAEoCVIHbWVzc2FnZQ==');

const $core.Map<$core.String, $core.dynamic> DataSourceViewServiceBase$json = {
  '1': 'DataSourceViewService',
  '2': [
    {
      '1': 'AddDataSourceView',
      '2': '.csharp_backend.AddDataSourceViewRequest',
      '3': '.csharp_backend.AddDataSourceViewResponse',
      '4': {}
    },
    {
      '1': 'ListDataSourceView',
      '2': '.csharp_backend.ListDataSourceViewRequest',
      '3': '.csharp_backend.ListDataSourceViewResponse',
      '4': {}
    },
    {
      '1': 'ModifyDataSourceView',
      '2': '.csharp_backend.ModifyDataSourceViewRequest',
      '3': '.csharp_backend.ModifyDataSourceViewResponse',
      '4': {}
    },
    {
      '1': 'RemoveDataSourceView',
      '2': '.csharp_backend.RemoveDataSourceViewRequest',
      '3': '.csharp_backend.RemoveDataSourceViewResponse',
      '4': {}
    },
  ],
};

@$core.Deprecated('Use dataSourceViewServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    DataSourceViewServiceBase$messageJson = {
  '.csharp_backend.AddDataSourceViewRequest': AddDataSourceViewRequest$json,
  '.csharp_backend.DataSourceView': DataSourceView$json,
  '.csharp_backend.View': View$json,
  '.csharp_backend.Column': Column$json,
  '.csharp_backend.AddDataSourceViewResponse': AddDataSourceViewResponse$json,
  '.csharp_backend.ListDataSourceViewRequest': ListDataSourceViewRequest$json,
  '.csharp_backend.ListDataSourceViewResponse': ListDataSourceViewResponse$json,
  '.csharp_backend.ModifyDataSourceViewRequest':
      ModifyDataSourceViewRequest$json,
  '.csharp_backend.ModifyDataSourceViewResponse':
      ModifyDataSourceViewResponse$json,
  '.csharp_backend.RemoveDataSourceViewRequest':
      RemoveDataSourceViewRequest$json,
  '.csharp_backend.RemoveDataSourceViewResponse':
      RemoveDataSourceViewResponse$json,
};

/// Descriptor for `DataSourceViewService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List dataSourceViewServiceDescriptor = $convert.base64Decode(
    'ChVEYXRhU291cmNlVmlld1NlcnZpY2USagoRQWRkRGF0YVNvdXJjZVZpZXcSKC5jc2hhcnBfYm'
    'Fja2VuZC5BZGREYXRhU291cmNlVmlld1JlcXVlc3QaKS5jc2hhcnBfYmFja2VuZC5BZGREYXRh'
    'U291cmNlVmlld1Jlc3BvbnNlIgASbQoSTGlzdERhdGFTb3VyY2VWaWV3EikuY3NoYXJwX2JhY2'
    'tlbmQuTGlzdERhdGFTb3VyY2VWaWV3UmVxdWVzdBoqLmNzaGFycF9iYWNrZW5kLkxpc3REYXRh'
    'U291cmNlVmlld1Jlc3BvbnNlIgAScwoUTW9kaWZ5RGF0YVNvdXJjZVZpZXcSKy5jc2hhcnBfYm'
    'Fja2VuZC5Nb2RpZnlEYXRhU291cmNlVmlld1JlcXVlc3QaLC5jc2hhcnBfYmFja2VuZC5Nb2Rp'
    'ZnlEYXRhU291cmNlVmlld1Jlc3BvbnNlIgAScwoUUmVtb3ZlRGF0YVNvdXJjZVZpZXcSKy5jc2'
    'hhcnBfYmFja2VuZC5SZW1vdmVEYXRhU291cmNlVmlld1JlcXVlc3QaLC5jc2hhcnBfYmFja2Vu'
    'ZC5SZW1vdmVEYXRhU291cmNlVmlld1Jlc3BvbnNlIgA=');
