---
alwaysApply: false
---
# 从业务流程到领域设计的一步一步指导

## 我的思考过程：分7步分析你的流程

### 第一步：扫描并提取所有动词和名词（5分钟）

从你的流程中提取：

**名词**：
- Agent, Message, Conversation, Intent, Chat, Task, Planning, TODOTree
- KnowledgeTree, Rule, Context, Prompt, NodeExe, LLM, Graph, GraphState
- NodeExecutor, ToolDecision, PlanNextDecision, SubProblem

**动词**：
- ProcessMessage, RouteMessage, HandleChat, ProcessComplexTask
- GenerateTODOTree, GetKnowledgeTree, GetRules, BuildContext, BuildPrompt
- ChatWithTools, ParseResult, ConvertTODOTreeToKnowledgeTree
- BuildTaskGraphFromTree, ExecuteTaskGraph, ExecuteNode, UpdateKnowledgeTree
- OnTaskCompleted, CheckOverallStatus, AddNodes

---

### 第二步：聚类成候选领域（10分钟）

**第一轮聚类**：

1. **对话相关**：
   - Agent, Message, Conversation, Intent, Chat, RouteMessage, HandleChat

2. **规划相关**：
   - Planning, TODOTree, GenerateTODOTree, ParseResult, OnTaskCompleted
   - CheckOverallStatus, PlanNextDecision

3. **知识相关**：
   - KnowledgeTree, Rule, GetKnowledgeTree, GetRules, UpdateKnowledgeTree

4. **执行相关**：
   - Graph, GraphState, NodeExecutor, ExecuteTaskGraph, ExecuteNode
   - ToolDecision, BuildTaskGraphFromTree

5. **LLM交互**：
   - NodeExe, ChatWithTools, LLM, BuildPrompt

---

### 第三步：识别领域边界和关系（15分钟）

```mermaid
graph TD
    User[用户] --> Agent[Agent应用层]
    
    subgraph "对话领域"
        A1[意图识别]
        A2[对话路由]
        A3[聊天处理]
    end
    
    subgraph "规划领域" 
        B1[任务分解]
        B2[计划生成]
        B3[计划调整]
    end
    
    subgraph "知识领域"
        C1[规则管理]
        C2[上下文管理]
        C3[知识存储]
    end
    
    subgraph "执行领域"
        D1[图构建]
        D2[任务调度]
        D3[节点执行]
    end
    
    Agent --> A1
    A2 -->|简单对话| A3
    A2 -->|复杂任务| B1
    B1 --> C2
    C2 --> B2
    B2 --> D1
    D1 --> D2
    D2 --> D3
    D3 --> C3
    D3 -->|任务完成| B3
    B3 --> D1
    
    %% 依赖关系
    B1 -.-> C1
    B2 -.-> C1
    D3 -.-> C1
```

---

### 第四步：识别聚合根和实体（20分钟）

根据名词和动词关系，识别聚合根：

1. **Conversation（对话聚合根）**
   - 包含：Message, Intent
   - 职责：管理对话状态，路由消息

2. **Plan（计划聚合根）**
   - 包含：Task, TODOTree
   - 职责：管理计划生命周期，调整计划

3. **KnowledgeTree（知识树聚合根）**
   - 包含：Rule, SubProblem, KnowledgeNode
   - 职责：管理知识结构和规则

4. **TaskGraph（任务图聚合根）**
   - 包含：Node, Edge, GraphState
   - 职责：管理执行状态和进度

5. **ToolExecutor（工具执行聚合根）**
   - 包含：Tool, ToolCall, ExecutionResult
   - 职责：管理工具执行和结果

---

### 第五步：提取值对象和领域服务（15分钟）

**值对象（不可变，无标识）**：
1. Intent：意图类型+置信度
2. Prompt：系统提示+用户提示+上下文
3. Context：规划上下文
4. ExecutionResult：执行结果（成功/失败+输出）
5. Rule：规则（ID+内容+适用条件）

**领域服务（协调多个实体）**：
1. IntentAnalyzer：分析消息意图
2. TODOTreeGenerator：从目标生成TODOTree
3. GraphBuilder：从TODOTree构建图
4. NodeExecutor：执行单个节点
5. RuleMatcher：为任务匹配规则

