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

@$core.Deprecated('Use columnTypeDescriptor instead')
const ColumnType$json = {
  '1': 'ColumnType',
  '2': [
    {'1': 'COLUMN_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'COLUMN_TYPE_STRING', '2': 1},
    {'1': 'COLUMN_TYPE_INT64', '2': 2},
    {'1': 'COLUMN_TYPE_UINT64', '2': 3},
    {'1': 'COLUMN_TYPE_FLOAT64', '2': 4},
    {'1': 'COLUMN_TYPE_BOOL', '2': 5},
    {'1': 'COLUMN_TYPE_DATE', '2': 6},
    {'1': 'COLUMN_TYPE_DATETIME', '2': 7},
    {'1': 'COLUMN_TYPE_BASE64', '2': 8},
    {'1': 'COLUMN_TYPE_JSON', '2': 9},
    {'1': 'COLUMN_TYPE_YAML', '2': 10},
  ],
};

/// Descriptor for `ColumnType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List columnTypeDescriptor = $convert.base64Decode(
    'CgpDb2x1bW5UeXBlEhsKF0NPTFVNTl9UWVBFX1VOU1BFQ0lGSUVEEAASFgoSQ09MVU1OX1RZUE'
    'VfU1RSSU5HEAESFQoRQ09MVU1OX1RZUEVfSU5UNjQQAhIWChJDT0xVTU5fVFlQRV9VSU5UNjQQ'
    'AxIXChNDT0xVTU5fVFlQRV9GTE9BVDY0EAQSFAoQQ09MVU1OX1RZUEVfQk9PTBAFEhQKEENPTF'
    'VNTl9UWVBFX0RBVEUQBhIYChRDT0xVTU5fVFlQRV9EQVRFVElNRRAHEhYKEkNPTFVNTl9UWVBF'
    'X0JBU0U2NBAIEhQKEENPTFVNTl9UWVBFX0pTT04QCRIUChBDT0xVTU5fVFlQRV9ZQU1MEAo=');

@$core.Deprecated('Use columnBitFlagDescriptor instead')
const ColumnBitFlag$json = {
  '1': 'ColumnBitFlag',
  '2': [
    {'1': 'COLUMN_BIT_FLAG_UNSPECIFIED', '2': 0},
    {'1': 'COLUMN_BIT_FLAG_PRIMARY_KEY', '2': 1},
    {'1': 'COLUMN_BIT_FLAG_AUTO_INCREMENT', '2': 2},
    {'1': 'COLUMN_BIT_FLAG_UNIQUE_INDEX', '2': 4},
    {'1': 'COLUMN_BIT_FLAG_INDEX', '2': 8},
  ],
};

/// Descriptor for `ColumnBitFlag`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List columnBitFlagDescriptor = $convert.base64Decode(
    'Cg1Db2x1bW5CaXRGbGFnEh8KG0NPTFVNTl9CSVRfRkxBR19VTlNQRUNJRklFRBAAEh8KG0NPTF'
    'VNTl9CSVRfRkxBR19QUklNQVJZX0tFWRABEiIKHkNPTFVNTl9CSVRfRkxBR19BVVRPX0lOQ1JF'
    'TUVOVBACEiAKHENPTFVNTl9CSVRfRkxBR19VTklRVUVfSU5ERVgQBBIZChVDT0xVTU5fQklUX0'
    'ZMQUdfSU5ERVgQCA==');

@$core.Deprecated('Use operatorDescriptor instead')
const Operator$json = {
  '1': 'Operator',
  '2': [
    {'1': 'OPERATOR_UNSPECIFIED', '2': 0},
    {'1': 'OPERATOR_EQUAL', '2': 1},
    {'1': 'OPERATOR_NOT_EQUAL', '2': 2},
    {'1': 'OPERATOR_GREATER_THAN', '2': 3},
    {'1': 'OPERATOR_LESS_THAN', '2': 4},
    {'1': 'OPERATOR_GREATER_THAN_OR_EQUAL', '2': 5},
    {'1': 'OPERATOR_LESS_THAN_OR_EQUAL', '2': 6},
    {'1': 'OPERATOR_LIKE', '2': 7},
    {'1': 'OPERATOR_NOT_LIKE', '2': 8},
    {'1': 'OPERATOR_IN', '2': 9},
    {'1': 'OPERATOR_NOT_IN', '2': 10},
  ],
};

