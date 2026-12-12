# k-codec-cbor

K 语言的二进制对象库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按偏移解码无符号 32 位整数、短负数、字符串、字节、空值、布尔及容器头。kind 0 至 6 对应整数、文本、字节、数组、映射、空值和布尔。容器由调用方继续遍历，未验证 UTF-8。

## 使用

```k
import codec_cbor from "kense-labs/k-codec-cbor@main";
```

[实际接口](codec_cbor.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为双字节整数固定标记的 64 种高低字节组合及截断。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
