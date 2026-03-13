---
alwaysApply: false
---
# DDD 命名规则

**目标**：包名、文件名、接口名能直接表达职责与层次，降低认知负担。

---

## 1. 通用语言

- 与领域专家用同一套词汇，领域层避免技术黑话。
- 示例：图内用 `node.go` 不用 `task_node.go`（"任务"属规划层）；聚合根用 `ExecutionGraph` / `ExecutionRun` 表静态图与执行会话。

## 2. 按架构层次划分包

- 包名 = 架构角色，一眼可知职责。
- 约定示例：`core/` 或 `aggregate/` 放聚合根与实体；`service/` 放领域服务；`outgoing/` 领域所需依赖（领域定义、infra 实现）；`incoming/` 领域对外接口；`event/` 领域事件；值对象可合并为 `vo.go`。

## 3. 用具体职责命名，避免模糊

- 禁止大而空的包名：`utils`、`common`、`core`、`analyzer` 等。
- 依赖方向用出站/入站区分：`outgoing/`（领域定义、基础设施实现）、`incoming/`（领域对外接口）；不用泛化的 `needs`、`provides`。

## 4. 一致与对称

- 相关概念对称命名：如 `GraphBuilderService` 与 `EdgeBuilderService`，`incoming` 与 `outgoing`。

## 5. 简洁但完整

- 能用一个词就不用两个；包名已给的上下文不要在文件名里重复。
- 示例：`service/executor.go` 而非 `service/graph_executor.go`；`facade.go` 而非 `runtime_facade.go`。
- 限界上下文目录不加 `context` 后缀：`conversation/`、`planning/`。
- 应用层编排用动词短语：`ProcessConversation`、`BuildGraphFromPlan`；实现类不加 `Impl` 后缀，可用 `Default*`、`*Adapter` 或不同包区分。

---

## 对比速查

| 旧命名 | 新命名 | 理由 |
|--------|--------|------|
| core/task_node.go | aggregate/node.go | 聚合明确，术语统一 |
| needs/graph_state_writer.go | outgoing/state_writer.go | 体现依赖方向 |
| provides/provides.go | incoming/graph_service.go | 接口语义清晰 |
| service/build/runtime_facade.go | service/facade.go | 去掉冗余前缀与过细子包 |
| service/execute/graph_executor.go | service/executor.go | 包名即上下文 |
| registry/ | 并入 outgoing 或 service | 避免零散辅助包 |

## 反例与改进

| 不推荐 | 推荐 | 理由 |
|--------|------|------|
| Manager、Helper、Util | UserService、EmailSender | 体现具体职责 |
| get()、set() 无描述 | getUserId()、setEmail() | 语义明确 |
| data、info、obj | userProfile、orderPayload | 避免泛化变量名 |
| doWork() | processPayment() | 动词表意 |
| 单字母 a、b、c（非循环） | age、width、height | 可读性 |
| XXResult、XXResponse、Result | 具体类型或 XxxOutput、XxxSummary | 避免泛化结果名 |


 5. 1. 直接用业务名称（最推荐）
接口的名字直接反映它在领域中的角色，不加任何技术后缀。

IntentClassifier – 意图分类器

UserRepository – 用户仓储

PaymentGateway – 支付网关

优点：代码即文档，读起来就是业务语言，符合通用语言。

2. 使用“Gateway”后缀
如果接口主要是用来访问外部系统或资源，可以用 Gateway 强调其“通道”性质。

LlmGateway – LLM 访问网关

SmsGateway – 短信网关

DatabaseGateway – 数据库网关

优点：明确表示这是一个对外部系统的入口，适合基础设施层的实现。

3. 使用“Provider”后缀
如果接口主要是提供某种能力或数据，可以用 Provider。

IntentProvider – 意图提供者（可能从 LLM、缓存或本地规则提供）

ConfigProvider – 配置提供者

TimeProvider – 时间提供者（用于解耦系统时间）

优点：强调“提供”这个动作，适合依赖注入的场景。

4. 使用“Client”后缀
如果接口主要是用来调用远程服务，可以用 Client。

LlmClient – LLM 客户端

WeatherApiClient – 天气 API 客户端

优点：一看就知道是外部服务的客户端，常用于基础设施层。

5. 使用“Service”后缀（但要注意）
在领域层，Service 通常指领域服务（包含业务逻辑）。若把接口命名为 LlmService，易被误认为含业务逻辑，而实际只是对外依赖的抽象。用 Service 命名此类接口时需谨慎，避免与领域服务混淆。
