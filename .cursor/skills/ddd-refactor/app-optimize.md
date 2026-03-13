---
alwaysApply: false
---

# 分层协调优化：分析与实践指南

## 概述

在基于 DDD（领域驱动设计）的架构中，协调逻辑的分层是保持代码清晰和可维护性的关键。本文档基于 ChatApplicationService 重构经验，总结如何识别、分析和优化不同层次的协调逻辑。

## 1. 问题背景

当应用服务变得臃肿、承担过多职责时，通常是因为协调逻辑层次不清晰。例如：

- **ChatApplicationService**（重构前）：249 行，包含 11 个私有方法
- **问题症状**：应用层既做高层级协调（路由、验证、DTO 转换），又做低层级协调（业务步骤编排）
- **后果**：代码难以理解、测试困难、扩展性差

## 2. 协调层次识别

### 2.1 高层级协调（应用层职责）

**特征**：
- 跨多个领域服务的**用例级编排**
- 面向外部系统（API、UI、消息队列）
- 处理**技术关注点**：输入验证、安全、事务、监控
- 负责**DTO 转换**和**应用事件发布**
- 变化频率较低（跟随技术栈）

**判断**：用第 3 节决策树判定；满足「涉及外部系统 / DTO 或应用级错误」即归应用层。

**示例**：
```scala
// 1. 输入验证 - 技术关注点
val validation = MessageValidator.validateUserInput(cmd.userInput)

// 2. 会话管理 - 跨领域服务协调
val manager = deps.sessionConversationRegistry.getOrCreate(sessionId)

// 3. 意图路由 - 用例级决策
intentType match {
  case IntentType.GoToPlan => ...  // 高层级路由决策
  case IntentType.GoToChat => ...
}

// 4. 事件发布 - 面向外部系统
eventPublisher(writer).publishThinking(...)
```

### 2.2 低层级协调（领域层职责）

**特征**：
- 单个业务流内部的**逻辑编排**
- 面向**业务规则和流程**
- 处理**领域对象之间的交互**
- 封装**业务决策和策略**
- 变化频率较高（跟随业务需求）

**判断**：用第 3 节决策树判定；满足「业务规则/多领域对象完成一目标/业务决策」即归领域层。

**示例**：
```scala
// 规划执行流程 - 业务逻辑编排
val llmContextPlan = await(assemblePlanContext(...))
val matchedSkillIds = deps.planningSkillResolver.resolvePlanSkillIds(...)
val planResult = await(generatePlan(...))
await(runPlanGraphAndExecute(...))

// 聊天执行流程 - 业务逻辑编排  
val llmContext = await(deps.contextAssembler.assemble(...))
val systemPrompt = deps.contextAssembler.buildSystemPrompt(...)
await(chat.run(...))
```

## 3. 分析框架：决策树

先用决策树判定归属，再按 4.2 选择重构模式。

```
检查协调逻辑：
├── 是否涉及外部系统集成（API、UI、消息队列）？
│   └── 是 → 高层级协调（应用层）
├── 是否处理 DTO 转换或应用级错误？
│   └── 是 → 高层级协调（应用层）
├── 是否实现具体业务规则或决策？
│   └── 是 → 低层级协调（领域层）
├── 是否协调多个领域对象完成业务目标？
│   └── 是 → 低层级协调（领域层）
└── 是否封装可复用的业务流程？
    └── 是 → 低层级协调（领域层）
```

## 4. 可用的设计模式（App 层优化）

