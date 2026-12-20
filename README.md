# k-fs-du

K0111 · 目录空间统计 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

显式栈遍历可信静态目录，统计普通文件逻辑字节、文件、目录含根、符号链接及其他项，不跟随链接。深度或字节预算不足不提交结果。按路径计数，不按硬链接去重。路径最多 4095 字节，标准库换行分隔列表不支持文件名含换行。不计分配块或并发变化。

## 架构与安装

公开接口与实现位于 [`fs_du.k`](fs_du.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_du;`：

```sh
k add kense-labs/k-fs-du --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_du.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：根目录和子目录分别放 0–4 字节文件及一个目录链接，枚举预算 0–8，核对精确求和、项数和失败目标保留。端到端另测循环链接、汉字、深度限制、非 root 权限和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
