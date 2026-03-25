---
inclusion: fileMatch
fileMatchPattern: "**/controller/**,**/interceptor/**,**/config/Security*,**/filter/**"
---

# 安全与接口规范

## 接口安全

- 所有接口必须做权限校验（Token/Session）
- 敏感操作加频率限制（登录、发短信、支付）
- 入参必须校验，使用 `@Valid` + `@NotNull`, `@Size`, `@Pattern` 等
- 返回数据脱敏：手机号、身份证、邮箱部分隐藏
- 禁止在 URL 中传递敏感参数，用 POST body 或 Header

## RESTful 接口设计

- GET 查询、POST 创建、PUT 全量更新、PATCH 部分更新、DELETE 删除
- URL 用名词复数：`/api/users`, `/api/orders`
- 嵌套资源：`/api/users/{userId}/orders`
- 分页参数：`page`（从1开始）, `size`（默认10，最大100）
- 排序参数：`sort=createTime,desc`

## 参数校验

```java
// DTO 校验示例
public class CreateUserDTO {
    @NotBlank(message = "用户名不能为空")
    @Size(min = 2, max = 20, message = "用户名长度2-20")
    private String username;

    @NotBlank(message = "密码不能为空")
    @Pattern(regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).{8,}$", message = "密码需包含大小写字母和数字，至少8位")
    private String password;

    @Email(message = "邮箱格式不正确")
    private String email;
}
```

## 防重复提交

- 关键写操作加幂等性控制（Token 机制或数据库唯一约束）
- 前端按钮防抖 + 后端幂等双重保障