| 模式 | 用途 | 适用场景 | 在本文中的对应 |
|------|------|----------|----------------|
| **策略模式** | 按意图/类型选不同执行分支 | 多分支（如 Plan / Chat），需独立测试与扩展 | 分支处理器 `ConversationBranchHandler`，按意图路由到 `PlanBranchHandler` / `ChatBranchHandler` |
| **用例类（Interactor）** | 一个用例一个类，收拢编排 | 应用服务膨胀、多私有方法、需单测用例 | 每个用例一个类（如 `ProcessConversationUseCase`），应用服务只做委托 |
| **协调器（Coordinator）** | 领域内多步业务编排下沉 | 复杂多步业务、需在领域层封装流程 | 模式一：`PlanExecutionCoordinator` / `ChatExecutionCoordinator` |
| **工作流（Workflow）** | 多步骤流程封装 | 步骤固定、可复用的业务流程 | 模式三：`PlanExecutionWorkflow`，可由协调器内调 |
| **门面（Facade）** | 应用层薄入口，只做路由与转换 | 统一入口、验证、DTO/事件 | 应用服务仅：验证 → 路由 → 调 UseCase/协调器 → 发布事件 → 转 DTO |
| **管道/步骤组合** | 步骤函数化，andThen / for 组合 | 步骤清晰、希望每步可单测与替换 | 将 getConversation、classifyIntent 等定义为函数再组合 |
| **参数对象（Parameter Object）** | 多参收口为 case class | 协调器/用例方法参数过多、接口易膨胀 | 用 `PlanExecutionInput` / `Command` 收口，见 9.5 |

**选择建议**：先按第 3 节决策树区分「高层级 vs 低层级」协调；高层级留在应用层用**用例类 + 策略/门面**；低层级用**协调器或工作流**下沉到领域层；接口用**参数对象**控制膨胀。

## 5. 优化策略

### 5.1 重构指导原则

1. **应用层应薄**：只做路由、验证、DTO 转换、事件发布
2. **领域层应厚**：包含所有业务协调和规则
3. **技术关注点上浮**：输入验证、安全、监控放在应用层
4. **业务关注点下沉**：业务流程、决策逻辑放在领域层

### 5.2 具体重构模式

**模式选择**：复杂多步业务 → 模式一（协调器）；简单协调 → 模式二（增强领域服务）；已有 Workflow 可复用 → 模式三或由协调器内调。

#### 模式一：提取领域协调器（推荐）
**适用场景**：复杂的业务流程协调

**实施步骤**：
1. 创建领域协调器接口（如 `PlanExecutionCoordinator`）
2. 实现协调器，迁移低层级协调逻辑
3. 应用层调用协调器，处理高层级协调

**接口设计**：协调器不接收 writer/发布相关入参，只返回含事件数据的 Result；错误用 `Either[String, Result]`，由应用层发布事件与转换 DTO。
```scala
trait PlanExecutionCoordinator {
  def coordinate(
    sessionId: String,
    userInput: String,
    conversationContent: String,
    intent: Intent
  ): Future[Either[String, PlanExecutionCoordinatorResult]]
}
```

**结果封装**：
```scala
case class PlanExecutionCoordinatorResult(
  llmContext: LlmConversationContext,     // 事件数据
  planResult: PlanResult,                 // 事件数据
  execResult: PlanExecutionResult         // 业务结果
)
```

#### 模式二：增强现有领域服务
**适用场景**：简单的协调逻辑

**实施步骤**：
1. 扩展现有领域服务接口
2. 将协调逻辑迁移到领域服务
3. 应用层直接调用增强后的领域服务

#### 模式三：工作流模式
**适用场景**：复杂的多步骤业务流程

**实施步骤**：
1. 创建专用的工作流类（如 `PlanExecutionWorkflow`）
2. 封装完整的业务流程和规则
3. 应用层调用工作流执行方法

## 6. 实施步骤：四阶段重构法

- **阶段一**：建 `domain/orchestration/`、`infrastructure/orchestration/`，定义 Result 类型与协调器接口、实现骨架。
- **阶段二**：实现协调器并迁移低层级协调；事件发布留在应用层，协调器只返回事件数据；保持 Either 错误处理。
- **阶段三**：应用层移除低层级协调方法，保留验证/路由/事件发布/DTO 转换，注入并调用协调器。
- **阶段四**：更新组合根与注入、现有测试与协调器单测，验证功能。

（完整步骤与耗时估算见 `docs/layered-coordination-optimization.md`。）

## 7. 案例分析：ChatApplicationService 重构

