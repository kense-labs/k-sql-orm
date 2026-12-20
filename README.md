# k-sql-orm

K0619 · 实体持久化 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

乐观并发控制(OCC) ORM 实体存储，区分新增(version=0)与更新(version 精确匹配)，版本冲突拒绝覆盖。

## 架构与安装

根门面 [`sql_orm.k`](sql_orm.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import sql_orm;`：

```sh
k add kense-labs/k-sql-orm --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](sql_orm.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：实体主键 0..2、已有版本 0..2 与提交版本 0..3 共 36 组持久化状态。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
