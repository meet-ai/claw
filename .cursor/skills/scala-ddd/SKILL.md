---
name: scala-ddd
description: >-
  Scala + DDD 开发指南：Scala 项目的 DDD 目录结构、trait 分层、
  限界上下文隔离、包设计。当用户在 Scala 项目中实践 DDD、
  设计目录结构、使用 trait 做依赖倒置、处理跨上下文通信时使用。
  触发词：Scala DDD、Scala 目录结构、trait 分层、Scala 限界上下文、
  Scala 包结构、Scala 领域建模。
---

# Scala + DDD 开发指南

## Scala DDD 目录结构

按限界上下文分模块，每个模块内部分三层：

```
src/main/scala/
├── order/                        # 订单上下文
│   ├── application/              # 应用层
│   │   └── OrderAppService.scala
│   ├── domain/                   # 领域层
│   │   ├── Order.scala           # 聚合根
│   │   ├── OrderItem.scala       # 实体
│   │   ├── vo.scala              # 值对象合并文件
│   │   ├── OrderService.scala    # 领域服务
│   │   └── needs.scala           # 对外部依赖的 trait
│   ├── infrastructure/           # 基础设施层
│   │   └── OrderRepository.scala # 仓储实现
│   └── provides.scala            # 对外提供的接口
├── payment/                      # 支付上下文
│   └── ...
├── shared/                       # 共享类型（Money、UserId）
│   └── vo.scala
└── app/                          # 启动与组装
    └── Main.scala
```

### 关键约定
- `provides.scala` — 模块对外提供的接口
- `needs.scala` — 模块对外部的依赖接口（trait）
- `vo.scala` — 值对象合并到一个文件
- 单个实现不用接口，不使用 `XXXImpl` 后缀

详细指引见 [dir-scala.md](dir-scala.md)

---

## Trait 分层（依赖倒置）

**核心**: 领域层用 trait 定义"做什么"，基础设施层实现"怎么做"

### 何时分离

当业务逻辑和技术实现混在一起，难以一眼看出"在做什么"时：
- 修改技术选型需翻遍业务代码
- 单测被大量技术细节干扰

### 实现步骤
1. 领域层定义 trait（只表达业务语义）
2. 基础设施层实现 trait（封装技术细节）
3. 通过 DI 在启动时注入

```scala
// domain/needs.scala - 领域层
trait EventStreamWriter:
  def write(event: DomainEvent): Future[Unit]
  def close(): Future[Unit]

// infrastructure/SseEventStreamWriter.scala - 基础设施层
class SseEventStreamWriter extends EventStreamWriter:
  def write(event: DomainEvent): Future[Unit] = // SSE 技术实现
  def close(): Future[Unit] = // 关闭 SSE 连接
```

详细指引见 [trait-layer.md](trait-layer.md)

---

## 上下文隔离原则

1. **一个上下文一个模块** — `order/`、`risk/`、`payment/` 各自独立
2. **禁止跨上下文 domain 直接依赖** — `order.domain` 不能 `import risk.domain.*`
3. **跨上下文通信** — 仅通过 port（trait）+ infrastructure 的 client 实现
4. **共享** — 仅公共类型（Money、UserId）放 `shared/`，业务概念不共享

### 跨上下文协调方式

| 方式 | 适用 |
|------|------|
| 同步编排 | 简单流程，应用服务顺序调用各上下文 |
| 事件驱动 | 解耦，异步后续步骤 |
| 流程管理器 | 长流程、多步、需状态 |

详细指引见 [all-in-one.md](all-in-one.md)

---

## 其他参考

| 主题 | 参考文件 |
|------|---------|
| DDD 精简流程 | [all-in-one.md](all-in-one.md) |
| 自动化 DDD 流程 | [auto-coding.md](auto-coding.md) |
| Mock 驱动流程 | [mock-drive-flow.md](mock-drive-flow.md) |
| 库依赖参考 | [lib.md](lib.md) |
