# k-sql-postgres

K 语言的关系数据库驱动库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

PostgreSQL v3 StartupMessage 与 AuthenticationOk、ReadyForQuery 握手。只支持可信本地模拟对端，无密码认证、TLS 或 SQL 执行。

## 使用

```k
import sql_postgres from "kense-labs/k-sql-postgres@main";
```

[实际接口](sql_postgres.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为认证类型、事务状态和包截断组合。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
