// This is a generated file - do not edit.
//
// Generated from data_source_view.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'data_source_view.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'data_source_view.pbenum.dart';

class Column extends $pb.GeneratedMessage {
  factory Column({
    $core.String? name,
    $core.String? englishName,
    $core.String? cnName,
    ColumnType? columnType,
    $core.String? comment,
    $fixnum.Int64? bitFlags,
  }) {
    final result = create();
    if (name != null) result.name = name;
    if (englishName != null) result.englishName = englishName;
    if (cnName != null) result.cnName = cnName;
    if (columnType != null) result.columnType = columnType;
    if (comment != null) result.comment = comment;
    if (bitFlags != null) result.bitFlags = bitFlags;
    return result;
  }

  Column._();

  factory Column.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Column.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Column',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'englishName')
    ..aOS(3, _omitFieldNames ? '' : 'cnName')
    ..aE<ColumnType>(4, _omitFieldNames ? '' : 'columnType',
        enumValues: ColumnType.values)
    ..aOS(5, _omitFieldNames ? '' : 'comment')
    ..a<$fixnum.Int64>(
        6, _omitFieldNames ? '' : 'bitFlags', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Column clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Column copyWith(void Function(Column) updates) =>
      super.copyWith((message) => updates(message as Column)) as Column;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Column create() => Column._();
  @$core.override
  Column createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Column getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Column>(create);
  static Column? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get englishName => $_getSZ(1);
  @$pb.TagNumber(2)
  set englishName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEnglishName() => $_has(1);
  @$pb.TagNumber(2)
  void clearEnglishName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get cnName => $_getSZ(2);
  @$pb.TagNumber(3)
  set cnName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCnName() => $_has(2);
  @$pb.TagNumber(3)
  void clearCnName() => $_clearField(3);

  @$pb.TagNumber(4)
  ColumnType get columnType => $_getN(3);
  @$pb.TagNumber(4)
  set columnType(ColumnType value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasColumnType() => $_has(3);
  @$pb.TagNumber(4)
  void clearColumnType() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get comment => $_getSZ(4);
  @$pb.TagNumber(5)
  set comment($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasComment() => $_has(4);
  @$pb.TagNumber(5)
  void clearComment() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get bitFlags => $_getI64(5);
  @$pb.TagNumber(6)
  set bitFlags($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBitFlags() => $_has(5);
  @$pb.TagNumber(6)
  void clearBitFlags() => $_clearField(6);
}

/// 定义对一张表的视图
class View extends $pb.GeneratedMessage {
  factory View({
    $core.String? table,
    $core.Iterable<Column>? columns,
  }) {
    final result = create();
    if (table != null) result.table = table;
    if (columns != null) result.columns.addAll(columns);
    return result;
  }

  View._();

  factory View.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory View.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'View',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'table')
    ..pPM<Column>(2, _omitFieldNames ? '' : 'columns',
        subBuilder: Column.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  View clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  View copyWith(void Function(View) updates) =>
      super.copyWith((message) => updates(message as View)) as View;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static View create() => View._();
  @$core.override
  View createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static View getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<View>(create);
  static View? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get table => $_getSZ(0);
  @$pb.TagNumber(1)
  set table($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTable() => $_has(0);
  @$pb.TagNumber(1)
  void clearTable() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Column> get columns => $_getList(1);
}

/// 对应 data_source_views 表
class DataSourceView extends $pb.GeneratedMessage {
  factory DataSourceView({
    $fixnum.Int64? viewId,
    $core.String? viewName,
    $fixnum.Int64? dataSourceId,
    $fixnum.Int64? roleId,
    View? defines,
  }) {
    final result = create();
    if (viewId != null) result.viewId = viewId;
    if (viewName != null) result.viewName = viewName;
    if (dataSourceId != null) result.dataSourceId = dataSourceId;
    if (roleId != null) result.roleId = roleId;
    if (defines != null) result.defines = defines;
    return result;
  }

  DataSourceView._();

  factory DataSourceView.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DataSourceView.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DataSourceView',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'viewName')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'dataSourceId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(4, _omitFieldNames ? '' : 'roleId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOM<View>(5, _omitFieldNames ? '' : 'defines', subBuilder: View.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataSourceView clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataSourceView copyWith(void Function(DataSourceView) updates) =>
      super.copyWith((message) => updates(message as DataSourceView))
          as DataSourceView;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DataSourceView create() => DataSourceView._();
  @$core.override
  DataSourceView createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DataSourceView getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DataSourceView>(create);
  static DataSourceView? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get viewId => $_getI64(0);
  @$pb.TagNumber(1)
  set viewId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasViewId() => $_has(0);
  @$pb.TagNumber(1)
  void clearViewId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get viewName => $_getSZ(1);
  @$pb.TagNumber(2)
  set viewName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewName() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewName() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get dataSourceId => $_getI64(2);
  @$pb.TagNumber(3)
  set dataSourceId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDataSourceId() => $_has(2);
  @$pb.TagNumber(3)
  void clearDataSourceId() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get roleId => $_getI64(3);
  @$pb.TagNumber(4)
  set roleId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRoleId() => $_has(3);
  @$pb.TagNumber(4)
  void clearRoleId() => $_clearField(4);

  @$pb.TagNumber(5)
  View get defines => $_getN(4);
  @$pb.TagNumber(5)
  set defines(View value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDefines() => $_has(4);
  @$pb.TagNumber(5)
  void clearDefines() => $_clearField(5);
  @$pb.TagNumber(5)
  View ensureDefines() => $_ensure(4);
}

class AddDataSourceViewRequest extends $pb.GeneratedMessage {
  factory AddDataSourceViewRequest({
    $core.String? sessionId,
    DataSourceView? dataSourceView,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSourceView != null) result.dataSourceView = dataSourceView;
    return result;
  }

  AddDataSourceViewRequest._();

  factory AddDataSourceViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddDataSourceViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddDataSourceViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<DataSourceView>(2, _omitFieldNames ? '' : 'dataSourceView',
        subBuilder: DataSourceView.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceViewRequest copyWith(
          void Function(AddDataSourceViewRequest) updates) =>
      super.copyWith((message) => updates(message as AddDataSourceViewRequest))
          as AddDataSourceViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddDataSourceViewRequest create() => AddDataSourceViewRequest._();
  @$core.override
  AddDataSourceViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddDataSourceViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddDataSourceViewRequest>(create);
  static AddDataSourceViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  DataSourceView get dataSourceView => $_getN(1);
  @$pb.TagNumber(2)
  set dataSourceView(DataSourceView value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSourceView() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSourceView() => $_clearField(2);
  @$pb.TagNumber(2)
  DataSourceView ensureDataSourceView() => $_ensure(1);
}

class AddDataSourceViewResponse extends $pb.GeneratedMessage {
  factory AddDataSourceViewResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  AddDataSourceViewResponse._();

  factory AddDataSourceViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddDataSourceViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddDataSourceViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceViewResponse copyWith(
          void Function(AddDataSourceViewResponse) updates) =>
      super.copyWith((message) => updates(message as AddDataSourceViewResponse))
          as AddDataSourceViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddDataSourceViewResponse create() => AddDataSourceViewResponse._();
  @$core.override
  AddDataSourceViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddDataSourceViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddDataSourceViewResponse>(create);
  static AddDataSourceViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);
}

class ListDataSourceViewRequest extends $pb.GeneratedMessage {
  factory ListDataSourceViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? dataSourceId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSourceId != null) result.dataSourceId = dataSourceId;
    return result;
  }

  ListDataSourceViewRequest._();

  factory ListDataSourceViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListDataSourceViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDataSourceViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'dataSourceId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceViewRequest copyWith(
          void Function(ListDataSourceViewRequest) updates) =>
      super.copyWith((message) => updates(message as ListDataSourceViewRequest))
          as ListDataSourceViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDataSourceViewRequest create() => ListDataSourceViewRequest._();
  @$core.override
  ListDataSourceViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListDataSourceViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDataSourceViewRequest>(create);
  static ListDataSourceViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get dataSourceId => $_getI64(1);
  @$pb.TagNumber(2)
  set dataSourceId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSourceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSourceId() => $_clearField(2);
}

class ListDataSourceViewResponse extends $pb.GeneratedMessage {
  factory ListDataSourceViewResponse({
    $core.int? code,
    $core.String? message,
    $core.Iterable<DataSourceView>? dataSourceViews,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (dataSourceViews != null) result.dataSourceViews.addAll(dataSourceViews);
    return result;
  }

  ListDataSourceViewResponse._();

  factory ListDataSourceViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListDataSourceViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDataSourceViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..pPM<DataSourceView>(3, _omitFieldNames ? '' : 'dataSourceViews',
        subBuilder: DataSourceView.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceViewResponse copyWith(
          void Function(ListDataSourceViewResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListDataSourceViewResponse))
          as ListDataSourceViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDataSourceViewResponse create() => ListDataSourceViewResponse._();
  @$core.override
  ListDataSourceViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListDataSourceViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDataSourceViewResponse>(create);
  static ListDataSourceViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<DataSourceView> get dataSourceViews => $_getList(2);
}

class ModifyDataSourceViewRequest extends $pb.GeneratedMessage {
  factory ModifyDataSourceViewRequest({
    $core.String? sessionId,
    DataSourceView? dataSourceView,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSourceView != null) result.dataSourceView = dataSourceView;
    return result;
  }

  ModifyDataSourceViewRequest._();

  factory ModifyDataSourceViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyDataSourceViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyDataSourceViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<DataSourceView>(2, _omitFieldNames ? '' : 'dataSourceView',
        subBuilder: DataSourceView.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceViewRequest copyWith(
          void Function(ModifyDataSourceViewRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ModifyDataSourceViewRequest))
          as ModifyDataSourceViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceViewRequest create() =>
      ModifyDataSourceViewRequest._();
  @$core.override
  ModifyDataSourceViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyDataSourceViewRequest>(create);
  static ModifyDataSourceViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  DataSourceView get dataSourceView => $_getN(1);
  @$pb.TagNumber(2)
  set dataSourceView(DataSourceView value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSourceView() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSourceView() => $_clearField(2);
  @$pb.TagNumber(2)
  DataSourceView ensureDataSourceView() => $_ensure(1);
}

class ModifyDataSourceViewResponse extends $pb.GeneratedMessage {
  factory ModifyDataSourceViewResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  ModifyDataSourceViewResponse._();

  factory ModifyDataSourceViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyDataSourceViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyDataSourceViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceViewResponse copyWith(
          void Function(ModifyDataSourceViewResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ModifyDataSourceViewResponse))
          as ModifyDataSourceViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceViewResponse create() =>
      ModifyDataSourceViewResponse._();
  @$core.override
  ModifyDataSourceViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyDataSourceViewResponse>(create);
  static ModifyDataSourceViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);
}

class RemoveDataSourceViewRequest extends $pb.GeneratedMessage {
  factory RemoveDataSourceViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? viewId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (viewId != null) result.viewId = viewId;
    return result;
  }

  RemoveDataSourceViewRequest._();

  factory RemoveDataSourceViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveDataSourceViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDataSourceViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceViewRequest copyWith(
          void Function(RemoveDataSourceViewRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveDataSourceViewRequest))
          as RemoveDataSourceViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceViewRequest create() =>
      RemoveDataSourceViewRequest._();
  @$core.override
  RemoveDataSourceViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDataSourceViewRequest>(create);
  static RemoveDataSourceViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get viewId => $_getI64(1);
  @$pb.TagNumber(2)
  set viewId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewId() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewId() => $_clearField(2);
}

class RemoveDataSourceViewResponse extends $pb.GeneratedMessage {
  factory RemoveDataSourceViewResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  RemoveDataSourceViewResponse._();

  factory RemoveDataSourceViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveDataSourceViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDataSourceViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceViewResponse copyWith(
          void Function(RemoveDataSourceViewResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveDataSourceViewResponse))
          as RemoveDataSourceViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceViewResponse create() =>
      RemoveDataSourceViewResponse._();
  @$core.override
  RemoveDataSourceViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDataSourceViewResponse>(create);
  static RemoveDataSourceViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);
}

class QueryTableMetaRequest extends $pb.GeneratedMessage {
  factory QueryTableMetaRequest({
    $core.String? sessionId,
    $fixnum.Int64? dataSourceId,
    $core.String? tableName,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSourceId != null) result.dataSourceId = dataSourceId;
    if (tableName != null) result.tableName = tableName;
    return result;
  }

  QueryTableMetaRequest._();

  factory QueryTableMetaRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory QueryTableMetaRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueryTableMetaRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'dataSourceId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(3, _omitFieldNames ? '' : 'tableName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryTableMetaRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryTableMetaRequest copyWith(
          void Function(QueryTableMetaRequest) updates) =>
      super.copyWith((message) => updates(message as QueryTableMetaRequest))
          as QueryTableMetaRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static QueryTableMetaRequest create() => QueryTableMetaRequest._();
  @$core.override
  QueryTableMetaRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static QueryTableMetaRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueryTableMetaRequest>(create);
  static QueryTableMetaRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get dataSourceId => $_getI64(1);
  @$pb.TagNumber(2)
  set dataSourceId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSourceId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSourceId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get tableName => $_getSZ(2);
  @$pb.TagNumber(3)
  set tableName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTableName() => $_has(2);
  @$pb.TagNumber(3)
  void clearTableName() => $_clearField(3);
}

class QueryTableMetaResponse extends $pb.GeneratedMessage {
  factory QueryTableMetaResponse({
    $core.int? code,
    $core.String? message,
    $core.Iterable<Column>? columns,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (columns != null) result.columns.addAll(columns);
    return result;
  }

  QueryTableMetaResponse._();

  factory QueryTableMetaResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory QueryTableMetaResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueryTableMetaResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..pPM<Column>(3, _omitFieldNames ? '' : 'columns',
        subBuilder: Column.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryTableMetaResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryTableMetaResponse copyWith(
          void Function(QueryTableMetaResponse) updates) =>
      super.copyWith((message) => updates(message as QueryTableMetaResponse))
          as QueryTableMetaResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static QueryTableMetaResponse create() => QueryTableMetaResponse._();
  @$core.override
  QueryTableMetaResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static QueryTableMetaResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueryTableMetaResponse>(create);
  static QueryTableMetaResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Column> get columns => $_getList(2);
}

class OrderBy extends $pb.GeneratedMessage {
  factory OrderBy({
    $core.String? columnName,
    $core.bool? asc,
  }) {
    final result = create();
    if (columnName != null) result.columnName = columnName;
    if (asc != null) result.asc = asc;
    return result;
  }

  OrderBy._();

  factory OrderBy.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderBy.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderBy',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'columnName')
    ..aOB(2, _omitFieldNames ? '' : 'asc')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderBy clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderBy copyWith(void Function(OrderBy) updates) =>
      super.copyWith((message) => updates(message as OrderBy)) as OrderBy;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderBy create() => OrderBy._();
  @$core.override
  OrderBy createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static OrderBy getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OrderBy>(create);
  static OrderBy? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get columnName => $_getSZ(0);
  @$pb.TagNumber(1)
  set columnName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasColumnName() => $_has(0);
  @$pb.TagNumber(1)
  void clearColumnName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get asc => $_getBF(1);
  @$pb.TagNumber(2)
  set asc($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAsc() => $_has(1);
  @$pb.TagNumber(2)
  void clearAsc() => $_clearField(2);
}

class Filter extends $pb.GeneratedMessage {
  factory Filter({
    $core.String? columnName,
    Operator? op,
    $core.String? value,
    $core.Iterable<$core.String>? values,
  }) {
    final result = create();
    if (columnName != null) result.columnName = columnName;
    if (op != null) result.op = op;
    if (value != null) result.value = value;
    if (values != null) result.values.addAll(values);
    return result;
  }

  Filter._();

  factory Filter.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Filter.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Filter',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'columnName')
    ..aE<Operator>(2, _omitFieldNames ? '' : 'op', enumValues: Operator.values)
    ..aOS(3, _omitFieldNames ? '' : 'value')
    ..pPS(4, _omitFieldNames ? '' : 'values')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Filter clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Filter copyWith(void Function(Filter) updates) =>
      super.copyWith((message) => updates(message as Filter)) as Filter;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Filter create() => Filter._();
  @$core.override
  Filter createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Filter getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Filter>(create);
  static Filter? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get columnName => $_getSZ(0);
  @$pb.TagNumber(1)
  set columnName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasColumnName() => $_has(0);
  @$pb.TagNumber(1)
  void clearColumnName() => $_clearField(1);

  @$pb.TagNumber(2)
  Operator get op => $_getN(1);
  @$pb.TagNumber(2)
  set op(Operator value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOp() => $_has(1);
  @$pb.TagNumber(2)
  void clearOp() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get value => $_getSZ(2);
  @$pb.TagNumber(3)
  set value($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasValue() => $_has(2);
  @$pb.TagNumber(3)
  void clearValue() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get values => $_getList(3);
}

class QueryViewRequest extends $pb.GeneratedMessage {
  factory QueryViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? viewId,
    $core.Iterable<$core.String>? columns,
    $core.Iterable<OrderBy>? orderBy,
    $core.Iterable<Filter>? filters,
    $fixnum.Int64? start,
    $fixnum.Int64? limit,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (viewId != null) result.viewId = viewId;
    if (columns != null) result.columns.addAll(columns);
    if (orderBy != null) result.orderBy.addAll(orderBy);
    if (filters != null) result.filters.addAll(filters);
    if (start != null) result.start = start;
    if (limit != null) result.limit = limit;
    return result;
  }

  QueryViewRequest._();

  factory QueryViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory QueryViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueryViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..pPS(3, _omitFieldNames ? '' : 'columns')
    ..pPM<OrderBy>(4, _omitFieldNames ? '' : 'orderBy',
        subBuilder: OrderBy.create)
    ..pPM<Filter>(5, _omitFieldNames ? '' : 'filters',
        subBuilder: Filter.create)
    ..a<$fixnum.Int64>(6, _omitFieldNames ? '' : 'start', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(7, _omitFieldNames ? '' : 'limit', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryViewRequest copyWith(void Function(QueryViewRequest) updates) =>
      super.copyWith((message) => updates(message as QueryViewRequest))
          as QueryViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static QueryViewRequest create() => QueryViewRequest._();
  @$core.override
  QueryViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static QueryViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueryViewRequest>(create);
  static QueryViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get viewId => $_getI64(1);
  @$pb.TagNumber(2)
  set viewId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewId() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get columns => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<OrderBy> get orderBy => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<Filter> get filters => $_getList(4);

  @$pb.TagNumber(6)
  $fixnum.Int64 get start => $_getI64(5);
  @$pb.TagNumber(6)
  set start($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStart() => $_has(5);
  @$pb.TagNumber(6)
  void clearStart() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get limit => $_getI64(6);
  @$pb.TagNumber(7)
  set limit($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLimit() => $_has(6);
  @$pb.TagNumber(7)
  void clearLimit() => $_clearField(7);
}

class StoreByDataType extends $pb.GeneratedMessage {
  factory StoreByDataType({
    $core.Iterable<$core.String>? stringValues,
    $core.Iterable<$fixnum.Int64>? int64Values,
    $core.Iterable<$fixnum.Int64>? uint64Values,
    $core.Iterable<$core.double>? float64Values,
    $core.Iterable<$core.bool>? boolValues,
  }) {
    final result = create();
    if (stringValues != null) result.stringValues.addAll(stringValues);
    if (int64Values != null) result.int64Values.addAll(int64Values);
    if (uint64Values != null) result.uint64Values.addAll(uint64Values);
    if (float64Values != null) result.float64Values.addAll(float64Values);
    if (boolValues != null) result.boolValues.addAll(boolValues);
    return result;
  }

  StoreByDataType._();

  factory StoreByDataType.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory StoreByDataType.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StoreByDataType',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..pPS(1, _omitFieldNames ? '' : 'stringValues')
    ..p<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'int64Values', $pb.PbFieldType.K6)
    ..p<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'uint64Values', $pb.PbFieldType.KU6)
    ..p<$core.double>(
        4, _omitFieldNames ? '' : 'float64Values', $pb.PbFieldType.KD)
    ..p<$core.bool>(5, _omitFieldNames ? '' : 'boolValues', $pb.PbFieldType.KB)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StoreByDataType clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StoreByDataType copyWith(void Function(StoreByDataType) updates) =>
      super.copyWith((message) => updates(message as StoreByDataType))
          as StoreByDataType;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static StoreByDataType create() => StoreByDataType._();
  @$core.override
  StoreByDataType createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static StoreByDataType getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StoreByDataType>(create);
  static StoreByDataType? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get stringValues => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$fixnum.Int64> get int64Values => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$fixnum.Int64> get uint64Values => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.double> get float64Values => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.bool> get boolValues => $_getList(4);
}

class QueryViewResponse extends $pb.GeneratedMessage {
  factory QueryViewResponse({
    $core.int? code,
    $core.String? message,
    $core.Iterable<$core.MapEntry<$core.String, StoreByDataType>>? data,
    View? defines,
    $fixnum.Int64? totalCount,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (data != null) result.data.addEntries(data);
    if (defines != null) result.defines = defines;
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  QueryViewResponse._();

  factory QueryViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory QueryViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'QueryViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..m<$core.String, StoreByDataType>(3, _omitFieldNames ? '' : 'data',
        entryClassName: 'QueryViewResponse.DataEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: StoreByDataType.create,
        valueDefaultOrMaker: StoreByDataType.getDefault,
        packageName: const $pb.PackageName('csharp_backend'))
    ..aOM<View>(4, _omitFieldNames ? '' : 'defines', subBuilder: View.create)
    ..a<$fixnum.Int64>(
        5, _omitFieldNames ? '' : 'totalCount', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  QueryViewResponse copyWith(void Function(QueryViewResponse) updates) =>
      super.copyWith((message) => updates(message as QueryViewResponse))
          as QueryViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static QueryViewResponse create() => QueryViewResponse._();
  @$core.override
  QueryViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static QueryViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<QueryViewResponse>(create);
  static QueryViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, StoreByDataType> get data => $_getMap(2);

  @$pb.TagNumber(4)
  View get defines => $_getN(3);
  @$pb.TagNumber(4)
  set defines(View value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasDefines() => $_has(3);
  @$pb.TagNumber(4)
  void clearDefines() => $_clearField(4);
  @$pb.TagNumber(4)
  View ensureDefines() => $_ensure(3);

  @$pb.TagNumber(5)
  $fixnum.Int64 get totalCount => $_getI64(4);
  @$pb.TagNumber(5)
  set totalCount($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTotalCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearTotalCount() => $_clearField(5);
}

class InsertToViewRequest extends $pb.GeneratedMessage {
  factory InsertToViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? viewId,
    $core.Iterable<$core.MapEntry<$core.String, StoreByDataType>>? data,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (viewId != null) result.viewId = viewId;
    if (data != null) result.data.addEntries(data);
    return result;
  }

  InsertToViewRequest._();

  factory InsertToViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory InsertToViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InsertToViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..m<$core.String, StoreByDataType>(3, _omitFieldNames ? '' : 'data',
        entryClassName: 'InsertToViewRequest.DataEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: StoreByDataType.create,
        valueDefaultOrMaker: StoreByDataType.getDefault,
        packageName: const $pb.PackageName('csharp_backend'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InsertToViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InsertToViewRequest copyWith(void Function(InsertToViewRequest) updates) =>
      super.copyWith((message) => updates(message as InsertToViewRequest))
          as InsertToViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static InsertToViewRequest create() => InsertToViewRequest._();
  @$core.override
  InsertToViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static InsertToViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InsertToViewRequest>(create);
  static InsertToViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get viewId => $_getI64(1);
  @$pb.TagNumber(2)
  set viewId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewId() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, StoreByDataType> get data => $_getMap(2);
}

class InsertToViewResponse extends $pb.GeneratedMessage {
  factory InsertToViewResponse({
    $core.int? code,
    $core.String? message,
    $fixnum.Int64? insertedCount,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (insertedCount != null) result.insertedCount = insertedCount;
    return result;
  }

  InsertToViewResponse._();

  factory InsertToViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory InsertToViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'InsertToViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'insertedCount', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InsertToViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InsertToViewResponse copyWith(void Function(InsertToViewResponse) updates) =>
      super.copyWith((message) => updates(message as InsertToViewResponse))
          as InsertToViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static InsertToViewResponse create() => InsertToViewResponse._();
  @$core.override
  InsertToViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static InsertToViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InsertToViewResponse>(create);
  static InsertToViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get insertedCount => $_getI64(2);
  @$pb.TagNumber(3)
  set insertedCount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasInsertedCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearInsertedCount() => $_clearField(3);
}

class UpdateToViewRequest extends $pb.GeneratedMessage {
  factory UpdateToViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? viewId,
    $core.Iterable<$core.MapEntry<$core.String, StoreByDataType>>? data,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (viewId != null) result.viewId = viewId;
    if (data != null) result.data.addEntries(data);
    return result;
  }

  UpdateToViewRequest._();

  factory UpdateToViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateToViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateToViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..m<$core.String, StoreByDataType>(3, _omitFieldNames ? '' : 'data',
        entryClassName: 'UpdateToViewRequest.DataEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: StoreByDataType.create,
        valueDefaultOrMaker: StoreByDataType.getDefault,
        packageName: const $pb.PackageName('csharp_backend'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateToViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateToViewRequest copyWith(void Function(UpdateToViewRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateToViewRequest))
          as UpdateToViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateToViewRequest create() => UpdateToViewRequest._();
  @$core.override
  UpdateToViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateToViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateToViewRequest>(create);
  static UpdateToViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get viewId => $_getI64(1);
  @$pb.TagNumber(2)
  set viewId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewId() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, StoreByDataType> get data => $_getMap(2);
}

class UpdateToViewResponse extends $pb.GeneratedMessage {
  factory UpdateToViewResponse({
    $core.int? code,
    $core.String? message,
    $fixnum.Int64? updatedCount,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (updatedCount != null) result.updatedCount = updatedCount;
    return result;
  }

  UpdateToViewResponse._();

  factory UpdateToViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateToViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateToViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'updatedCount', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateToViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateToViewResponse copyWith(void Function(UpdateToViewResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateToViewResponse))
          as UpdateToViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateToViewResponse create() => UpdateToViewResponse._();
  @$core.override
  UpdateToViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateToViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateToViewResponse>(create);
  static UpdateToViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get updatedCount => $_getI64(2);
  @$pb.TagNumber(3)
  set updatedCount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdatedCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdatedCount() => $_clearField(3);
}

class DeleteToViewRequest extends $pb.GeneratedMessage {
  factory DeleteToViewRequest({
    $core.String? sessionId,
    $fixnum.Int64? viewId,
    $core.Iterable<$core.MapEntry<$core.String, StoreByDataType>>? data,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (viewId != null) result.viewId = viewId;
    if (data != null) result.data.addEntries(data);
    return result;
  }

  DeleteToViewRequest._();

  factory DeleteToViewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteToViewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteToViewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'viewId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..m<$core.String, StoreByDataType>(3, _omitFieldNames ? '' : 'data',
        entryClassName: 'DeleteToViewRequest.DataEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OM,
        valueCreator: StoreByDataType.create,
        valueDefaultOrMaker: StoreByDataType.getDefault,
        packageName: const $pb.PackageName('csharp_backend'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteToViewRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteToViewRequest copyWith(void Function(DeleteToViewRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteToViewRequest))
          as DeleteToViewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteToViewRequest create() => DeleteToViewRequest._();
  @$core.override
  DeleteToViewRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteToViewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteToViewRequest>(create);
  static DeleteToViewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get viewId => $_getI64(1);
  @$pb.TagNumber(2)
  set viewId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasViewId() => $_has(1);
  @$pb.TagNumber(2)
  void clearViewId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, StoreByDataType> get data => $_getMap(2);
}

class DeleteToViewResponse extends $pb.GeneratedMessage {
  factory DeleteToViewResponse({
    $core.int? code,
    $core.String? message,
    $fixnum.Int64? deletedCount,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (deletedCount != null) result.deletedCount = deletedCount;
    return result;
  }

  DeleteToViewResponse._();

  factory DeleteToViewResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteToViewResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteToViewResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'deletedCount', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteToViewResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteToViewResponse copyWith(void Function(DeleteToViewResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteToViewResponse))
          as DeleteToViewResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteToViewResponse create() => DeleteToViewResponse._();
  @$core.override
  DeleteToViewResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteToViewResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteToViewResponse>(create);
  static DeleteToViewResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get code => $_getIZ(0);
  @$pb.TagNumber(1)
  set code($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get deletedCount => $_getI64(2);
  @$pb.TagNumber(3)
  set deletedCount($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDeletedCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearDeletedCount() => $_clearField(3);
}

class DataSourceViewServiceApi {
  final $pb.RpcClient _client;

  DataSourceViewServiceApi(this._client);

  /// @path=/api/v1/add_data_source_view
  $async.Future<AddDataSourceViewResponse> addDataSourceView(
          $pb.ClientContext? ctx, AddDataSourceViewRequest request) =>
      _client.invoke<AddDataSourceViewResponse>(ctx, 'DataSourceViewService',
          'AddDataSourceView', request, AddDataSourceViewResponse());

  /// @path=/api/v1/list_data_source_view
  $async.Future<ListDataSourceViewResponse> listDataSourceView(
          $pb.ClientContext? ctx, ListDataSourceViewRequest request) =>
      _client.invoke<ListDataSourceViewResponse>(ctx, 'DataSourceViewService',
          'ListDataSourceView', request, ListDataSourceViewResponse());

  /// @path=/api/v1/modify_data_source_view
  $async.Future<ModifyDataSourceViewResponse> modifyDataSourceView(
          $pb.ClientContext? ctx, ModifyDataSourceViewRequest request) =>
      _client.invoke<ModifyDataSourceViewResponse>(ctx, 'DataSourceViewService',
          'ModifyDataSourceView', request, ModifyDataSourceViewResponse());

  /// @path=/api/v1/remove_data_source_view
  $async.Future<RemoveDataSourceViewResponse> removeDataSourceView(
          $pb.ClientContext? ctx, RemoveDataSourceViewRequest request) =>
      _client.invoke<RemoveDataSourceViewResponse>(ctx, 'DataSourceViewService',
          'RemoveDataSourceView', request, RemoveDataSourceViewResponse());

  /// @path=/api/v1/query_table_meta
  $async.Future<QueryTableMetaResponse> queryTableMeta(
          $pb.ClientContext? ctx, QueryTableMetaRequest request) =>
      _client.invoke<QueryTableMetaResponse>(ctx, 'DataSourceViewService',
          'QueryTableMeta', request, QueryTableMetaResponse());

  /// @path=/api/v1/query_view
  $async.Future<QueryViewResponse> queryView(
          $pb.ClientContext? ctx, QueryViewRequest request) =>
      _client.invoke<QueryViewResponse>(ctx, 'DataSourceViewService',
          'QueryView', request, QueryViewResponse());

  /// @path=/api/v1/insert_to_view
  $async.Future<InsertToViewResponse> insertToView(
          $pb.ClientContext? ctx, InsertToViewRequest request) =>
      _client.invoke<InsertToViewResponse>(ctx, 'DataSourceViewService',
          'InsertToView', request, InsertToViewResponse());

  /// @path=/api/v1/update_to_view
  $async.Future<UpdateToViewResponse> updateToView(
          $pb.ClientContext? ctx, UpdateToViewRequest request) =>
      _client.invoke<UpdateToViewResponse>(ctx, 'DataSourceViewService',
          'UpdateToView', request, UpdateToViewResponse());

  /// @path=/api/v1/delete_to_view
  $async.Future<DeleteToViewResponse> deleteToView(
          $pb.ClientContext? ctx, DeleteToViewRequest request) =>
      _client.invoke<DeleteToViewResponse>(ctx, 'DataSourceViewService',
          'DeleteToView', request, DeleteToViewResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
