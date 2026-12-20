# k-identity-sessionid

K0485 · 会话标识管理 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

会话标识轮换管理：防会话固定攻击（新旧 ID 必须不同且高熵 >=16 字节）、代数递增及过期校验。

## 架构与安装

根门面 [`identity_sessionid.k`](identity_sessionid.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_sessionid;`：

```sh
k add kense-labs/k-identity-sessionid --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_sessionid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：有效与短会话 ID、复用旧 ID 拒绝、代数边界及过期时刻组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
