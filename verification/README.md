# 有限域契约验证

- 实现提交 `7b1289b8331eddc75d4078a5056a2975bf89b735`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按偏移解码无符号 32 位整数、短负数、字符串、字节、空值、布尔及容器头。kind 0 至 6 对应整数、文本、字节、数组、映射、空值和布尔。容器由调用方继续遍历，未验证 UTF-8。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 64 个，为假的有 128 个。
- 输入边界为双字节整数固定标记的 64 种高低字节组合及截断。
- 契约文件 SHA-256 为 `e729309578a85edd109bf44bdf20c6a7b6576dcbc7b4dfa8a658812c801eacc7`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    for j in width { n = n * 256 + s[p] as i64; p += 1; }` 改为 `    for j in width { n = n * 255 + s[p] as i64; p += 1; }` 后，第 128 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
