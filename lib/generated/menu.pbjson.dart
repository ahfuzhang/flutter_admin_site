// This is a generated file - do not edit.
//
// Generated from menu.proto.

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

@$core.Deprecated('Use menuDescriptor instead')
const Menu$json = {
  '1': 'Menu',
  '2': [
    {'1': 'menu_id', '3': 1, '4': 1, '5': 4, '10': 'menuId'},
    {'1': 'menu_name', '3': 2, '4': 1, '5': 9, '10': 'menuName'},
    {'1': 'parent_id', '3': 3, '4': 1, '5': 4, '10': 'parentId'},
    {'1': 'role_id', '3': 4, '4': 1, '5': 4, '10': 'roleId'},
    {'1': 'link', '3': 5, '4': 1, '5': 9, '10': 'link'},
    {'1': 'target', '3': 6, '4': 1, '5': 9, '10': 'target'},
    {'1': 'bit_flags', '3': 7, '4': 1, '5': 4, '10': 'bitFlags'},
  ],
};

/// Descriptor for `Menu`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List menuDescriptor = $convert.base64Decode(
    'CgRNZW51EhcKB21lbnVfaWQYASABKARSBm1lbnVJZBIbCgltZW51X25hbWUYAiABKAlSCG1lbn'
    'VOYW1lEhsKCXBhcmVudF9pZBgDIAEoBFIIcGFyZW50SWQSFwoHcm9sZV9pZBgEIAEoBFIGcm9s'
    'ZUlkEhIKBGxpbmsYBSABKAlSBGxpbmsSFgoGdGFyZ2V0GAYgASgJUgZ0YXJnZXQSGwoJYml0X2'
    'ZsYWdzGAcgASgEUghiaXRGbGFncw==');

@$core.Deprecated('Use addMenuRequestDescriptor instead')
const AddMenuRequest$json = {
  '1': 'AddMenuRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'menu',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.Menu',
      '10': 'menu'
    },
  ],
};

/// Descriptor for `AddMenuRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addMenuRequestDescriptor = $convert.base64Decode(
    'Cg5BZGRNZW51UmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSKAoEbWVudR'
    'gCIAEoCzIULmNzaGFycF9iYWNrZW5kLk1lbnVSBG1lbnU=');

@$core.Deprecated('Use addMenuResponseDescriptor instead')
const AddMenuResponse$json = {
  '1': 'AddMenuResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `AddMenuResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addMenuResponseDescriptor = $convert.base64Decode(
    'Cg9BZGRNZW51UmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgASgJUg'
    'dtZXNzYWdl');

@$core.Deprecated('Use listMenuRequestDescriptor instead')
const ListMenuRequest$json = {
  '1': 'ListMenuRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `ListMenuRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMenuRequestDescriptor = $convert.base64Decode(
    'Cg9MaXN0TWVudVJlcXVlc3QSHQoKc2Vzc2lvbl9pZBgBIAEoCVIJc2Vzc2lvbklk');

@$core.Deprecated('Use listMenuResponseDescriptor instead')
const ListMenuResponse$json = {
  '1': 'ListMenuResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'menus',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.Menu',
      '10': 'menus'
    },
  ],
};

/// Descriptor for `ListMenuResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMenuResponseDescriptor = $convert.base64Decode(
    'ChBMaXN0TWVudVJlc3BvbnNlEhIKBGNvZGUYASABKAVSBGNvZGUSGAoHbWVzc2FnZRgCIAEoCV'
    'IHbWVzc2FnZRIqCgVtZW51cxgDIAMoCzIULmNzaGFycF9iYWNrZW5kLk1lbnVSBW1lbnVz');

@$core.Deprecated('Use removeMenuRequestDescriptor instead')
const RemoveMenuRequest$json = {
  '1': 'RemoveMenuRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {'1': 'menu_id', '3': 2, '4': 1, '5': 4, '10': 'menuId'},
  ],
};

/// Descriptor for `RemoveMenuRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeMenuRequestDescriptor = $convert.base64Decode(
    'ChFSZW1vdmVNZW51UmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSFwoHbW'
    'VudV9pZBgCIAEoBFIGbWVudUlk');

