---
alwaysApply: false
---
# DDD 简化目录结构指导文档

## 一、核心设计原则

### 1.1 简化目标

- **平衡清晰度与复杂度**：保持架构清晰的同时减少不必要的分层
- **按需演进**：从简单开始，随业务增长逐步结构化
- **反映业务**：目录结构应体现业务领域而非技术概念
- **团队友好**：结构与团队规模和组织方式匹配

### 1.2 关键取舍

- **保留**：领域层独立性、聚合边界、依赖方向
- **可简化**：过度分层、模式滥用、目录深度
- **灵活调整**：根据项目阶段和团队经验调整严格程度

### 1.3 设计理念

采用 **模块化限界上下文** 的组织方式，每个限界上下文作为一个独立模块，内部包含完整的三层架构（Application、Domain、Infrastructure）。

**核心优势**:
- ✅ 模块边界清晰，每个上下文是独立的业务单元
- ✅ 模块内部包含完整的三层架构，便于理解和维护
- ✅ 支持模块独立开发和测试
- ✅ 符合 DDD 限界上下文的设计理念

### 1.4 基础设施层组织原则

**核心思想**：基础设施层不仅包含基础技术实现，还包含**业务实现**的组织方式。

**组织原则**：
1. **按"适配方向"或"技术领域"组织**：`executors/`, `llm/`, `tools/`, `memory/` 都是围绕明确的业务能力领域组织的
2. **明确体现"实现接口"的关系**：每个子目录的核心任务，就是提供领域层对应接口的具体实现
3. **区分"核心业务实现"与"支撑性组件"**：
   - **核心业务实现**：`executors/`, `llm/`, `tools/`, `memory/` 是直接实现核心领域接口的部分
   - **支撑性组件**：`messaging/`, `monitoring/`, `config/` 是提供跨领域技术支撑的横切关注点
4. **为复杂实现提供内部子结构**：例如，`graph_executor/` 下有自己的 `nodes/` 和 `converters/`，因为Graph执行本身就是一个复杂的技术子领域

---

## 二、上下文（Bounded Context）划分策略

### 2.1 单体服务上下文数量建议

- **小型系统**（1-2个团队）：2-3个上下文
- **中型系统**（2-3个团队）：3-5个上下文（推荐）
- **大型系统**（3+个团队）：5-8个上下文（考虑微服务准备）

### 2.2 划分信号

✅ **应该拆分**：
- 术语冲突（同一概念在不同上下文有不同含义）
- 团队边界（不同团队负责不同业务域）
- 独立演化需求（不同上下文有不同的变更频率）
- 技术栈差异（需要不同的技术实现）

❌ **不应拆分**：
- 仅为"理论正确"（没有实际业务需求）
- 每个实体一个上下文（过度拆分）
- 团队内部模块（可以合并到同一上下文）

### 2.3 常见划分模式

**电商系统推荐划分**（4-5个上下文）：
- **用户上下文**：认证、权限、资料
- **商品上下文**：目录、库存、分类
- **订单上下文**：下单、流程、状态
- **支付上下文**：支付、退款、对账
- **通知上下文**：消息、推送、模板

---

## 三、标准目录结构模板