---

### 第六步：确定分层架构（10分钟）

**应用层**：
```
├── AgentService (ProcessMessage入口)
├── ComplexTaskOrchestrator (复杂任务协调)
└── SimpleChatOrchestrator (简单聊天处理)
```

**领域层**：
```
├── conversation/
│   ├── Conversation (聚合根)
│   ├── IntentAnalyzer (领域服务)
│   └── ChatService (领域服务)
├── planning/
│   ├── Plan (聚合根)
│   ├── TODOTreeGenerator (领域服务)
│   └── PlanAdjuster (领域服务)
├── knowledge/
│   ├── KnowledgeTree (聚合根)
│   ├── RuleRepository (仓储接口)
│   └── ContextBuilder (领域服务)
└── execution/
    ├── TaskGraph (聚合根)
    ├── GraphExecutor (领域服务)
    └── NodeExecutor (领域服务)
```

**基础设施层**：
```
├── llm/ (LLM调用实现)
├── tools/ (工具执行实现)
└── storage/ (知识存储实现)
```
### 第七步：编写领域对象草图（15分钟）

```go
// 1. Conversation 聚合根草图
type Conversation struct {
    id          string
    messages    []Message
    intent      Intent
    state       ConversationState
    
    // 领域方法
    RouteMessage() (MessageRoute, error)
    AddMessage(Message) error
    AnalyzeIntent() (Intent, error)
}

// 2. Plan 聚合根草图
type Plan struct {
    id          string
    goal        string
    todoTree    TODOTree
    status      PlanStatus
    
    // 领域方法
    GenerateTODOTree() error
    AdjustPlan(ExecutionResult) error
    IsComplete() bool
}

// 3. TODOTree 值对象草图
type TODOTree struct {
    root    *TaskNode
    tasks   map[string]Task
    
    // 值对象方法
    ToKnowledgeTree() KnowledgeTree
    Validate() error
}

// 4. TaskGraph 聚合根草图
type TaskGraph struct {
    id          string
    nodes       []GraphNode
    edges       []DependencyEdge
    state       GraphExecutionState
    
    // 领域方法
    BuildFromTODOTree(TODOTree) error
    Execute() (ExecutionResult, error)
    AddNode(Task) error
}
```

---

## 完整的设计生成流程

### 阶段一：原始流程分析（30分钟）

#### 第1步：标记流程中的技术决策点

在你的流程中，我标记了技术决策点：

- [ ] NodeExe.ChatWithTools() - 这是技术实现还是领域概念？
- [ ] 工具调用执行 - 需要领域模型吗？
- [ ] LLM response body解析 - 属于哪个领域？
- [ ] embedding相似度匹配 - 基础设施还是领域逻辑？

---

#### 第2步：区分核心逻辑和实现细节

**核心业务逻辑（必须建模）**：
1. 意图识别和路由
2. 任务分解和规划
3. 知识匹配和规则应用
4. 任务执行和状态管理

**实现细节（可以推迟）**：
1. LLM具体调用方式
2. embedding算法
3. 工具调用协议
4. 持久化存储方式

---

#### 第3步：绘制概念依赖图

```go
// 概念依赖关系
concept_dependencies = {
    "Intent": ["Message", "Conversation"],
    "TODOTree": ["Task", "Goal", "Context"],
    "KnowledgeTree": ["Rule", "SubProblem", "TODOTree"],
    "TaskGraph": ["GraphNode", "Dependency", "ExecutionState"],
    "Execution": ["NodeExecutor", "Tool", "Result"],
}

// 关键问题：哪个概念是中心？
// 分析：Task是中心概念，连接多个领域
Task --> Planning (被规划)
Task --> Execution (被执行)
Task --> Knowledge (有规则)
Task --> Conversation (源于用户意图)
```
### 阶段二：领域设计细化（45分钟）

#### 第4步：定义每个领域的职责边界

**对话领域 (Conversation)**

职责：
- 接收和解析用户消息
- 识别意图（简单对话/复杂任务）
- 管理对话状态和上下文
- 路由到合适的处理流程