/// Descriptor for `Operator`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List operatorDescriptor = $convert.base64Decode(
    'CghPcGVyYXRvchIYChRPUEVSQVRPUl9VTlNQRUNJRklFRBAAEhIKDk9QRVJBVE9SX0VRVUFMEA'
    'ESFgoST1BFUkFUT1JfTk9UX0VRVUFMEAISGQoVT1BFUkFUT1JfR1JFQVRFUl9USEFOEAMSFgoS'
    'T1BFUkFUT1JfTEVTU19USEFOEAQSIgoeT1BFUkFUT1JfR1JFQVRFUl9USEFOX09SX0VRVUFMEA'
    'USHwobT1BFUkFUT1JfTEVTU19USEFOX09SX0VRVUFMEAYSEQoNT1BFUkFUT1JfTElLRRAHEhUK'
    'EU9QRVJBVE9SX05PVF9MSUtFEAgSDwoLT1BFUkFUT1JfSU4QCRITCg9PUEVSQVRPUl9OT1RfSU'
    '4QCg==');

@$core.Deprecated('Use columnDescriptor instead')
const Column$json = {
  '1': 'Column',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'english_name', '3': 2, '4': 1, '5': 9, '10': 'englishName'},
    {'1': 'cn_name', '3': 3, '4': 1, '5': 9, '10': 'cnName'},
    {
      '1': 'column_type',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.csharp_backend.ColumnType',
      '10': 'columnType'
    },
    {'1': 'comment', '3': 5, '4': 1, '5': 9, '10': 'comment'},
    {'1': 'bit_flags', '3': 6, '4': 1, '5': 4, '10': 'bitFlags'},
  ],
};

/// Descriptor for `Column`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List columnDescriptor = $convert.base64Decode(
    'CgZDb2x1bW4SEgoEbmFtZRgBIAEoCVIEbmFtZRIhCgxlbmdsaXNoX25hbWUYAiABKAlSC2VuZ2'
    'xpc2hOYW1lEhcKB2NuX25hbWUYAyABKAlSBmNuTmFtZRI7Cgtjb2x1bW5fdHlwZRgEIAEoDjIa'
    'LmNzaGFycF9iYWNrZW5kLkNvbHVtblR5cGVSCmNvbHVtblR5cGUSGAoHY29tbWVudBgFIAEoCV'
    'IHY29tbWVudBIbCgliaXRfZmxhZ3MYBiABKARSCGJpdEZsYWdz');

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

@$core.Deprecated('Use queryTableMetaRequestDescriptor instead')
const QueryTableMetaRequest$json = {
  '1': 'QueryTableMetaRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'data_source_id', '3': 2, '4': 1, '5': 4, '10': 'dataSourceId'},
    {'1': 'table_name', '3': 3, '4': 1, '5': 9, '10': 'tableName'},
  ],
};

/// Descriptor for `QueryTableMetaRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queryTableMetaRequestDescriptor = $convert.base64Decode(
    'ChVRdWVyeVRhYmxlTWV0YVJlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklkEi'
    'QKDmRhdGFfc291cmNlX2lkGAIgASgEUgxkYXRhU291cmNlSWQSHQoKdGFibGVfbmFtZRgDIAEo'
    'CVIJdGFibGVOYW1l');

@$core.Deprecated('Use queryTableMetaResponseDescriptor instead')
const QueryTableMetaResponse$json = {
  '1': 'QueryTableMetaResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'columns',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.Column',
      '10': 'columns'
    },
  ],
};

/// Descriptor for `QueryTableMetaResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queryTableMetaResponseDescriptor = $convert.base64Decode(
    'ChZRdWVyeVRhYmxlTWV0YVJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZR'
    'gCIAEoCVIHbWVzc2FnZRIwCgdjb2x1bW5zGAMgAygLMhYuY3NoYXJwX2JhY2tlbmQuQ29sdW1u'
    'Ugdjb2x1bW5z');

