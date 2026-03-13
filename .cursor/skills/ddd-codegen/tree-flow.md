---
alwaysApply: false
---
# DDD 第三阶段：代码流程图展示（基于已完成功能设计）

## 📋 步骤定位说明

**重要声明**：此步骤必须在完成 Domain 层和 Application 层设计之后进行！

### 前置依赖
- ✅ Domain 层设计完成（实体、值对象、领域服务、聚合、仓储接口）
- ✅ Application 层设计完成（应用服务、命令、查询、DTO）
- ✅ 限界上下文设计完成
- 🔄 业务流程映射（可选，作为业务背景参考）

### 核心目的
**将已完成的代码设计转换为可视化的流程图**，用于：
- 🔍 **验证设计一致性**：确保各层设计相互配合
- 📋 **指导开发实现**：为开发人员提供清晰的实现路径
- 🔧 **支持代码审查**：便于团队成员理解和审查设计
- 🤝 **促进团队沟通**：提供标准化的技术交流语言

### 不是做什么
- ❌ 不是设计生成阶段（Domain/Application 层设计已完成）
- ❌ 不是业务分析阶段（业务流程已理解）
- ❌ 不是编码实现阶段（这是设计验证阶段）

---

## 目标

**基于已完成的 Domain 层和 Application 层设计，使用代码流程图的方式来可视化业务流程**。

将线性的业务流程映射转换为层次清晰、技术详细的树状流程图展示，提供完整的调用链和技术实现细节。

## 输出约定

本阶段输出写入 `docs/ddd.md` 第6部分（树状流程/代码流程图）。输入从同文件第3、4、6部分读取。

---

## 输入

- ✅ `docs/ddd.md` 第6部分（Domain/Application 层设计）
- ✅ `docs/ddd.md` 第3部分（限界上下文）
- 🔄 `docs/ddd.md` 第1部分（业务流程映射，可选）

## 输出

写入 `docs/ddd.md` 第6部分：代码流程图（树状格式）、技术实现细节验证、设计一致性检查报告

---

## 树状流程图格式规范

### 1. 基本结构

```
用户输入消息
    ↓
[Application 层] ApplicationService.MethodName()
    ↓
[Domain 层] DomainService.ProcessRequest()
    ├── Branch1.Condition() [分支1描述]
    │   ├── SubStep1 [子步骤描述]
    │   ├── SubStep2 [子步骤描述]
    │   └── 返回 Branch1Result
    ├── Branch2.Condition() [分支2描述]
    │   ├── SubStep3 [子步骤描述]
    │   └── 返回 Branch2Result
    └── 返回 FinalResult
```

### 2. 流向符号

| 符号  | 含义              | 示例                |
| ----- | ----------------- | ------------------- |
| `↓`   | 顺序执行          | `Step1 → Step2`     |
| `├──` | 分支开始          | `├── Condition1`    |
| `└──` | 分支结束/最后分支 | `└── FinalStep`     |
| `→`   | 方法调用结果      | `Method() → Result` |

### 3. 层级标识

| 标识                  | 含义       | 颜色 |
| --------------------- | ---------- | ---- |
| `[Application 层]`    | 应用服务层 | 蓝色 |
| `[Domain 层]`         | 领域服务层 | 绿色 |
| `[Infrastructure 层]` | 基础设施层 | 橙色 |

---

## 转换步骤

### 前提条件
**必须先完成**：
- Domain 层实体、值对象、领域服务设计
- Application 层应用服务、命令、查询设计
- 聚合和仓储接口定义

### 第一步：基于应用服务识别入口点

**输入**：Application 层设计文档

**从应用服务开始构建流程**：
```
# 从 Application 层应用服务开始
用户输入消息
    ↓
[Application 层] OrderApplicationService.PlaceOrder(cmd)
    ↓
[Domain 层] OrderAggregate.Place()  # 调用领域对象
```

### 第二步：基于领域设计展开详细调用链

**方法**：基于已完成的 Domain 层设计，为每个步骤添加：
- ✅ **具体的方法调用**（来自领域服务设计）
- ✅ **参数信息**（来自命令/查询对象设计）
- ✅ **返回值**（来自领域对象设计）
- ✅ **内部处理逻辑**（来自聚合和实体设计）