@$core.Deprecated('Use removeMenuResponseDescriptor instead')
const RemoveMenuResponse$json = {
  '1': 'RemoveMenuResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `RemoveMenuResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeMenuResponseDescriptor = $convert.base64Decode(
    'ChJSZW1vdmVNZW51UmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgAS'
    'gJUgdtZXNzYWdl');

@$core.Deprecated('Use modifyMenuRequestDescriptor instead')
const ModifyMenuRequest$json = {
  '1': 'ModifyMenuRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
    {
      '1': 'menu',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.Menu',
      '10': 'menu'
    },
  ],
};

/// Descriptor for `ModifyMenuRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyMenuRequestDescriptor = $convert.base64Decode(
    'ChFNb2RpZnlNZW51UmVxdWVzdBIdCgpzZXNzaW9uX2lkGAEgASgJUglzZXNzaW9uSWQSKAoEbW'
    'VudRgCIAEoCzIULmNzaGFycF9iYWNrZW5kLk1lbnVSBG1lbnU=');

@$core.Deprecated('Use modifyMenuResponseDescriptor instead')
const ModifyMenuResponse$json = {
  '1': 'ModifyMenuResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ModifyMenuResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List modifyMenuResponseDescriptor = $convert.base64Decode(
    'ChJNb2RpZnlNZW51UmVzcG9uc2USEgoEY29kZRgBIAEoBVIEY29kZRIYCgdtZXNzYWdlGAIgAS'
    'gJUgdtZXNzYWdl');

@$core.Deprecated('Use loadMenuTreeRequestDescriptor instead')
const LoadMenuTreeRequest$json = {
  '1': 'LoadMenuTreeRequest',
  '2': [
    {'1': 'session_id', '3': 1, '4': 1, '5': 9, '10': 'sessionId'},
  ],
};

/// Descriptor for `LoadMenuTreeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loadMenuTreeRequestDescriptor = $convert.base64Decode(
    'ChNMb2FkTWVudVRyZWVSZXF1ZXN0Eh0KCnNlc3Npb25faWQYASABKAlSCXNlc3Npb25JZA==');

@$core.Deprecated('Use menuTreeNodeDescriptor instead')
const MenuTreeNode$json = {
  '1': 'MenuTreeNode',
  '2': [
    {'1': 'menu_id', '3': 1, '4': 1, '5': 4, '10': 'menuId'},
    {'1': 'menu_name', '3': 2, '4': 1, '5': 9, '10': 'menuName'},
    {'1': 'link', '3': 3, '4': 1, '5': 9, '10': 'link'},
    {'1': 'target', '3': 4, '4': 1, '5': 9, '10': 'target'},
    {'1': 'bit_flags', '3': 5, '4': 1, '5': 4, '10': 'bitFlags'},
    {
      '1': 'children',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.csharp_backend.MenuTreeNode',
      '10': 'children'
    },
  ],
};

/// Descriptor for `MenuTreeNode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List menuTreeNodeDescriptor = $convert.base64Decode(
    'CgxNZW51VHJlZU5vZGUSFwoHbWVudV9pZBgBIAEoBFIGbWVudUlkEhsKCW1lbnVfbmFtZRgCIA'
    'EoCVIIbWVudU5hbWUSEgoEbGluaxgDIAEoCVIEbGluaxIWCgZ0YXJnZXQYBCABKAlSBnRhcmdl'
    'dBIbCgliaXRfZmxhZ3MYBSABKARSCGJpdEZsYWdzEjgKCGNoaWxkcmVuGAYgAygLMhwuY3NoYX'
    'JwX2JhY2tlbmQuTWVudVRyZWVOb2RlUghjaGlsZHJlbg==');

@$core.Deprecated('Use loadMenuTreeResponseDescriptor instead')
const LoadMenuTreeResponse$json = {
  '1': 'LoadMenuTreeResponse',
  '2': [
    {'1': 'code', '3': 1, '4': 1, '5': 5, '10': 'code'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'menus',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.csharp_backend.MenuTreeNode',
      '10': 'menus'
    },
  ],
};

