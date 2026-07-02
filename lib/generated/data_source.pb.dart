// This is a generated file - do not edit.
//
// Generated from data_source.proto.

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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

/// 对应 data_sources 表
class DataSource extends $pb.GeneratedMessage {
  factory DataSource({
    $fixnum.Int64? dataSourceId,
    $core.String? dataSourceName,
    $core.String? dataSourceHost,
    $core.int? dataSourcePort,
    $core.String? dataSourceUser,
    $core.String? dataSourcePwd,
    $core.String? dataSourceDb,
    $core.String? charset,
    $core.int? maxPoolSize,
    $core.bool? connectionReset,
    $core.int? connectionTimeOutSeconds,
    $core.int? commandTimeoutSeconds,
    $core.String? options,
  }) {
    final result = create();
    if (dataSourceId != null) result.dataSourceId = dataSourceId;
    if (dataSourceName != null) result.dataSourceName = dataSourceName;
    if (dataSourceHost != null) result.dataSourceHost = dataSourceHost;
    if (dataSourcePort != null) result.dataSourcePort = dataSourcePort;
    if (dataSourceUser != null) result.dataSourceUser = dataSourceUser;
    if (dataSourcePwd != null) result.dataSourcePwd = dataSourcePwd;
    if (dataSourceDb != null) result.dataSourceDb = dataSourceDb;
    if (charset != null) result.charset = charset;
    if (maxPoolSize != null) result.maxPoolSize = maxPoolSize;
    if (connectionReset != null) result.connectionReset = connectionReset;
    if (connectionTimeOutSeconds != null)
      result.connectionTimeOutSeconds = connectionTimeOutSeconds;
    if (commandTimeoutSeconds != null)
      result.commandTimeoutSeconds = commandTimeoutSeconds;
    if (options != null) result.options = options;
    return result;
  }

  DataSource._();