```
project/
├── cmd/                                    # 应用入口点
│   └── main/
│       ├── [app-name]/                    # 主程序入口
│       │   └── main.go
│       ├── command/                       # CLI 命令（按上下文分组）
│       │   ├── [context1]/                # 上下文1的命令
│       │   │   └── [command].go
│       │   ├── [context2]/                # 上下文2的命令
│       │   │   └── [command].go
│       │   └── command.go                # 根命令
│       └── container/
│           └── container.go               # DI 容器初始化
│
├── internal/                              # 私有代码
│   ├── modules/                           # 业务模块（限界上下文）
│   │   │
│   │   ├── [context1]/                    # 上下文1模块
│   │   │   ├── application/               # 应用层
│   │   │   │   ├── commands/              # 命令用例
│   │   │   │   │   └── [verb]_[object]_use_case.go
│   │   │   │   ├── queries/               # 查询用例
│   │   │   │   │   └── [verb]_[object]_use_case.go
│   │   │   │   ├── events/                # 事件处理用例
│   │   │   │   │   └── [event]_handler.go
│   │   │   │   └── services/              # 应用服务（编排用例）
│   │   │   │       └── [service]_service.go
│   │   │   ├── domain/                    # 领域层
│   │   │   │   ├── entities/              # 实体
│   │   │   │   │   └── [entity]_entity.go
│   │   │   │   ├── valueobjects/          # 值对象
│   │   │   │   │   └── [value_object]_vo.go
│   │   │   │   ├── repositories/           # 仓储接口
│   │   │   │   │   └── [entity]_repository.go
│   │   │   │   ├── services/               # 领域服务接口
│   │   │   │   │   └── [service]_service.go
│   │   │   │   └── events/                 # 领域事件
│   │   │   │       └── [event]_event.go
│   │   │   └── infrastructure/            # 基础设施层（技术实现全集）
│   │   │       ├── executors/              # 【核心】执行器实现
│   │   │       │   ├── graph_executor/     # 基于Graph引擎的执行器（实现 ITaskExecutor）
│   │   │       │   │   ├── graph_task_executor.go
│   │   │       │   │   ├── nodes/          # 各类Graph节点实现（搜索节点、计算节点等）
│   │   │       │   │   │   ├── search_node.go
│   │   │       │   │   │   └── compute_node.go
│   │   │       │   │   └── converters/     # Plan领域对象 <-> Graph技术模型的转换器
│   │   │       │   │       └── plan_to_graph_converter.go
│   │   │       │   └── simple_executor/    # 简单的顺序执行器实现
│   │   │       │       └── simple_task_executor.go
│   │   │       ├── llm/                    # 【核心】大模型集成
│   │   │       │   ├── openai/             # OpenAI适配器（实现 ILanguageModel）
│   │   │       │   │   ├── openai_client.go
│   │   │       │   │   └── models/         # OpenAI API的请求/响应DTO
│   │   │       │   │       ├── request.go
│   │   │       │   │       └── response.go
│   │   │       │   ├── anthropic/          # Claude适配器
│   │   │       │   │   └── anthropic_client.go
│   │   │       │   ├── local/              # 本地模型适配器
│   │   │       │   │   └── local_client.go
│   │   │       │   └── models/             # 各厂商API的通用模型定义
│   │   │       │       └── common.go
│   │   │       ├── tools/                  # 【核心】工具实现库
│   │   │       │   ├── web_search/         # 搜索工具（实现 ISearchTool）
│   │   │       │   │   └── web_search_tool.go
│   │   │       │   ├── calculator/        # 计算工具
│   │   │       │   │   └── calculator_tool.go
│   │   │       │   ├── code_executor/      # 代码执行工具
│   │   │       │   │   └── code_executor_tool.go
│   │   │       │   └── third_party/        # 第三方API工具封装
│   │   │       │       └── third_party_tool.go
│   │   │       ├── memory/                # 【核心】记忆与存储
│   │   │       │   ├── repositories/      # 传统数据库仓储实现（如 GormTaskRepository）
│   │   │       │   │   ├── gorm_repository.go
│   │   │       │   │   └── in_memory_repository.go
│   │   │       │   ├── vector_store/       # 向量存储实现（连接Milvus, Pinecone）
│   │   │       │   │   ├── milvus_store.go
│   │   │       │   │   └── pinecone_store.go
│   │   │       │   └── caches/             # 缓存实现（如Redis缓存任务结果）
│   │   │       │       └── redis_cache.go
│   │   │       ├── messaging/              # 消息与事件
│   │   │       │   ├── events/             # 领域事件发布实现（如发往Kafka）
│   │   │       │   │   ├── kafka_publisher.go
│   │   │       │   │   └── in_memory_bus.go
│   │   │       │   ├── commands/           # 命令消息处理
│   │   │       │   │   └── command_handler.go
│   │   │       │   └── brokers/            # 消息代理抽象与实现
│   │   │       │       └── message_broker.go
│   │   │       ├── workflow/               # 【专用组件】工作流引擎封装
│   │   │       │   └── airflow/            # 如果将复杂任务编排委托给Airflow
│   │   │       │       └── airflow_adapter.go
│   │   │       ├── monitoring/            # 【横切关注点】监控
│   │   │       │   ├── tracers/           # 执行链路追踪（如OpenTelemetry集成）
│   │   │       │   │   └── otel_tracer.go
│   │   │       │   └── loggers/            # 结构化日志
│   │   │       │       └── structured_logger.go
│   │   │       └── config/                 # 外部配置与集成
│   │   │           ├── clients/            # 外部服务客户端（数据库、Redis等连接池）
│   │   │           │   ├── db_client.go
│   │   │           │   └── redis_client.go
│   │   │           └── factories/          # 复杂对象的工厂（如Agent工厂）
│   │   │               └── agent_factory.go
│   │   │
│   │   ├── [context2]/                    # 上下文2模块
│   │   │   └── ...                        # 同样的三层结构
│   │   │
│   │   └── shared/                        # 共享模块（跨限界上下文）
│   │       ├── kernel/                    # 共享内核（公共领域模型）
│   │       │   ├── entities/
│   │       │   │   └── [shared_entity]_entity.go
│   │       │   └── valueobjects/
│   │       │       └── [shared_vo]_vo.go
│   │       └── infrastructure/           # 共享基础设施
│   │           ├── database/              # 数据库连接
│   │           │   ├── [db1]/
│   │           │   └── [db2]/
│   │           ├── external/              # 外部服务
│   │           │   ├── [service1]/
│   │           │   └── [service2]/
│   │           └── di/                    # 依赖注入
│   │               ├── container.go
│   │               └── providers/
│   │
│   ├── interfaces/                        # 接口层（可选）
│   │   ├── rest/                          # REST API
│   │   │   ├── handlers/
│   │   │   └── middleware/
│   │   ├── grpc/                          # gRPC
│   │   │   └── handlers/
│   │   └── wails/                         # Wails 桌面应用
│   │       └── handlers/
│   │
│   └── pkg/                               # 可公开的库（可选）
│       └── utils/                         # 工具库
│
├── configs/                               # 配置文件
│   ├── config.example.yaml
│   └── config.yaml
│
├── deployments/                           # 部署配置
│   └── docker-compose.yml
│
├── scripts/                               # 脚本
│   └── ...
│
├── tests/                                 # 集成测试、e2e测试
│   ├── unit/
│   ├── integration/
│   └── e2e/
│
├── docs/                                  # 文档
│   └── UC-<ID>-*.md
│
├── go.mod
├── go.sum
└── README.md
```

---

## 四、Go语言特定实现

### 4.1 三层架构方案（最推荐）

```
internal/
├── domain/              # 领域层（核心）
│   ├── order/          # 订单聚合包（package order）
│   │   ├── order.go    # 聚合根
│   │   ├── order_item.go
│   │   ├── value.go
│   │   └── repository.go
│   └── product/        # 产品聚合包
├── application/         # 应用层
│   ├── orderapp/       # 应用服务包（package orderapp）
│   │   ├── service.go
│   │   └── dto.go
│   └── productapp/
├── infrastructure/      # 基础设施
│   ├── persistence/
│   └── messaging/
└── interfaces/         # 接口层
    ├── http/
    └── grpc/
```

### 4.2 聚合内部组织

**聚合包推荐结构**：
```
order/                  // 订单聚合包（package order）
├── order.go           // 聚合根（核心业务逻辑）
├── order_item.go      // 子实体（OrderItem）
├── value.go           // 值对象（OrderStatus, Money等）
├── repository.go      // 仓储接口（OrderRepository）
├── service.go         // 领域服务（OrderService，如果需要）
├── event.go           // 领域事件定义（OrderCreated等）
├── order_test.go      // 测试文件（与源文件同目录）
└── repository_test.go // 仓储接口测试
```

