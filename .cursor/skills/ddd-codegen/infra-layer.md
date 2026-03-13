---
alwaysApply: false
---
# 基础设施层代码判断规则

## 核心原则

**基础设施层处理"如何与外部世界交互"的技术细节，而非"业务是什么"的核心逻辑。**

**Infra是业务的"手脚"和"工具"，而非"大脑"。**
- ✅ 忠实地执行来自领域和应用的指令
- ✅ 与外部世界打交道
- ❌ 绝不替业务做决定

---

## ✅ 属于基础设施层的代码

### 1. 外部存储与中间件操作
- **数据库**：SQL执行、ORM操作、连接与事务管理
- **缓存**：Redis、Memcached客户端调用
- **消息队列**：Kafka、RabbitMQ的生产与消费
- **对象存储**：本地文件系统、S3、OSS API调用

### 2. 外部服务通信
- **HTTP/RPC客户端**：第三方API调用
- **外部SDK**：供应商官方SDK使用

### 3. 接口实现
- **仓储实现**：实现 `domain.Repository` 接口
- **服务适配器**：实现领域服务接口，内部调用外部服务

### 4. 技术横切关注点
- **配置管理**：环境变量、配置文件、配置中心读取
- **日志记录**：日志框架使用与输出
- **监控追踪**：指标埋点、Trace记录
- **序列化**：JSON/XML/Protobuf编解码

### 5. 通用技术工具
- **加密解密**：AES、RSA等算法实现
- **工具函数**：日期格式化、字符串处理、ID生成等无业务含义的工具

## ❌ 不属于基础设施层的代码

### 1. 包含业务规则或决策逻辑
**反例**：SQL WHERE条件中的复杂业务筛选逻辑应属于领域层规约（Specification）模式。

**判断标准**：代码随业务政策变化而变 → 不属于Infra。

### 2. 直接操作领域模型内部
**反例**：直接new实体并调用多个setter修改状态，破坏聚合根封装。

**正确做法**：调用聚合根上的业务方法。

**原则**：Infra是"搬运工"，接收完整领域对象进行持久化，不进行业务解释或操作。

### 3. 领域服务接口定义
**关键点**：`domain`包下的Repository、Service接口定义属于领域层，Infra层仅实现它们。

## 📋 实战检查清单

面对文件或函数，回答以下问题。**问题1或2回答"是" → 属于Infra**：

| 序号 | 问题                                                         | 判断标准           |
| ---- | ------------------------------------------------------------ | ------------------ |
| 1    | 是否操作数据库、缓存、消息队列、外部API或文件系统？          | ✅ 是 → Infra       |
| 2    | 是否是技术接口的具体实现（接口定义在domain/application层）？ | ✅ 是 → Infra       |
| 3    | 是否处理纯技术问题（配置、日志、网络、序列化）？             | ✅ 是 → Infra       |
| 4    | 换等效技术实现（MySQL→PgSQL，Redis→Memcached）是否需要重写？ | ✅ 需重写 → Infra   |
| 5    | 业务规则或流程变更时是否需要修改？                           | ❌ 不该修改 → Infra |

**黄金判断标准**：问题4和5。Infra代码应因技术选型变化而变，不应因业务规则变化而变。

## 🛠️ 重构操作指南

判断代码属于Infra后，执行以下步骤：

1. **移动到正确目录**：移至 `infrastructure/` 相应子目录（按技术栈分类）
2. **实现上层接口**：确保实现领域层或应用层定义的接口
3. **依赖注入**：在DI容器中注册实现，注入给依赖其接口的上层服务
4. **清理业务逻辑**：剥离隐含的业务判断，移回领域模型

---

## 📁 Infrastructure 层目录结构规范

### 核心原则

**双重视图组织**：
1. **技术栈视图**：按技术类型组织（`clients/`, `persistence/`, `messaging/`）
2. **领域适配视图**：按领域能力组织（`adapters/execution_engine/`）

### 标准目录结构

```
infra/
├── clients/          # 外部服务客户端（HTTP/gRPC）
├── persistence/      # 数据持久化（repositories/, caches/）
├── messaging/       # 消息与事件（事件总线、消息队列）
├── config/           # 配置管理
├── api/              # 入站适配器（HTTP/gRPC/GraphQL）
├── adapters/         # 出站适配器（按领域能力组织）
│   ├── execution_engine/
│   ├── tool_invocation/
│   └── context_management/
├── logging/          # 日志实现
├── monitoring/       # 监控与可观测性
└── shared/           # Infra 内部共享工具（私有）
```

