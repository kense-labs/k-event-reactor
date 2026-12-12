# 有限域契约验证

- 实现提交 `06197f147ae2db8d897baddd8c12382b2004597d`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为64 个借用套接字的单线程就绪循环。单调令牌、同代合并、取消过滤、轮转取出及毫秒超时。实测双连接同时到达、撤销重注册及两千轮通知回收。由调用方关闭套接字，不支持跨线程共享。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 175 个，为假的有 81 个。
- 输入边界为四个注册项所有通知子集与撤销子集共 256 种，逐个重新注册已取消槽位，核对交付集合、无重复、旧事件不送达新注册者。
- 契约文件 SHA-256 为 `c691c33e967fab62b01857d7b84d1b99e62a872cdf89bc2d358b284cf15e4887`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `queued == r.tokens[i]` 改为 `queued != r.tokens[i]` 后，第 16 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
