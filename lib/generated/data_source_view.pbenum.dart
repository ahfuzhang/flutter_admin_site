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

class ColumnBitFlag extends $pb.ProtobufEnum {
  static const ColumnBitFlag COLUMN_BIT_FLAG_UNSPECIFIED =
      ColumnBitFlag._(0, _omitEnumNames ? '' : 'COLUMN_BIT_FLAG_UNSPECIFIED');
  static const ColumnBitFlag COLUMN_BIT_FLAG_PRIMARY_KEY =
      ColumnBitFlag._(1, _omitEnumNames ? '' : 'COLUMN_BIT_FLAG_PRIMARY_KEY');
  static const ColumnBitFlag COLUMN_BIT_FLAG_AUTO_INCREMENT = ColumnBitFlag._(
      2, _omitEnumNames ? '' : 'COLUMN_BIT_FLAG_AUTO_INCREMENT');
  static const ColumnBitFlag COLUMN_BIT_FLAG_UNIQUE_INDEX =
      ColumnBitFlag._(4, _omitEnumNames ? '' : 'COLUMN_BIT_FLAG_UNIQUE_INDEX');
  static const ColumnBitFlag COLUMN_BIT_FLAG_INDEX =
      ColumnBitFlag._(8, _omitEnumNames ? '' : 'COLUMN_BIT_FLAG_INDEX');

  static const $core.List<ColumnBitFlag> values = <ColumnBitFlag>[
    COLUMN_BIT_FLAG_UNSPECIFIED,
    COLUMN_BIT_FLAG_PRIMARY_KEY,
    COLUMN_BIT_FLAG_AUTO_INCREMENT,
    COLUMN_BIT_FLAG_UNIQUE_INDEX,
    COLUMN_BIT_FLAG_INDEX,
  ];

  static final $core.Map<$core.int, ColumnBitFlag> _byValue =
      $pb.ProtobufEnum.initByValue(values);
  static ColumnBitFlag? valueOf($core.int value) => _byValue[value];

  const ColumnBitFlag._(super.value, super.name);
}

class Operator extends $pb.ProtobufEnum {
  static const Operator OPERATOR_UNSPECIFIED =
      Operator._(0, _omitEnumNames ? '' : 'OPERATOR_UNSPECIFIED');
  static const Operator OPERATOR_EQUAL =
      Operator._(1, _omitEnumNames ? '' : 'OPERATOR_EQUAL');
  static const Operator OPERATOR_NOT_EQUAL =
      Operator._(2, _omitEnumNames ? '' : 'OPERATOR_NOT_EQUAL');
  static const Operator OPERATOR_GREATER_THAN =
      Operator._(3, _omitEnumNames ? '' : 'OPERATOR_GREATER_THAN');
  static const Operator OPERATOR_LESS_THAN =
      Operator._(4, _omitEnumNames ? '' : 'OPERATOR_LESS_THAN');
  static const Operator OPERATOR_GREATER_THAN_OR_EQUAL =
      Operator._(5, _omitEnumNames ? '' : 'OPERATOR_GREATER_THAN_OR_EQUAL');
  static const Operator OPERATOR_LESS_THAN_OR_EQUAL =
      Operator._(6, _omitEnumNames ? '' : 'OPERATOR_LESS_THAN_OR_EQUAL');
  static const Operator OPERATOR_LIKE =
      Operator._(7, _omitEnumNames ? '' : 'OPERATOR_LIKE');
  static const Operator OPERATOR_NOT_LIKE =
      Operator._(8, _omitEnumNames ? '' : 'OPERATOR_NOT_LIKE');
  static const Operator OPERATOR_IN =
      Operator._(9, _omitEnumNames ? '' : 'OPERATOR_IN');
  static const Operator OPERATOR_NOT_IN =
      Operator._(10, _omitEnumNames ? '' : 'OPERATOR_NOT_IN');

  static const $core.List<Operator> values = <Operator>[
    OPERATOR_UNSPECIFIED,
    OPERATOR_EQUAL,
    OPERATOR_NOT_EQUAL,
    OPERATOR_GREATER_THAN,
    OPERATOR_LESS_THAN,
    OPERATOR_GREATER_THAN_OR_EQUAL,
    OPERATOR_LESS_THAN_OR_EQUAL,
    OPERATOR_LIKE,
    OPERATOR_NOT_LIKE,
    OPERATOR_IN,
    OPERATOR_NOT_IN,
  ];

  static final $core.List<Operator?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 10);
  static Operator? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Operator._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