**⚠️ 注意**：如果 Infrastructure 层存在上述目录之外的目录，需要检查是否拆分不当。常见问题包括：
- 使用领域概念命名（如 `context/`, `knowledge/`）→ 应改为 `adapters/context_management/`
- 职责混杂（如根目录下大量 `.go` 文件）→ 应按技术栈归类到相应目录
- 业务逻辑泄露（如包含业务规则）→ 应移到 Domain 层或 Application 层

---

## 📝 命名规范

### 文件命名原则

**核心原则**：文件名应直接揭示其内容，而非其形式。

#### ❌ 错误命名（冗余后缀）

```
command_executor_impl.go        # ❌ 冗余 _impl 后缀
triple_graph_adapter.go          # ❌ 冗余 _adapter 后缀
graph_service_impl.go           # ❌ 冗余 _impl 后缀
tool_cache.go                   # ❌ 未表明技术实现
```

#### ✅ 正确命名（揭示内容）

```
# 实现接口时，使用接口名或技术实现名
executor.go                      # ✅ 实现 GraphExecutor 接口
task_repository_gorm.go         # ✅ 使用 GORM 实现 TaskRepository
tool_cache_redis.go             # ✅ 使用 Redis 实现工具缓存
event_bus_inmemory.go            # ✅ 使用内存实现事件总线

# 适配器时，使用适配目标
aws_s3_client.go                 # ✅ 适配 AWS S3
llm_openai_client.go             # ✅ 适配 OpenAI API
context_manager_memory.go        # ✅ 内存实现上下文管理器
```

### 命名规则表

| 类型         | 命名规则                                    | 示例                      |
| ------------ | ------------------------------------------- | ------------------------- |
| **仓储实现** | `{entity}_repository_{tech}.go`             | `task_repository_gorm.go` |
| **服务实现** | `{service}_{tech}.go` 或 `{service}.go`     | `event_bus_inmemory.go`   |
| **客户端**   | `{target}_client.go`                        | `aws_s3_client.go`        |
| **适配器**   | `{target}_adapter.go` 或放在 `adapters/` 下 | `aws_s3_adapter.go`       |
| **缓存实现** | `{entity}_cache_{tech}.go`                  | `tool_cache_redis.go`     |
| **事件总线** | `event_bus_{tech}.go`                       | `event_bus_kafka.go`      |

### 包命名规范

- **技术栈目录**：使用技术名称（`clients`, `persistence`, `messaging`）
- **领域适配目录**：使用领域能力名称（`execution_engine`, `tool_invocation`）
- **避免领域概念泄露**：不使用 `context/`, `knowledge/`, `problem/` 等领域概念作为目录名

---

## 📦 目录候选清单

### 核心目录（推荐）

| 目录           | 职责           | 关键点                                          |
| -------------- | -------------- | ----------------------------------------------- |
| `clients/`     | 外部服务客户端 | 实现 `domain.*Gateway` 接口                     |
| `persistence/` | 数据持久化     | 实现 `domain.Repository` 接口                   |
| `messaging/`   | 消息与事件     | 区分领域事件定义（domain/）和技术发布（infra/） |
| `api/`         | 入站适配器     | 协议解析、路由，调用应用层服务                  |
| `adapters/`    | 出站适配器     | 按领域能力组织技术实现（需满足三大前提）        |
| `config/`      | 配置管理       | 提供全局唯一配置访问入口                        |
| `logging/`     | 日志实现       | 实现 `Logger` 接口                              |
| `monitoring/`  | 监控埋点       | 通过接口抽象，避免直接依赖                      |
| `shared/`      | Infra 内部工具 | 私有工具库，不被 domain/application 导入        |
| `mocks/`       | 测试 Mock      | 工具自动生成，通常在 `.gitignore` 中            |

### 扩展目录（按需使用）

