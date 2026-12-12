# 跨平台就绪循环接口草案

建议导入名为 `event_reactor`。以下为讨论用伪签名，未承诺 K ABI。

```text
wait_ready(input, options) -> Result
reactor_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 注册项和事件序列，首个夹具使用「为跨平台就绪循环构造最小有效注册项和事件序列，调用 wait_ready。对照组覆盖两个事件同时到达再撤销一个」 |
| 成功 | 返回就绪通知，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。旧句柄事件不得送达新注册者 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
