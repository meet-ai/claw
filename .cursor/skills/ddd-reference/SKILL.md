---
name: ddd-reference
description: >-
  DDD 概念参考百科：聚合、限界上下文、端口适配器、事件总线、领域元素、
  设计模式等 DDD 核心概念查阅。当用户查询 DDD 概念定义、聚合设计规则、
  限界上下文边界、端口适配器模式、事件驱动、配置管理、
  接口设计等概念时使用。
  触发词：聚合、限界上下文、端口适配器、六边形、事件总线、领域事件、
  领域服务、值对象、实体、仓储、DDD概念、设计模式、命令模式、
  洋葱架构、CQRS、事件溯源。
---

# DDD 概念参考

按主题索引，按需查阅详细参考文件。

## 概念索引

| 主题 | 参考文件 | 核心内容 |
|------|---------|---------|
| **聚合设计** | [aggregate.md](aggregate.md) | 聚合根、事务边界、一致性规则 |
| **限界上下文** | [bounded-context.md](bounded-context.md) | 上下文边界、用例数量指南、合理性评估 |
| **端口适配器** | [port-adapter.md](port-adapter.md) | 六边形架构、输入/输出端口、适配器实现 |
| **事件总线** | [eventbus.md](eventbus.md) | 领域事件、事件驱动、Sink vs EventBus |
| **领域元素** | [elements.md](elements.md) | 实体、值对象、领域服务、仓储 |
| **设计模式** | [design-pattern.md](design-pattern.md) | 命令模式、策略模式、规约模式 |
| **分层决策** | [layer-decision.md](layer-decision.md) | Domain vs Infra 判断、快速决策表 |
| **接口设计** | [interface.md](interface.md) | 接口类型、接口设计原则 |
| **洋葱 vs 六边形** | [onion-vs-hex.md](onion-vs-hex.md) | 架构风格对比与选择 |
| **配置管理** | [config.md](config.md) | DDD 中的配置设计 |
| **应用服务与聚合** | [app-aggre-service.md](app-aggre-service.md) | 应用服务如何协调聚合 |
| **调用流程** | [callflow.md](callflow.md) | 各层调用关系 |
| **过度设计** | [overdesign.md](overdesign.md) | 识别和避免过度设计 |
| **跨上下文** | [cross-context.md](cross-context.md) | 跨上下文通信与数据传递 |
| **目录结构** | [code-dir.md](code-dir.md) | DDD 标准目录结构 |
| **文档结构** | [docs-dir.md](docs-dir.md) | DDD 文档组织 |
| **DDD 入门** | [howto.md](howto.md) | DDD 实践指南 |

---

## 快速查阅

### 实体 vs 值对象

| 维度 | 实体 | 值对象 |
|------|------|--------|
| 标识 | 有唯一ID | 无ID，按属性相等 |
| 可变性 | 可变（有生命周期） | 不可变 |
| 创建 | `new Order(id)` | `Money(100, "CNY")` |
| 比较 | 按ID比较 | 按所有属性比较 |

### 聚合边界三原则
1. **事务一致性** — 聚合内的状态变化必须在一个事务内完成
2. **最小边界** — 聚合尽可能小，只包含必须一起变化的实体
3. **通过ID引用** — 聚合之间通过ID引用，不直接持有对方

### 端口适配器

```
外部 → [输入适配器] → [输入端口] → 应用核心 → [输出端口] → [输出适配器] → 外部
       (HTTP Handler)  (UseCase接口)             (Repository接口)  (DB实现)
```

### 领域事件命名
- 过去式：`OrderPlaced`、`PaymentCompleted`、`StockReserved`
- 携带：事件ID、聚合ID、发生时间、相关数据
