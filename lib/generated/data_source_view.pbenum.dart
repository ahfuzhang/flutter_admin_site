// This is a generated file - do not edit.
//
// Generated from data_source_view.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class ColumnType extends $pb.ProtobufEnum {
  static const ColumnType COLUMN_TYPE_UNSPECIFIED =
      ColumnType._(0, _omitEnumNames ? '' : 'COLUMN_TYPE_UNSPECIFIED');
  static const ColumnType COLUMN_TYPE_STRING =
      ColumnType._(1, _omitEnumNames ? '' : 'COLUMN_TYPE_STRING');
  static const ColumnType COLUMN_TYPE_INT64 =
      ColumnType._(2, _omitEnumNames ? '' : 'COLUMN_TYPE_INT64');
  static const ColumnType COLUMN_TYPE_UINT64 =
      ColumnType._(3, _omitEnumNames ? '' : 'COLUMN_TYPE_UINT64');
  static const ColumnType COLUMN_TYPE_FLOAT64 =
      ColumnType._(4, _omitEnumNames ? '' : 'COLUMN_TYPE_FLOAT64');
  static const ColumnType COLUMN_TYPE_BOOL =
      ColumnType._(5, _omitEnumNames ? '' : 'COLUMN_TYPE_BOOL');
  static const ColumnType COLUMN_TYPE_DATE =
      ColumnType._(6, _omitEnumNames ? '' : 'COLUMN_TYPE_DATE');
  static const ColumnType COLUMN_TYPE_DATETIME =
      ColumnType._(7, _omitEnumNames ? '' : 'COLUMN_TYPE_DATETIME');
  static const ColumnType COLUMN_TYPE_BASE64 =
      ColumnType._(8, _omitEnumNames ? '' : 'COLUMN_TYPE_BASE64');
  static const ColumnType COLUMN_TYPE_JSON =
      ColumnType._(9, _omitEnumNames ? '' : 'COLUMN_TYPE_JSON');
  static const ColumnType COLUMN_TYPE_YAML =
      ColumnType._(10, _omitEnumNames ? '' : 'COLUMN_TYPE_YAML');

  static const $core.List<ColumnType> values = <ColumnType>[
    COLUMN_TYPE_UNSPECIFIED,
    COLUMN_TYPE_STRING,
    COLUMN_TYPE_INT64,
    COLUMN_TYPE_UINT64,
    COLUMN_TYPE_FLOAT64,
    COLUMN_TYPE_BOOL,
    COLUMN_TYPE_DATE,
    COLUMN_TYPE_DATETIME,
    COLUMN_TYPE_BASE64,
    COLUMN_TYPE_JSON,
    COLUMN_TYPE_YAML,
  ];

  static final $core.List<ColumnType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 10);
  static ColumnType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ColumnType._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
