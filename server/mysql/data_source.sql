-- 提供管理后台所需的基本表
CREATE DATABASE IF NOT EXISTS `flutter_admin`
/*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */
;

use flutter_admin;

create table IF NOT EXISTS data_sources(
    data_source_id bigint unsigned AUTO_INCREMENT not null comment 'data_source id',
    data_source_name varchar(200) not null comment 'data_source name',
    data_source_host varchar(200) not null default '' comment 'data_source host',
    data_source_port int not null default 3306 comment 'data_source port',
    data_source_user varchar(200) not null default '' comment 'data_source host',
    data_source_pwd varchar(500) not null default '' comment 'data_source password',
    data_source_db varchar(200) not null default '' comment 'data_source database',
    charset varchar(100) not null default '' comment 'charset',
    max_pool_size int not null default 0 comment 'max_pool_size',
    connection_reset boolean not null default False comment 'connection_reset',
    connection_time_out_seconds int not null default 15 comment 'connection_time_out_seconds',
    command_timeout_seconds int not null default 30 comment 'command_timeout_seconds',
    options varchar(1000) not null default '' comment 'dsn options',
    primary key (data_source_id),
    unique (data_source_name)
) ENGINE = InnoDB AUTO_INCREMENT = 1 DEFAULT CHARSET = utf8mb4 comment = '';

create table IF NOT EXISTS data_source_views(
    view_id bigint unsigned AUTO_INCREMENT not null comment 'view id',
    view_name varchar(200) not null comment 'view name',
    data_source_id bigint unsigned not null comment 'data_source_id',
    role_id bigint unsigned not null comment 'role_id',
    defines MEDIUMBLOB null comment 'table defines', -- 使用 protobuf 格式，定义一个表的结构
    primary key (view_id),
    FOREIGN KEY (data_source_id) REFERENCES data_sources(data_source_id)
) ENGINE = InnoDB AUTO_INCREMENT = 1 DEFAULT CHARSET = utf8mb4 comment = '';
