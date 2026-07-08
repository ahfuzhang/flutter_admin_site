-- 测试表：覆盖 data_source_view.proto 中 ColumnType 定义的各种列类型
-- 由 test/mysql/prompt.md 描述生成，供导入测试 MySQL 服务器使用

DROP TABLE IF EXISTS `test_data_types`;

CREATE TABLE `test_data_types` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  `col_string` VARCHAR(255) NOT NULL COMMENT '对应 COLUMN_TYPE_STRING',
  `col_int64` BIGINT NOT NULL COMMENT '对应 COLUMN_TYPE_INT64',
  `col_uint64` BIGINT UNSIGNED NOT NULL COMMENT '对应 COLUMN_TYPE_UINT64',
  `col_float64` DOUBLE NOT NULL COMMENT '对应 COLUMN_TYPE_FLOAT64',
  `col_bool` TINYINT(1) NOT NULL COMMENT '对应 COLUMN_TYPE_BOOL',
  `col_date` DATE NOT NULL COMMENT '对应 COLUMN_TYPE_DATE',
  `col_datetime` DATETIME NOT NULL COMMENT '对应 COLUMN_TYPE_DATETIME',
  `col_base64` TEXT NOT NULL COMMENT '对应 COLUMN_TYPE_BASE64，存储 base64 编码后的字符串',
  `col_json` JSON NOT NULL COMMENT '对应 COLUMN_TYPE_JSON',
  `col_yaml` TEXT NOT NULL COMMENT '对应 COLUMN_TYPE_YAML',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='测试各种列类型的数据表';

-- 插入 120 条测试数据
INSERT INTO `test_data_types`
  (`col_string`, `col_int64`, `col_uint64`, `col_float64`, `col_bool`, `col_date`, `col_datetime`, `col_base64`, `col_json`, `col_yaml`)
