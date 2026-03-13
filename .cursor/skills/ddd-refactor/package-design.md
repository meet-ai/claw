---
alwaysApply: false
---
首先在该 package 的源码文件目录下，创建 aREADME.md ，用于生成以下内容的分析结果（含**类型系统设计**，见文档最后）：

## 识别核心问题域
```
原始需求 → 这是一个"流式处理系统"，需要：
1. 接收多种协议的消息
2. 处理消息流
3. 分发给多个订阅者
4. 支持分布式部署
5. 确保可靠性和可观测性
```

## 第二步：应用架构模式
基于需求选择了分层架构 + 微内核模式：

text
分层结构：
┌─────────────────────────┐
│  网关/协议层 (Gateway)   │ ← 处理外部连接
├─────────────────────────┤
│  消息处理层 (Message)    │ ← 业务逻辑核心
├─────────────────────────┤
│  分发层 (Channel)       │ ← 内部消息路由
├─────────────────────────┤
│  基础设施层 (Infra)     │ ← 集群、会话等
└─────────────────────────┘

## 按职责分离（SRP）
每个目录对应一个独立的职责：

协议相关 → protocol/
消息处理 → message/
         ├── message.go        # 聚合根
         ├── header.go         # 值对象
         ├── body.go           # 值对象
         ├── metadata.go       # 值对象
         ├── vo.go       # 值对象,一般值对象较少，可以直接合并到一个文件中
         ├── service.go       #  领域服务
         ├── provides.go      #  如果提供了什么功能接口,**接口**
         ├── needs.go         #  如果依赖需要外部 **接口**
         └── event.go          # 领域事件
订阅分发 → channel/
        ├── channel.go        # 聚合根
        ├── subscription.go   # 实体
        ├── policy.go         # 值对象（分发策略）
        ├── needs.go         #  如果依赖需要外部接口
        ├── provides.go      #  如果提供了什么功能接口
        └── rules.go          # 值对象（通道规则）
连接管理 → connection/
会话状态 → session/
集群协调 → cluster/
横切关注点 → middleware/
系统协调 → coordinator/

禁止叫 xx_impl.go 这种文件名

## 第四步骤:
    1. 创建实体和值对象以及聚合文件 model.go/或者和目录同名.go
    2. 创建 service.go, 不包含细节。以协调聚合,组织流程为主要逻辑.

## 第四步：识别变化点和稳定点
text
变化点（易变）：
- 协议支持（新增WebSocket/SSE/gRPC）
- 中间件（新增认证/限流策略）
- 监控后端（Prometheus/StatsD）

稳定点（核心）：
- 消息流转模型
- 通道订阅机制
- 集群协调逻辑

将变化点设计为可插拔模块

## 第五步：分析该模块哪些地方有第三方依赖， 考虑对外部依赖设计接口（Port）
识别所有外部依赖，将其抽象为接口：
### 识别第三方依赖的标准
1. **外部系统调用**：HTTP客户端、gRPC客户端、消息队列客户端
2. **数据持久化**：数据库、文件系统、对象存储
3. **基础设施服务**：缓存、配置中心、服务发现、监控系统
4. **第三方SDK**：云服务SDK、认证服务、支付服务

### 接口设计原则
- **Domain层**：定义 `needs.go`，声明需要的接口（Port）
- **Infrastructure层**：实现接口（Adapter），放在对应的 infra 包中
- **接口命名**：使用业务语言，避免技术细节（如 `UserRepository` 而非 `MySQLUserDAO`）


### 常见依赖模式与接口命名

