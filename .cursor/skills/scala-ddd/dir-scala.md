---
alwaysApply: false
---
# 交易流程的 App / Domain / 限界上下文（Scala）以下以**交易系统**为例说明先上下文、后分层的包结构与隔离原则。## 业务流程与限界上下文

流程：`[用户下单] → [校验输入] → [获取/创建订单] → [风控与路由] → [执行：支付 或 挂单撮合] → [组装并返回结果]`

| 限界上下文 | 职责 | 领域概念 |
|------------|------|----------|
| **Order** | 订单生命周期、订单状态、订单聚合 | Order、OrderItem、OrderStatus |
| **Risk** | 风控检查、限额、路由决策 | RiskResult、RoutingDecision、LimitCheck |
| **Payment** | 支付、扣款、退款 | Payment、PaymentResult、Gateway |
| **Execution** | 挂单、撮合、成交 | Trade、OrderBook、MatchEngine |

可选：**Process** 上下文负责复杂长流程（如预占库存→支付→确认）的状态机与跨上下文协调。

## App 与 Domain 职责

- **校验输入**：App 或入口层（过滤器/中间件）；非领域逻辑。
- **获取/创建订单**：Order 上下文；Order 聚合根、OrderRepository 在 domain，持久化在 infrastructure。
- **风控与路由**：Risk 上下文；RiskService、RoutingDecision 在 domain，外部风控 API 通过 port 在 infrastructure。
- **执行分支**：**应用层编排**。根据路由结果调用 Payment 或 Execution；应用服务不实现业务规则，只调用各上下文的领域能力。
- **组装并返回结果**：应用层（OrderAppService 或 ProcessOrder 的返回封装）。

## 跨上下文协调

| 方式 | 适用 | 说明 |
|------|------|------|
| **同步编排** | 简单下单、即时支付 | 入口应用服务顺序调用各上下文（通过防腐层/port）；如 ProcessOrder 内调用 risk → payment 或 execution。 |
| **事件驱动** | 解耦、异步后续步骤 | 领域层发布事件（如 OrderCreated、PaymentCompleted），其他上下文订阅处理。 |
| **流程管理器** | 长流程、多步、需状态 | 独立 Process 上下文维护流程实例与状态，监听事件并驱动支付、库存、执行等。 |

## 上下文隔离原则

- **一个上下文一个模块**：`order/`、`risk/`、`payment/`、`execution/` 等各自独立目录（不加 context 后缀），内部才分 application / domain / infrastructure。
- **禁止跨上下文的 domain 直接依赖**：例如 order 的 domain 不能 `import risk.domain.*`；只能依赖本上下文的 model/service 和 **port（needs/）**。
- **跨上下文通信**：仅通过 **port 接口 + infrastructure 的 client 实现**。例如 order 的 application 依赖 `RiskClient`（接口在 order 的 needs 或 shared），实现在 `order/infrastructure/client/RiskClient.scala` 里调用 risk 的 API 或本地接口（实现类与 port 同名、不同包即可，不加 Impl 后缀）。
- **共享**：仅公共类型（如 Money、UserId）放在 `shared/`；业务概念不共享，通过 DTO/事件在边界转换。

## 包结构：按限界上下文分模块（以交易为例）

**先上下文、后分层**。每个上下文一个顶层目录，内部含 application / domain / infrastructure。

```
core/src/
├── api/                              # HTTP/入口（可委托到 order）
├── order/                            # 订单上下文（入口编排在此）
│   ├── application/
│   │   ├── OrderAppService.scala    # 入口：校验、委托、组装响应
│   │   ├── ProcessOrder.scala        # 编排：订单→风控→路由→支付/执行
│   │   ├── Commands.scala
│   │   ├── Dtos.scala
│   │   └── needs/                   # 依赖其他上下文的 port（RiskClient、PaymentClient 等）
│   ├── domain/
│   │   ├── model/
│   │   │   ├── Order.scala
│   │   │   └── OrderItem.scala
│   │   ├── service/
│   │   │   └── OrderPricingService.scala
│   │   └── needs/                   # 本上下文对外的 port（如 OrderRepository）
│   └── infrastructure/
│       ├── persistence/             # Order 持久化
│       └── client/                  # 调用 risk、payment、execution 的客户端（防腐层）
├── risk/
│   ├── application/
│   ├── domain/
│   │   ├── model/                   # RiskResult, RoutingDecision
│   │   └── service/                 # RiskService, LimitChecker
│   └── infrastructure/              # 外部风控 API 等
├── payment/
│   ├── application/
│   ├── domain/                      # Payment, PaymentResult
│   └── infrastructure/              # 支付网关适配
├── execution/
│   ├── application/                 # PlaceOrder, MatchEngine
│   ├── domain/                      # Trade, OrderBook
│   └── infrastructure/
├── process/                         # 可选，复杂长流程
│   ├── application/
│   ├── domain/                      # OrderFulfillmentProcess, ProcessState
│   └── infrastructure/
└── shared/                          # 跨上下文共享（Money, UserId 等）
    ├── domain/
    └── infrastructure/
```- **入口**：`order.application.OrderAppService` 接收下单请求，校验后通过 `infrastructure/client/` 调用 risk、payment、execution。
- **防腐层**：`order/infrastructure/client/` 内是 RiskClient、PaymentClient、ExecutionClient 等，封装协议与 DTO 转换，应用层只依赖 port 接口。
- **与“先层后上下文”的对应**：若当前为 `application/order`、`domain/order` 等，属“先层后上下文”；要严格按限界上下文边界划分模块，采用上述 **order/** 等目录（不加 context 后缀）。## 易错点1. **风控/路由结果**应落在 Risk 上下文的领域类型（如 `RiskResult`、`RoutingDecision`），应用层只做“根据结果分支调用”，不在 app 里写“什么结果走支付/挂单”的业务规则（可放在 domain 的 RoutingDecision 或策略中）。
2. **订单状态**只在 Order 上下文中变更；Risk/Payment/Execution 通过入参接收“当前订单摘要”，不直接持有 Order 引用。
3. **防腐层**：跨上下文调用用 port（needs/） + infrastructure 实现，避免 application 或 domain 直接依赖其他上下文的实现类。
4. **流程管理器**：仅在存在“长时、多步、需持久化流程状态”时引入 Process 上下文；简单同步下单不必上流程管理器。
5. **隔离**：任一上下文的 domain 与 application 均不 import 其他上下文的包；只依赖本上下文的 needs（port）或 shared，由 infrastructure/client 在运行时对接其他上下文。
6. **命名**：文件夹不加 context 后缀；应用层编排类不加 UseCase 后缀；实现类不加 Impl 后缀（与 port 同名放不同包，或用 Default*、*Adapter）。用 order/、ProcessOrder、RiskClient、PaymentClient 等即可。