@$core.Deprecated('Use orderByDescriptor instead')
const OrderBy$json = {
  '1': 'OrderBy',
  '2': [
    {'1': 'column_name', '3': 1, '4': 1, '5': 9, '10': 'columnName'},
    {'1': 'asc', '3': 2, '4': 1, '5': 8, '10': 'asc'},
  ],
};

/// Descriptor for `OrderBy`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderByDescriptor = $convert.base64Decode(
    'CgdPcmRlckJ5Eh8KC2NvbHVtbl9uYW1lGAEgASgJUgpjb2x1bW5OYW1lEhAKA2FzYxgCIAEoCF'
    'IDYXNj');

@$core.Deprecated('Use filterDescriptor instead')
const Filter$json = {
  '1': 'Filter',
  '2': [
    {'1': 'column_name', '3': 1, '4': 1, '5': 9, '10': 'columnName'},
    {
      '1': 'op',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.csharp_backend.Operator',
      '10': 'op'
    },
    {'1': 'value', '3': 3, '4': 1, '5': 9, '10': 'value'},
    {'1': 'values', '3': 4, '4': 3, '5': 9, '10': 'values'},
  ],
};

/// Descriptor for `Filter`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List filterDescriptor = $convert.base64Decode(
    'CgZGaWx0ZXISHwoLY29sdW1uX25hbWUYASABKAlSCmNvbHVtbk5hbWUSKAoCb3AYAiABKA4yGC'
    '5jc2hhcnBfYmFja2VuZC5PcGVyYXRvclICb3ASFAoFdmFsdWUYAyABKAlSBXZhbHVlEhYKBnZh'
    'bHVlcxgEIAMoCVIGdmFsdWVz');

@$core.Deprecated('Use queryViewRequestDescriptor instead')
const QueryViewRequest$json = {
  '1': 'QueryViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'view_id', '3': 2, '4': 1, '5': 4, '10': 'viewId'},
    {'1': 'columns', '3': 3, '4': 3, '5': 9, '10': 'columns'},
    {
      '1': 'order_by',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.OrderBy',
      '10': 'orderBy'
    },
    {
      '1': 'filters',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.Filter',
      '10': 'filters'
    },
    {'1': 'start', '3': 6, '4': 1, '5': 4, '10': 'start'},
    {'1': 'limit', '3': 7, '4': 1, '5': 4, '10': 'limit'},
  ],
};

/// Descriptor for `QueryViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queryViewRequestDescriptor = $convert.base64Decode(
    'ChBRdWVyeVZpZXdSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZBIXCgd2aW'
    'V3X2lkGAIgASgEUgZ2aWV3SWQSGAoHY29sdW1ucxgDIAMoCVIHY29sdW1ucxIyCghvcmRlcl9i'
    'eRgEIAMoCzIXLmNzaGFycF9iYWNrZW5kLk9yZGVyQnlSB29yZGVyQnkSMAoHZmlsdGVycxgFIA'
    'MoCzIWLmNzaGFycF9iYWNrZW5kLkZpbHRlclIHZmlsdGVycxIUCgVzdGFydBgGIAEoBFIFc3Rh'
    'cnQSFAoFbGltaXQYByABKARSBWxpbWl0');

@$core.Deprecated('Use storeByDataTypeDescriptor instead')
const StoreByDataType$json = {
  '1': 'StoreByDataType',
  '2': [
    {'1': 'string_values', '3': 1, '4': 3, '5': 9, '10': 'stringValues'},
    {'1': 'int64_values', '3': 2, '4': 3, '5': 3, '10': 'int64Values'},
    {'1': 'uint64_values', '3': 3, '4': 3, '5': 4, '10': 'uint64Values'},
    {'1': 'float64_values', '3': 4, '4': 3, '5': 1, '10': 'float64Values'},
    {'1': 'bool_values', '3': 5, '4': 3, '5': 8, '10': 'boolValues'},
  ],
};