**示例**：
```
Planning.GenerateTODOTree(message, conversationID)
    ├── WorkProgressTracker.UpdateStage(StagePlanning, "正在生成任务规划")
    ├── 通过 ContextManager 获取 KnowledgeTree（包含规则）
    │   ├── ContextManager.Query(ctx, conversationID, &ContextQuery{
    │   │       Type: ContextTypeKOT,
    │   │   })
    │   ├── ContextManager 内部：
    │   │   ├── 根据 conversationID 获取 KnowledgeTree
    │   │   │   knowledgeTree := knowledgeTreeRepo.FindByConversationID(ctx, conversationID)
    │   │   └── 返回 KOTContext（包含 KnowledgeTree 上下文）
    │   └── 从 KOTContext 获取 KnowledgeTree
    ├── 通过工具调用获取规则（可选）
    │   ├── NodeExe.ChatWithTools() [工具调用]
    │   │   ├── 工具调用：get_rules(message)
    │   │   │   └── 返回相关规则（添加到 KnowledgeTree）
    │   │   └── 更新 KnowledgeTree.Rules
    │   └── 设置 RootProblemID
    ├── 从 KnowledgeTree 获取规则
    ├── 构建规划上下文（从 KnowledgeTree 获取规则）
    ├── 构建 Prompt（规则已注入）
    ├── PlanningAdapter.GeneratePlanWithRules() [多轮 chatWithTools]
    │   ├── 内部调用 LLM.ChatWithTools() 进行多轮对话
    │   │   ├── ToolDecision：LLM 决定使用哪些工具
    │   │   ├── 工具调用执行（如 query_knowledge_tree）
    │   │   └── 继续多轮对话直到 LLM 给出最终规划结果
    │   └── 返回规划结果（TODOPlan）
    └── 解析规划结果 → TODOTree
```

### 第三步：添加分支和条件逻辑

**识别分支点**：
- 条件判断（if-else）
- 异常处理
- 并行执行
- 循环处理

**分支表示**：
```
├── 如果是复杂任务（processComplexTask）：
│   ├── WorkProgressTracker.UpdateStage(StagePlanning, "开始规划任务")
│   └── Planning.GenerateTODOTree(message, conversationID)
│       └── [详细子流程...]
│
└── 如果是简单对话（processChat）：
    └── Chat.HandleChat(conversationID) [Chat 模块处理]
```

### 第四步：添加技术实现细节

**包含信息**：
- 具体的数据结构
- 方法签名和参数
- 返回值类型
- 错误处理
- 状态更新
- 数据持久化

**示例**：
```go
// 方法调用细节
ContextManager.Query(ctx, conversationID, &ContextQuery{
    Type: ContextTypeKOT,
    ProblemID: "",
    Level: 1,
    Options: &QueryOptions{
        MaxResults: 10,
        IncludeResults: true,
        IncludeMessages: true,
    },
})

// 返回值处理
返回 KOTContext（包含 KnowledgeTree 上下文）
```

---

## 展示层级和粒度控制

### 1. 顶级流程（概述）

```
用户输入消息
    ↓
[Application 层] Agent.ProcessMessage()
    ↓
[Domain 层] ConversationMessageProcessor.ProcessMessage()
    ├── CommandInChat.ProcessCommand() [命令处理]
    ├── Conversation.RouteMessage() [消息路由]
    └── 返回 MessageProcessingDecision
    ↓
[Domain 层] ConversationOrchestrator.ProcessConversation()
    ├── IntentChat → processChat() [简单对话处理]
    └── IntentPlan → processComplexTask() [复杂任务处理]
```

### 2. 中级流程（关键路径）

```
Planning.GenerateTODOTree(message, conversationID)
    ├── 获取 KnowledgeTree（包含规则）
    ├── 工具调用获取规则（可选）
    ├── 构建规划上下文
    ├── 生成规划结果
    └── 解析为 TODOTree
```

### 3. 详细流程（完整实现）

```
Planning.GenerateTODOTree(message, conversationID)
    ├── WorkProgressTracker.UpdateStage(StagePlanning, "正在生成任务规划")
    ├── 通过 ContextManager 获取 KnowledgeTree
    │   ├── ContextManager.Query(ctx, conversationID, &ContextQuery{Type: ContextTypeKOT})
    │   └── 返回 KOTContext
    ├── 通过工具调用获取规则（可选）
    │   ├── NodeExe.ChatWithTools() [工具调用]
    │   └── 更新 KnowledgeTree.Rules
    ├── 从 KnowledgeTree 获取规则
    ├── 构建规划上下文
    ├── 构建 Prompt（规则已注入）
    ├── PlanningAdapter.GeneratePlanWithRules() [多轮 chatWithTools]
    │   ├── ToolDecision：决定使用哪些工具
    │   ├── 工具调用执行
    │   └── 返回规划结果
    └── 解析规划结果 → TODOTree
```

