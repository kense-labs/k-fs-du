# k-fs-du

K0111 · 目录空间统计 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

显式栈遍历可信静态目录，统计普通文件逻辑字节、文件、目录含根、符号链接及其他项，不跟随链接。深度或字节预算不足不提交结果。按路径计数，不按硬链接去重。路径最多 4095 字节，标准库换行分隔列表不支持文件名含换行。不计分配块或并发变化。

## 使用与验证

在消费项目运行 `k add kense-labs/k-fs-du` 和 `k lock`，然后在源码中使用 `import fs_du;`。

[实现](fs_du.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

根目录和子目录分别放 0–4 字节文件及一个目录链接，枚举预算 0–8，核对精确求和、项数和失败目标保留。端到端另测循环链接、汉字、深度限制、非 root 权限和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