**文件组织原则**：
- **小聚合**（<500行）：单文件或少数文件
  - 示例：`order.go`（包含聚合根、值对象、事件）
- **中聚合**（500-2000行）：按类型拆分文件
  - 示例：`order.go`, `value.go`, `repository.go`, `service.go`
- **大聚合**（>2000行）：考虑子目录，或重新评估聚合设计
  - 示例：可能需要拆分为多个子聚合

**文件拆分策略**：
1. **聚合根独立文件**：`order.go` 始终独立
2. **子实体独立文件**：如果子实体复杂（>200行），独立文件
3. **值对象合并文件**：相关值对象放在 `value.go` 中
4. **服务独立文件**：领域服务放在 `service.go` 中
5. **事件合并文件**：相关事件放在 `event.go` 中

### 4.3 Go包命名规范

**避免包名冲突**：
- `domain/order/` → `package order`
- `application/orderapp/` → `package orderapp`（加后缀区分）
- `interfaces/http/order/` → `package orderhttp`（加前缀区分）

**包命名原则**：
- 使用小写单数名词
- 简洁明了，反映职责
- 避免技术术语（如 `manager`, `util`, `helper`）

---

## 五、目录说明

### 1. cmd/ 目录

**职责**: 应用入口和 CLI 命令

**组织方式**:
- 按限界上下文分组 CLI 命令
- 每个上下文有独立的命令目录

**示例**:
- `cmd/main/command/attackchain/` - 攻击链分析命令
- `cmd/main/command/assetcollection/` - 资产收集命令

---

### 2. internal/modules/ 目录

**职责**: 业务模块（限界上下文）

**组织方式**:
- 每个限界上下文作为一个独立模块
- 每个模块内部包含完整的三层架构

**模块结构**:
```
[context]/
├── application/          # 应用层
│   ├── commands/         # 命令用例（改变状态）
│   ├── queries/          # 查询用例（读取状态）
│   ├── events/           # 事件处理用例
│   └── services/         # 应用服务（编排用例）
├── domain/               # 领域层
│   ├── entities/         # 实体
│   ├── valueobjects/     # 值对象
│   ├── repositories/     # 仓储接口
│   ├── services/         # 领域服务接口
│   └── events/           # 领域事件
└── infrastructure/       # 基础设施层（技术实现全集）
    ├── executors/        # 【核心】执行器实现（实现 ITaskExecutor）
    │   ├── graph_executor/
    │   └── simple_executor/
    ├── llm/              # 【核心】大模型集成（实现 ILanguageModel）
    │   ├── openai/
    │   ├── anthropic/
    │   └── local/
    ├── tools/            # 【核心】工具实现库（实现 ITool）
    │   ├── web_search/
    │   ├── calculator/
    │   └── code_executor/
    ├── memory/           # 【核心】记忆与存储
    │   ├── repositories/  # 数据库仓储实现
    │   ├── vector_store/   # 向量存储实现
    │   └── caches/         # 缓存实现
    ├── messaging/        # 消息与事件
    │   ├── events/        # 事件发布实现
    │   └── brokers/       # 消息代理
    ├── monitoring/       # 【横切关注点】监控
    │   ├── tracers/       # 链路追踪
    │   └── loggers/       # 日志
    └── config/            # 外部配置与集成
        ├── clients/       # 外部服务客户端
        └── factories/     # 对象工厂
```

---

### 3. internal/modules/shared/ 目录

**职责**: 共享模块（跨限界上下文）