| 目录           | 适用场景                                   |
| -------------- | ------------------------------------------ |
| `auth/`        | 复杂多来源认证授权                         |
| `search/`      | 外部搜索引擎集成                           |
| `storage/`     | 文件/对象存储                              |
| `queue/`       | 后台任务处理                               |
| `distributed/` | 微服务协调（服务发现、配置中心、分布式锁） |
| `workflow/`    | 外部工作流引擎                             |
| `ai/` 或 `ml/` | AI/ML 服务客户端                           |
| `geo/`         | 地理位置服务                               |
| `third_party/` | 复杂第三方服务集成                         |
| `legacy/`      | 遗留系统适配                               |
| `network/`     | 底层网络通信                               |
| `utils/`       | 技术工具函数（可与 `shared/` 合并）        |

**选择原则**：文件数量 > 5 个、逻辑复杂、需要独立配置时创建新目录，否则合并到现有目录。

---

## 🔑 Adapters 目录存在的三大前提

**核心原则**：不是所有接口实现都需要放在 `adapters/` 目录。只有满足以下三个前提时，才应该使用 `adapters/` 目录。

### 前提 1：存在一个需要被实现的"端口"

**要求**：在领域层或应用层，已经定义了一个接口（在六边形架构中称为"端口"），它声明了系统需要的能力。

**判断标准**：
- ✅ 端口接口定义在 `domain/` 或 `ports/` 层
- ✅ Adapter 实现该端口接口
- ✅ 符合六边形架构的端口-适配器模式

**示例**：
```go
// ports/services/iagent_service.go
type IAgentService interface {
    ProcessMessage(ctx context.Context, message string) error
    Stop() error
}

// infrastructure/adapters/agent_service/agent_service_adapter.go
type AgentServiceAdapter struct {
    agentService domain.SecurityAgentService
}

func (a *AgentServiceAdapter) ProcessMessage(ctx context.Context, message string) error {
    // 实现端口接口
}
```

**不符合的情况**：
- ❌ 没有端口接口定义，直接实现具体功能
- ❌ 接口定义在 Infrastructure 层（应该在上层）

---

### 前提 2：该能力有"多种、可替换的实现方式"

**要求**：这是决定你是否需要单独设立 adapter 目录，而非简单放在 `clients/` 或 `persistence/` 的关键因素。

**场景 A：一能力对多技术**
- 同一个能力（如 `FileStorage`）可以根据配置或环境，由不同技术提供
- 例如：本地磁盘、AWS S3、阿里云OSS、自建MinIO
- 将这些实现都放在 `adapters/file_storage/` 下，逻辑清晰

**场景 B：一技术对多能力**
- 一个复杂的外部SDK可能提供了多种能力
- 例如：一个AI平台SDK可能同时提供了文本生成、图像识别、语音合成等功能
- 可以创建 `adapters/ai_platform/` 目录，在里面实现多个领域接口

**判断标准**：
- ✅ 有至少 2 种实现方式（如默认实现 + Mock 实现）
- ✅ 可以通过配置或环境变量切换实现
- ✅ 实现了策略模式或工厂模式

**不符合的情况**：
- ❌ 每个接口只有一种实现方式
- ❌ 没有可替换性（无法切换实现）
- ❌ 只是简单的委托（delegation），没有适配逻辑

**如果只有一种实现**：
- 考虑移到 `clients/` 目录（如果是客户端调用）
- 考虑移到 `service/` 目录（如果是服务实现）
- 或者直接放在 `infrastructure/` 根目录下

---

### 前提 3：实现本身包含"适配逻辑"

**要求**：如果只是简单地将第三方API的参数映射到你的领域对象，这更像一个纯粹的 client。当实现中包含显著的"翻译"或"桥接"逻辑时，adapter 的命名就更为贴切。

**适配逻辑示例**：

1. **模型转换**：
   ```go
   // 将 Domain 层的 ContextInfo 转换为 Ports 层的 ContextInfoDTO
   func toContextInfoDTO(info *domain.ContextInfo) *ports.ContextInfoDTO {
       // 复杂的转换逻辑
       // - 类型转换（int → int64）
       // - 嵌套结构转换
       // - 字段映射
   }
   ```

2. **横切关注点**：
   ```go
   // 添加事件发布（Domain 层不关心事件发布）
   func (a *Adapter) ProcessMessage(ctx context.Context, message string) error {
       err := a.domainService.ProcessMessage(ctx, message)
       
       // 适配逻辑：发布事件
       if a.eventPublisher != nil {
           event := &MessageProcessedEvent{...}
           _ = a.eventPublisher.Publish(ctx, event)
       }
       
       return err
   }
   ```

