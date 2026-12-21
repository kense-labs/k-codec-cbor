# 二进制对象接口草案

建议导入名为 `codec_cbor`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_item(s: const u8[:], at: i64, out: Value&) -> bool
write_head(major: i64, x: i64, out: u8[>..]&) -> bool
write_uint(x: i64, out: u8[>..]&) -> bool
write_int(x: i64, out: u8[>..]&) -> bool
write_null(out: u8[>..]&) -> bool
write_bool(v: bool, out: u8[>..]&) -> bool
write_bytes(s: const u8[:], out: u8[>..]&) -> bool
write_text(s: const u8[:], out: u8[>..]&) -> bool
write_array_header(len: i64, out: u8[>..]&) -> bool
write_map_header(len: i64, out: u8[>..]&) -> bool
cbor_diagnostic(at: i64) -> u8[>..]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为二进制对象构造最小有效模式与二进制片段，调用 read_item。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
