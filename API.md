# 通配符匹配接口草案

建议导入名为 `text_glob`。以下为讨论用伪签名，未承诺 K ABI。

```text
match_glob(pattern: const u8[:], text: const u8[:], matched: bool&) -> i64
match_glob_with(spec: GlobSpec, pattern: const u8[:], text: const u8[:], matched: bool&) -> i64
is_valid_glob(pattern: const u8[:]) -> bool
is_match(pattern: const u8[:], text: const u8[:]) -> bool
escape_glob(literal: const u8[:], out: u8[>..]&) -> i64
has_meta(pattern: const u8[:]) -> bool
glob_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文本与字符偏移，首个夹具使用「为通配符匹配构造最小有效文本与字符偏移，调用 match_glob。对照组覆盖ASCII、汉字、组合音标与空串」 |
| 成功 | 返回文本结果与位置映射，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。无效序列返回首个错误的字节位置 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