边界：
- 不关心规划具体如何生成
- 不直接调用LLM
- 不管理工具执行

**规划领域 (Planning)**

职责：
- 将目标分解为可执行任务
- 生成TODOTree结构
- 根据执行结果调整计划
- 管理计划生命周期

边界：
- 不执行具体任务
- 不管理对话状态
- 不直接访问知识存储

**知识领域 (Knowledge)**

职责：
- 管理规则库和知识结构
- 为任务匹配适用规则
- 构建执行上下文
- 存储和检索知识

边界：
- 不决定如何使用规则
- 不执行任务
- 不生成计划

**执行领域 (Execution)**

职责：
- 构建任务执行图
- 调度和执行任务
- 管理执行状态
- 处理工具调用

边界：
- 不修改计划结构
- 不管理对话
- 不直接访问LLM

---

#### 第5步：设计领域事件流

```go
// 事件驱动的协作方式
// 事件流：
// 1. UserMessageReceived (对话领域发布)
// 2. IntentIdentified (对话领域发布)
// 3. PlanGenerationRequested (应用层监听并调用规划领域)
// 4. TODOTreeGenerated (规划领域发布)
// 5. KnowledgeTreeUpdated (知识领域发布)
// 6. TaskGraphBuilt (执行领域发布)
// 7. NodeExecuted (执行领域发布)
// 8. TaskCompleted (执行领域发布)
// 9. PlanAdjusted (规划领域发布)
// 10. ExecutionCompleted (执行领域发布)
```

**事件流**：
1. UserMessageReceived (对话领域发布)
2. IntentIdentified (对话领域发布)
3. PlanGenerationRequested (应用层监听并调用规划领域)
4. TODOTreeGenerated (规划领域发布)
5. KnowledgeTreeUpdated (知识领域发布)
6. TaskGraphBuilt (执行领域发布)
7. NodeExecuted (执行领域发布)
8. TaskCompleted (执行领域发布)
9. PlanAdjusted (规划领域发布)
10. ExecutionCompleted (执行领域发布)

---

#### 第6步：设计关键接口契约

```go
// 领域间协作接口

// 1. 对话 → 规划
type PlanningRequest struct {
    Goal    string
    Context ConversationContext
}

// 2. 规划 → 知识
type KnowledgeQuery struct {
    TaskDescription string
    TaskType        TaskType
}

// 3. 知识 → 规划
type PlanningContext struct {
    Rules            []Rule
    RelatedKnowledge []KnowledgeNode
    Constraints      []Constraint
}

// 4. 规划 → 执行
type ExecutionPlan struct {
    TODOTree     TODOTree
    Dependencies []Dependency
    Priority     ExecutionPriority
}

// 5. 执行 → 规划（回调）
type TaskCompletionCallback struct {
    TaskID  string
    Result  ExecutionResult
    Context ExecutionContext
}
```
### 阶段三：目录结构生成（15分钟）

#### 第7步：基于分析生成目录