---

## 最佳实践

### 1. 层级控制

**原则**：根据受众和目的选择合适的展示深度

| 受众     | 目的         | 建议层级 |
| -------- | ------------ | -------- |
| 产品经理 | 理解业务流程 | 顶级流程 |
| 架构师   | 了解系统设计 | 中级流程 |
| 开发人员 | 实现功能     | 详细流程 |
| 测试人员 | 验证逻辑     | 详细流程 |

### 2. 一致性保证

**命名规范**：
- 方法名使用 PascalCase：`GenerateTODOTree()`
- 参数使用 camelCase：`conversationID`
- 数据结构明确标注：`&ContextQuery{...}`
- 返回值描述清晰：`返回 KOTContext`

**格式规范**：
- 缩进使用4个空格
- 分支使用 `├──` 和 `└──`
- 注释使用 `[描述]` 格式
- 代码块使用 ````go` 标记

### 3. 可维护性

**更新原则**：
- 代码变更时同步更新流程图
- 定期review流程图的准确性
- 为复杂分支添加索引引用

**文档管理**：
- 流程图与代码保持同步
- 版本控制流程图变更
- 建立流程图的变更日志

---

## 工具和模板

### 1. 流程图生成工具

**推荐工具**：
- VS Code + Markdown Preview
- Draw.io (在线绘图)
- PlantUML (文本生成图表)

### 2. 标准模板

**完整流程模板**（基于已完成功能设计）：
```markdown
## [模块名称]代码调用流程

### 概述

[简要描述基于已完成功能设计的流程目的和范围]

**核心设计原则**：
1. [基于 Domain 层设计的原则1]
2. [基于 Application 层设计的原则2]
3. [基于限界上下文设计的原则3]

---

### 整体流程图

```
用户输入消息
    ↓
[Application 层] ApplicationService.MethodName(cmd)  // 已设计的应用服务
    ↓
[Domain 层] DomainService.ProcessRequest()  // 已设计的领域服务
    ├── Branch1.Condition() [基于领域逻辑的分支1]
    │   ├── SubStep1 [调用已设计的领域对象方法]
    │   ├── SubStep2 [调用已设计的仓储接口]
    │   └── 返回 Branch1Result
    ├── Branch2.Condition() [基于领域逻辑的分支2]
    │   ├── SubStep3 [调用已设计的领域对象方法]
    │   └── 返回 Branch2Result
    └── 返回 FinalResult
```

---

### 详细流程分析

#### 阶段 1：应用层入口处理

##### 1.1 ApplicationService.MethodName()

**位置**：`internal/modules/[module]/application/service.go` （已设计）

**职责**：
- 接收用户输入并转换为命令对象
- 参数验证（基于已设计的验证规则）
- 调用领域服务（基于已设计的领域服务接口）

**详细流程**：
```
ApplicationService.MethodName(cmd)  // cmd 是已设计的命令对象
    ↓
1. 参数验证（基于已设计的验证规则）
    ├── 必填字段检查
    ├── 数据格式验证
    └── 业务规则校验
    ↓
2. 调用领域服务（基于已设计的领域服务接口）
    DomainService.Process(cmd)
    ↓
3. 返回结果（基于已设计的 DTO）
    ├── 成功：返回已设计的成功 DTO
    └── 失败：返回错误信息
```

---

### 关键数据流

#### 1. [数据流名称]

**描述**：[基于已设计的数据结构和接口]

```
[数据源] → [处理步骤1 - 调用已设计的接口] → [处理步骤2 - 调用已设计的领域对象] → [数据目的地]
```

#### 2. [数据流名称]

**描述**：[基于已设计的仓储和实体]

```
[数据源] → [处理步骤 - 调用已设计的仓储] → [数据目的地]
```

---

### 设计一致性验证