/// Descriptor for `StoreByDataType`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List storeByDataTypeDescriptor = $convert.base64Decode(
    'Cg9TdG9yZUJ5RGF0YVR5cGUSIwoNc3RyaW5nX3ZhbHVlcxgBIAMoCVIMc3RyaW5nVmFsdWVzEi'
    'EKDGludDY0X3ZhbHVlcxgCIAMoA1ILaW50NjRWYWx1ZXMSIwoNdWludDY0X3ZhbHVlcxgDIAMo'
    'BFIMdWludDY0VmFsdWVzEiUKDmZsb2F0NjRfdmFsdWVzGAQgAygBUg1mbG9hdDY0VmFsdWVzEh'
    '8KC2Jvb2xfdmFsdWVzGAUgAygIUgpib29sVmFsdWVz');

@$core.Deprecated('Use queryViewResponseDescriptor instead')
const QueryViewResponse$json = {
  '1': 'QueryViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'data',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.QueryViewResponse.DataEntry',
      '10': 'data'
    },
    {
      '1': 'defines',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.View',
      '10': 'defines'
    },
    {'1': 'total_count', '3': 5, '4': 1, '5': 4, '10': 'totalCount'},
  ],
  '3': [QueryViewResponse_DataEntry$json],
};

@$core.Deprecated('Use queryViewResponseDescriptor instead')
const QueryViewResponse_DataEntry$json = {
  '1': 'DataEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.StoreByDataType',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `QueryViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List queryViewResponseDescriptor = $convert.base64Decode(
    'ChFRdWVyeVZpZXdSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAiABKA'
    'lSB21lc3NhZ2USPwoEZGF0YRgDIAMoCzIrLmNzaGFycF9iYWNrZW5kLlF1ZXJ5Vmlld1Jlc3Bv'
    'bnNlLkRhdGFFbnRyeVIEZGF0YRIuCgdkZWZpbmVzGAQgASgLMhQuY3NoYXJwX2JhY2tlbmQuVm'
    'lld1IHZGVmaW5lcxIfCgt0b3RhbF9jb3VudBgFIAEoBFIKdG90YWxDb3VudBpYCglEYXRhRW50'
    'cnkSEAoDa2V5GAEgASgJUgNrZXkSNQoFdmFsdWUYAiABKAsyHy5jc2hhcnBfYmFja2VuZC5TdG'
    '9yZUJ5RGF0YVR5cGVSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use insertToViewRequestDescriptor instead')
const InsertToViewRequest$json = {
  '1': 'InsertToViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'view_id', '3': 2, '4': 1, '5': 4, '10': 'viewId'},
    {
      '1': 'data',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.InsertToViewRequest.DataEntry',
      '10': 'data'
    },
  ],
  '3': [InsertToViewRequest_DataEntry$json],
};

@$core.Deprecated('Use insertToViewRequestDescriptor instead')
const InsertToViewRequest_DataEntry$json = {
  '1': 'DataEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.StoreByDataType',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `InsertToViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List insertToViewRequestDescriptor = $convert.base64Decode(
    'ChNJbnNlcnRUb1ZpZXdSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZBIXCg'
    'd2aWV3X2lkGAIgASgEUgZ2aWV3SWQSQQoEZGF0YRgDIAMoCzItLmNzaGFycF9iYWNrZW5kLklu'
    'c2VydFRvVmlld1JlcXVlc3QuRGF0YUVudHJ5UgRkYXRhGlgKCURhdGFFbnRyeRIQCgNrZXkYAS'
    'ABKAlSA2tleRI1CgV2YWx1ZRgCIAEoCzIfLmNzaGFycF9iYWNrZW5kLlN0b3JlQnlEYXRhVHlw'
    'ZVIFdmFsdWU6AjgB');

@$core.Deprecated('Use insertToViewResponseDescriptor instead')
const InsertToViewResponse$json = {
  '1': 'InsertToViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'inserted_count', '3': 3, '4': 1, '5': 4, '10': 'insertedCount'},
  ],
};

/// Descriptor for `InsertToViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List insertToViewResponseDescriptor = $convert.base64Decode(
    'ChRJbnNlcnRUb1ZpZXdSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAi'
    'ABKAlSB21lc3NhZ2USJQoOaW5zZXJ0ZWRfY291bnQYAyABKARSDWluc2VydGVkQ291bnQ=');