### 7.1 重构前问题
- **代码量**：249 行，11 个私有方法
- **职责混杂**：包含 `runGoToPlan`、`runGoToChat` 等低层级协调
- **可读性差**：主流程被大量私有方法遮蔽

### 7.2 重构后架构

```
应用层 (ChatApplicationService)
├── 输入验证
├── 获取会话
├── 意图分类 (调用 IntentClassifier)
├── 路由分发
│   ├── GoToPlan → PlanExecutionCoordinator.coordinate()
│   └── GoToChat → ChatExecutionCoordinator.coordinate()
├── 事件发布 (基于领域结果)
└── DTO 转换

领域协调层
├── PlanExecutionCoordinator
│   ├── assembleContext()
│   ├── generatePlan()
│   ├── executePlan() → 调用 PlanExecutionWorkflow
│   └── 返回 CoordinatorResult (含需要发布的事件数据)
└── ChatExecutionCoordinator
    ├── assembleContext()
    └── generateResponse() → 调用 Chat.run()
```

### 7.3 注意点
- 应用层只做高层级协调；事件发布必须在应用层根据 Result 显式调用，避免遗漏（见 10.1）。
- 协调器可独立单测；新增意图时增加新协调器即可。

## 8. 关键决策点

### 8.1 事件数据传递方式
**推荐**：协调器返回 `CoordinatorResult`（含事件数据），应用层发布。协调器接口**不**包含 writer 或发布回调，否则依赖方向反转。

### 8.2 错误处理边界
**推荐方案**：协调器返回 `Either[String, CoordinatorResult]`，应用层转换为 `ConversationResponse`
- 保持现有的错误处理模式
- 领域层不依赖应用层的 `ConversationResponse`

### 8.3 依赖传递方式
**推荐方案**：精确依赖注入（非完整依赖集合）
- 每个协调器只接收需要的依赖
- 符合单一职责原则
- 便于测试

## 9. 最佳实践

### 9.1 设计原则
1. **单一职责**：每个类只做一件事
2. **开闭原则**：对扩展开放，对修改关闭
3. **依赖倒置**：高层模块不依赖低层模块细节
4. **接口隔离**：客户端不应依赖它不需要的接口

### 9.2 代码组织
1. **按层次组织**：`domain/orchestration/` 存放协调器接口
2. **按实现组织**：`infrastructure/orchestration/` 存放协调器实现
3. **结果类型独立**：单独定义 `CoordinatorResults` 类型
4. **依赖显式声明**：构造函数明确声明所需依赖

### 9.3 测试策略
1. **单元测试协调器**：验证业务协调逻辑
2. **集成测试应用层**：验证高层级协调和事件发布
3. **模拟依赖**：使用测试替身替代真实依赖
4. **验证事件数据**：确保协调器返回正确的事件数据

## 10. 常见陷阱与规避

### 10.1 事件发布遗漏
**问题**：协调器迁移后忘记发布事件
**规避**：单元测试验证所有事件发布路径

### 10.2 依赖传递错误
**问题**：运行时缺失依赖
**规避**：编译时类型检查，IDE 辅助

### 10.3 性能影响
**问题**：额外对象创建开销
**规避**：依赖注入开销可忽略，保持简单设计

### 10.4 测试覆盖
**问题**：现有测试失败
**规避**：分阶段实施，每阶段验证功能

### 10.5 协调器接口膨胀
**问题**：`coordinate(...)` 入参过多，难以测试和演进
**规避**：用入参 case class（如 `PlanExecutionInput`）或 Context 对象收口；只注入协调器真正需要的依赖

## 11. 总结

**原则**：应用层薄（路由/验证/DTO/事件），领域层厚（业务协调与规则）。协调逻辑先用决策树分层，再选 5.2 模式；可用设计模式见第 4 节。

**适用场景**：应用服务 >200 行、多私有协调方法、业务逻辑常改、需独立测业务协调时。

---

**文档版本**：1.1 | **最后更新**：2026-03-02 | 完整案例与阶段细节见 `docs/layered-coordination-optimization.md`