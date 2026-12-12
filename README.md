# k-event-reactor

K1081 · 跨平台就绪循环 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

64 个借用套接字的单线程就绪循环。单调令牌、同代合并、取消过滤、轮转取出及毫秒超时。实测双连接同时到达、撤销重注册及两千轮通知回收。由调用方关闭套接字，不支持跨线程共享。

## 使用与验证

在消费项目运行 `k add kense-labs/k-event-reactor` 和 `k lock`，然后在源码中使用 `import event_reactor;`。

[实现](event_reactor.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四个注册项所有通知子集与撤销子集共 256 种，逐个重新注册已取消槽位，核对交付集合、无重复、旧事件不送达新注册者。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