```
internal/modules/agent/
├── application/                    # 应用层
│   ├── agent_service.go           # 主入口
│   ├── orchestrators/             # 流程协调器
│   │   ├── complex_task_orchestrator.go
│   │   └── simple_chat_orchestrator.go
│   ├── commands/                  # 命令模式
│   │   ├── process_message_command.go
│   │   └── execute_plan_command.go
│   └── dtos/                      # 数据传输对象
│       ├── message_dto.go
│       └── plan_dto.go
│
├── domain/                        # 领域层
│   ├── conversation/              # 对话领域
│   │   ├── conversation.go        # 聚合根
│   │   ├── message.go             # 实体
│   │   ├── intent.go              # 值对象
│   │   ├── services/              # 领域服务
│   │   │   ├── intent_analyzer.go
│   │   │   └── conversation_router.go
│   │   ├── events/                # 领域事件
│   │   │   ├── message_received.go
│   │   │   └── intent_identified.go
│   │   └── exceptions/            # 领域异常
│   │       └── invalid_intent_exception.go
│   │
│   ├── planning/                  # 规划领域
│   │   ├── plan.go                # 聚合根
│   │   ├── task.go                # 实体
│   │   ├── todo_tree.go           # 值对象
│   │   ├── services/
│   │   │   ├── todo_tree_generator.go
│   │   │   ├── plan_adjuster.go
│   │   │   └── context_builder.go
│   │   ├── strategies/            # 策略模式
│   │   │   ├── simple_decomposition.go
│   │   │   └── iterative_refinement.go
│   │   ├── events/
│   │   │   ├── plan_generated.go
│   │   │   └── task_completed.go
│   │   └── valueobjects/          # 其他值对象
│   │       ├── planning_context.go
│   │       └── execution_constraint.go
│   │
│   ├── knowledge/                 # 知识领域
│   │   ├── knowledge_tree.go      # 聚合根
│   │   ├── rule.go                # 实体
│   │   ├── sub_problem.go         # 实体
│   │   ├── services/
│   │   │   ├── rule_matcher.go
│   │   │   ├── knowledge_retriever.go
│   │   │   └── context_assembler.go
│   │   ├── repositories/          # 仓储接口
│   │   │   └── rule_repository.go
│   │   └── events/
│   │       └── knowledge_updated.go
│   │
│   └── execution/                 # 执行领域
│       ├── task_graph.go          # 聚合根
│       ├── graph_node.go          # 实体
│       ├── execution_state.go     # 值对象
│       ├── services/
│       │   ├── graph_builder.go
│       │   ├── graph_executor.go
│       │   └── node_executor.go
│       ├── strategies/
│       │   ├── sequential_execution.go
│       │   └── parallel_execution.go
│       ├── events/
│       │   ├── graph_built.go
│       │   ├── node_executed.go
│       │   └── execution_completed.go
│       └── tooling/               # 工具执行子域
│           ├── tool.go            # 实体
│           ├── tool_call.go       # 值对象
│           └── services/
│               └── tool_executor.go
│
└── infrastructure/                # 基础设施层
    ├── api/                       # 外部API适配器
    │   ├── llm/
    │   │   ├── openai_adapter.go
    │   │   └── anthropic_adapter.go
    │   └── tools/
    │       ├── github_adapter.go
    │       └── web_search_adapter.go
    ├── persistence/               # 持久化实现
    │   ├── repositories/
    │   │   ├── plan_repository_impl.go
    │   │   └── rule_repository_impl.go
    │   └── models/                # 数据模型
    │       ├── plan_model.go
    │       └── rule_model.go
    ├── messaging/                 # 消息通信
    │   ├── event_bus.go
    │   └── event_publisher.go
    └── config/                    # 配置管理
        ├── config_loader.go
        └── feature_flags.go
```

---

### 阶段四：实现优先级排序（10分钟）

#### 第8步：确定MVP实现顺序

**第1批：核心对话和规划（2-3天）**
1. Conversation 聚合根 + IntentAnalyzer
2. Plan 聚合根 + TODOTreeGenerator
3. 简单的对话路由逻辑

目标：能接收消息 → 识别意图 → 生成简单计划

**第2批：基础执行能力（2-3天）**
1. TaskGraph 聚合根 + GraphBuilder
2. 简单的顺序执行器
3. Mock的NodeExecutor

目标：能执行简单顺序任务

**第3批：知识管理（1-2天）**
1. KnowledgeTree 聚合根
2. 内存RuleRepository
3. 简单的RuleMatcher

目标：能为任务匹配规则

**第4批：完整流程集成（2-3天）**
1. ComplexTaskOrchestrator
2. 领域事件系统
3. 错误处理和重试

目标：能处理端到端的复杂任务

**第5批：优化和扩展（持续）**
1. 并行执行
2. LLM集成
3. 工具调用
4. 持久化存储

---

#### 第9步：定义每个领域的最小接口

```go
// 最小可工作接口定义

// 对话领域
type ConversationService interface {
    ProcessMessage(msg Message) (Intent, error)
}

// 规划领域  
type PlanningService interface {
    GeneratePlan(goal string) (Plan, error)
}

// 执行领域
type ExecutionService interface {
    ExecutePlan(plan Plan) (ExecutionResult, error)
}

// 知识领域（初期可以简化）
type KnowledgeService interface {
    GetRulesForTask(task Task) ([]Rule, error)
}
```
### 阶段五：验证和调整（10分钟）

