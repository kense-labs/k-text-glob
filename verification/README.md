# 有限域契约验证

- 实现提交 `75c86173c8669b168f45ac5d355c22dd0b206912`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为通配符模式匹配器，支持 *、?、[a-z] 与 [!...] 字符类及反斜杠转义，先校验模式语法再执行匹配。
- [独立判据及枚举](model.k) 生成 22 个观察值，期望为真的有 16 个，为假的有 6 个。
- 输入边界为枚举合法通配符模式与畸形未闭合字符类/悬空转义模式搭配多组样本，校验语法拒绝与精确匹配结果。
- 契约文件 SHA-256 为 `8a5bfdf54794fd9d1f906dd156537f0c58efd14421412750d06eb5aa599918b3`。

## 结果

```text
states: 43 generated, 22 distinct, 0 left on queue, depth 2
actions (times enabled): Done=21 Evaluate=21
VERDICT: PASS
states: 45 generated, 23 distinct, 0 left on queue, depth 2
actions (times enabled): Done=22 Evaluate=22
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    matched = false;
    if !text_glob_core::valid_pattern(pattern) {
        return 1;` 改为 `    matched = false;
    if pattern.len == 0 {
        return 1;` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
