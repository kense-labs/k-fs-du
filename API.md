# 目录空间统计接口草案

建议导入名为 `fs_du`。以下为讨论用伪签名，未承诺 K ABI。

```text
disk_usage(root, max_depth, budget, out) -> i64
disk_usage_shallow(root, budget, out) -> i64
disk_usage_unlimited(root, max_depth, out) -> i64
usage_total_entries(u) -> i64
usage_add(dst, src)
format_bytes(bytes, out)
du_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 根路径与文件项，首个夹具使用「为目录空间统计构造最小有效根路径与文件项，调用 disk_usage。对照组覆盖临时目录、空文件与链接」 |
| 成功 | 返回文件操作结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。权限不足不遗留半写入文件 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