@$core.Deprecated('Use updateToViewRequestDescriptor instead')
const UpdateToViewRequest$json = {
  '1': 'UpdateToViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'view_id', '3': 2, '4': 1, '5': 4, '10': 'viewId'},
    {
      '1': 'data',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.UpdateToViewRequest.DataEntry',
      '10': 'data'
    },
  ],
  '3': [UpdateToViewRequest_DataEntry$json],
};

@$core.Deprecated('Use updateToViewRequestDescriptor instead')
const UpdateToViewRequest_DataEntry$json = {
  '1': 'DataEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.StoreByDataType',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `UpdateToViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateToViewRequestDescriptor = $convert.base64Decode(
    'ChNVcGRhdGVUb1ZpZXdSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZBIXCg'
    'd2aWV3X2lkGAIgASgEUgZ2aWV3SWQSQQoEZGF0YRgDIAMoCzItLmNzaGFycF9iYWNrZW5kLlVw'
    'ZGF0ZVRvVmlld1JlcXVlc3QuRGF0YUVudHJ5UgRkYXRhGlgKCURhdGFFbnRyeRIQCgNrZXkYAS'
    'ABKAlSA2tleRI1CgV2YWx1ZRgCIAEoCzIfLmNzaGFycF9iYWNrZW5kLlN0b3JlQnlEYXRhVHlw'
    'ZVIFdmFsdWU6AjgB');

@$core.Deprecated('Use updateToViewResponseDescriptor instead')
const UpdateToViewResponse$json = {
  '1': 'UpdateToViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'updated_count', '3': 3, '4': 1, '5': 4, '10': 'updatedCount'},
  ],
};

/// Descriptor for `UpdateToViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateToViewResponseDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVUb1ZpZXdSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAi'
    'ABKAlSB21lc3NhZ2USIwoNdXBkYXRlZF9jb3VudBgDIAEoBFIMdXBkYXRlZENvdW50');

@$core.Deprecated('Use deleteToViewRequestDescriptor instead')
const DeleteToViewRequest$json = {
  '1': 'DeleteToViewRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'view_id', '3': 2, '4': 1, '5': 4, '10': 'viewId'},
    {
      '1': 'data',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.DeleteToViewRequest.DataEntry',
      '10': 'data'
    },
  ],
  '3': [DeleteToViewRequest_DataEntry$json],
};

@$core.Deprecated('Use deleteToViewRequestDescriptor instead')
const DeleteToViewRequest_DataEntry$json = {
  '1': 'DataEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {
      '1': 'value',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.StoreByDataType',
      '10': 'value'
    },
  ],
  '7': {'7': true},
};

/// Descriptor for `DeleteToViewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteToViewRequestDescriptor = $convert.base64Decode(
    'ChNEZWxldGVUb1ZpZXdSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZBIXCg'
    'd2aWV3X2lkGAIgASgEUgZ2aWV3SWQSQQoEZGF0YRgDIAMoCzItLmNzaGFycF9iYWNrZW5kLkRl'
    'bGV0ZVRvVmlld1JlcXVlc3QuRGF0YUVudHJ5UgRkYXRhGlgKCURhdGFFbnRyeRIQCgNrZXkYAS'
    'ABKAlSA2tleRI1CgV2YWx1ZRgCIAEoCzIfLmNzaGFycF9iYWNrZW5kLlN0b3JlQnlEYXRhVHlw'
    'ZVIFdmFsdWU6AjgB');

@$core.Deprecated('Use deleteToViewResponseDescriptor instead')
const DeleteToViewResponse$json = {
  '1': 'DeleteToViewResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'deleted_count', '3': 3, '4': 1, '5': 4, '10': 'deletedCount'},
  ],
};