/// Descriptor for `LoadMenuTreeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loadMenuTreeResponseDescriptor = $convert.base64Decode(
    'ChRMb2FkTWVudVRyZWVSZXNwb25zZRISCgRjb2RlGAEgASgFUgRjb2RlEhgKB21lc3NhZ2UYAi'
    'ABKAlSB21lc3NhZ2USMgoFbWVudXMYAyABKAsyHC5jc2hhcnBfYmFja2VuZC5NZW51VHJlZU5v'
    'ZGVSBW1lbnVz');

const $core.Map<$core.String, $core.dynamic> MenuServiceBase$json = {
  '1': 'MenuService',
  '2': [
    {
      '1': 'AddMenu',
      '2': '.csharp_backend.AddMenuRequest',
      '3': '.csharp_backend.AddMenuResponse',
      '4': {}
    },
    {
      '1': 'ListMenu',
      '2': '.csharp_backend.ListMenuRequest',
      '3': '.csharp_backend.ListMenuResponse',
      '4': {}
    },
    {
      '1': 'RemoveMenu',
      '2': '.csharp_backend.RemoveMenuRequest',
      '3': '.csharp_backend.RemoveMenuResponse',
      '4': {}
    },
    {
      '1': 'ModifyMenu',
      '2': '.csharp_backend.ModifyMenuRequest',
      '3': '.csharp_backend.ModifyMenuResponse',
      '4': {}
    },
    {
      '1': 'LoadMenuTree',
      '2': '.csharp_backend.LoadMenuTreeRequest',
      '3': '.csharp_backend.LoadMenuTreeResponse',
      '4': {}
    },
  ],
};

@$core.Deprecated('Use menuServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    MenuServiceBase$messageJson = {
  '.csharp_backend.AddMenuRequest': AddMenuRequest$json,
  '.csharp_backend.Menu': Menu$json,
  '.csharp_backend.AddMenuResponse': AddMenuResponse$json,
  '.csharp_backend.ListMenuRequest': ListMenuRequest$json,
  '.csharp_backend.ListMenuResponse': ListMenuResponse$json,
  '.csharp_backend.RemoveMenuRequest': RemoveMenuRequest$json,
  '.csharp_backend.RemoveMenuResponse': RemoveMenuResponse$json,
  '.csharp_backend.ModifyMenuRequest': ModifyMenuRequest$json,
  '.csharp_backend.ModifyMenuResponse': ModifyMenuResponse$json,
  '.csharp_backend.LoadMenuTreeRequest': LoadMenuTreeRequest$json,
  '.csharp_backend.LoadMenuTreeResponse': LoadMenuTreeResponse$json,
  '.csharp_backend.MenuTreeNode': MenuTreeNode$json,
};

/// Descriptor for `MenuService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List menuServiceDescriptor = $convert.base64Decode(
    'CgtNZW51U2VydmljZRJMCgdBZGRNZW51Eh4uY3NoYXJwX2JhY2tlbmQuQWRkTWVudVJlcXVlc3'
    'QaHy5jc2hhcnBfYmFja2VuZC5BZGRNZW51UmVzcG9uc2UiABJPCghMaXN0TWVudRIfLmNzaGFy'
    'cF9iYWNrZW5kLkxpc3RNZW51UmVxdWVzdBogLmNzaGFycF9iYWNrZW5kLkxpc3RNZW51UmVzcG'
    '9uc2UiABJVCgpSZW1vdmVNZW51EiEuY3NoYXJwX2JhY2tlbmQuUmVtb3ZlTWVudVJlcXVlc3Qa'
    'Ii5jc2hhcnBfYmFja2VuZC5SZW1vdmVNZW51UmVzcG9uc2UiABJVCgpNb2RpZnlNZW51EiEuY3'
    'NoYXJwX2JhY2tlbmQuTW9kaWZ5TWVudVJlcXVlc3QaIi5jc2hhcnBfYmFja2VuZC5Nb2RpZnlN'
    'ZW51UmVzcG9uc2UiABJbCgxMb2FkTWVudVRyZWUSIy5jc2hhcnBfYmFja2VuZC5Mb2FkTWVudV'
    'RyZWVSZXF1ZXN0GiQuY3NoYXJwX2JhY2tlbmQuTG9hZE1lbnVUcmVlUmVzcG9uc2UiAA==');
