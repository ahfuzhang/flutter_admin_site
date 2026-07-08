
# Backend

* 数据库的封装：支持 prepared statement  ✅
* 如何动态的对一个表做 CRUD
* 支持多 Service  ✅
* 增加鉴权功能
* 同一个 proto 文件中的多个 service 的支持
* c# 的 http client 的开发

# 数据库，通用 crud 能力

* data source 表，定义所有的 dsn  ✅
* 定义视图
  - 那个数据源
  - 有哪些字段
    - 什么数据类型

* 查询接口:
  - from: 视图 id
  - select: 哪些字段
  - where: 过滤条件
  - order by: 排序方式
  - limit: 限制
* 删除接口
* 添加接口
* 修改接口

* 需要考虑复杂的环境问题
  - 环境

# UI

* tree view 组件  => 50%
* grid 组件  => 20%
* 多 tab 页支持  ✅
* 内嵌浏览器支持
* 弹出窗口的支持

* Native
  - 支持按照 http2 或者 grpc 来请求后端
