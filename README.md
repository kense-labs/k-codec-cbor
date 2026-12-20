# k-codec-cbor

K0262 · 二进制对象 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按偏移解码无符号 32 位整数、短负数、字符串、字节、空值、布尔及容器头。kind 0 至 6 对应整数、文本、字节、数组、映射、空值和布尔。容器由调用方继续遍历，未验证 UTF-8。

## 架构与安装

公开接口与实现位于 [`codec_cbor.k`](codec_cbor.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_cbor;`：

```sh
k add kense-labs/k-codec-cbor --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_cbor.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：双字节整数固定标记的 64 种高低字节组合及截断。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
