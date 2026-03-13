---
alwaysApply: false
---

# 应用层重构：私有方法过多与 UseCase 归属

## 一、应用层私有方法过多的分析与优化

### 1. 现象与原因

`processConversation` 等用例在应用服务中衍生出大量私有方法（如 `run`、`runSteps`、`getConversationContent`、`classifyIntent`、`runPlanBranch`、`runChatBranch`），会让人怀疑应用层是否过厚。

**为何会形成大量私有方法：**

- **单一职责**：用例包含校验、取会话、意图分类、分支路由、后处理等步骤，拆成小方法便于主流程清晰。
- **可读与维护**：长方法难维护，拆分后方法名即子任务说明。
- **复用**：如 `pushContextMatchToThinking` 在多分支共用，抽取避免重复。

拆分本身合理，但需保证：私有方法**只做编排**，不承载业务规则；且过多私有方法会导致类膨胀、难以单独测试。

### 2. 应用层职责边界

应用层应：

- **薄**：只做流程编排、事务边界、权限/输入校验，不含业务规则。
- **依赖领域**：业务逻辑委托给领域服务、实体、值对象。
- **可测**：通过 mock 领域依赖即可测试用例。

若私有方法仅编排领域服务（如 IntentClassifier、PlanCoordinator、ChatExecutionCoordinator）和基础设施（如流式输出），则仍在应用层边界内；一旦内含业务规则，应下沉到领域层。

### 3. 优化方向

#### 3.1 分支提取为策略类（推荐）

将 `runPlanBranch`、`runChatBranch` 抽成实现同一接口的类，按意图选择执行：

```scala
trait ConversationBranchHandler {
  def handle(sessionId: String, userInput: String, conversationContent: String, intent: Intent)(implicit ...): Future[Either[String, ConversationResponse]]
}
class PlanBranchHandler(deps: PlanningDeps, ...) extends ConversationBranchHandler { ... }
class ChatBranchHandler(deps: ChatDeps, ...) extends ConversationBranchHandler { ... }
```

应用服务中持有一组策略（如 Map），按意图类型路由。分支逻辑可独立测试。

#### 3.2 步骤函数化 / 管道组合

将各步骤定义为函数，用 `andThen` 或 for 推导组合：

```scala
val validate: Command => Either[Error, Command] = ...
val getConversation: (Command, ConversationManager) => Future[ConversationContent] = ...
val classifyIntent: ConversationContent => Future[Either[Error, IntentType]] = ...
```

步骤解耦为可单独测试和替换的函数。

#### 3.3 每个用例一个类（推荐）

为每个用例建独立类，类名即用例名（如 `ProcessConversationUseCase`），构造注入依赖，提供 `execute`：

```scala
class ProcessConversationUseCase(
  sessionConversationRegistry: ...,
  intentClassifier: ...,
  planCoordinator: ...,
  chatCoordinator: ...,
  streamWriter: StreamWriterForUI.Handle,
  ...
) {
  def execute(cmd: Commands.ProcessConversationCommand)(implicit ec: ExecutionContext, mat: Materializer): Future[Either[String, Dtos.ConversationResponseDTO]] = {
    // 原本 processConversation 的完整流程
  }
}

class ChatApplicationService(processConversationUseCase: ProcessConversationUseCase) {
  def processConversation(...) = processConversationUseCase.execute(...)
}
```

好处：用例单一职责、可独立测试、避免服务类膨胀。

#### 3.4 保留私有方法时的可测试性

若暂不抽取，可将方法提升为 `protected[package]` 或放入伴生对象以便测试；Scala 下更推荐抽成独立类或函数。

### 4. 综合建议（按优先级）

1. **提取分支处理器**：`runPlanBranch`、`runChatBranch` 移到独立类，应用服务只做路由。
2. **步骤函数化**：`getConversationContent`、`classifyIntent` 等作为顶层函数或 `ConversationSteps` 对象，便于单测。
3. **采用“每个用例一个类”**：若用例会继续增加，整体迁移到该模式。
4. **守住边界**：检查现有私有方法，仅保留编排；若有业务规则（计算、决策），移至领域层。

---

## 二、UseCase 类是否属于应用层

**结论：是。UseCase 类属于应用层，是应用层实现用例的推荐方式之一。**

### 1. 应用层定位

应用层负责：接收 UI/API 请求 → 校验输入 → 通过仓储/工厂获取领域对象 → 调用领域服务/实体 → 协调事务、发布领域事件 → 将结果转为 DTO。**不包含业务规则**，仅做编排与协调。

### 2. 用例类 vs 应用服务

| 方式 | 说明 | 优点 | 缺点 |
|------|------|------|------|
| 应用服务 | 一个类多个用例方法（如 processConversation、getHistory） | 类少、相关功能集中 | 易膨胀，私有逻辑难单测 |
| 用例类 | 每个用例一个类（ProcessConversationUseCase、GetConversationHistoryUseCase） | 单一职责、可单测、结构清晰 | 类数量增加 |

两者都是应用层实现，仅组织方式不同；复杂系统更推荐用例类模式。

### 3. 包结构建议

```text
com.myapp
├── application
│   ├── dto
│   ├── usecase
│   │   ├── ProcessConversationUseCase
│   │   ├── GetConversationHistoryUseCase
│   │   └── ...
│   └── service          // 可选：粗粒度门面
├── domain
│   ├── entity
│   ├── valueobject
│   ├── repository
│   └── service
└── infrastructure
    ├── repository
    ├── client
    └── ...
```

用例类放在 `application.usecase`，依赖领域层接口（依赖倒置），不依赖具体实现。

### 4. 用例类实现要点（Scala）

- 构造参数注入依赖（仓储、领域服务、流写入等）。
- 提供 `execute(cmd)`，返回 `Future[Either[Error, Result]]` 或 `EitherT`。
- 内部用 for 推导或 async/await 编排步骤。

```scala
class ProcessConversationUseCase(
  conversationRepo: ConversationRepository,
  intentClassifier: IntentClassifier,
  planCoordinator: PlanCoordinator,
  chatCoordinator: ChatExecutionCoordinator,
  streamWriter: StreamWriterForUI.Handle
) {
  def execute(cmd: Commands.ProcessConversationCommand)(implicit ec: ExecutionContext): Future[Either[String, ConversationResponseDTO]] = {
    // 验证 → 获取会话 → 分类意图 → 分支处理 → 返回 DTO
    ...
  }
}
```

控制器可直接依赖用例类，无需经过大应用服务：

```scala
class ChatController(processConversationUseCase: ProcessConversationUseCase) {
  def processConversation(cmd: Commands.ProcessConversationCommand): Future[Result] =
    processConversationUseCase.execute(cmd).map(...)
}
```

将 UseCase 类放在 application 层，并把“大服务”拆成多个用例类，即符合“应用层不应过厚”的目标。
