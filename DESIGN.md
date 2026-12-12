# 跨平台就绪循环设计

## 责任范围

在事件循环场景中处理注册项和事件序列，仅负责跨平台就绪循环，向调用方交付就绪通知。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/event.md)。

## 技术路径

- 建议采用独立设计。先核对 net,os 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-async-cancel](https://github.com/kense-labs/k-async-cancel)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `wait_ready` 时的约束为「旧句柄事件不得送达新注册者」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
