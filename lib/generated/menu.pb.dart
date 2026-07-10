// This is a generated file - do not edit.
//
// Generated from menu.proto.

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

class Menu extends $pb.GeneratedMessage {
  factory Menu({
    $fixnum.Int64? menuId,
    $core.String? menuName,
    $fixnum.Int64? parentId,
    $fixnum.Int64? roleId,
    $core.String? link,
    $core.String? target,
    $fixnum.Int64? bitFlags,
  }) {
    final result = create();
    if (menuId != null) result.menuId = menuId;
    if (menuName != null) result.menuName = menuName;
    if (parentId != null) result.parentId = parentId;
    if (roleId != null) result.roleId = roleId;
    if (link != null) result.link = link;
    if (target != null) result.target = target;
    if (bitFlags != null) result.bitFlags = bitFlags;
    return result;
  }

  Menu._();

  factory Menu.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Menu.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Menu',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'menuId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'menuName')
    ..a<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'parentId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(4, _omitFieldNames ? '' : 'roleId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(5, _omitFieldNames ? '' : 'link')
    ..aOS(6, _omitFieldNames ? '' : 'target')
    ..a<$fixnum.Int64>(
        7, _omitFieldNames ? '' : 'bitFlags', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Menu clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Menu copyWith(void Function(Menu) updates) =>
      super.copyWith((message) => updates(message as Menu)) as Menu;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Menu create() => Menu._();
  @$core.override
  Menu createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Menu getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Menu>(create);
  static Menu? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get menuId => $_getI64(0);
  @$pb.TagNumber(1)
  set menuId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMenuId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMenuId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get menuName => $_getSZ(1);
  @$pb.TagNumber(2)
  set menuName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMenuName() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenuName() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get parentId => $_getI64(2);
  @$pb.TagNumber(3)
  set parentId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasParentId() => $_has(2);
  @$pb.TagNumber(3)
  void clearParentId() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get roleId => $_getI64(3);
  @$pb.TagNumber(4)
  set roleId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRoleId() => $_has(3);
  @$pb.TagNumber(4)
  void clearRoleId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get link => $_getSZ(4);
  @$pb.TagNumber(5)
  set link($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLink() => $_has(4);
  @$pb.TagNumber(5)
  void clearLink() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get target => $_getSZ(5);
  @$pb.TagNumber(6)
  set target($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTarget() => $_has(5);
  @$pb.TagNumber(6)
  void clearTarget() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get bitFlags => $_getI64(6);
  @$pb.TagNumber(7)
  set bitFlags($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBitFlags() => $_has(6);
  @$pb.TagNumber(7)
  void clearBitFlags() => $_clearField(7);
}

class AddMenuRequest extends $pb.GeneratedMessage {
  factory AddMenuRequest({
    $core.String? sessionId,
    Menu? menu,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (menu != null) result.menu = menu;
    return result;
  }

  AddMenuRequest._();

  factory AddMenuRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddMenuRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddMenuRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<Menu>(2, _omitFieldNames ? '' : 'menu', subBuilder: Menu.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddMenuRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddMenuRequest copyWith(void Function(AddMenuRequest) updates) =>
      super.copyWith((message) => updates(message as AddMenuRequest))
          as AddMenuRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddMenuRequest create() => AddMenuRequest._();
  @$core.override
  AddMenuRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddMenuRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddMenuRequest>(create);
  static AddMenuRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  Menu get menu => $_getN(1);
  @$pb.TagNumber(2)
  set menu(Menu value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMenu() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenu() => $_clearField(2);
  @$pb.TagNumber(2)
  Menu ensureMenu() => $_ensure(1);
}

class AddMenuResponse extends $pb.GeneratedMessage {
  factory AddMenuResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  AddMenuResponse._();

  factory AddMenuResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddMenuResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddMenuResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddMenuResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddMenuResponse copyWith(void Function(AddMenuResponse) updates) =>
      super.copyWith((message) => updates(message as AddMenuResponse))
          as AddMenuResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddMenuResponse create() => AddMenuResponse._();
  @$core.override
  AddMenuResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddMenuResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddMenuResponse>(create);
  static AddMenuResponse? _defaultInstance;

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

class ListMenuRequest extends $pb.GeneratedMessage {
  factory ListMenuRequest({
    $core.String? sessionId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  ListMenuRequest._();

  factory ListMenuRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMenuRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMenuRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMenuRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMenuRequest copyWith(void Function(ListMenuRequest) updates) =>
      super.copyWith((message) => updates(message as ListMenuRequest))
          as ListMenuRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMenuRequest create() => ListMenuRequest._();
  @$core.override
  ListMenuRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMenuRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMenuRequest>(create);
  static ListMenuRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);
}

class ListMenuResponse extends $pb.GeneratedMessage {
  factory ListMenuResponse({
    $core.int? code,
    $core.String? message,
    $core.Iterable<Menu>? menus,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (menus != null) result.menus.addAll(menus);
    return result;
  }

  ListMenuResponse._();

  factory ListMenuResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMenuResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMenuResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..pPM<Menu>(3, _omitFieldNames ? '' : 'menus', subBuilder: Menu.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMenuResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMenuResponse copyWith(void Function(ListMenuResponse) updates) =>
      super.copyWith((message) => updates(message as ListMenuResponse))
          as ListMenuResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMenuResponse create() => ListMenuResponse._();
  @$core.override
  ListMenuResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMenuResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMenuResponse>(create);
  static ListMenuResponse? _defaultInstance;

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
  $pb.PbList<Menu> get menus => $_getList(2);
}

class RemoveMenuRequest extends $pb.GeneratedMessage {
  factory RemoveMenuRequest({
    $core.String? sessionId,
    $fixnum.Int64? menuId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (menuId != null) result.menuId = menuId;
    return result;
  }

  RemoveMenuRequest._();

  factory RemoveMenuRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveMenuRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveMenuRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'menuId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveMenuRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveMenuRequest copyWith(void Function(RemoveMenuRequest) updates) =>
      super.copyWith((message) => updates(message as RemoveMenuRequest))
          as RemoveMenuRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveMenuRequest create() => RemoveMenuRequest._();
  @$core.override
  RemoveMenuRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveMenuRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveMenuRequest>(create);
  static RemoveMenuRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get menuId => $_getI64(1);
  @$pb.TagNumber(2)
  set menuId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMenuId() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenuId() => $_clearField(2);
}

class RemoveMenuResponse extends $pb.GeneratedMessage {
  factory RemoveMenuResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  RemoveMenuResponse._();

  factory RemoveMenuResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveMenuResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveMenuResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveMenuResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveMenuResponse copyWith(void Function(RemoveMenuResponse) updates) =>
      super.copyWith((message) => updates(message as RemoveMenuResponse))
          as RemoveMenuResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveMenuResponse create() => RemoveMenuResponse._();
  @$core.override
  RemoveMenuResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveMenuResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveMenuResponse>(create);
  static RemoveMenuResponse? _defaultInstance;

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

class ModifyMenuRequest extends $pb.GeneratedMessage {
  factory ModifyMenuRequest({
    $core.String? sessionId,
    Menu? menu,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    if (menu != null) result.menu = menu;
    return result;
  }

  ModifyMenuRequest._();

  factory ModifyMenuRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyMenuRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyMenuRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..aOM<Menu>(2, _omitFieldNames ? '' : 'menu', subBuilder: Menu.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyMenuRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyMenuRequest copyWith(void Function(ModifyMenuRequest) updates) =>
      super.copyWith((message) => updates(message as ModifyMenuRequest))
          as ModifyMenuRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyMenuRequest create() => ModifyMenuRequest._();
  @$core.override
  ModifyMenuRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyMenuRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyMenuRequest>(create);
  static ModifyMenuRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);

  @$pb.TagNumber(2)
  Menu get menu => $_getN(1);
  @$pb.TagNumber(2)
  set menu(Menu value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMenu() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenu() => $_clearField(2);
  @$pb.TagNumber(2)
  Menu ensureMenu() => $_ensure(1);
}

class ModifyMenuResponse extends $pb.GeneratedMessage {
  factory ModifyMenuResponse({
    $core.int? code,
    $core.String? message,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    return result;
  }

  ModifyMenuResponse._();

  factory ModifyMenuResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ModifyMenuResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ModifyMenuResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyMenuResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ModifyMenuResponse copyWith(void Function(ModifyMenuResponse) updates) =>
      super.copyWith((message) => updates(message as ModifyMenuResponse))
          as ModifyMenuResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ModifyMenuResponse create() => ModifyMenuResponse._();
  @$core.override
  ModifyMenuResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ModifyMenuResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ModifyMenuResponse>(create);
  static ModifyMenuResponse? _defaultInstance;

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

class LoadMenuTreeRequest extends $pb.GeneratedMessage {
  factory LoadMenuTreeRequest({
    $core.String? sessionId,
  }) {
    final result = create();
    if (sessionId != null) result.sessionId = sessionId;
    return result;
  }

  LoadMenuTreeRequest._();

  factory LoadMenuTreeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoadMenuTreeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoadMenuTreeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'sessionId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadMenuTreeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadMenuTreeRequest copyWith(void Function(LoadMenuTreeRequest) updates) =>
      super.copyWith((message) => updates(message as LoadMenuTreeRequest))
          as LoadMenuTreeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoadMenuTreeRequest create() => LoadMenuTreeRequest._();
  @$core.override
  LoadMenuTreeRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoadMenuTreeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoadMenuTreeRequest>(create);
  static LoadMenuTreeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get sessionId => $_getSZ(0);
  @$pb.TagNumber(1)
  set sessionId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSessionId() => $_has(0);
  @$pb.TagNumber(1)
  void clearSessionId() => $_clearField(1);
}

class MenuTreeNode extends $pb.GeneratedMessage {
  factory MenuTreeNode({
    $fixnum.Int64? menuId,
    $core.String? menuName,
    $core.String? link,
    $core.String? target,
    $fixnum.Int64? bitFlags,
    $core.Iterable<MenuTreeNode>? children,
  }) {
    final result = create();
    if (menuId != null) result.menuId = menuId;
    if (menuName != null) result.menuName = menuName;
    if (link != null) result.link = link;
    if (target != null) result.target = target;
    if (bitFlags != null) result.bitFlags = bitFlags;
    if (children != null) result.children.addAll(children);
    return result;
  }

  MenuTreeNode._();

  factory MenuTreeNode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MenuTreeNode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MenuTreeNode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'menuId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'menuName')
    ..aOS(3, _omitFieldNames ? '' : 'link')
    ..aOS(4, _omitFieldNames ? '' : 'target')
    ..a<$fixnum.Int64>(
        5, _omitFieldNames ? '' : 'bitFlags', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..pPM<MenuTreeNode>(6, _omitFieldNames ? '' : 'children',
        subBuilder: MenuTreeNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MenuTreeNode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MenuTreeNode copyWith(void Function(MenuTreeNode) updates) =>
      super.copyWith((message) => updates(message as MenuTreeNode))
          as MenuTreeNode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MenuTreeNode create() => MenuTreeNode._();
  @$core.override
  MenuTreeNode createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MenuTreeNode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MenuTreeNode>(create);
  static MenuTreeNode? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get menuId => $_getI64(0);
  @$pb.TagNumber(1)
  set menuId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMenuId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMenuId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get menuName => $_getSZ(1);
  @$pb.TagNumber(2)
  set menuName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMenuName() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenuName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get link => $_getSZ(2);
  @$pb.TagNumber(3)
  set link($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLink() => $_has(2);
  @$pb.TagNumber(3)
  void clearLink() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get target => $_getSZ(3);
  @$pb.TagNumber(4)
  set target($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTarget() => $_has(3);
  @$pb.TagNumber(4)
  void clearTarget() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get bitFlags => $_getI64(4);
  @$pb.TagNumber(5)
  set bitFlags($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBitFlags() => $_has(4);
  @$pb.TagNumber(5)
  void clearBitFlags() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<MenuTreeNode> get children => $_getList(5);
}

class LoadMenuTreeResponse extends $pb.GeneratedMessage {
  factory LoadMenuTreeResponse({
    $core.int? code,
    $core.String? message,
    MenuTreeNode? menus,
  }) {
    final result = create();
    if (code != null) result.code = code;
    if (message != null) result.message = message;
    if (menus != null) result.menus = menus;
    return result;
  }

  LoadMenuTreeResponse._();

  factory LoadMenuTreeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoadMenuTreeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoadMenuTreeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'csharp_backend'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'code')
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..aOM<MenuTreeNode>(3, _omitFieldNames ? '' : 'menus',
        subBuilder: MenuTreeNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadMenuTreeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoadMenuTreeResponse copyWith(void Function(LoadMenuTreeResponse) updates) =>
      super.copyWith((message) => updates(message as LoadMenuTreeResponse))
          as LoadMenuTreeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoadMenuTreeResponse create() => LoadMenuTreeResponse._();
  @$core.override
  LoadMenuTreeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoadMenuTreeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoadMenuTreeResponse>(create);
  static LoadMenuTreeResponse? _defaultInstance;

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
  MenuTreeNode get menus => $_getN(2);
  @$pb.TagNumber(3)
  set menus(MenuTreeNode value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasMenus() => $_has(2);
  @$pb.TagNumber(3)
  void clearMenus() => $_clearField(3);
  @$pb.TagNumber(3)
  MenuTreeNode ensureMenus() => $_ensure(2);
}

class MenuServiceApi {
  final $pb.RpcClient _client;

  MenuServiceApi(this._client);

  /// @path=/api/v1/add_menu
  $async.Future<AddMenuResponse> addMenu(
          $pb.ClientContext? ctx, AddMenuRequest request) =>
      _client.invoke<AddMenuResponse>(
          ctx, 'MenuService', 'AddMenu', request, AddMenuResponse());

  /// @path=/api/v1/list_menu
  $async.Future<ListMenuResponse> listMenu(
          $pb.ClientContext? ctx, ListMenuRequest request) =>
      _client.invoke<ListMenuResponse>(
          ctx, 'MenuService', 'ListMenu', request, ListMenuResponse());

  /// @path=/api/v1/remove_menu
  $async.Future<RemoveMenuResponse> removeMenu(
          $pb.ClientContext? ctx, RemoveMenuRequest request) =>
      _client.invoke<RemoveMenuResponse>(
          ctx, 'MenuService', 'RemoveMenu', request, RemoveMenuResponse());

  /// @path=/api/v1/modify_menu
  $async.Future<ModifyMenuResponse> modifyMenu(
          $pb.ClientContext? ctx, ModifyMenuRequest request) =>
      _client.invoke<ModifyMenuResponse>(
          ctx, 'MenuService', 'ModifyMenu', request, ModifyMenuResponse());

  /// @path=/api/v1/load_menu_tree
  $async.Future<LoadMenuTreeResponse> loadMenuTree(
          $pb.ClientContext? ctx, LoadMenuTreeRequest request) =>
      _client.invoke<LoadMenuTreeResponse>(
          ctx, 'MenuService', 'LoadMenuTree', request, LoadMenuTreeResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
