# 有限域契约验证

- 实现提交 `ce765ee6d753143a6806e487c2098e242838d096`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为显式栈遍历可信静态目录，统计普通文件逻辑字节、文件、目录含根、符号链接及其他项，不跟随链接。深度或字节预算不足不提交结果。按路径计数，不按硬链接去重。路径最多 4095 字节，标准库换行分隔列表不支持文件名含换行。不计分配块或并发变化。
- [独立判据及枚举](model.k) 生成 225 个观察值，期望为真的有 125 个，为假的有 100 个。
- 输入边界为根目录和子目录分别放 0–4 字节文件及一个目录链接，枚举预算 0–8，核对精确求和、项数和失败目标保留。端到端另测循环链接、汉字、深度限制、非 root 权限和重放。
- 契约文件 SHA-256 为 `6bafb0e976a93a3e7e9cd9e8bba3e24c607471fb53571d90decf9793b8a2e855`。

## 结果

```text
states: 449 generated, 225 distinct, 0 left on queue, depth 2
actions (times enabled): Done=224 Evaluate=224
VERDICT: PASS
states: 451 generated, 226 distinct, 0 left on queue, depth 2
actions (times enabled): Done=225 Evaluate=225
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `n > budget - sum.bytes` 改为 `n >= budget - sum.bytes` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
