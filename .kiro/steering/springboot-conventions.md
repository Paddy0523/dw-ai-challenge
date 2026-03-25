---
inclusion: auto
---

# Spring Boot 项目开发规范

## 项目结构

遵循标准分层架构：

```
src/main/java/com/example/项目名/
├── controller/       # REST 接口层，只做参数校验和调用 service
├── service/          # 业务逻辑层
│   └── impl/         # service 实现类
├── mapper/           # MyBatis/JPA 数据访问层
├── model/
│   ├── entity/       # 数据库实体类
│   ├── dto/          # 数据传输对象（接口入参/出参）
│   └── vo/           # 视图对象（返回给前端）
├── config/           # 配置类
├── common/           # 通用工具、常量、枚举
│   ├── exception/    # 自定义异常
│   └── result/       # 统一返回结果
└── interceptor/      # 拦截器、过滤器
```

## 编码规范

### Controller 层
- 使用 `@RestController` + `@RequestMapping` 注解
- 方法返回统一结果类 `Result<T>`
- 入参使用 DTO，加 `@Valid` 校验
- 不写业务逻辑，只调用 Service

### Service 层
- 接口定义在 `service/`，实现在 `service/impl/`
- 事务注解 `@Transactional` 加在 Service 实现类方法上
- 复杂业务拆分成多个私有方法

### 数据访问层
- MyBatis 用 `@Mapper` 注解，XML 放 `resources/mapper/`
- JPA 继承 `JpaRepository`
- 禁止在 Controller 直接调用 Mapper/Repository

### 命名规范
- 类名：大驼峰 `UserController`, `OrderServiceImpl`
- 方法名：小驼峰 `getUserById`, `createOrder`
- 常量：全大写下划线 `MAX_RETRY_COUNT`
- URL 路径：小写短横线 `/api/user-orders`
- 数据库表/字段：小写下划线 `user_order`, `create_time`

## 统一返回格式

```java
public class Result<T> {
    private int code;       // 业务状态码
    private String message; // 提示信息
    private T data;         // 数据
}
```

- 成功：`Result.success(data)`
- 失败：`Result.error(code, message)`

## 异常处理

- 使用 `@RestControllerAdvice` 全局异常处理
- 自定义业务异常 `BusinessException`
- 不要在 Controller 里 try-catch，让全局处理器统一处理

## 配置管理

- 敏感信息不要硬编码，用 `application.yml` + 环境变量
- 多环境配置：`application-dev.yml`, `application-prod.yml`
- 自定义配置用 `@ConfigurationProperties` 绑定

## 日志规范

- 使用 `@Slf4j`（Lombok）或 `LoggerFactory.getLogger()`
- 日志级别：ERROR（异常）> WARN（预期外）> INFO（关键流程）> DEBUG（调试）
- 日志包含上下文：`log.info("创建订单成功, userId={}, orderId={}", userId, orderId)`
- 禁止用 `System.out.println`
