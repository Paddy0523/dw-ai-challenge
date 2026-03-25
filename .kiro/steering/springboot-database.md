---
inclusion: fileMatch
fileMatchPattern: "**/mapper/**,**/entity/**,**/repository/**,**/*Mapper*,**/*Repository*,**/resources/mapper/**"
---

# 数据库开发规范

## 实体类规范

- 使用 `@Data`（Lombok）简化 getter/setter
- 主键用 `Long` 类型，字段名 `id`
- 必须包含 `createTime`, `updateTime` 字段，类型 `LocalDateTime`
- 逻辑删除字段 `deleted`，类型 `Integer`，默认 0
- 禁止使用 `java.util.Date`，统一用 `java.time` 包

## SQL 规范

- 禁止 `SELECT *`，明确列出需要的字段
- 分页查询必须有 `ORDER BY`
- 大表查询必须走索引，避免全表扫描
- `WHERE` 条件中禁止对字段做函数运算（会导致索引失效）
- `IN` 子句元素不超过 500 个，超过用临时表或分批查询
- 批量插入用 `INSERT INTO ... VALUES (),(),()` 而非循环单条插入

## MyBatis 规范

- XML 文件放 `resources/mapper/` 目录
- `resultMap` 优先于 `resultType`
- 动态 SQL 用 `<if>`, `<choose>`, `<foreach>` 标签
- `#{}` 防注入，禁止用 `${}` 拼接用户输入
- 复杂查询写 XML，简单 CRUD 可用注解

## 事务规范

- 只读操作加 `@Transactional(readOnly = true)`
- 写操作指定回滚异常 `@Transactional(rollbackFor = Exception.class)`
- 事务方法不要太长，避免长事务锁表
- 避免在事务中调用外部接口（HTTP、MQ）