| 场景类型     | 职责           | 接口命名模式           | 示例                                  | 使用场景                               |
| ------------ | -------------- | ---------------------- | ------------------------------------- | -------------------------------------- |
| **数据类**   | 数据获取/存储  | Repository / Provider  | `UserRepository`<br>`ConfigProvider`  | 需要CRUD或查询数据                     |
| **算法类**   | 可变业务规则   | Strategy / Policy      | `DiscountStrategy`<br>`RoutingPolicy` | 有多种算法实现，需灵活切换             |
| **操作类**   | 外部服务调用   | Service / Client       | `PaymentService`<br>`EmailClient`     | 委托完整的外部操作                     |
| **事件类**   | 领域事件发布   | Publisher / Dispatcher | `DomainEventPublisher`                | 需要发布事件给其他上下文               |
| **审计类**   | 操作审计追踪   | Auditor / Logger       | `OperationAuditor`                    | 需要记录业务操作日志                   |
| **生成类**   | ID/编码生成    | Generator / Encoder    | `IdGenerator`<br>`HashEncoder`        | 生成唯一标识或编码                     |
| **配置类**   | 运行时配置     | Configurer / Resolver  | `FeatureFlagResolver`                 | 需要动态配置或开关                     |
| **调度类**   | 分布式任务调度 | TaskScheduler          | `TaskScheduler`                       | 定时任务、延迟任务，时间驱动、异步执行 |
| **批处理类** | 大批量数据处理 | BatchProcessor         | `BatchProcessor`                      | 分片、容错、进度跟踪                   |
| **存储类**   | 文件/对象存储  | FileStorage            | `FileStorage`                         | 上传下载、云存储，流式处理、元数据管理 |
| **搜索类**   | 全文搜索       | SearchIndexer          | `SearchIndexer`                       | 复杂查询需求，索引、分词、相关性排序   |
| **国际化类** | 多语言支持     | Translator             | `Translator`                          | 键值翻译、语言包管理                   |
| **工作流类** | 复杂审批流程   | WorkflowEngine         | `WorkflowEngine`                      | 状态机、条件分支                       |

### 接口设计示例

```go
// message/needs.go - 数据类
type MessageRepository interface {
    Save(ctx context.Context, msg *Message) error
    FindByID(ctx context.Context, id string) (*Message, error)
}

// channel/needs.go - 算法类
type RoutingPolicy interface {
    SelectChannel(ctx context.Context, msg *Message) (*Channel, error)
}

// message/needs.go - 操作类
type NotificationService interface {
    Send(ctx context.Context, notification *Notification) error
}

// message/needs.go - 事件类
type DomainEventPublisher interface {
    Publish(ctx context.Context, event DomainEvent) error
}

// message/needs.go - 生成类
type MessageIdGenerator interface {
    Generate() (string, error)
}

// infra/message/repository.go - Infrastructure层实现
type DynamoDBMessageRepository struct {
    client *dynamodb.Client
}
```

### 判断是否需要接口
- ✅ **需要接口**：可能替换的实现（数据库、缓存、外部API、第三方服务）
- ✅ **需要接口**：有多种实现策略（算法、策略、规则引擎）
- ✅ **需要接口**：需要测试隔离（Mock外部依赖）
- ❌ **不需要接口**：纯业务逻辑、内部工具函数、值对象
- ❌ **不需要接口**：单一实现且不会变化（内部工具类）



## 第六步, 分析其他模块如何使用这个模块,在哪些场景下该如何使用

##  根据第六步分析, 创建 actor 模式的 domain service, 提供对外服务,设计交互的message . **切记精简实现,不要过度设计**
参考 @.cursor/rules/ddd-100-actor.md

---

## 类型系统设计
### 目标
用类型明确「谁依赖谁」：Domain 不依赖具体实现，Application 只依赖 Port 类型，Infrastructure 提供实现类型；业务语义用领域类型表达，技术细节用实现类型封装。

### 类型归属与依赖方向