**组成**:
- **kernel/**: 共享内核，包含共享的领域模型（实体、值对象）
- **infrastructure/**: 共享基础设施，包含数据库连接、外部服务、DI 容器

---

### 4. internal/interfaces/ 目录

**职责**: 接口层（可选）

**组织方式**:
- 按接口类型组织（REST、gRPC、Wails等）

---

## 文件命名规范

### 核心原则

- **简洁优先**：文件名应简洁明了，避免冗余后缀
- **类型明确**：文件名应清楚表达文件内容类型
- **一致性**：同一类型的文件使用统一的命名模式
- **Go惯例**：遵循Go语言社区的最佳实践

### 领域层文件命名

**聚合包内文件命名**（推荐）：
```go
// 领域层（聚合包内）
order.go          // 聚合根（如果聚合根和实体在同一文件）
order_item.go     // 特定实体（如果拆分）
value.go          // 值对象（可能包含多个值对象）
repository.go     // 仓储接口
service.go        // 领域服务接口+简单实现
event.go          // 领域事件定义
```

**示例**：
```
domain/order/
├── order.go           // Order聚合根
├── order_item.go      // OrderItem实体
├── value.go           // OrderStatus, Money等值对象
├── repository.go      // OrderRepository接口
├── service.go         // OrderService领域服务
└── event.go           // OrderCreated等事件
```

### 基础设施层文件命名

**核心原则**：按"适配方向"或"技术领域"组织，而非单纯按技术类型

#### 1. 核心业务实现（实现领域接口）

**执行器实现命名**：
```go
// 基础设施层 - 执行器实现
graph_task_executor.go      // Graph执行器（实现 ITaskExecutor）
simple_task_executor.go     // 简单执行器
```

**示例**：
```
infrastructure/executors/
├── graph_executor/
│   ├── graph_task_executor.go    // Graph执行器实现
│   ├── nodes/                    # Graph节点实现
│   │   ├── search_node.go
│   │   └── compute_node.go
│   └── converters/              # 领域对象转换器
│       └── plan_to_graph_converter.go
└── simple_executor/
    └── simple_task_executor.go
```

**LLM适配器命名**：
```go
// 基础设施层 - LLM适配器
openai_client.go          // OpenAI适配器（实现 ILanguageModel）
anthropic_client.go       // Claude适配器
local_client.go           // 本地模型适配器
```

**示例**：
```
infrastructure/llm/
├── openai/
│   ├── openai_client.go         // OpenAI客户端实现
│   └── models/                  # OpenAI API模型
│       ├── request.go
│       └── response.go
├── anthropic/
│   └── anthropic_client.go
└── local/
    └── local_client.go
```

**工具实现命名**：
```go
// 基础设施层 - 工具实现
web_search_tool.go        // 搜索工具（实现 ISearchTool）
calculator_tool.go         // 计算工具
code_executor_tool.go      // 代码执行工具
```

**示例**：
```
infrastructure/tools/
├── web_search/
│   └── web_search_tool.go
├── calculator/
│   └── calculator_tool.go
└── code_executor/
    └── code_executor_tool.go
```

#### 2. 存储实现

**仓储实现命名**：
```go
// 基础设施层 - 仓储实现
gorm_repository.go        // GORM仓储实现
in_memory_repository.go   // 内存仓储实现
```

**示例**：
```
infrastructure/memory/
├── repositories/
│   ├── gorm_repository.go        // GORM仓储实现
│   └── in_memory_repository.go   // 内存仓储实现
├── vector_store/
│   ├── milvus_store.go          // Milvus向量存储
│   └── pinecone_store.go        // Pinecone向量存储
└── caches/
    └── redis_cache.go            // Redis缓存实现
```

#### 3. 支撑性组件（横切关注点）

**消息和事件命名**：
```go
// 基础设施层 - 消息和事件
kafka_publisher.go        // Kafka事件发布器
in_memory_bus.go          // 内存事件总线
```

**监控和日志命名**：
```go
// 基础设施层 - 监控和日志
otel_tracer.go            // OpenTelemetry追踪器
structured_logger.go      // 结构化日志
```

**示例**：
```
infrastructure/messaging/
├── events/
│   ├── kafka_publisher.go
│   └── in_memory_bus.go
└── brokers/
    └── message_broker.go

infrastructure/monitoring/
├── tracers/
│   └── otel_tracer.go
└── loggers/
    └── structured_logger.go
```

### 应用层文件命名

**应用服务文件命名**：
```go
// 应用层
service.go              // 应用服务（主要编排逻辑）
handler.go              // HTTP 处理器
dto.go                  // 数据传输对象
command.go              // 命令对象
query.go                // 查询对象
```

**示例**：
```
application/orderapp/
├── service.go          // OrderApplicationService
├── dto.go              // OrderDTO, OrderItemDTO等
├── command.go          // PlaceOrderCommand, CancelOrderCommand
└── query.go            // GetOrderQuery, ListOrdersQuery

interfaces/http/order/
└── handler.go          // OrderHTTPHandler
```

### 特殊情况命名规则

#### 1. 单一类型文件

**如果文件只包含一个类型，文件名与类型名一致**：
```go
// 单一类型文件
money.go           // 只包含 Money 类型
address.go         // 只包含 Address 类型
user_id.go         // 只包含 UserID 类型
```

#### 2. 多类型文件

**如果文件包含多个相关类型，使用概括性名称**：
```go
// 多类型文件
value_objects.go   // 包含多个值对象（Money, Address, Phone等）
events.go          // 包含多个事件类型（OrderCreated, OrderCancelled等）
errors.go          // 包含多个错误定义（DomainError, ValidationError等）
types.go           // 包含多个相关类型定义
```

#### 3. 测试文件命名

**测试文件与源文件对应，使用 `_test.go` 后缀**：
```go
// 测试文件
order_test.go          // 对 order.go 的测试
repository_test.go     // 对 repository.go 的测试
service_test.go        // 对 service.go 的测试
```

**测试文件组织**：
- 与源文件同目录（推荐）
- 或放在 `test/` 子目录中（大型测试）

#### 4. 共享类型文件命名

**共享类型使用明确的包路径和文件名**：
```
shared/kernel/valueobjects/
├── money.go       // 共享的 Money 类型
├── address.go     // 共享的 Address 类型
└── id.go          // 共享的 ID 类型

shared/kernel/events/
└── base_event.go  // 基础事件类型
```

### 用例文件命名（可选）

**如果使用用例模式，遵循以下命名**：
```
[动词][业务对象]_use_case.go
```

**示例**：
- `place_order_use_case.go`
- `cancel_order_use_case.go`
- `get_order_details_use_case.go`

**注意**：对于中小型项目，用例可以直接放在应用服务中，无需单独文件。

### 文件命名决策树

```
文件包含什么？
├── 单一类型 → 文件名 = 类型名（如 money.go）
├── 多个相关类型 → 概括性名称（如 value_objects.go）
├── 接口定义 → 接口名（如 repository.go, service.go）
├── 实现 → 实现方式前缀（如 mysql_repository.go）
└── 测试 → 源文件名 + _test.go
```

### 命名示例对比

**❌ 不推荐**：
```
order_entity.go              // 冗余后缀
order_repository_interface.go // 过于冗长
order_service_implementation.go // 过于冗长
```

**✅ 推荐**：
```
order.go                     // 聚合根
repository.go                // 仓储接口（在order包内）
mysql_repository.go          // MySQL实现（在infrastructure包内）
service.go                   // 服务接口
```

---

## 包导入规范

### 导入顺序

1. 标准库
2. 第三方库
3. 项目内部包

### 导入示例

```go
package attackchain

import (
    // 标准库
    "context"
    "fmt"
    
    // 第三方库
    "github.com/samber/do"
    
    // 项目内部包
    "project/internal/modules/shared/kernel/entities"
    "project/internal/modules/assetcollection/domain/services"
)
```

---

## 六、依赖关系管理

### 6.1 依赖规则

✅ **允许的依赖方向**：
```
接口层 → 应用层 → 领域层 ← 基础设施层
```

❌ **禁止的依赖**：
- 领域层 → 应用层/接口层
- 领域层 → 具体基础设施实现
- 跨上下文直接导入实体

### 6.2 跨上下文通信

**正确方式1：接口隔离**
```go
// 在依赖方定义所需接口
type ProductService interface {
    GetProductInfo(ctx context.Context, id string) (ProductInfo, error)
}
```

**正确方式2：事件驱动**
```go
type ProductPriceChangedEvent struct {
    ProductID string
    NewPrice  decimal.Decimal
}
```

**正确方式3：共享内核**
```
shared/
├── kernel/
│   ├── valueobjects/    // 共享值对象
│   └── events/          // 基础事件类型
```

### 6.3 Go包导入规范

**❌ 错误：直接导入另一个上下文的实体**
```go
import "github.com/project/internal/domain/product"
```

**✅ 正确：通过接口或DTO**
```go
import (
    // 定义本地所需接口
    "github.com/project/internal/domain/order"
    // 或使用共享DTO
    "github.com/project/internal/shared/dto"
)
```

---

## 七、模块依赖关系

### 模块间依赖

- 模块通过共享内核（shared/kernel）共享领域模型
- 模块通过共享基础设施（shared/infrastructure）共享技术实现
- 模块之间通过接口依赖，不直接依赖实现

### 依赖方向

```
[context1] → shared/kernel
[context2] → shared/kernel
[context1] → shared/infrastructure
[context2] → shared/infrastructure
```

---

## 八、实施步骤与演进策略

### 8.1 四阶段演进

**阶段1：MVP启动期**
- 结构：扁平化
- 上下文：1个
- 重点：验证业务

**阶段2：快速增长期**
- 结构：三层架构
- 上下文：2-3个
- 重点：建立边界

**阶段3：成熟稳定期**
- 结构：模块化聚合
- 上下文：3-5个
- 重点：优化内聚

**阶段4：微服务准备期**
- 结构：独立模块包
- 上下文：5-8个
- 重点：解耦通信

### 8.2 渐进式重构

**步骤1：识别聚合边界**
- 通过事件风暴或业务分析会识别核心聚合

**步骤2：建立基础分层**
- 先建立 `domain/` 和 `infrastructure/` 基础分层

**步骤3：抽取应用服务**
- 当业务逻辑复杂时，抽取 `application` 层

**步骤4：模块化聚合**
- 当聚合复杂度增加时，按聚合组织目录

**步骤5：上下文拆分**
- 当上下文过大时，按业务能力拆分

### 8.3 检查清单

- [ ] 每个聚合是否有明确的聚合根？
- [ ] 聚合是否通过根实体访问？
- [ ] 聚合间是否通过ID而非对象引用？
- [ ] 领域层是否不依赖基础设施具体实现？
- [ ] 包命名是否清晰反映层次和职责？
- [ ] 导入语句是否能看出依赖方向？
- [ ] 测试是否与实现代码同目录或邻近？

---

## 九、使用示例

### 创建新聚合

**方式1：按聚合组织（推荐）**
```bash
# 创建订单聚合目录结构
mkdir -p internal/domain/order

# 创建聚合文件
touch internal/domain/order/order.go          # 聚合根
touch internal/domain/order/order_item.go     # 子实体（如果需要）
touch internal/domain/order/value.go          # 值对象
touch internal/domain/order/repository.go     # 仓储接口
touch internal/domain/order/service.go        # 领域服务（如果需要）
touch internal/domain/order/event.go          # 领域事件
touch internal/domain/order/order_test.go     # 测试文件
```

**方式2：按模块组织（大型项目）**
```bash
# 创建新模块目录结构
mkdir -p internal/modules/newcontext/{application,domain,infrastructure}

# 创建领域层文件
mkdir -p internal/modules/newcontext/domain/order
touch internal/modules/newcontext/domain/order/{order.go,value.go,repository.go}

# 创建应用层文件
mkdir -p internal/modules/newcontext/application/orderapp
touch internal/modules/newcontext/application/orderapp/{service.go,dto.go,command.go}

# 创建基础设施层文件
mkdir -p internal/modules/newcontext/infrastructure/persistence/mysql
touch internal/modules/newcontext/infrastructure/persistence/mysql/order_repository.go
```

### 创建应用服务

```bash
# 创建应用服务包
mkdir -p internal/application/orderapp

# 创建应用服务文件
touch internal/application/orderapp/service.go    # 应用服务
touch internal/application/orderapp/dto.go        # DTO定义
touch internal/application/orderapp/command.go    # 命令对象
touch internal/application/orderapp/query.go      # 查询对象
```

### 创建基础设施实现

#### 方式1：按技术领域组织（推荐，体现业务实现）

```bash
# 创建执行器实现
mkdir -p internal/infrastructure/executors/graph_executor
mkdir -p internal/infrastructure/executors/graph_executor/{nodes,converters}
touch internal/infrastructure/executors/graph_executor/graph_task_executor.go
touch internal/infrastructure/executors/graph_executor/nodes/search_node.go
touch internal/infrastructure/executors/graph_executor/converters/plan_to_graph_converter.go

# 创建LLM适配器
mkdir -p internal/infrastructure/llm/{openai,anthropic,local}
mkdir -p internal/infrastructure/llm/openai/models
touch internal/infrastructure/llm/openai/openai_client.go
touch internal/infrastructure/llm/openai/models/{request.go,response.go}
touch internal/infrastructure/llm/anthropic/anthropic_client.go

# 创建工具实现
mkdir -p internal/infrastructure/tools/{web_search,calculator,code_executor}
touch internal/infrastructure/tools/web_search/web_search_tool.go
touch internal/infrastructure/tools/calculator/calculator_tool.go

# 创建存储实现
mkdir -p internal/infrastructure/memory/{repositories,vector_store,caches}
touch internal/infrastructure/memory/repositories/gorm_repository.go
touch internal/infrastructure/memory/vector_store/milvus_store.go
touch internal/infrastructure/memory/caches/redis_cache.go

# 创建支撑性组件
mkdir -p internal/infrastructure/messaging/{events,brokers}
touch internal/infrastructure/messaging/events/kafka_publisher.go
mkdir -p internal/infrastructure/monitoring/{tracers,loggers}
touch internal/infrastructure/monitoring/tracers/otel_tracer.go
```

#### 方式2：按技术类型组织（简单项目）

```bash
# 创建MySQL仓储实现
mkdir -p internal/infrastructure/persistence/mysql
touch internal/infrastructure/persistence/mysql/order_repository.go

# 创建Redis缓存实现
mkdir -p internal/infrastructure/cache/redis
touch internal/infrastructure/cache/redis/cache.go

# 创建外部服务适配器
mkdir -p internal/infrastructure/external/payment
touch internal/infrastructure/external/payment/http_client.go
```

### 创建接口层

```bash
# 创建HTTP处理器
mkdir -p internal/interfaces/http
touch internal/interfaces/http/order_handler.go
touch internal/interfaces/http/product_handler.go

# 创建gRPC服务
mkdir -p internal/interfaces/grpc
touch internal/interfaces/grpc/server.go
```

### 创建共享类型

```bash
# 创建共享值对象
mkdir -p internal/shared/kernel/valueobjects
touch internal/shared/kernel/valueobjects/money.go
touch internal/shared/kernel/valueobjects/address.go
touch internal/shared/kernel/valueobjects/id.go
```

---

## 十、基础设施层详细组织指南

### 10.1 核心业务实现 vs 支撑性组件

#### 核心业务实现（直接实现领域接口）

**特点**：
- 直接实现领域层定义的接口（如 `ITaskExecutor`, `ILanguageModel`, `ITool`）
- 是系统的"四肢"，执行核心业务能力
- 按技术领域组织，而非技术类型

**组织方式**：
```
infrastructure/
├── executors/          # 实现 ITaskExecutor
│   └── graph_executor/
├── llm/                # 实现 ILanguageModel
│   └── openai/
├── tools/              # 实现 ITool
│   └── web_search/
└── memory/             # 实现 IRepository, IVectorStore
    ├── repositories/
    └── vector_store/
```

#### 支撑性组件（横切关注点）

**特点**：
- 提供跨领域的技术支撑
- 不直接实现领域接口，而是为系统提供能力
- 让系统更健壮、可观测

**组织方式**：
```
infrastructure/
├── messaging/          # 消息和事件（横切关注点）
├── monitoring/          # 监控和追踪（横切关注点）
└── config/             # 配置管理（横切关注点）
```

### 10.2 复杂实现的子结构

**原则**：当实现本身足够复杂时，提供内部子结构

**示例：Graph执行器**：
```
graph_executor/
├── graph_task_executor.go    # 主执行器
├── nodes/                    # Graph节点实现（复杂子领域）
│   ├── search_node.go
│   └── compute_node.go
└── converters/              # 领域对象转换器（复杂转换逻辑）
    └── plan_to_graph_converter.go
```

**判断标准**：
- 实现文件超过500行 → 考虑拆分
- 有明确的子领域（如nodes、converters）→ 创建子目录
- 有多个相关实现（如多个LLM适配器）→ 按厂商组织

### 10.3 接口实现关系明确化

**原则**：目录结构应明确体现"实现接口"的关系

**示例**：
```go
// 领域层定义接口
// domain/services/task_executor.go
package services

type ITaskExecutor interface {
    Execute(ctx context.Context, plan *Plan) error
}

// 基础设施层实现接口
// infrastructure/executors/graph_executor/graph_task_executor.go
package graph_executor

import "project/internal/domain/services"

type GraphTaskExecutor struct {
    // ...
}

// 实现 ITaskExecutor 接口
func (e *GraphTaskExecutor) Execute(ctx context.Context, plan *services.Plan) error {
    // Graph执行逻辑
}
```

**目录命名建议**：
- 如果只有一个实现：直接命名（如 `graph_executor.go`）
- 如果有多个实现：按实现方式组织（如 `graph_executor/`, `simple_executor/`）

---

## 十一、反模式与常见陷阱

### 11.1 结构设计陷阱

❌ **按数据库表设计目录**
✅ **按业务能力设计目录**

❌ **贫血模型**（只有getter/setter）
✅ **富模型**（包含业务行为）

❌ **上帝聚合**（一个聚合做所有事）
✅ **适度大小的聚合**（单一职责）

❌ **按技术分层分包**（`controllers/`, `models/`）
✅ **按业务上下文分包**（`order/`, `product/`）

❌ **基础设施层只有 `clients/` 和 `repositories/`**
✅ **按技术领域组织**（`executors/`, `llm/`, `tools/`, `memory/`）

### 11.2 Go特定陷阱

**❌ 循环导入**
```go
// package A import B, package B import A
```

**❌ 过度抽象**（过早接口）
```go
// 只有一个实现时不要定义接口
```

**❌ 包名冲突**
```go
// domain/order 和 application/order 包名相同
```

**❌ 暴露领域模型**
```go
// 领域实体直接作为API响应暴露
```

**❌ 基础设施层组织混乱**
```go
// 所有实现都放在 infrastructure/clients/ 下
// 无法看出实现的是哪个接口
```

**✅ 解决方案**：
1. 使用DTO转换层
2. 明确包命名规范
3. 使用依赖注入管理依赖
4. 定期检查导入图
5. **按技术领域组织基础设施层**：`executors/`, `llm/`, `tools/` 等，而非简单的 `clients/`

---

## 十二、基础设施层组织示例

### 12.1 Agent执行系统示例

**领域层接口定义**：
```go
// domain/services/task_executor.go
package services

type ITaskExecutor interface {
    Execute(ctx context.Context, plan *Plan) error
}

// domain/services/language_model.go
package services

type ILanguageModel interface {
    Generate(ctx context.Context, prompt *Prompt) (*Response, error)
}

// domain/services/tool.go
package services

type ITool interface {
    Execute(ctx context.Context, input *ToolInput) (*ToolResult, error)
}
```

**基础设施层实现组织**：
```
infrastructure/
├── executors/                    # 实现 ITaskExecutor
│   ├── graph_executor/           # Graph执行器实现
│   │   ├── graph_task_executor.go
│   │   ├── nodes/                # Graph节点实现（复杂子领域）
│   │   │   ├── search_node.go
│   │   │   └── compute_node.go
│   │   └── converters/          # 领域对象转换器
│   │       └── plan_to_graph_converter.go
│   └── simple_executor/         # 简单执行器实现
│       └── simple_task_executor.go
│
├── llm/                          # 实现 ILanguageModel
│   ├── openai/                   # OpenAI适配器
│   │   ├── openai_client.go
│   │   └── models/               # OpenAI API模型
│   │       ├── request.go
│   │       └── response.go
│   ├── anthropic/               # Claude适配器
│   │   └── anthropic_client.go
│   └── local/                    # 本地模型适配器
│       └── local_client.go
│
├── tools/                        # 实现 ITool
│   ├── web_search/               # 搜索工具
│   │   └── web_search_tool.go
│   ├── calculator/               # 计算工具
│   │   └── calculator_tool.go
│   └── code_executor/            # 代码执行工具
│       └── code_executor_tool.go
│
├── memory/                       # 存储实现
│   ├── repositories/             # 数据库仓储实现
│   │   ├── gorm_repository.go
│   │   └── in_memory_repository.go
│   ├── vector_store/             # 向量存储实现
│   │   ├── milvus_store.go
│   │   └── pinecone_store.go
│   └── caches/                   # 缓存实现
│       └── redis_cache.go
│
├── messaging/                    # 消息和事件（支撑性组件）
│   ├── events/
│   │   ├── kafka_publisher.go
│   │   └── in_memory_bus.go
│   └── brokers/
│       └── message_broker.go
│
├── monitoring/                   # 监控（支撑性组件）
│   ├── tracers/
│   │   └── otel_tracer.go
│   └── loggers/
│       └── structured_logger.go
│
└── config/                       # 配置管理（支撑性组件）
    ├── clients/
    │   ├── db_client.go
    │   └── redis_client.go
    └── factories/
        └── agent_factory.go
```

### 12.2 电商系统示例

**领域层接口定义**：
```go
// domain/services/payment_processor.go
package services

type IPaymentProcessor interface {
    ProcessPayment(ctx context.Context, order *Order) (*PaymentResult, error)
}

// domain/services/inventory_provider.go
package services

type IInventoryProvider interface {
    CheckAvailability(ctx context.Context, productID string, quantity int) (bool, error)
}
```

**基础设施层实现组织**：
```
infrastructure/
├── payment/                      # 实现 IPaymentProcessor
│   ├── stripe/                   # Stripe支付适配器
│   │   └── stripe_client.go
│   ├── alipay/                   # 支付宝适配器
│   │   └── alipay_client.go
│   └── models/                   # 支付API模型
│       └── payment_request.go
│
├── inventory/                    # 实现 IInventoryProvider
│   ├── http/                     # HTTP库存服务适配器
│   │   └── inventory_client.go
│   └── cache/                    # 库存缓存
│       └── inventory_cache.go
│
├── shipping/                     # 物流服务适配器
│   ├── fedex/
│   └── dhl/
│
└── notification/                 # 通知服务（支撑性组件）
    ├── email/
    └── sms/
```

### 12.3 组织原则总结

**核心原则**：
1. **按技术领域组织**：`executors/`, `llm/`, `tools/` 等，而非 `clients/`
2. **明确接口实现关系**：目录结构应体现"实现哪个接口"
3. **区分核心和支撑**：核心业务实现 vs 横切关注点
4. **复杂实现提供子结构**：如 `graph_executor/nodes/`, `llm/openai/models/`

**判断标准**：
- 如果实现的是领域接口 → 核心业务实现（`executors/`, `llm/`, `tools/`）
- 如果是跨领域支撑 → 支撑性组件（`messaging/`, `monitoring/`）
- 如果实现足够复杂 → 提供子结构（`nodes/`, `converters/`, `models/`）

---

## 十三、技术栈特定建议

### 11.1 Go语言最佳实践

```go
// 1. 使用internal目录保护领域模型
// 2. 接口定义靠近使用者（依赖倒置）
// 3. 包名小写单数，简洁明了
// 4. 避免init()函数，使用显式初始化
// 5. 使用wire或fx等DI框架管理依赖
```

**推荐工具链**：
- **项目管理**：go modules
- **依赖注入**：google/wire, uber/fx, samber/do
- **测试**：标准testing包，testify辅助
- **代码生成**：go generate
- **文档**：go doc + Swagger/OpenAPI

### 13.2 包设计决策树

```
是否需要独立演化？
├── 是 → 单独上下文 → 独立包/module
└── 否 → 同一上下文内
    │
    ├── 是否有明确聚合根？
    │   ├── 是 → 聚合包（domain/{aggregate}）
    │   └── 否 → 值对象/共享类型
    │
    └── 是否跨聚合协调？
        ├── 是 → 领域服务（domain/services/）
        └── 否 → 应用服务（application/{context}app/）
```

### 13.3 基础设施层组织决策树

```
实现的是什么？
├── 领域接口实现 → 核心业务实现
│   ├── 执行器接口 → executors/
│   ├── LLM接口 → llm/
│   ├── 工具接口 → tools/
│   └── 存储接口 → memory/
│
├── 横切关注点 → 支撑性组件
│   ├── 消息和事件 → messaging/
│   ├── 监控和追踪 → monitoring/
│   └── 配置管理 → config/
│
└── 实现是否复杂？
    ├── 是 → 提供子结构（nodes/, converters/, models/）
    └── 否 → 单文件或简单目录
```

---

## 十四、度量与改进

### 12.1 健康度指标

- **聚合大小**：单个聚合不超过2000行代码
- **依赖深度**：导入链不超过4层
- **包内聚度**：同一包内文件关联度高
- **变更影响**：修改一处不影响无关模块
- **认知负担**：新成员能在1天内理解目录结构

### 12.2 重构信号

**需要重构的信号**：
1. 频繁跨目录修改相关功能
2. 包导入出现循环依赖
3. 单个文件超过500行
4. 聚合边界模糊，职责不清
5. 团队抱怨"找不到代码在哪里"

**重构策略**：
1. 提取聚合：将大聚合拆分为小聚合
2. 提升层级：将通用逻辑提升到共享位置
3. 调整边界：根据变更频率调整上下文边界
4. 引入防腐层：隔离外部变化影响

---

## 十五、总结要点

### 15.1 核心决策

- **分层 vs 分包**：中等项目用分层，大项目用分包
- **上下文数量**：单体服务3-5个上下文最佳
- **聚合粒度**：按事务边界和业务规则划分
- **包命名**：清晰反映层次和职责（如 `order` vs `orderapp`）
- **基础设施组织**：按技术领域组织（`executors/`, `llm/`, `tools/`），而非技术类型（`clients/`）

### 15.2 简化口诀

```
领域核心要独立，
聚合边界需清晰。
依赖方向不能反，
渐进演进最实际。
目录反映业务域，
分层不要太过细。
基础设施按领域，
核心支撑要区分。
团队规模定结构，
实用胜过教科书。
```

### 15.3 基础设施层组织口诀

```
基础设施不简单，
业务实现要体现。
按领域而非按类型，
executors/llm/tools/要清晰。
核心实现和支撑，
横切关注要分离。
复杂实现子结构，
nodes/converters/models/。
接口实现关系明，
目录结构见真章。
```

### 15.4 快速开始模板

**完整项目结构模板**：
```bash
# 小型Go DDD项目模板
go mod init myapp

# 创建基础目录结构
mkdir -p cmd/server
mkdir -p internal/{domain,application,infrastructure,interfaces}
mkdir -p internal/domain/{order,product,shared/kernel/valueobjects}
mkdir -p internal/application/{orderapp,productapp}
mkdir -p internal/infrastructure/{persistence/mysql,cache/redis,external/payment}
mkdir -p internal/interfaces/http

# 创建示例文件（领域层）
touch internal/domain/order/{order.go,order_item.go,value.go,repository.go,service.go,event.go}
touch internal/domain/product/{product.go,value.go,repository.go}

# 创建示例文件（应用层）
touch internal/application/orderapp/{service.go,dto.go,command.go,query.go}
touch internal/application/productapp/{service.go,dto.go}

# 创建示例文件（基础设施层 - 按技术领域组织）
# 核心业务实现
mkdir -p internal/infrastructure/executors/graph_executor/{nodes,converters}
touch internal/infrastructure/executors/graph_executor/graph_task_executor.go
mkdir -p internal/infrastructure/llm/{openai,anthropic}
touch internal/infrastructure/llm/openai/openai_client.go
mkdir -p internal/infrastructure/tools/{web_search,calculator}
touch internal/infrastructure/tools/web_search/web_search_tool.go
mkdir -p internal/infrastructure/memory/{repositories,caches}
touch internal/infrastructure/memory/repositories/gorm_repository.go
touch internal/infrastructure/memory/caches/redis_cache.go

# 支撑性组件
mkdir -p internal/infrastructure/messaging/events
touch internal/infrastructure/messaging/events/kafka_publisher.go
mkdir -p internal/infrastructure/monitoring/{tracers,loggers}
touch internal/infrastructure/monitoring/tracers/otel_tracer.go

# 创建示例文件（接口层）
touch internal/interfaces/http/{order_handler.go,product_handler.go}

# 创建入口文件
touch cmd/server/main.go
```

**推荐的文件内容示例**：

```go
// internal/domain/order/order.go
package order

type Order struct {
    ID    OrderID
    Items []OrderItem
    // ...
}

// internal/domain/order/value.go
package order

type OrderStatus string
type Money struct { /* ... */ }

