
# 目标

生成测试表和测试数据。

# 步骤

* 生成一个测试表，要求包含 /Users/ahfu/code/github.com/ahfuzhang/flutter_admin_site/server/proto/data_source_view.proto 抽象出来的多种类型的列。

核心是:

```protobuf
enum ColumnType {
  COLUMN_TYPE_UNSPECIFIED = 0;
  COLUMN_TYPE_STRING = 1;
  COLUMN_TYPE_INT64 = 2;
  COLUMN_TYPE_UINT64 = 3;
  COLUMN_TYPE_FLOAT64 = 4;
  COLUMN_TYPE_BOOL = 5;
  COLUMN_TYPE_DATE = 6;
  COLUMN_TYPE_DATETIME = 7;
  COLUMN_TYPE_BASE64 = 8;
  COLUMN_TYPE_JSON = 9;
  COLUMN_TYPE_YAML = 10;
}
```

* 生成至少 100 条测试数据

* 以上生成的内容都放到 test_data.sql 中，便于我导入到测试 mysql 服务器中