  factory DataSource.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DataSource.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DataSource',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..a<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'dataSourceId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'dataSourceName')
    ..aOS(3, _omitFieldNames ? '' : 'dataSourceHost')
    ..aI(4, _omitFieldNames ? '' : 'dataSourcePort')
    ..aOS(5, _omitFieldNames ? '' : 'dataSourceUser')
    ..aOS(6, _omitFieldNames ? '' : 'dataSourcePwd')
    ..aOS(7, _omitFieldNames ? '' : 'dataSourceDb')
    ..aOS(8, _omitFieldNames ? '' : 'charset')
    ..aI(9, _omitFieldNames ? '' : 'maxPoolSize')
    ..aOB(10, _omitFieldNames ? '' : 'connectionReset')
    ..aI(11, _omitFieldNames ? '' : 'connectionTimeOutSeconds')
    ..aI(12, _omitFieldNames ? '' : 'commandTimeoutSeconds')
    ..aOS(13, _omitFieldNames ? '' : 'options')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataSource clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DataSource copyWith(void Function(DataSource) updates) =>
      super.copyWith((message) => updates(message as DataSource)) as DataSource;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DataSource create() => DataSource._();
  @$core.override
  DataSource createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DataSource getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DataSource>(create);
  static DataSource? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get dataSourceId => $_getI64(0);
  @$pb.TagNumber(1)
  set dataSourceId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDataSourceId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDataSourceId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get dataSourceName => $_getSZ(1);
  @$pb.TagNumber(2)
  set dataSourceName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSourceName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSourceName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get dataSourceHost => $_getSZ(2);
  @$pb.TagNumber(3)
  set dataSourceHost($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDataSourceHost() => $_has(2);
  @$pb.TagNumber(3)
  void clearDataSourceHost() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get dataSourcePort => $_getIZ(3);
  @$pb.TagNumber(4)
  set dataSourcePort($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDataSourcePort() => $_has(3);
  @$pb.TagNumber(4)
  void clearDataSourcePort() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get dataSourceUser => $_getSZ(4);
  @$pb.TagNumber(5)
  set dataSourceUser($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDataSourceUser() => $_has(4);
  @$pb.TagNumber(5)
  void clearDataSourceUser() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get dataSourcePwd => $_getSZ(5);
  @$pb.TagNumber(6)
  set dataSourcePwd($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDataSourcePwd() => $_has(5);
  @$pb.TagNumber(6)
  void clearDataSourcePwd() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get dataSourceDb => $_getSZ(6);
  @$pb.TagNumber(7)
  set dataSourceDb($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDataSourceDb() => $_has(6);
  @$pb.TagNumber(7)
  void clearDataSourceDb() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get charset => $_getSZ(7);
  @$pb.TagNumber(8)
  set charset($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCharset() => $_has(7);
  @$pb.TagNumber(8)
  void clearCharset() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get maxPoolSize => $_getIZ(8);
  @$pb.TagNumber(9)
  set maxPoolSize($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMaxPoolSize() => $_has(8);
  @$pb.TagNumber(9)
  void clearMaxPoolSize() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get connectionReset => $_getBF(9);
  @$pb.TagNumber(10)
  set connectionReset($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasConnectionReset() => $_has(9);
  @$pb.TagNumber(10)
  void clearConnectionReset() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get connectionTimeOutSeconds => $_getIZ(10);
  @$pb.TagNumber(11)
  set connectionTimeOutSeconds($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasConnectionTimeOutSeconds() => $_has(10);
  @$pb.TagNumber(11)
  void clearConnectionTimeOutSeconds() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get commandTimeoutSeconds => $_getIZ(11);
  @$pb.TagNumber(12)
  set commandTimeoutSeconds($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCommandTimeoutSeconds() => $_has(11);
  @$pb.TagNumber(12)
  void clearCommandTimeoutSeconds() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get options => $_getSZ(12);
  @$pb.TagNumber(13)
  set options($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasOptions() => $_has(12);
  @$pb.TagNumber(13)
  void clearOptions() => $_clearField(13);
}

class AddDataSourceRequest extends $pb.GeneratedMessage {
  factory AddDataSourceRequest({
    $core.String? sessionId,
    DataSource? dataSource,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSource != null) result.dataSource = dataSource;
    return result;
  }

  AddDataSourceRequest._();

  factory AddDataSourceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddDataSourceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddDataSourceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<DataSource>(2, _omitFieldNames ? '' : 'dataSource',
        subBuilder: DataSource.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceRequest copyWith(void Function(AddDataSourceRequest) updates) =>
      super.copyWith((message) => updates(message as AddDataSourceRequest))
          as AddDataSourceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddDataSourceRequest create() => AddDataSourceRequest._();
  @$core.override
  AddDataSourceRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddDataSourceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddDataSourceRequest>(create);
  static AddDataSourceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  DataSource get dataSource => $_getN(1);
  @$pb.TagNumber(2)
  set dataSource(DataSource value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSource() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSource() => $_clearField(2);
  @$pb.TagNumber(2)
  DataSource ensureDataSource() => $_ensure(1);
}

class AddDataSourceResponse extends $pb.GeneratedMessage {
  factory AddDataSourceResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  AddDataSourceResponse._();

  factory AddDataSourceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddDataSourceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddDataSourceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddDataSourceResponse copyWith(
          void Function(AddDataSourceResponse) updates) =>
      super.copyWith((message) => updates(message as AddDataSourceResponse))
          as AddDataSourceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddDataSourceResponse create() => AddDataSourceResponse._();
  @$core.override
  AddDataSourceResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddDataSourceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddDataSourceResponse>(create);
  static AddDataSourceResponse? _defaultInstance;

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

class ListDataSourceRequest extends $pb.GeneratedMessage {
  factory ListDataSourceRequest({
    $core.String? sessionId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  ListDataSourceRequest._();

  factory ListDataSourceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListDataSourceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDataSourceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceRequest copyWith(
          void Function(ListDataSourceRequest) updates) =>
      super.copyWith((message) => updates(message as ListDataSourceRequest))
          as ListDataSourceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDataSourceRequest create() => ListDataSourceRequest._();
  @$core.override
  ListDataSourceRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListDataSourceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDataSourceRequest>(create);
  static ListDataSourceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);
}

class ListDataSourceResponse extends $pb.GeneratedMessage {
  factory ListDataSourceResponse({
    $core.int? code,
    $core.String? message,
    $core.Iterable<DataSource>? dataSources,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (dataSources != null) result.dataSources.addAll(dataSources);
    return result;
  }

  ListDataSourceResponse._();

  factory ListDataSourceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListDataSourceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDataSourceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..pPM<DataSource>(3, _omitFieldNames ? '' : 'dataSources',
        subBuilder: DataSource.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDataSourceResponse copyWith(
          void Function(ListDataSourceResponse) updates) =>
      super.copyWith((message) => updates(message as ListDataSourceResponse))
          as ListDataSourceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListDataSourceResponse create() => ListDataSourceResponse._();
  @$core.override
  ListDataSourceResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListDataSourceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDataSourceResponse>(create);
  static ListDataSourceResponse? _defaultInstance;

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
  $pb.PbList<DataSource> get dataSources => $_getList(2);
}

class ModifyDataSourceRequest extends $pb.GeneratedMessage {
  factory ModifyDataSourceRequest({
    $core.String? sessionId,
    DataSource? dataSource,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSource != null) result.dataSource = dataSource;
    return result;
  }

  ModifyDataSourceRequest._();

  factory ModifyDataSourceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyDataSourceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyDataSourceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<DataSource>(2, _omitFieldNames ? '' : 'dataSource',
        subBuilder: DataSource.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceRequest copyWith(
          void Function(ModifyDataSourceRequest) updates) =>
      super.copyWith((message) => updates(message as ModifyDataSourceRequest))
          as ModifyDataSourceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceRequest create() => ModifyDataSourceRequest._();
  @$core.override
  ModifyDataSourceRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyDataSourceRequest>(create);
  static ModifyDataSourceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  DataSource get dataSource => $_getN(1);
  @$pb.TagNumber(2)
  set dataSource(DataSource value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSource() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSource() => $_clearField(2);
  @$pb.TagNumber(2)
  DataSource ensureDataSource() => $_ensure(1);
}

class ModifyDataSourceResponse extends $pb.GeneratedMessage {
  factory ModifyDataSourceResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  ModifyDataSourceResponse._();

  factory ModifyDataSourceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyDataSourceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyDataSourceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyDataSourceResponse copyWith(
          void Function(ModifyDataSourceResponse) updates) =>
      super.copyWith((message) => updates(message as ModifyDataSourceResponse))
          as ModifyDataSourceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceResponse create() => ModifyDataSourceResponse._();
  @$core.override
  ModifyDataSourceResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyDataSourceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyDataSourceResponse>(create);
  static ModifyDataSourceResponse? _defaultInstance;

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

class RemoveDataSourceRequest extends $pb.GeneratedMessage {
  factory RemoveDataSourceRequest({
    $core.String? sessionId,
    $fixnum.Int64? dataSourceId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSourceId != null) result.dataSourceId = dataSourceId;
    return result;
  }

  RemoveDataSourceRequest._();

  factory RemoveDataSourceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveDataSourceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDataSourceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(
        2, _omitFieldNames ? '' : 'dataSourceId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceRequest copyWith(
          void Function(RemoveDataSourceRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveDataSourceRequest))
          as RemoveDataSourceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceRequest create() => RemoveDataSourceRequest._();
  @$core.override
  RemoveDataSourceRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDataSourceRequest>(create);
  static RemoveDataSourceRequest? _defaultInstance;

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

class RemoveDataSourceResponse extends $pb.GeneratedMessage {
  factory RemoveDataSourceResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  RemoveDataSourceResponse._();

  factory RemoveDataSourceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveDataSourceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveDataSourceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveDataSourceResponse copyWith(
          void Function(RemoveDataSourceResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveDataSourceResponse))
          as RemoveDataSourceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceResponse create() => RemoveDataSourceResponse._();
  @$core.override
  RemoveDataSourceResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveDataSourceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveDataSourceResponse>(create);
  static RemoveDataSourceResponse? _defaultInstance;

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

class TestDataSourceRequest extends $pb.GeneratedMessage {
  factory TestDataSourceRequest({
    $core.String? sessionId,
    DataSource? dataSource,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (dataSource != null) result.dataSource = dataSource;
    return result;
  }

  TestDataSourceRequest._();

  factory TestDataSourceRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TestDataSourceRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestDataSourceRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<DataSource>(2, _omitFieldNames ? '' : 'dataSource',
        subBuilder: DataSource.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestDataSourceRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestDataSourceRequest copyWith(
          void Function(TestDataSourceRequest) updates) =>
      super.copyWith((message) => updates(message as TestDataSourceRequest))
          as TestDataSourceRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TestDataSourceRequest create() => TestDataSourceRequest._();
  @$core.override
  TestDataSourceRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TestDataSourceRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestDataSourceRequest>(create);
  static TestDataSourceRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  DataSource get dataSource => $_getN(1);
  @$pb.TagNumber(2)
  set dataSource(DataSource value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDataSource() => $_has(1);
  @$pb.TagNumber(2)
  void clearDataSource() => $_clearField(2);
  @$pb.TagNumber(2)
  DataSource ensureDataSource() => $_ensure(1);
}

class TestDataSourceResponse extends $pb.GeneratedMessage {
  factory TestDataSourceResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  TestDataSourceResponse._();

  factory TestDataSourceResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TestDataSourceResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TestDataSourceResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestDataSourceResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TestDataSourceResponse copyWith(
          void Function(TestDataSourceResponse) updates) =>
      super.copyWith((message) => updates(message as TestDataSourceResponse))
          as TestDataSourceResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TestDataSourceResponse create() => TestDataSourceResponse._();
  @$core.override
  TestDataSourceResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TestDataSourceResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TestDataSourceResponse>(create);
  static TestDataSourceResponse? _defaultInstance;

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

class DataSourceServiceApi {
  final $pb.RpcClient _client;

  DataSourceServiceApi(this._client);

  /// @path=/api/v1/add_data_source
  $async.Future<AddDataSourceResponse> addDataSource(
          $pb.ClientContext? ctx, AddDataSourceRequest request) =>
      _client.invoke<AddDataSourceResponse>(ctx, 'DataSourceService',
          'AddDataSource', request, AddDataSourceResponse());

  /// @path=/api/v1/list_data_source
  $async.Future<ListDataSourceResponse> listDataSource(
          $pb.ClientContext? ctx, ListDataSourceRequest request) =>
      _client.invoke<ListDataSourceResponse>(ctx, 'DataSourceService',
          'ListDataSource', request, ListDataSourceResponse());

  /// @path=/api/v1/modify_data_source
  $async.Future<ModifyDataSourceResponse> modifyDataSource(
          $pb.ClientContext? ctx, ModifyDataSourceRequest request) =>
      _client.invoke<ModifyDataSourceResponse>(ctx, 'DataSourceService',
          'ModifyDataSource', request, ModifyDataSourceResponse());

  /// @path=/api/v1/remove_data_source
  $async.Future<RemoveDataSourceResponse> removeDataSource(
          $pb.ClientContext? ctx, RemoveDataSourceRequest request) =>
      _client.invoke<RemoveDataSourceResponse>(ctx, 'DataSourceService',
          'RemoveDataSource', request, RemoveDataSourceResponse());

  /// @path=/api/v1/test_data_source
  $async.Future<TestDataSourceResponse> testDataSource(
          $pb.ClientContext? ctx, TestDataSourceRequest request) =>
      _client.invoke<TestDataSourceResponse>(ctx, 'DataSourceService',
          'TestDataSource', request, TestDataSourceResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