VALUES
  ('赵六-Xian-0001', -5768028939, 6256639846003601842, -37081.377119, 0, '2021-04-20', '2026-04-06 07:54:12', 'cGF5bG9hZC0wMDAxLXBhcnRuZXI=', '{"id": 1, "tag": "trial", "score": 83.62, "active": true, "children": ["Beijing"]}', 'id: 1
tag: normal
score: 35.88
active: false'),
  ('Frank-Xian-0002', -7724313580, 16637572870912926681, -1989.145196, 1, '2024-08-21', '2023-07-08 12:57:36', 'cGF5bG9hZC0wMDAyLXBhcnRuZXI=', '{"id": 2, "tag": "partner", "score": 31.0, "active": false, "children": ["Xian", "Shenzhen", "Beijing"]}', 'id: 2
tag: blocked
score: 54.34
active: false'),
  ('Grace-Wuhan-0003', 8273271075, 5408414397073220121, 96779.366739, 1, '2018-07-25', '2025-07-07 02:10:46', 'cGF5bG9hZC0wMDAzLXZpcA==', '{"id": 3, "tag": "partner", "score": 49.59, "active": true, "children": ["Wuhan", "Guangzhou", "Shanghai"]}', 'id: 3
tag: internal
score: 58.45
active: false'),
  ('吴十-Chengdu-0004', -1337343516, 17482598276407886674, -28521.586938, 1, '2019-03-03', '2018-02-16 00:17:47', 'cGF5bG9hZC0wMDA0LW5vcm1hbA==', '{"id": 4, "tag": "internal", "score": 12.33, "active": true, "children": ["Hangzhou"]}', 'id: 4
tag: internal
score: 43.32
active: false'),
  ('Frank-Shenzhen-0005', -4966291506, 4712628501361051953, 88769.604838, 0, '2025-12-06', '2020-04-17 09:02:37', 'cGF5bG9hZC0wMDA1LXBhcnRuZXI=', '{"id": 5, "tag": "blocked", "score": 8.1, "active": false, "children": ["Hangzhou"]}', 'id: 5
tag: blocked
score: 38.37
active: true'),
  ('李四-Hangzhou-0006', 2244721760, 7445697290358541877, -53230.492819, 1, '2020-08-07', '2021-02-25 03:56:41', 'cGF5bG9hZC0wMDA2LXRyaWFs', '{"id": 6, "tag": "vip", "score": 60.56, "active": false, "children": []}', 'id: 6
tag: partner
score: 40.07
active: true'),
  ('王五-Xian-0007', 9814390415, 15494770891273402976, 77069.501719, 0, '2020-07-19', '2025-06-28 23:03:57', 'cGF5bG9hZC0wMDA3LXZpcA==', '{"id": 7, "tag": "blocked", "score": 15.39, "active": false, "children": ["Shanghai", "Wuhan"]}', 'id: 7
tag: normal
score: 1.83
active: true'),
  ('Frank-Xian-0008', 9401166820, 7692174138552152009, -24881.718287, 0, '2022-12-22', '2018-03-19 09:12:54', 'cGF5bG9hZC0wMDA4LXZpcA==', '{"id": 8, "tag": "internal", "score": 58.47, "active": true, "children": ["Chengdu", "Xian", "Wuhan"]}', 'id: 8
tag: vip
score: 97.68
active: false'),
  ('Frank-Chengdu-0009', 2067952608, 4135223823298334805, 19901.658018, 1, '2026-11-18', '2021-02-23 11:23:29', 'cGF5bG9hZC0wMDA5LW5vcm1hbA==', '{"id": 9, "tag": "normal", "score": 85.83, "active": false, "children": ["Hangzhou"]}', 'id: 9
tag: normal
score: 19.62
active: false'),
  ('Alice-Beijing-0010', 8591946323, 10887048768934420326, -41921.732345, 1, '2025-07-28', '2019-07-18 13:41:52', 'cGF5bG9hZC0wMDEwLW5vcm1hbA==', '{"id": 10, "tag": "normal", "score": 64.14, "active": true, "children": ["Shanghai", "Beijing", "Shenzhen"]}', 'id: 10
tag: vip
score: 17.1
active: false'),
  ('张三-Beijing-0011', -4409553056, 8841512978456083748, -62704.037143, 1, '2020-07-13', '2021-02-19 23:31:15', 'cGF5bG9hZC0wMDExLWJsb2NrZWQ=', '{"id": 11, "tag": "blocked", "score": 95.54, "active": true, "children": ["Xian"]}', 'id: 11
tag: trial
score: 91.75
active: true'),
  ('Frank-Shenzhen-0012', -9793578501, 3614877697449543405, -13632.83329, 1, '2024-08-28', '2018-03-05 07:04:57', 'cGF5bG9hZC0wMDEyLXRyaWFs', '{"id": 12, "tag": "blocked", "score": 98.83, "active": true, "children": ["Wuhan", "Hangzhou", "Shanghai"]}', 'id: 12
tag: partner
score: 50.81
active: true'),
  ('孙八-Hangzhou-0013', 2044610449, 11438395750649713384, 61552.953776, 1, '2024-01-28', '2024-06-18 00:24:49', 'cGF5bG9hZC0wMDEzLW5vcm1hbA==', '{"id": 13, "tag": "vip", "score": 93.84, "active": true, "children": ["Wuhan"]}', 'id: 13
tag: blocked
score: 85.89
active: false'),
  ('李四-Guangzhou-0014', -3223006806, 1987905087354063225, -15583.986006, 1, '2022-04-06', '2019-01-16 06:06:25', 'cGF5bG9hZC0wMDE0LWJsb2NrZWQ=', '{"id": 14, "tag": "trial", "score": 69.53, "active": true, "children": []}', 'id: 14
tag: normal
score: 86.98
active: false'),
  ('王五-Beijing-0015', 5110067393, 5603374564677671005, -60203.411439, 1, '2019-06-09', '2026-10-14 23:23:57', 'cGF5bG9hZC0wMDE1LW5vcm1hbA==', '{"id": 15, "tag": "partner", "score": 58.25, "active": false, "children": ["Hangzhou"]}', 'id: 15
tag: trial
score: 39.02
active: false'),
  ('孙八-Shanghai-0016', 8653170637, 14003568396224788966, -57480.741634, 0, '2021-03-26', '2023-11-01 16:52:03', 'cGF5bG9hZC0wMDE2LW5vcm1hbA==', '{"id": 16, "tag": "vip", "score": 65.8, "active": true, "children": []}', 'id: 16
tag: internal
score: 74.56
active: false'),
  ('Frank-Hangzhou-0017', -2945725604, 10369890509659022958, 20663.732075, 0, '2021-11-21', '2024-02-21 04:31:28', 'cGF5bG9hZC0wMDE3LWludGVybmFs', '{"id": 17, "tag": "partner", "score": 62.11, "active": false, "children": ["Guangzhou", "Xian", "Hangzhou"]}', 'id: 17
tag: internal
score: 35.33
active: false'),
  ('Henry-Beijing-0018', 6814115301, 12005124344129127430, -41252.109605, 0, '2025-07-19', '2025-10-16 05:15:51', 'cGF5bG9hZC0wMDE4LXBhcnRuZXI=', '{"id": 18, "tag": "partner", "score": 83.38, "active": true, "children": ["Xian"]}', 'id: 18
tag: vip
score: 36.54
active: true'),
  ('Grace-Beijing-0019', -4171284266, 1784822754425821011, 75627.070671, 0, '2022-05-03', '2025-06-07 03:07:37', 'cGF5bG9hZC0wMDE5LWludGVybmFs', '{"id": 19, "tag": "blocked", "score": 18.81, "active": true, "children": []}', 'id: 19
tag: trial
score: 14.84
active: true'),
  ('Bob-Chengdu-0020', 6229015662, 12370133734766451265, 83380.967137, 1, '2020-05-23', '2022-12-17 04:28:18', 'cGF5bG9hZC0wMDIwLXBhcnRuZXI=', '{"id": 20, "tag": "blocked", "score": 71.7, "active": true, "children": []}', 'id: 20
tag: normal
score: 54.47
active: true'),
  ('李四-Hangzhou-0021', 1838205057, 12323491744970450415, 78162.332909, 0, '2020-09-10', '2024-08-12 15:57:02', 'cGF5bG9hZC0wMDIxLWludGVybmFs', '{"id": 21, "tag": "internal", "score": 95.33, "active": true, "children": ["Hangzhou", "Guangzhou"]}', 'id: 21
tag: blocked
score: 83.78
active: true'),
  ('李四-Hangzhou-0022', 9422665389, 14950630755352712214, -51060.668155, 0, '2025-03-04', '2020-02-20 03:51:35', 'cGF5bG9hZC0wMDIyLWludGVybmFs', '{"id": 22, "tag": "normal", "score": 94.64, "active": false, "children": ["Shenzhen", "Guangzhou"]}', 'id: 22
tag: internal
score: 96.12
active: true'),
  ('Emma-Xian-0023', 6267940065, 15458732706932254892, -40742.64213, 0, '2019-06-21', '2022-10-15 11:10:15', 'cGF5bG9hZC0wMDIzLXBhcnRuZXI=', '{"id": 23, "tag": "trial", "score": 26.31, "active": true, "children": []}', 'id: 23
tag: vip
score: 54.29
active: false'),
  ('Grace-Beijing-0024', 3737717244, 11912623732738361415, -73541.515275, 0, '2021-08-04', '2025-11-18 23:58:58', 'cGF5bG9hZC0wMDI0LXRyaWFs', '{"id": 24, "tag": "partner", "score": 99.47, "active": false, "children": []}', 'id: 24
tag: vip
score: 82.72
active: true'),
  ('Charlie-Shanghai-0025', 7267704751, 12487248690643350726, 46.039035, 0, '2020-05-06', '2020-10-04 13:48:10', 'cGF5bG9hZC0wMDI1LWJsb2NrZWQ=', '{"id": 25, "tag": "partner", "score": 99.81, "active": true, "children": ["Xian"]}', 'id: 25
tag: vip
score: 45.07
active: false'),
  ('Frank-Hangzhou-0026', 8928087314, 10219137066779000931, -11143.929345, 0, '2025-07-04', '2024-06-13 03:47:00', 'cGF5bG9hZC0wMDI2LWludGVybmFs', '{"id": 26, "tag": "partner", "score": 80.4, "active": true, "children": []}', 'id: 26
tag: trial
score: 35.83
active: false'),
  ('Grace-Shenzhen-0027', -8875024056, 2703065709801207087, 73795.581148, 0, '2025-09-14', '2022-10-02 04:52:37', 'cGF5bG9hZC0wMDI3LW5vcm1hbA==', '{"id": 27, "tag": "blocked", "score": 33.24, "active": true, "children": ["Chengdu", "Wuhan", "Shenzhen"]}', 'id: 27
tag: trial
score: 22.52
active: true'),
  ('Grace-Wuhan-0028', -3670934325, 16347404861185010144, 32072.14894, 1, '2024-01-05', '2020-04-10 18:46:54', 'cGF5bG9hZC0wMDI4LXRyaWFs', '{"id": 28, "tag": "internal", "score": 48.07, "active": true, "children": ["Beijing", "Wuhan", "Guangzhou"]}', 'id: 28
tag: trial
score: 57.23
active: true'),
  ('李四-Shenzhen-0029', 7232876109, 4330551008191676770, -4481.789833, 0, '2023-07-14', '2021-06-01 14:43:02', 'cGF5bG9hZC0wMDI5LWludGVybmFs', '{"id": 29, "tag": "normal", "score": 7.5, "active": false, "children": ["Hangzhou", "Wuhan"]}', 'id: 29
tag: vip
score: 73.72
active: true'),
  ('David-Chengdu-0030', -1286744397, 10110408833204593516, -72669.569296, 0, '2026-01-21', '2022-07-08 19:14:20', 'cGF5bG9hZC0wMDMwLXZpcA==', '{"id": 30, "tag": "normal", "score": 37.38, "active": false, "children": ["Beijing", "Hangzhou"]}', 'id: 30
tag: blocked
score: 23.97
active: true'),
  ('孙八-Shenzhen-0031', 9274927546, 5855641070022655433, 96987.842396, 1, '2024-09-05', '2018-08-26 05:04:43', 'cGF5bG9hZC0wMDMxLWJsb2NrZWQ=', '{"id": 31, "tag": "blocked", "score": 58.43, "active": true, "children": ["Shenzhen", "Hangzhou"]}', 'id: 31
tag: normal
score: 23.31
active: false'),
  ('David-Shanghai-0032', -7462473585, 8455896420998232250, -21901.41756, 0, '2019-12-13', '2022-03-22 11:54:02', 'cGF5bG9hZC0wMDMyLWJsb2NrZWQ=', '{"id": 32, "tag": "normal", "score": 41.76, "active": true, "children": ["Shanghai", "Hangzhou", "Shenzhen"]}', 'id: 32
tag: vip
score: 52.79
active: true'),
  ('钱七-Wuhan-0033', -3659579388, 6075277236035321190, 29366.939879, 0, '2018-06-18', '2023-11-06 12:51:31', 'cGF5bG9hZC0wMDMzLW5vcm1hbA==', '{"id": 33, "tag": "normal", "score": 40.42, "active": true, "children": ["Shenzhen", "Beijing"]}', 'id: 33
tag: vip
score: 19.99
active: false'),
  ('Charlie-Beijing-0034', 9409669530, 14457318391560155341, 73592.176507, 1, '2020-04-15', '2023-11-13 12:01:46', 'cGF5bG9hZC0wMDM0LXRyaWFs', '{"id": 34, "tag": "blocked", "score": 95.68, "active": true, "children": ["Shenzhen", "Beijing", "Xian"]}', 'id: 34
tag: trial
score: 84.94
active: true'),
  ('Charlie-Shenzhen-0035', -2776418516, 14029610907286408980, -58364.864713, 0, '2018-06-06', '2018-06-12 12:46:48', 'cGF5bG9hZC0wMDM1LWJsb2NrZWQ=', '{"id": 35, "tag": "partner", "score": 88.35, "active": false, "children": []}', 'id: 35
tag: blocked
score: 60.73
active: false'),
  ('孙八-Wuhan-0036', 4340225383, 8679257499948334052, -66909.64578, 1, '2024-02-22', '2025-05-16 19:22:09', 'cGF5bG9hZC0wMDM2LXRyaWFs', '{"id": 36, "tag": "blocked", "score": 5.44, "active": false, "children": []}', 'id: 36
tag: vip
score: 26.97
active: true'),
  ('王五-Shanghai-0037', -6314771076, 15845076897620022650, 76775.880308, 1, '2024-08-05', '2022-01-12 01:09:40', 'cGF5bG9hZC0wMDM3LXRyaWFs', '{"id": 37, "tag": "partner", "score": 41.62, "active": true, "children": ["Wuhan"]}', 'id: 37
tag: internal
score: 0.23
active: false'),
  ('Emma-Chengdu-0038', -8222717755, 6234066703833417688, -5588.230161, 0, '2020-07-10', '2026-03-24 10:47:59', 'cGF5bG9hZC0wMDM4LXZpcA==', '{"id": 38, "tag": "trial", "score": 33.52, "active": true, "children": ["Chengdu", "Guangzhou", "Beijing"]}', 'id: 38
tag: blocked
score: 51.0
active: false'),
  ('Alice-Chengdu-0039', -4734959018, 17657822957124773729, -745.379926, 0, '2023-03-12', '2021-01-24 14:22:19', 'cGF5bG9hZC0wMDM5LWJsb2NrZWQ=', '{"id": 39, "tag": "partner", "score": 12.01, "active": false, "children": ["Beijing", "Guangzhou"]}', 'id: 39
tag: normal
score: 64.95
active: true'),
  ('Bob-Wuhan-0040', 1259947025, 17509100471468053626, -25657.330382, 0, '2023-08-03', '2026-12-02 06:26:09', 'cGF5bG9hZC0wMDQwLXZpcA==', '{"id": 40, "tag": "partner", "score": 61.34, "active": true, "children": ["Shanghai"]}', 'id: 40
tag: normal
score: 32.76
active: false'),
  ('孙八-Wuhan-0041', -3342040847, 4818774910762490182, -50279.392161, 0, '2024-09-05', '2025-09-02 21:49:51', 'cGF5bG9hZC0wMDQxLWludGVybmFs', '{"id": 41, "tag": "internal", "score": 91.77, "active": false, "children": []}', 'id: 41
tag: blocked
score: 37.69
active: true'),
  ('王五-Guangzhou-0042', -4833574157, 16801692590910030255, 15123.42876, 0, '2024-09-20', '2023-05-07 02:00:23', 'cGF5bG9hZC0wMDQyLXBhcnRuZXI=', '{"id": 42, "tag": "normal", "score": 9.84, "active": true, "children": ["Beijing"]}', 'id: 42
tag: vip
score: 98.3
active: false'),
  ('王五-Guangzhou-0043', 448466545, 9845069375388643195, -7775.38035, 0, '2020-12-01', '2019-10-25 20:19:05', 'cGF5bG9hZC0wMDQzLWJsb2NrZWQ=', '{"id": 43, "tag": "partner", "score": 92.44, "active": true, "children": ["Wuhan", "Hangzhou", "Guangzhou"]}', 'id: 43
tag: blocked
score: 88.49
active: true'),
  ('Emma-Beijing-0044', 8748002471, 15565242870987189605, -69623.655873, 1, '2026-08-23', '2024-07-15 22:00:05', 'cGF5bG9hZC0wMDQ0LXRyaWFs', '{"id": 44, "tag": "internal", "score": 98.66, "active": true, "children": []}', 'id: 44
tag: trial
score: 26.91
active: true'),
  ('David-Beijing-0045', -3083999972, 12298878919866400249, -53918.127079, 0, '2023-01-20', '2019-08-01 01:26:23', 'cGF5bG9hZC0wMDQ1LWludGVybmFs', '{"id": 45, "tag": "trial", "score": 56.24, "active": true, "children": []}', 'id: 45
tag: internal
score: 76.19
active: false'),
  ('Emma-Shanghai-0046', -7352172825, 11535198355071915664, -28857.114333, 1, '2023-03-02', '2023-07-02 13:42:03', 'cGF5bG9hZC0wMDQ2LXBhcnRuZXI=', '{"id": 46, "tag": "blocked", "score": 1.38, "active": false, "children": ["Chengdu", "Shanghai", "Wuhan"]}', 'id: 46
tag: normal
score: 19.01
active: false'),
  ('王五-Hangzhou-0047', -681473773, 8453098952252504440, 90360.192134, 0, '2026-08-09', '2018-11-25 17:17:52', 'cGF5bG9hZC0wMDQ3LW5vcm1hbA==', '{"id": 47, "tag": "blocked", "score": 5.5, "active": true, "children": ["Wuhan", "Beijing", "Chengdu"]}', 'id: 47
tag: normal
score: 40.9
active: true'),
  ('钱七-Chengdu-0048', 7680969872, 7354196617914319780, 30395.698787, 1, '2022-10-02', '2024-05-24 16:36:09', 'cGF5bG9hZC0wMDQ4LWJsb2NrZWQ=', '{"id": 48, "tag": "blocked", "score": 91.11, "active": true, "children": ["Shenzhen", "Guangzhou"]}', 'id: 48
tag: normal
score: 57.56
active: true'),
  ('吴十-Shanghai-0049', 650264636, 155470589053690045, -63434.044305, 0, '2024-06-14', '2023-03-06 02:12:18', 'cGF5bG9hZC0wMDQ5LWludGVybmFs', '{"id": 49, "tag": "partner", "score": 80.14, "active": false, "children": ["Chengdu", "Guangzhou"]}', 'id: 49
tag: trial
score: 68.06
active: false'),
  ('吴十-Shanghai-0050', -8026519314, 2141499325920140313, -16929.594102, 1, '2025-01-17', '2026-05-02 04:18:11', 'cGF5bG9hZC0wMDUwLWludGVybmFs', '{"id": 50, "tag": "blocked", "score": 95.4, "active": true, "children": ["Shanghai"]}', 'id: 50
tag: partner
score: 92.81
active: true'),
  ('Bob-Guangzhou-0051', -7922386749, 4847926532249887608, 41501.457694, 1, '2018-08-09', '2020-05-04 08:50:23', 'cGF5bG9hZC0wMDUxLXRyaWFs', '{"id": 51, "tag": "normal", "score": 41.48, "active": true, "children": ["Wuhan", "Chengdu", "Beijing"]}', 'id: 51
tag: trial
score: 25.97
active: false'),
  ('吴十-Shanghai-0052', 926188617, 3239304021122862892, 6598.856002, 1, '2023-08-28', '2018-08-17 02:14:44', 'cGF5bG9hZC0wMDUyLWludGVybmFs', '{"id": 52, "tag": "trial", "score": 80.69, "active": true, "children": ["Shanghai"]}', 'id: 52
tag: vip
score: 16.75
active: true'),
  ('王五-Shanghai-0053', -9529765574, 2799366392105164405, -97887.234365, 1, '2024-04-23', '2022-02-20 07:27:53', 'cGF5bG9hZC0wMDUzLXBhcnRuZXI=', '{"id": 53, "tag": "internal", "score": 47.27, "active": false, "children": []}', 'id: 53
tag: internal
score: 78.68
active: false'),
  ('Charlie-Shenzhen-0054', 1447578481, 16213825631396567037, -10904.695794, 1, '2023-04-20', '2021-04-19 00:27:49', 'cGF5bG9hZC0wMDU0LXZpcA==', '{"id": 54, "tag": "blocked", "score": 79.39, "active": false, "children": ["Shanghai", "Xian"]}', 'id: 54
tag: trial
score: 55.73
active: false'),
  ('Bob-Shanghai-0055', -6190906977, 2048041065180212099, 54590.197044, 0, '2018-09-21', '2021-07-16 07:49:51', 'cGF5bG9hZC0wMDU1LW5vcm1hbA==', '{"id": 55, "tag": "partner", "score": 69.43, "active": false, "children": ["Xian", "Guangzhou"]}', 'id: 55
tag: internal
score: 93.29
active: true'),
  ('李四-Beijing-0056', 4988035584, 14120934678137185872, -93114.398737, 0, '2019-01-12', '2022-07-26 08:39:31', 'cGF5bG9hZC0wMDU2LXRyaWFs', '{"id": 56, "tag": "blocked", "score": 30.16, "active": true, "children": ["Guangzhou", "Hangzhou", "Shanghai"]}', 'id: 56
tag: normal
score: 90.41
active: false'),
  ('赵六-Hangzhou-0057', -530107133, 9413787617061610468, 396.974414, 0, '2023-04-01', '2020-05-27 14:54:05', 'cGF5bG9hZC0wMDU3LXZpcA==', '{"id": 57, "tag": "normal", "score": 26.8, "active": false, "children": []}', 'id: 57
tag: vip
score: 32.66
active: true'),
  ('吴十-Beijing-0058', -4846899135, 5980953089115589171, -81256.596545, 1, '2024-03-15', '2018-06-23 09:38:08', 'cGF5bG9hZC0wMDU4LXRyaWFs', '{"id": 58, "tag": "blocked", "score": 13.61, "active": false, "children": ["Shenzhen", "Guangzhou"]}', 'id: 58
tag: partner
score: 88.78
active: false'),
  ('Frank-Chengdu-0059', -5331112669, 17387654170531617847, -71328.528337, 0, '2018-07-10', '2023-06-03 18:58:30', 'cGF5bG9hZC0wMDU5LW5vcm1hbA==', '{"id": 59, "tag": "trial", "score": 48.04, "active": false, "children": ["Xian"]}', 'id: 59
tag: internal
score: 3.76
active: false'),
  ('Charlie-Wuhan-0060', -653196887, 3542783970696043551, -50523.786932, 0, '2018-11-13', '2025-11-22 02:25:33', 'cGF5bG9hZC0wMDYwLXZpcA==', '{"id": 60, "tag": "normal", "score": 50.28, "active": true, "children": ["Guangzhou"]}', 'id: 60
tag: internal
score: 46.99
active: true'),
  ('周九-Xian-0061', 3432513059, 15566386296327113350, 84262.042105, 1, '2025-07-22', '2024-10-18 15:25:54', 'cGF5bG9hZC0wMDYxLWJsb2NrZWQ=', '{"id": 61, "tag": "vip", "score": 68.35, "active": false, "children": ["Wuhan"]}', 'id: 61
tag: normal
score: 9.98
active: true'),
  ('周九-Guangzhou-0062', 291144640, 13697421843888308406, -81950.364142, 0, '2023-02-03', '2020-02-11 10:10:06', 'cGF5bG9hZC0wMDYyLW5vcm1hbA==', '{"id": 62, "tag": "vip", "score": 76.29, "active": false, "children": []}', 'id: 62
tag: normal
score: 30.22
active: false'),
  ('Emma-Guangzhou-0063', -5143245587, 15055292543232207590, -66448.746503, 0, '2018-12-11', '2026-12-17 08:47:36', 'cGF5bG9hZC0wMDYzLXZpcA==', '{"id": 63, "tag": "internal", "score": 14.8, "active": true, "children": ["Shenzhen", "Hangzhou"]}', 'id: 63
tag: vip
score: 78.18
active: true'),
  ('张三-Beijing-0064', -547470560, 15377268041726680003, -76738.897485, 1, '2019-02-28', '2021-05-02 16:37:28', 'cGF5bG9hZC0wMDY0LWJsb2NrZWQ=', '{"id": 64, "tag": "vip", "score": 71.72, "active": true, "children": ["Chengdu", "Hangzhou", "Shanghai"]}', 'id: 64
tag: trial
score: 49.31
active: true'),
  ('Charlie-Shenzhen-0065', 8604701914, 10689914585343630896, -75141.501261, 1, '2026-11-09', '2019-11-09 03:45:04', 'cGF5bG9hZC0wMDY1LXBhcnRuZXI=', '{"id": 65, "tag": "vip", "score": 63.71, "active": true, "children": []}', 'id: 65
tag: internal
score: 24.06
active: false'),
  ('张三-Shenzhen-0066', -5571537323, 10350056013851975593, -91049.127259, 1, '2018-08-27', '2025-12-24 00:08:40', 'cGF5bG9hZC0wMDY2LWludGVybmFs', '{"id": 66, "tag": "partner", "score": 39.23, "active": true, "children": ["Wuhan"]}', 'id: 66
tag: normal
score: 52.0
active: false'),
  ('David-Hangzhou-0067', 7846132988, 11198056949559388833, 50520.589967, 0, '2019-03-04', '2023-01-01 20:19:01', 'cGF5bG9hZC0wMDY3LWJsb2NrZWQ=', '{"id": 67, "tag": "vip", "score": 28.6, "active": true, "children": ["Hangzhou", "Beijing"]}', 'id: 67
tag: internal
score: 93.27
active: false'),
  ('Grace-Guangzhou-0068', -6020951315, 4653954773082849208, -4143.303257, 1, '2019-06-06', '2019-07-09 05:27:56', 'cGF5bG9hZC0wMDY4LWJsb2NrZWQ=', '{"id": 68, "tag": "partner", "score": 19.75, "active": true, "children": ["Shanghai", "Guangzhou", "Chengdu"]}', 'id: 68
tag: partner
score: 61.6
active: false'),
  ('周九-Shanghai-0069', -2133803393, 5627127717395670688, -53723.360039, 0, '2026-04-07', '2024-04-21 05:59:57', 'cGF5bG9hZC0wMDY5LW5vcm1hbA==', '{"id": 69, "tag": "normal", "score": 89.31, "active": false, "children": ["Hangzhou", "Wuhan"]}', 'id: 69
tag: trial
score: 27.6
active: true'),
  ('Alice-Beijing-0070', -4219242964, 15984694270033767052, -56535.169932, 0, '2026-03-11', '2023-02-19 07:04:56', 'cGF5bG9hZC0wMDcwLXRyaWFs', '{"id": 70, "tag": "trial", "score": 19.4, "active": false, "children": ["Xian", "Chengdu"]}', 'id: 70
tag: trial
score: 3.88
active: true'),
  ('吴十-Shenzhen-0071', 2775717728, 2142668338645298242, -17110.629357, 0, '2020-11-09', '2021-11-28 02:49:22', 'cGF5bG9hZC0wMDcxLWludGVybmFs', '{"id": 71, "tag": "trial", "score": 31.35, "active": false, "children": ["Shanghai", "Xian"]}', 'id: 71
tag: normal
score: 37.32
active: true'),
  ('Emma-Guangzhou-0072', 9450979205, 15360250973657926644, -35163.718425, 0, '2022-03-16', '2022-11-02 18:24:03', 'cGF5bG9hZC0wMDcyLXZpcA==', '{"id": 72, "tag": "trial", "score": 83.67, "active": true, "children": ["Chengdu"]}', 'id: 72
tag: normal
score: 15.94
active: true'),
  ('王五-Xian-0073', -3725766148, 17303188220496880867, 69784.262515, 1, '2023-11-10', '2022-04-14 16:18:43', 'cGF5bG9hZC0wMDczLW5vcm1hbA==', '{"id": 73, "tag": "blocked", "score": 92.54, "active": true, "children": ["Shenzhen", "Chengdu"]}', 'id: 73
tag: blocked
score: 66.6
active: true'),
  ('David-Shenzhen-0074', -9803754980, 15533627928271803524, 5458.046172, 0, '2020-11-03', '2025-09-13 04:18:45', 'cGF5bG9hZC0wMDc0LWJsb2NrZWQ=', '{"id": 74, "tag": "partner", "score": 63.01, "active": false, "children": []}', 'id: 74
tag: internal
score: 80.68
active: false'),
  ('周九-Xian-0075', 4101758934, 13528393889709793177, -44186.246587, 1, '2021-01-01', '2023-11-18 06:27:43', 'cGF5bG9hZC0wMDc1LWludGVybmFs', '{"id": 75, "tag": "internal", "score": 5.93, "active": false, "children": ["Chengdu"]}', 'id: 75
tag: normal
score: 8.9
active: true'),
  ('Grace-Shanghai-0076', 2915129054, 17042532157562058264, -89436.253873, 1, '2020-02-24', '2021-12-10 22:43:43', 'cGF5bG9hZC0wMDc2LXZpcA==', '{"id": 76, "tag": "normal", "score": 13.37, "active": true, "children": ["Shanghai", "Chengdu", "Guangzhou"]}', 'id: 76
tag: partner
score: 93.79
active: true'),
  ('Charlie-Shenzhen-0077', -2159546121, 6390575549385195752, -11703.703559, 1, '2025-07-27', '2020-08-27 23:16:13', 'cGF5bG9hZC0wMDc3LXZpcA==', '{"id": 77, "tag": "trial", "score": 22.62, "active": false, "children": ["Shanghai", "Xian", "Shenzhen"]}', 'id: 77
tag: trial
score: 64.76
active: true'),
  ('Alice-Beijing-0078', -8298262959, 14489868832760866299, 69883.569852, 1, '2023-09-18', '2018-01-05 07:44:05', 'cGF5bG9hZC0wMDc4LXZpcA==', '{"id": 78, "tag": "vip", "score": 80.97, "active": false, "children": ["Wuhan"]}', 'id: 78
tag: trial
score: 24.77
active: false'),
  ('王五-Wuhan-0079', -4360871171, 17882896217843371043, -96977.621335, 0, '2026-12-06', '2021-08-24 22:27:55', 'cGF5bG9hZC0wMDc5LWJsb2NrZWQ=', '{"id": 79, "tag": "trial", "score": 42.39, "active": true, "children": ["Shanghai", "Guangzhou", "Chengdu"]}', 'id: 79
tag: blocked
score: 10.26
active: false'),
  ('王五-Shenzhen-0080', 4851539120, 5373540862639548075, -23698.977095, 0, '2023-04-17', '2018-05-17 16:52:37', 'cGF5bG9hZC0wMDgwLXZpcA==', '{"id": 80, "tag": "normal", "score": 29.6, "active": true, "children": []}', 'id: 80
tag: partner
score: 44.68
active: true'),
  ('Bob-Guangzhou-0081', 2633362492, 7572563968342689000, 24003.436191, 1, '2021-02-08', '2026-11-13 09:55:11', 'cGF5bG9hZC0wMDgxLWJsb2NrZWQ=', '{"id": 81, "tag": "normal", "score": 49.92, "active": false, "children": []}', 'id: 81
tag: trial
score: 24.02
active: false'),
  ('吴十-Wuhan-0082', -7299391262, 5844034561985904309, -81250.802007, 1, '2026-10-05', '2022-08-14 18:02:19', 'cGF5bG9hZC0wMDgyLXBhcnRuZXI=', '{"id": 82, "tag": "normal", "score": 62.63, "active": false, "children": ["Hangzhou"]}', 'id: 82
tag: blocked
score: 88.31
active: true'),
  ('David-Hangzhou-0083', -4557489893, 7473055612159935419, -59916.991991, 1, '2020-06-21', '2019-09-09 16:41:28', 'cGF5bG9hZC0wMDgzLWludGVybmFs', '{"id": 83, "tag": "partner", "score": 81.15, "active": false, "children": ["Xian", "Hangzhou", "Wuhan"]}', 'id: 83
tag: blocked
score: 45.53
active: false'),
  ('孙八-Chengdu-0084', 2367043629, 16973171395581251325, 74767.986389, 0, '2022-06-09', '2021-07-22 04:43:41', 'cGF5bG9hZC0wMDg0LWludGVybmFs', '{"id": 84, "tag": "blocked", "score": 72.58, "active": false, "children": ["Beijing"]}', 'id: 84
tag: trial
score: 39.35
active: true'),
  ('David-Hangzhou-0085', -2612808532, 11553832592166594795, -6424.277418, 1, '2023-01-25', '2018-10-17 01:18:09', 'cGF5bG9hZC0wMDg1LW5vcm1hbA==', '{"id": 85, "tag": "partner", "score": 57.17, "active": false, "children": ["Wuhan", "Shanghai"]}', 'id: 85
tag: trial
score: 13.28
active: true'),
  ('吴十-Wuhan-0086', -7483356724, 8535368548509633826, -10458.571552, 0, '2026-03-23', '2018-05-13 07:17:41', 'cGF5bG9hZC0wMDg2LXRyaWFs', '{"id": 86, "tag": "vip", "score": 47.87, "active": false, "children": ["Wuhan", "Chengdu"]}', 'id: 86
tag: vip
score: 64.29
active: false'),
  ('Grace-Wuhan-0087', 2849107582, 16511674817783075391, -55802.090131, 0, '2024-03-05', '2020-05-10 09:41:06', 'cGF5bG9hZC0wMDg3LWludGVybmFs', '{"id": 87, "tag": "blocked", "score": 9.37, "active": true, "children": ["Wuhan", "Chengdu", "Guangzhou"]}', 'id: 87
tag: normal
score: 83.08
active: true'),
  ('钱七-Guangzhou-0088', 8052143271, 3176005207816684039, 38608.811738, 0, '2019-09-13', '2025-06-12 08:43:34', 'cGF5bG9hZC0wMDg4LXBhcnRuZXI=', '{"id": 88, "tag": "blocked", "score": 63.43, "active": true, "children": []}', 'id: 88
tag: partner
score: 45.26
active: false'),
  ('王五-Wuhan-0089', -5746130047, 16713131326616726165, -48521.297738, 0, '2020-11-17', '2025-11-23 10:34:03', 'cGF5bG9hZC0wMDg5LWludGVybmFs', '{"id": 89, "tag": "internal", "score": 91.1, "active": true, "children": ["Shanghai", "Wuhan"]}', 'id: 89
tag: normal
score: 6.15
active: false'),
  ('王五-Guangzhou-0090', 2686706338, 17875261950509845709, -83777.619962, 1, '2018-02-01', '2024-03-25 21:35:54', 'cGF5bG9hZC0wMDkwLXRyaWFs', '{"id": 90, "tag": "trial", "score": 96.95, "active": false, "children": ["Chengdu", "Shenzhen"]}', 'id: 90
tag: partner
score: 49.99
active: false'),
  ('周九-Xian-0091', -1613260838, 16463031846694533567, -66894.280912, 0, '2022-03-19', '2018-03-11 17:16:25', 'cGF5bG9hZC0wMDkxLW5vcm1hbA==', '{"id": 91, "tag": "vip", "score": 18.02, "active": false, "children": ["Chengdu"]}', 'id: 91
tag: blocked
score: 95.46
active: false'),
  ('王五-Chengdu-0092', 5952136812, 16319963148595752249, 92255.156703, 1, '2018-11-04', '2026-01-21 13:59:28', 'cGF5bG9hZC0wMDkyLW5vcm1hbA==', '{"id": 92, "tag": "internal", "score": 22.58, "active": true, "children": []}', 'id: 92
tag: trial
score: 62.94
active: false'),
  ('孙八-Guangzhou-0093', 8011175925, 16186704908184228975, -32247.383246, 0, '2026-09-15', '2023-09-13 07:56:34', 'cGF5bG9hZC0wMDkzLXZpcA==', '{"id": 93, "tag": "trial", "score": 54.86, "active": false, "children": ["Shenzhen", "Xian"]}', 'id: 93
tag: partner
score: 33.97
active: true'),
  ('Alice-Shenzhen-0094', -9744400353, 16616332441247392897, -79530.452476, 0, '2023-08-12', '2019-03-01 02:12:30', 'cGF5bG9hZC0wMDk0LXBhcnRuZXI=', '{"id": 94, "tag": "vip", "score": 20.23, "active": true, "children": ["Hangzhou", "Xian", "Beijing"]}', 'id: 94
tag: normal
score: 13.5
active: true'),
  ('Frank-Shanghai-0095', -2955617651, 10327892116197429517, 4093.210644, 1, '2019-06-03', '2018-03-11 06:52:19', 'cGF5bG9hZC0wMDk1LWludGVybmFs', '{"id": 95, "tag": "vip", "score": 82.56, "active": true, "children": []}', 'id: 95
tag: blocked
score: 91.45
active: false'),
  ('Emma-Beijing-0096', -8664492647, 9762513233255796686, -27609.843416, 1, '2018-06-05', '2024-03-14 01:26:48', 'cGF5bG9hZC0wMDk2LWludGVybmFs', '{"id": 96, "tag": "trial", "score": 6.93, "active": true, "children": ["Hangzhou"]}', 'id: 96
tag: vip
score: 86.38
active: true'),
  ('Alice-Hangzhou-0097', -2318819037, 10419962913245888513, -15956.45532, 0, '2018-03-08', '2020-03-04 16:26:34', 'cGF5bG9hZC0wMDk3LXZpcA==', '{"id": 97, "tag": "vip", "score": 25.98, "active": false, "children": ["Shenzhen"]}', 'id: 97
tag: trial
score: 81.45
active: true'),
  ('王五-Hangzhou-0098', 1127599356, 5420816930292022180, -86677.686972, 0, '2021-04-22', '2022-01-13 15:08:25', 'cGF5bG9hZC0wMDk4LWludGVybmFs', '{"id": 98, "tag": "normal", "score": 8.81, "active": true, "children": ["Shanghai"]}', 'id: 98
tag: blocked
score: 94.05
active: true'),
  ('David-Shanghai-0099', -5681588227, 9866428618295063016, 41275.855984, 0, '2022-11-17', '2022-11-09 07:15:01', 'cGF5bG9hZC0wMDk5LXBhcnRuZXI=', '{"id": 99, "tag": "vip", "score": 44.63, "active": true, "children": ["Shanghai"]}', 'id: 99
tag: internal
score: 60.0
active: true'),
  ('Henry-Guangzhou-0100', 1894973515, 13925119834137911331, 45098.545512, 1, '2023-01-06', '2026-09-11 22:22:14', 'cGF5bG9hZC0wMTAwLXRyaWFs', '{"id": 100, "tag": "partner", "score": 97.09, "active": true, "children": ["Beijing", "Shenzhen"]}', 'id: 100
tag: blocked
score: 31.11
active: true'),
  ('张三-Chengdu-0101', 7655029279, 12796836477623522870, -11039.389537, 1, '2026-07-19', '2022-08-23 07:15:44', 'cGF5bG9hZC0wMTAxLXBhcnRuZXI=', '{"id": 101, "tag": "trial", "score": 16.84, "active": false, "children": ["Xian", "Chengdu", "Shenzhen"]}', 'id: 101
tag: trial
score: 3.72
active: true'),
  ('周九-Shanghai-0102', 1282281637, 8691441326422431988, 30751.760451, 0, '2026-12-23', '2019-12-11 08:27:06', 'cGF5bG9hZC0wMTAyLXZpcA==', '{"id": 102, "tag": "partner", "score": 16.53, "active": false, "children": ["Chengdu", "Beijing", "Guangzhou"]}', 'id: 102
tag: partner
score: 81.65
active: true'),
  ('吴十-Beijing-0103', -1107803626, 10296274182622413551, 40871.423297, 0, '2022-12-10', '2024-07-17 01:39:02', 'cGF5bG9hZC0wMTAzLXZpcA==', '{"id": 103, "tag": "vip", "score": 11.1, "active": false, "children": ["Chengdu", "Beijing"]}', 'id: 103
tag: internal
score: 38.03
active: true'),
  ('Emma-Guangzhou-0104', 764738711, 7270054789225586353, -55015.13484, 0, '2020-08-09', '2018-05-26 06:57:51', 'cGF5bG9hZC0wMTA0LXBhcnRuZXI=', '{"id": 104, "tag": "vip", "score": 50.8, "active": false, "children": ["Hangzhou", "Beijing", "Xian"]}', 'id: 104
tag: trial
score: 1.35
active: true'),
  ('李四-Hangzhou-0105', -7853353739, 7972116869343933288, -72419.661172, 1, '2021-11-19', '2023-09-27 03:52:22', 'cGF5bG9hZC0wMTA1LXZpcA==', '{"id": 105, "tag": "blocked", "score": 21.3, "active": false, "children": ["Beijing"]}', 'id: 105
tag: internal
score: 86.9
active: true'),
  ('王五-Beijing-0106', 976866629, 5186458491701484963, -56126.210746, 1, '2026-11-27', '2020-02-03 14:31:09', 'cGF5bG9hZC0wMTA2LW5vcm1hbA==', '{"id": 106, "tag": "normal", "score": 14.45, "active": false, "children": ["Shanghai", "Wuhan", "Beijing"]}', 'id: 106
tag: vip
score: 91.91
active: true'),
  ('孙八-Chengdu-0107', -4065199514, 3170579463300614896, 74004.930325, 1, '2022-02-14', '2020-04-17 08:23:44', 'cGF5bG9hZC0wMTA3LXRyaWFs', '{"id": 107, "tag": "partner", "score": 4.83, "active": false, "children": ["Shanghai"]}', 'id: 107
tag: blocked
score: 10.16
active: false'),
  ('张三-Wuhan-0108', -6772527557, 898499676347213140, -98119.298643, 0, '2026-05-06', '2026-12-28 02:30:53', 'cGF5bG9hZC0wMTA4LWludGVybmFs', '{"id": 108, "tag": "blocked", "score": 60.72, "active": true, "children": []}', 'id: 108
tag: trial
score: 77.61
active: false'),
  ('Henry-Hangzhou-0109', -7307955967, 16875806501767000221, 34882.033547, 0, '2026-01-22', '2019-11-13 15:01:01', 'cGF5bG9hZC0wMTA5LWJsb2NrZWQ=', '{"id": 109, "tag": "partner", "score": 28.87, "active": false, "children": ["Hangzhou", "Guangzhou", "Chengdu"]}', 'id: 109
tag: partner
score: 14.12
active: true'),
  ('周九-Shenzhen-0110', 8186807139, 16210606505250967481, -63637.299099, 0, '2019-12-03', '2018-04-06 13:30:07', 'cGF5bG9hZC0wMTEwLXRyaWFs', '{"id": 110, "tag": "trial", "score": 20.52, "active": false, "children": ["Guangzhou", "Beijing"]}', 'id: 110
tag: partner
score: 10.94
active: true'),
  ('张三-Shanghai-0111', 2515121055, 15199716759228278972, 81554.6969, 1, '2025-09-20', '2022-03-07 11:32:18', 'cGF5bG9hZC0wMTExLW5vcm1hbA==', '{"id": 111, "tag": "internal", "score": 50.52, "active": true, "children": ["Hangzhou", "Guangzhou", "Xian"]}', 'id: 111
tag: vip
score: 90.79
active: true'),
  ('Henry-Guangzhou-0112', -849732766, 9318200121694232895, -23138.746885, 0, '2018-09-11', '2023-10-21 05:31:47', 'cGF5bG9hZC0wMTEyLWludGVybmFs', '{"id": 112, "tag": "normal", "score": 93.86, "active": true, "children": ["Chengdu", "Hangzhou"]}', 'id: 112
tag: internal
score: 71.78
active: false'),
  ('钱七-Shenzhen-0113', 931221852, 9644769666285363854, 25788.72493, 1, '2021-12-25', '2018-10-09 21:07:05', 'cGF5bG9hZC0wMTEzLWJsb2NrZWQ=', '{"id": 113, "tag": "normal", "score": 17.54, "active": true, "children": ["Beijing", "Guangzhou"]}', 'id: 113
tag: internal
score: 71.19
active: false'),
  ('钱七-Guangzhou-0114', 2189935780, 11454685439579322323, -15701.83203, 0, '2025-12-18', '2019-02-22 10:03:30', 'cGF5bG9hZC0wMTE0LW5vcm1hbA==', '{"id": 114, "tag": "internal", "score": 86.06, "active": false, "children": []}', 'id: 114
tag: partner
score: 51.48
active: false'),
  ('赵六-Guangzhou-0115', 9781062418, 4269595899821823524, -7879.708455, 1, '2018-07-27', '2020-04-05 15:34:40', 'cGF5bG9hZC0wMTE1LWludGVybmFs', '{"id": 115, "tag": "internal", "score": 28.42, "active": true, "children": []}', 'id: 115
tag: vip
score: 88.81
active: false'),
  ('Charlie-Xian-0116', 1475827152, 618440274245101472, -80493.305992, 1, '2024-05-03', '2022-08-18 13:51:40', 'cGF5bG9hZC0wMTE2LW5vcm1hbA==', '{"id": 116, "tag": "normal", "score": 29.98, "active": false, "children": ["Guangzhou", "Chengdu"]}', 'id: 116
tag: vip
score: 66.2
active: true'),
  ('钱七-Hangzhou-0117', 1654314867, 5947704074535282993, 16669.448678, 0, '2019-05-04', '2020-01-17 22:16:24', 'cGF5bG9hZC0wMTE3LXBhcnRuZXI=', '{"id": 117, "tag": "internal", "score": 85.58, "active": false, "children": ["Chengdu", "Shanghai", "Xian"]}', 'id: 117
tag: internal
score: 33.74
active: true'),
  ('王五-Wuhan-0118', -5075810223, 7442235167826720640, -35939.424238, 1, '2021-04-19', '2018-05-08 05:47:04', 'cGF5bG9hZC0wMTE4LXZpcA==', '{"id": 118, "tag": "partner", "score": 78.28, "active": false, "children": []}', 'id: 118
tag: internal
score: 86.06
active: false'),
  ('赵六-Guangzhou-0119', 7744327684, 7767403725903213868, -19131.943326, 0, '2023-04-23', '2021-01-04 18:16:58', 'cGF5bG9hZC0wMTE5LW5vcm1hbA==', '{"id": 119, "tag": "normal", "score": 26.33, "active": true, "children": []}', 'id: 119
tag: normal
score: 45.66
active: false'),
  ('吴十-Xian-0120', -9217379167, 3042841455678725343, -41527.733914, 0, '2025-10-27', '2025-07-05 16:22:02', 'cGF5bG9hZC0wMTIwLWludGVybmFs', '{"id": 120, "tag": "trial", "score": 88.37, "active": false, "children": ["Wuhan", "Guangzhou", "Xian"]}', 'id: 120
tag: partner
score: 78.33
active: false');