3. **多系统组合**：
   ```go
   // 将多个外部系统的调用组合起来，以实现一个单一的领域服务接口
   func (a *Adapter) GetUserInfo(ctx context.Context, userID string) (*UserInfo, error) {
       // 调用用户服务
       user, _ := a.userService.GetUser(ctx, userID)
       // 调用权限服务
       permissions, _ := a.permissionService.GetPermissions(ctx, userID)
       // 组合结果
       return combineUserInfo(user, permissions), nil
   }
   ```

**判断标准**：
- ✅ 包含显著的"翻译"逻辑（Domain 模型 → DTO）
- ✅ 包含"桥接"逻辑（添加事件发布、日志记录等）
- ✅ 不是简单的参数映射

**不符合的情况**：
- ❌ 只是简单的 `return a.service.XXX()` 委托
- ❌ 没有模型转换或横切关注点
- ❌ 只是参数传递，没有适配逻辑

---

## 📋 Adapters 目录检查清单

在创建或评估 `adapters/` 目录时，检查以下三个前提：

### ✅ 前提 1 检查
- [ ] 端口接口是否定义在 Domain 层或 Ports 层？
- [ ] Adapter 是否正确实现了端口接口？
- [ ] 是否符合六边形架构的端口-适配器模式？

### ✅ 前提 2 检查
- [ ] 是否有至少 2 种实现方式？
- [ ] 是否可以通过配置切换实现？
- [ ] 是否实现了策略模式或工厂模式？
- [ ] 如果只有一种实现，是否应该移到其他目录？

### ✅ 前提 3 检查
- [ ] 是否包含模型转换逻辑（Domain → DTO）？
- [ ] 是否包含横切关注点（事件发布、日志记录等）？
- [ ] 是否包含多系统组合逻辑？
- [ ] 是否不是简单的委托？

---

## 🎯 Adapters 目录最佳实践

### 目录结构建议

**按能力创建子目录**：
```
adapters/
├── agent_service/
│   ├── agent_service_adapter.go          # 默认实现
│   ├── agent_service_mock_adapter.go    # Mock 实现（用于测试）
│   └── README.md                          # 说明为什么需要 Adapter
└── agent_query_service/
    ├── agent_query_service_adapter.go     # 默认实现
    └── agent_query_service_mock_adapter.go  # Mock 实现
```

**理由**：
- 按能力分类，便于管理
- 为未来多种实现预留空间
- 每个子目录可以有自己的 README 说明

### 命名规范

**移除冗余后缀**：
- ❌ `agent_service_adapter.go` → ✅ `agent_service.go`（如果放在 `adapters/agent_service/` 下）
- ❌ `file_storage_adapter.go` → ✅ `file_storage.go`（如果放在 `adapters/file_storage/` 下）

**使用技术实现名**（如果需要区分技术）：
- ✅ `file_storage_s3.go` - 使用 AWS S3 实现
- ✅ `file_storage_oss.go` - 使用阿里云 OSS 实现
- ✅ `file_storage_local.go` - 使用本地文件系统实现

### 文档说明

**在每个 Adapter 目录添加 README.md**：
```markdown
# Agent Service Adapter

## 为什么需要 Adapter？

1. **适配逻辑**：包含 Domain 模型到 DTO 的转换
2. **横切关注点**：添加事件发布、日志记录等
3. **未来扩展**：为多种实现预留空间（Mock、远程调用等）

## 实现列表

- `agent_service_adapter.go` - 默认实现（委托给 Domain 服务）
- `agent_service_mock_adapter.go` - Mock 实现（用于测试）
```

---

## 🔍 常见问题诊断

| 问题               | 表现                                           | 解决方案                                                      |
| ------------------ | ---------------------------------------------- | ------------------------------------------------------------- |
| **职责混杂**       | 文件随意堆放，`adapter.go` 与 `adapters/` 并存 | 按技术栈建立一级目录，严格归类                                |
| **模块耦合**       | 单个目录承担过多职责（如 `graph/` 有70+文件）  | 分解重组，按子职责拆分，重命名为 `adapters/execution_engine/` |
| **命名冗余**       | 大量 `_impl.go`、`_adapter.go` 后缀            | 移除冗余后缀，文件名直接表明实现的接口或使用的技术            |
| **领域泄露**       | 目录名使用领域概念（`context/`, `knowledge/`） | 改为技术目的命名，使用 `adapters/` 前缀                       |
| **services/ 目录** | Infra 层存在 `services/` 顶级目录              | 识别真实身份，迁移到 `adapters/` 或技术栈目录                 |