| 类型种类 | 所在层 | 特征 | 示例 |
| -------- | ------ | ----- | ----- |
| 实体/聚合根/值对象 | Domain | 无外部依赖，表达业务概念 | `Message`, `Channel`, `KnowledgeTree` |
| 领域规则/策略（接口） | Domain | Port，由 Infra 或 App 实现 | `KnowledgeProvider`, `GraphRunner` |
| 领域规则（纯逻辑） | Domain | 单实现、无接口，纯函数或对象 | `PrimaryTreeSelector`, 状态转换规则 |
| 命令/DTO/事件形状 | Application | 用例入参、出参、跨层传输 | `ProcessConversationCommand`, `ConversationResponseDTO` |
| 应用层 Port（需外部能力） | Application 或 Domain | 接口，由 Infra 实现 | `SessionConversationRegistry`, `StreamWriter` |
| 实现类（技术细节） | Infrastructure | 实现 Port，可替换 | `GraphRunnerExecutor`, `SessionConversationRegistryImpl` |

### 设计原则
- **Domain 不引用 Infra**：领域类型与接口只引用本层或标准库，不引用 infrastructure 包。
- **Application 只引用 Port**：应用层依赖「接口类型」（Domain/Application 的 trait/interface），不依赖具体实现类；组合根（通常在 Infra）才 new 实现并注入。
- **业务语义进 Domain**：凡「在什么条件下选什么」「如何校验、如何转换」等规则，用 Domain 类型或 Domain 内纯函数表达；实现类只做编排与状态存储。
- **实现类命名**：实现 Port 的类用业务含义命名（如 `DefaultKnowledgeProvider`），避免 `XxxImpl`；若同一 Port 有多个实现，用职责区分（如 `MemorySessionConversationRegistry`、`RedisSessionConversationRegistry`）。

### 示例（Go）

```go
// domain/message/message.go - 领域类型
type Message struct { ... }

// domain/message/needs.go - Port（领域层定义）
type MessageRepository interface {
    Save(ctx context.Context, msg *Message) error
    FindByID(ctx context.Context, id string) (*Message, error)
}

// application/dto.go - 应用层类型
type ProcessMessageCommand struct { UserInput string; SessionID string }
type ConversationResponseDTO struct { Content string; Steps []StepSummaryDTO }

// application/needs.go - 应用层 Port（可选，若由 App 定义更合适）
type SessionRegistry interface {
    GetOrCreate(sessionID string) (ConversationManager, error)
}

// infrastructure/message/repository.go - 实现类型
type DynamoDBMessageRepository struct { client *dynamodb.Client }
func (r *DynamoDBMessageRepository) Save(...) error { ... }
```

### 示例（Scala）

```scala
// domain/knowledge/PrimaryTreeSelector.scala - 领域规则（纯逻辑）
object PrimaryTreeSelector {
  def select(trees: Seq[KnowledgeTree]): Option[KnowledgeTree] = trees.headOption
}

// domain/knowledge/needs/KnowledgeProvider.scala - Port
trait KnowledgeProvider {
  def getKnowledgeTreesForSession(sessionId: String): Future[Seq[KnowledgeTree]]
  def getPrimaryTreeForSession(sessionId: String): Future[Option[KnowledgeTree]]
}

// application/needs/SessionConversationRegistry.scala - 应用层 Port
trait SessionConversationRegistry {
  def getOrCreate(sessionId: String): ConversationManager
}

// infrastructure/execution/GraphRunnerExecutor.scala - 实现（实现 domain.execution.needs.GraphRunner）
class GraphRunnerExecutor(...) extends GraphRunner { ... }

// infrastructure/SessionConversationRegistryImpl.scala - 实现应用层 Port
class SessionConversationRegistryImpl(contextWindow: Int) extends SessionConversationRegistry { ... }
```

### aREADME.md 中类型系统小结
在该 package 的 aREADME.md 中可增加一小节「类型与分层」：
- 本包**定义的类型**：列出核心实体、值对象、Port 接口。
- **依赖的 Port**：本包依赖的接口（needs）及所属包。
- **实现关系**：若本包在 Infra，写明实现了哪些 Port、位于哪一层。