#### Domain 层验证
- [ ] 实体方法调用与领域设计一致
- [ ] 值对象使用与设计一致
- [ ] 领域服务接口调用正确
- [ ] 聚合边界遵守设计约束

#### Application 层验证
- [ ] 命令/查询对象使用正确
- [ ] DTO 返回结构符合设计
- [ ] 事务边界设置合理
- [ ] 异常处理符合设计

#### Infrastructure 层验证
- [ ] 仓储实现调用正确
- [ ] 外部服务适配器使用正确
- [ ] 技术组件集成符合设计

---

### 关键设计决策回顾

#### 1. [已做出的设计决策名称]

**决策**：[回顾已做出的决策内容]

**验证**：
- [ ] 当前流程图是否正确体现了此决策
- [ ] 实现是否遵循了此决策
- [ ] 是否需要调整此决策

#### 2. [已做出的设计决策名称]

**决策**：[回顾已做出的决策内容]

**验证**：
- [ ] 当前流程图是否正确体现了此决策
- [ ] 实现是否遵循了此决策
- [ ] 是否需要调整此决策

---

## 检查清单

- [ ] 流程图与已完成的 Domain/Application 层设计一致
- [ ] 所有已设计的接口和方法都被正确调用
- [ ] 技术细节准确反映已设计的实现方案
- [ ] 文档结构清晰易读，便于开发实现

---

## 下一步

[下一步工作指引 - 通常是开始编码实现或进一步验证设计]
```

---

## 质量检查清单

### 流程图质量检查
- [ ] 流程图与实际代码实现一致
- [ ] 所有关键路径和分支已覆盖
- [ ] 技术细节准确（方法名、参数、返回值）
- [ ] 层级标识正确（Application/Domain/Infrastructure）

### 文档质量检查
- [ ] 格式规范统一（缩进、符号、对齐）
- [ ] 命名一致性（方法名、变量名、类型名）
- [ ] 注释清晰准确（[描述]格式）
- [ ] 可读性良好（逻辑清晰、层次分明）

### 维护性检查
- [ ] 文档与代码同步机制
- [ ] 变更追踪和版本控制
- [ ] 定期review和更新机制
- [ ] 跨团队协作支持

---

## 参考示例

### 示例1：简单业务流程

```
用户提交订单
    ↓
[Application 层] OrderService.PlaceOrder()
    ↓
[Domain 层] OrderAggregate.PlaceOrder()
    ├── 验证订单数据
    │   ├── 检查商品存在性
    │   ├── 验证库存充足
    │   └── 计算订单金额
    ├── 创建订单实体
    │   ├── 生成订单号
    │   ├── 设置订单状态
    │   └── 保存订单数据
    ├── 扣减库存
    │   └── 更新商品库存
    └── 发送确认邮件
        └── 调用邮件服务
```

### 示例2：复杂业务流程

```
用户发起转账
    ↓
[Application 层] TransferService.InitiateTransfer()
    ↓
[Domain 层] TransferService.ProcessTransfer()
    ├── 验证转账请求
    │   ├── 检查账户存在
    │   ├── 验证余额充足
    │   └── 检查转账限额
    ├── 如果是实时转账：
    │   ├── 执行实时转账
    │   │   ├── 扣减转出账户
    │   │   ├── 增加转入账户
    │   │   └── 生成交易记录
    │   └── 发送转账通知
    ├── 如果是预约转账：
    │   ├── 创建预约任务
    │   │   ├── 设置执行时间
    │   │   ├── 保存预约信息
    │   │   └── 安排定时执行
    │   └── 返回预约确认
    └── 返回转账结果
```

---

## 总结

**代码流程图是 DDD 设计验证和实现指导的核心工具**，它能够：

1. **验证设计完整性**：确保 Domain 层和 Application 层设计相互配合
2. **提供完整的技术视图**：从应用层到基础设施层的完整调用链
3. **支持多层次理解**：不同受众可以选择合适的查看深度
4. **保证实现一致性**：流程图与代码实现保持同步
5. **促进团队协作**：清晰的技术文档便于跨团队沟通
6. **支撑质量保证**：详细的流程文档支持测试和维护

**重要提醒**：此步骤必须在 Domain 层和 Application 层设计完成后进行，它是设计验证而非设计生成的关键环节。

通过遵循本文档的规范和最佳实践，可以创建出高质量、可维护的树状流程图文档，用于指导代码实现和验证设计正确性。