#### 第10步：用你的流程验证设计

回验你的原始流程：

| 原始步骤                       | 对应领域设计                            |
| ------------------------------ | --------------------------------------- |
| Agent.ProcessMessage()         | → AgentService.ProcessMessage()         |
| Conversation.RouteMessage()    | → Conversation.RouteMessage()           |
| ├── 简单对话                   | → SimpleChatOrchestrator.Handle()       |
| └── 复杂任务                   | → ComplexTaskOrchestrator.Handle()      |
| Planning.GenerateTODOTree()    | → PlanningService.GeneratePlan()        |
| 获取KnowledgeTree              | → KnowledgeService.GetContext()         |
| 构建规划上下文                 | → ContextBuilder.Build()                |
| 构建Prompt                     | → LLMAdapter.BuildPrompt() (基础设施)   |
| NodeExe.ChatWithTools()        | → NodeExecutor.Execute() + ToolExecutor |
| 解析规划结果                   | → TODOTreeParser.Parse()                |
| Planning.ConvertTODOTreeTo...  | → KnowledgeService.UpdateFromPlan()     |
| Graph.BuildTaskGraphFromTree() | → GraphBuilder.BuildFromPlan()          |
| Graph.ExecuteTaskGraph()       | → GraphExecutor.Execute()               |
| 任务调度                       | → TaskGraph.NextExecutableNode()        |
| NodeExecutor.ExecuteNode()     | → NodeExecutor.Execute()                |
| 任务完成回调                   | → PlanAdjuster.OnTaskCompleted()        |
| 更新KnowledgeTree              | → KnowledgeService.Update()             |
| PlanNextDecision               | → PlanAdjuster.DecideNextAction()       |
| 定期整体理解                   | → PlanReviewer.CheckStatus()            |

---

#### 第11步：发现设计问题并调整

**发现的问题**：
1. 原始流程中"构建Prompt"是技术细节，不应该在领域层
2. "embedding相似度匹配"是基础设施实现
3. "LLM response body解析"是适配器职责

**调整**：
1. 将Prompt构建移到基础设施层
2. 相似度匹配作为RuleMatcher的实现细节
3. LLM响应解析作为LLMAdapter的一部分

---

### 阶段六：生成实施指南（5分钟）

#### 第12步：创建逐步实施清单

**第1天：搭建框架**
- [ ] 创建基本目录结构
- [ ] 定义核心领域接口
- [ ] 实现最简单的Conversation聚合根

**第2天：对话和规划**
- [ ] 实现IntentAnalyzer
- [ ] 实现Plan聚合根
- [ ] 实现TODOTreeGenerator（简单版本）

**第3天：执行基础**
- [ ] 实现TaskGraph聚合根
- [ ] 实现GraphBuilder（简单依赖分析）
- [ ] 实现顺序GraphExecutor

**第4天：集成测试**
- [ ] 实现AgentService
- [ ] 编写端到端测试
- [ ] 验证完整流程

**第5天：知识管理**
- [ ] 实现KnowledgeTree
- [ ] 实现RuleMatcher
- [ ] 集成知识到规划流程

**第6天：优化扩展**
- [ ] 添加LLM集成
- [ ] 添加工具调用
- [ ] 实现并行执行

**持续改进**
- [ ] 添加监控和日志
- [ ] 优化性能
- [ ] 添加更多工具

---

## 总结：我的7步分析法

1. **词性分析**：提取所有名词和动词
2. **概念聚类**：按相关性分组
3. **边界识别**：找出自然分界点
4. **聚合识别**：确定聚合根和实体
5. **服务提取**：识别需要协调的逻辑
6. **分层设计**：确定架构层次
7. **验证迭代**：用原始流程验证并调整

### 方法论的关键

这个方法论的关键是从具体到抽象，再从抽象到具体：

1. **从你的具体流程开始**
2. **提取抽象概念**
3. **设计领域模型**
4. **映射回具体实现**