// internal/domain/order/repository.go
package order

type Repository interface {
    Save(ctx context.Context, order *Order) error
    FindByID(ctx context.Context, id OrderID) (*Order, error)
}

// internal/application/orderapp/service.go
package orderapp

type Service struct {
    orderRepo order.Repository
    // ...
}

// internal/infrastructure/memory/repositories/gorm_repository.go
package repositories

import (
    "project/internal/domain/order"
    "gorm.io/gorm"
)

type GormOrderRepository struct {
    db *gorm.DB
}

// 实现 order.Repository 接口
func (r *GormOrderRepository) Save(ctx context.Context, o *order.Order) error {
    // GORM实现
}

// internal/infrastructure/executors/graph_executor/graph_task_executor.go
package graph_executor

import (
    "project/internal/domain/task"
)

type GraphTaskExecutor struct {
    // 实现 task.ITaskExecutor 接口
}

func (e *GraphTaskExecutor) Execute(ctx context.Context, plan *task.Plan) error {
    // Graph执行逻辑
}

// internal/infrastructure/llm/openai/openai_client.go
package openai

import (
    "project/internal/domain/llm"
)

type OpenAIClient struct {
    apiKey string
}

// 实现 llm.ILanguageModel 接口
func (c *OpenAIClient) Generate(ctx context.Context, prompt *llm.Prompt) (*llm.Response, error) {
    // OpenAI API调用
}
```

---

## 十六、注意事项

1. **模块边界**: 每个模块是独立的业务单元，模块间通过共享内核和接口交互
2. **依赖方向**: 领域层不依赖基础设施层，通过接口实现依赖倒置
3. **命名一致性**: 遵循统一的命名规范，保持代码风格一致
4. **测试文件**: 测试文件与源文件对应，放在相同目录或 `tests/` 目录
5. **渐进演进**: 从简单开始，根据实际需求逐步结构化，避免过度设计
6. **基础设施组织**: 按技术领域组织（`executors/`, `llm/`, `tools/`），明确体现接口实现关系
7. **核心与支撑区分**: 核心业务实现（实现领域接口）与支撑性组件（横切关注点）要区分
8. **复杂实现子结构**: 当实现足够复杂时，提供内部子结构（如 `nodes/`, `converters/`）

---

## 相关文档

- [UC-001-目录结构设计-DeepSeek方案.md](../../docs/UC-001-目录结构设计-DeepSeek方案.md)
- [UC-001-限界上下文设计.md](../../docs/UC-001-限界上下文设计.md)
- [UC-001-用例分组分析.md](../../docs/UC-001-用例分组分析.md)