---

## ⚠️ Infrastructure 层不应存在 `services/` 目录

### 核心原则

**在 DDD 分层架构中，基础设施（Infra）层内原则上不应存在一个名为 `services/` 的顶级通用目录。**

**原因**：
- ❌ 与领域层的"领域服务"（Domain Service）命名冲突
- ❌ 与应用层的"应用服务"（Application Service）命名冲突
- ❌ 违反了 DDD 分层命名的清晰性原则
- ❌ 表明代码组织存在概念混淆或职责错位

**判断标准**：如果 Infrastructure 层存在 `services/` 目录，通常意味着代码组织存在问题，需要重构。

---

### 🔍 Infra 层中 `services/` 目录的常见真实身份

实际项目中，名为 `services/` 的目录下通常存放着以下两类代码，它们都应该被重新归类并重命名：

| 真实身份                                       | 典型特征                                                                                          | 应属目录与命名建议                                                                             | 示例（优化前 → 优化后）                                                                                 |
| ---------------------------------------------- | ------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| **1. 领域/应用服务接口的"外部实现"**（最常见） | 实现了某个在 `domain/` 或 `application/` 层定义的接口，但依赖于具体的外部技术（SDK、API、框架）。 | `adapters/` 下的相应子目录。文件名应体现其实现的技术。                                         | `services/PaymentServiceImpl.go` → `adapters/payment/stripe_adapter.go`（实现 `domain.PaymentService`） |
| **2. 纯粹的技术工具服务**                      | 不实现任何高层接口，只是一个用面向对象方式封装的、可复用的技术组件。                              | `shared/components/` 或按技术领域命名的目录（如 `email/`, `storage/`）。命名应体现其技术功能。 | `services/EmailSenderService.go` → `shared/email/smtp_sender.go` 或 `clients/email_sendgrid.go`         |

---

### 📂 重构决策路径

当你看到一个 `infrastructure/services/` 目录时，请使用以下流程进行判断和重构：

```
发现 infrastructure/services/ 目录
    ↓
检查目录下的 .go 文件
    ↓
它是否实现了 domain/ 或 application/ 层的某个接口（如 XxxService）？
    ├─ 是 → 身份：外部适配器
    │   ↓
    │   迁移至 adapters/
    │   ↓
    │   在 adapters/ 下按适配的领域能力创建子目录（如 adapters/payment/）
    │   ↓
    │   重命名文件以体现技术方式（如 stripe_adapter.go）
    │
    └─ 否 → 身份：技术工具
        ↓
        迁移至技术目录
        ↓
        它是一个通用的技术组件吗？
            ├─ 是 → 放入 shared/components/（如 sse_manager.go）
            └─ 否 → 放入对应的技术栈目录（如 messaging/email_sender.go）
```

---

### 💡 具体重构示例

#### 示例 1：领域服务接口的外部实现

**分析**：
- 文件：`infrastructure/service/stream_output_manager_impl.go`
- 文件名有 `_impl` 后缀，强烈暗示它实现了某个接口
- 功能"流式输出管理"很可能对应一个领域能力，如 `domain.StreamOutputManager`
- 内部可能依赖了具体的网络库或协议（如 SSE、WebSocket）

**决策**：
- ✅ 它属于"领域服务接口的外部实现"

**重构操作**：
1. **移动**：将文件从 `infrastructure/service/` 移至 `infrastructure/adapters/output/`
2. **重命名**：将文件改名为 `sse_stream_adapter.go`（如果使用 Server-Sent Events）或 `websocket_stream_adapter.go`
3. **删除后缀**：立即删除 `_impl` 后缀
4. **验证**：确保该文件的 struct 明确实现了 `domain.StreamOutputManager` 接口

**最终结构变化**：
```
# 重构前
infrastructure/
└── service/  # ❌ 模糊的目录
    └── stream_output_manager_impl.go  # ❌ 暴露实现细节的命名

# 重构后
infrastructure/
└── adapters/  # ✅ 清晰的适配器集合
    └── output/  # ✅ 按领域能力聚合
        └── sse_stream_adapter.go  # ✅ 清晰体现了"用SSE技术适配输出流"
```

#### 示例 2：纯粹的技术工具服务