/// Descriptor for `DeleteToViewResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteToViewResponseDescriptor = $convert.base64Decode(
    'ChREZWxldGVUb1ZpZXdSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAi'
    'ABKAlSB21lc3NhZ2USIwoNZGVsZXRlZF9jb3VudBgDIAEoBFIMZGVsZXRlZENvdW50');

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
    {
      '1': 'QueryTableMeta',
      '2': '.csharp_backend.QueryTableMetaRequest',
      '3': '.csharp_backend.QueryTableMetaResponse',
      '4': {}
    },
    {
      '1': 'QueryView',
      '2': '.csharp_backend.QueryViewRequest',
      '3': '.csharp_backend.QueryViewResponse',
      '4': {}
    },
    {
      '1': 'InsertToView',
      '2': '.csharp_backend.InsertToViewRequest',
      '3': '.csharp_backend.InsertToViewResponse',
      '4': {}
    },
    {
      '1': 'UpdateToView',
      '2': '.csharp_backend.UpdateToViewRequest',
      '3': '.csharp_backend.UpdateToViewResponse',
      '4': {}
    },
    {
      '1': 'DeleteToView',
      '2': '.csharp_backend.DeleteToViewRequest',
      '3': '.csharp_backend.DeleteToViewResponse',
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
  '.csharp_backend.QueryTableMetaRequest': QueryTableMetaRequest$json,
  '.csharp_backend.QueryTableMetaResponse': QueryTableMetaResponse$json,
  '.csharp_backend.QueryViewRequest': QueryViewRequest$json,
  '.csharp_backend.OrderBy': OrderBy$json,
  '.csharp_backend.Filter': Filter$json,
  '.csharp_backend.QueryViewResponse': QueryViewResponse$json,
  '.csharp_backend.QueryViewResponse.DataEntry':
      QueryViewResponse_DataEntry$json,
  '.csharp_backend.StoreByDataType': StoreByDataType$json,
  '.csharp_backend.InsertToViewRequest': InsertToViewRequest$json,
  '.csharp_backend.InsertToViewRequest.DataEntry':
      InsertToViewRequest_DataEntry$json,
  '.csharp_backend.InsertToViewResponse': InsertToViewResponse$json,
  '.csharp_backend.UpdateToViewRequest': UpdateToViewRequest$json,
  '.csharp_backend.UpdateToViewRequest.DataEntry':
      UpdateToViewRequest_DataEntry$json,
  '.csharp_backend.UpdateToViewResponse': UpdateToViewResponse$json,
  '.csharp_backend.DeleteToViewRequest': DeleteToViewRequest$json,
  '.csharp_backend.DeleteToViewRequest.DataEntry':
      DeleteToViewRequest_DataEntry$json,
  '.csharp_backend.DeleteToViewResponse': DeleteToViewResponse$json,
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
    'ZC5SZW1vdmVEYXRhU291cmNlVmlld1Jlc3BvbnNlIgASYQoOUXVlcnlUYWJsZU1ldGESJS5jc2'
    'hhcnBfYmFja2VuZC5RdWVyeVRhYmxlTWV0YVJlcXVlc3QaJi5jc2hhcnBfYmFja2VuZC5RdWVy'
    'eVRhYmxlTWV0YVJlc3BvbnNlIgASUgoJUXVlcnlWaWV3EiAuY3NoYXJwX2JhY2tlbmQuUXVlcn'
    'lWaWV3UmVxdWVzdBohLmNzaGFycF9iYWNrZW5kLlF1ZXJ5Vmlld1Jlc3BvbnNlIgASWwoMSW5z'
    'ZXJ0VG9WaWV3EiMuY3NoYXJwX2JhY2tlbmQuSW5zZXJ0VG9WaWV3UmVxdWVzdBokLmNzaGFycF'
    '9iYWNrZW5kLkluc2VydFRvVmlld1Jlc3BvbnNlIgASWwoMVXBkYXRlVG9WaWV3EiMuY3NoYXJw'
    'X2JhY2tlbmQuVXBkYXRlVG9WaWV3UmVxdWVzdBokLmNzaGFycF9iYWNrZW5kLlVwZGF0ZVRvVm'
    'lld1Jlc3BvbnNlIgASWwoMRGVsZXRlVG9WaWV3EiMuY3NoYXJwX2JhY2tlbmQuRGVsZXRlVG9W'
    'aWV3UmVxdWVzdBokLmNzaGFycF9iYWNrZW5kLkRlbGV0ZVRvVmlld1Jlc3BvbnNlIgA=');