**分析**：
- 文件：`infrastructure/service/email_sender_service.go`
- 不实现任何 Domain 或 Application 层接口
- 只是一个封装了 SMTP 发送逻辑的技术组件

**决策**：
- ✅ 它属于"纯粹的技术工具服务"

**重构操作**：
1. **移动**：将文件移至 `infrastructure/clients/email/` 或 `infrastructure/shared/email/`
2. **重命名**：将文件改名为 `smtp_sender.go` 或 `sendgrid_client.go`（根据使用的技术）
3. **删除后缀**：删除 `_service` 后缀

**最终结构变化**：
```
# 重构前
infrastructure/
└── service/  # ❌ 模糊的目录
    └── email_sender_service.go  # ❌ 命名不清晰

# 重构后
infrastructure/
└── clients/  # ✅ 技术栈目录
    └── email/
        └── smtp_sender.go  # ✅ 清晰体现了技术实现
```

---

### ✅ 总结与核心建议

**核心原则**：
- ❌ **避免在 Infra 层使用 `services/` 作为目录名**
- ✅ 它是一个强烈的"代码异味"，表明技术实现未能清晰地映射到架构角色

**正确的做法**：

1. **为领域能力定义接口**：
   - 在 `domain/` 或 `application/` 层，为需要外部技术支撑的能力（如支付、通知、输出流）定义清晰的接口

2. **使用 `adapters/` 作为主要收纳点**：
   - 在 `infrastructure/` 层创建 `adapters/` 目录
   - 按其支持的领域能力划分子目录
   - 将所有具体的接口实现放入其中

3. **使用技术性名称**：
   - 文件命名的第一部分应该是它使用的关键技术（如 `stripe_`, `sse_`, `smtp_`）
   - 最后以 `_adapter.go` 或直接以接口名结尾

**重构效果**：
- ✅ Infra 层从一个充满歧义的"杂物间"，变成一个接口清晰、技术明朗的"适配器工具箱"
- ✅ 完美支持领域核心的演进
- ✅ 符合 DDD 分层架构的清晰性原则

---

## 🎯 重构实施路径

### 阶段 1：接口先行
确保 Domain 层为所有需要 Infra 支持的功能定义了清晰的接口。

### 阶段 2：建立新目录
创建 `clients/`, `persistence/`, `messaging/`, `config/`, `adapters/` 等核心目录。

### 阶段 3：分批迁移（从简单到复杂）
1. 工具类和技术组件 → `persistence/caches/`, `config/`
2. 外部服务客户端 → `clients/`
3. 仓储实现 → `persistence/repositories/`
4. 复杂模块（如 `graph/`）→ `adapters/execution_engine/`

**迁移步骤**：移动文件 → 更新包声明 → 更新导入 → 更新 DI 配置 → 验证编译和测试

### 阶段 4：解耦最大模块
将 `graph/` 整体移到 `adapters/execution_engine/`，逐步拆分：
- `algorithm/` → 保留
- `event/` → 移到 `messaging/`
- `planning/` → 检查业务逻辑，移到 Domain 层
- `orchestration/` → 移到 Application 层

### 阶段 5：清理优化
删除旧目录，移除冗余后缀（`_impl.go`, `_adapter.go`），统一命名风格。

---

## 📋 重构检查清单

- [ ] **目录结构**：按技术栈建立一级目录，使用 `adapters/` 组织领域适配器，避免领域概念泄露
- [ ] **命名规范**：移除冗余后缀，文件名直接揭示内容，明确实现关系
- [ ] **职责边界**：无业务逻辑泄露，无应用层职责，只包含技术实现
- [ ] **模块耦合**：目录职责单一，避免"大泥球"，依赖清晰
- [ ] **services/ 目录**：Infrastructure 层不存在 `services/` 顶级目录，已识别并迁移到 `adapters/` 或技术栈目录

---

## 总结

**Infra是业务的"手脚"和"工具"，而非"大脑"。**

- ✅ 忠实地执行来自领域和应用的指令
- ✅ 与外部世界打交道
- ❌ 绝不替业务做决定

**目录结构原则**：
- ✅ 技术栈视图：按技术类型组织（`clients/`, `persistence/`, `messaging/`）
- ✅ 领域适配视图：按领域能力组织（`adapters/execution_engine/`）
- ✅ 命名清晰：直接揭示内容，移除冗余后缀

遵循此原则，架构层次将清晰明确，可维护性大幅提升。