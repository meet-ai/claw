---
alwaysApply: false
---
# DDD 第七阶段：开发实现 — TDD 指南

## 定位

本文档承接**战略设计 → 战术设计（领域建模）**的产出，作为「设计→实现」的衔接，指导如何用 TDD 将领域模型和用例落成可测试、可维护的代码。红-绿-重构循环与 DDD 各层落点见 **`ddd-cleancode-tdd.mdc`**。

## 关键逻辑（总览）

| 维度 | 要点 |
|------|------|
| **输入** | 行为归属、业务规则、用例/应用层边界、聚合边界 → 决定先写哪些失败测试。 |
| **流程** | AC（Given-When-Then）→ 写失败测试（红）→ 最简实现（绿）→ 重构；业务规则优先，测试=规则可执行形式。 |
| **规则↔测试** | 每条 AC 至少一个测试；组合规则覆盖各分支；测试名体现规则。 |
| **完整性** | 覆盖率+变异测试、场景遍历（正向/异常/边界/组合）、规则清单、领域专家+BDD 活文档、历史缺陷。 |
| **重构与纯洁性** | 全量相关测试必跑；领域层通过端口依赖、不依赖基础设施；难单测则考虑下沉或接口隔离。 |
| **模型演化** | 测试暴露坏味道→调整模型（职责拆分、值对象、聚合边界、领域服务、规范）；重构后全量测试，保持规则-测试可追溯。 |

## 输入从哪里来

| 建模产出                   | 文档来源                                 | 在 TDD 中的用法                                     |
| -------------------------- | ---------------------------------------- | --------------------------------------------------- |
| 行为归属（谁负责哪个动词） | `ddd-5-2-3-behavior-allocation.mdc`      | 为每个分配给实体/领域服务的行为编写对应单元测试     |
| 业务规则与不变式           | `ddd-5-2-4-rule-modeling.mdc`            | 每条规则 → 至少一个测试用例，测试名体现规则         |
| 用例与应用层边界           | `ddd-6-1-usecase-2-applayer.mdc`         | 为每个用例写应用层集成测试（Mock 领域），再实现编排 |
| 聚合与事务边界             | `ddd-5-2-2-aggregate-in-transaction.mdc` | 测试只通过聚合根改状态，验证一致性                  |

基于上述产出编写「第一个失败的测试」，再红-绿-重构实现。

## 从验收条件到测试再到领域代码（示例流程）

1. **验收条件（AC）**：当用户输入包含天气关键词时，系统应识别为「天气」意图。
2. **写失败测试（红）**：测试方法名直接对应 AC，如 `shouldRecognizeWeatherIntentWhenInputContainsWeatherKeywords`；Given 输入句子，When 调用 `IntentClassifier.classify(...)`，Then 断言意图类型为 weather。此时尚未实现，测试必红。
3. **最简实现（绿）**：创建 `IntentClassifier`，内部 if 包含「天气」则返回 weather，否则 unknown；测试变绿。
4. **重构**：抽取关键词配置、增加更多 AC 对应测试，保持领域层无外部依赖（纯洁性）。

要点：**业务规则 first** — 先有 AC，再写测试表达规则，最后实现；测试是业务规则的可执行形式。

## 规则捕获的来源：从用户故事到验收条件

规则分析的起点是用户故事及其验收条件，每个验收条件即一条具体业务规则。

### 1.1 用户故事拆分与 INVEST 原则

确保用户故事：Independent（独立）、Negotiable（可协商）、Valuable（有价值）、Estimable（可估算）、Small（小）、Testable（可测试）。故事过大易遗漏规则，应拆成多个小故事，每个对应一组明确验收条件。

### 1.2 验收条件编写技巧

- 使用 **Given-When-Then** 格式，例如：
  - 场景：用户输入包含天气关键词
  - Given 用户发送消息「今天天气怎么样」
  - When 系统处理消息
  - Then 应返回天气相关回复
- 覆盖正向与反向：正常流程 + 异常、边界、可选路径。
- 与领域专家共同评审，避免业务理解偏差。

### 1.3 示例映射（Example Mapping）

- 用户故事 → 黄色卡片；规则（验收条件）→ 蓝色；例子（具体数据）→ 绿色；待澄清问题 → 红色。便于快速发现遗漏规则和边界。

## 如何知道自己是否全部分析出来了？

无法 100% 保证，可通过以下手段提高覆盖率：

### 2.1 测试覆盖率与变异测试

- **代码覆盖率**（行/分支，如 JaCoCo）：发现未被执行到的代码；高覆盖率不等于规则完整。
- **变异测试**：对代码做小改动（变异），若测试未失败，说明测试可能不够强。

### 2.2 业务场景遍历

- 正向路径、替代路径、异常路径、边界值（如 0、最大、负数）、组合场景（多规则同时生效）。列出输入与状态组合，检查是否有对应测试。

### 2.3 领域专家与 BDD 活文档

- 定期向领域专家演示，请其补充场景或疑问。
- BDD 活文档让业务方看到测试描述并确认是否符合预期。

### 2.4 历史缺陷与规则清单

- 回顾历史缺陷中属于规则遗漏的，纳入新项目规则分析清单。
- **规则清单（Checklist）** 示例：创建/更新/删除规则、状态转换、计算规则、权限规则、约束规则、触发规则等；分析每个用户故事时逐项对照，减少遗漏。

## 从规则到测试：TDD 中的映射

每条验收条件至少对应一个测试；组合规则需覆盖各分支组合。示例：

- 规则：当用户输入包含「天气」时，系统返回天气回复。
- 测试方法名体现规则，如 `shouldReturnWeatherReplyWhenInputContainsWeatherKeyword`；Given 输入，When 调用领域/应用服务，Then 断言结果。
- 组合规则（如「VIP 且订单金额>100 则免运费」）需覆盖：非 VIP 且>100、VIP 且≤100、VIP 且>100 等用例。

## 迭代验证：规则分析不是一次性的

- 第一次迭代：基于用户故事与验收条件写出核心测试。
- 后续迭代：通过测试失败（红）发现新规则或边界，补充测试与实现。
- 代码审查：检查未覆盖的业务场景。
- 用户反馈：上线后未预期场景转化为新规则与测试。

## 对应测试用例（与 docs/ddd.md 对齐）

以下用例按用户故事与业务规则编写，采用 Given-When-Then，测试方法名体现规则。

### 按用户故事

**US-01 发送消息并得到回复**

| 场景               | Given                                          | When                                  | Then                         | 建议测试方法                                                                 |
| ------------------ | ---------------------------------------------- | ------------------------------------- | ---------------------------- | ---------------------------------------------------------------------------- |
| 输入合法走对话分支 | 会话存在、输入非空且长度合法、意图=Chat/simple | ProcessConversation                   | 返回一条助理回复并追加到会话 | processConversation_shouldAppendAssistantReplyWhenIntentIsChatAndSimple      |
| 输入合法走执行分支 | 会话存在、输入合法、意图=Execute/complex       | ProcessConversation                   | 经规划→图执行后返回结果      | processConversation_shouldReturnExecutionResultWhenIntentIsExecuteAndComplex |
| 输入不合法         | 输入为空或超长或非法字符                       | ProcessConversation / 验证入口        | 返回验证错误，不写会话       | messageValidator_shouldRejectEmptyOrInvalidInput                             |
| 意图不明           | 意图置信度低或无法分类                         | ClassifyIntent 或 ProcessConversation | 按 Chat 处理并可提示澄清     | intentClassifier_shouldFallbackToChatWhenIntentUnclear                       |

**US-02 创建新会话**

| 场景     | Given  | When               | Then                       | 建议测试方法                                                 |
| -------- | ------ | ------------------ | -------------------------- | ------------------------------------------------------------ |
| 创建成功 | 无前置 | CreateConversation | 返回新会话且 messages 为空 | createConversation_shouldReturnConversationWithEmptyMessages |

**US-03 清空会话**

| 场景     | Given                | When              | Then                       | 建议测试方法                                 |
| -------- | -------------------- | ----------------- | -------------------------- | -------------------------------------------- |
| 清空成功 | 会话存在且有多条消息 | ClearConversation | 该会话 messages 为空或重置 | clearConversation_shouldResetMessagesToEmpty |

**US-04 区分简单/复杂并路由**

| 场景             | Given                                 | When     | Then           | 建议测试方法                              |
| ---------------- | ------------------------------------- | -------- | -------------- | ----------------------------------------- |
| simple 路由对话  | 意图 type=Chat、complexity=simple     | 路由决策 | 走对话分支     | routing_shouldRouteToChatWhenSimple       |
| complex 路由执行 | 意图 type=Execute、complexity=complex | 路由决策 | 走规划与图执行 | routing_shouldRouteToExecutionWhenComplex |

**US-05 / US-06 异常与失败**

| 场景               | Given               | When                            | Then                                | 建议测试方法                                           |
| ------------------ | ------------------- | ------------------------------- | ----------------------------------- | ------------------------------------------------------ |
| 规划失败           | 目标/上下文可用     | GeneratePlan                    | 返回明确错误、建议简化或重述        | generatePlan_shouldReturnErrorWhenPlanFails            |
| 图构建失败（成环） | TODOPlan 中依赖成环 | BuildGraphFromPlan              | 返回依赖错误、不执行图              | buildGraph_shouldFailWhenDependenciesCycle             |
| 节点执行失败       | 某节点 LLM/工具失败 | ExecuteNode 或 ExecuteTaskGraph | 节点标记 Failed，图按策略继续或终止 | executeNode_shouldMarkFailedAndContinueOrAbortByPolicy |

### 按前置/后置/例外（PRE/POST/EXC）

| ID      | 条件类型 | Given-When-Then 要点                                               | 建议测试方法                                                      |
| ------- | -------- | ------------------------------------------------------------------ | ----------------------------------------------------------------- |
| PRE-01  | 前置     | Given 空/超长/非法输入 When 验证 Then 拒绝                         | messageValidator_shouldRejectWhenInputInvalid                     |
| PRE-02  | 前置     | Given 不存在的 sessionId When 发消息 Then 拒绝或先创建             | processConversation_shouldRequireExistingSessionWhenSessionScoped |
| PRE-03  | 前置     | Given 规则/知识树不可用 When GeneratePlan Then 失败或降级          | generatePlan_shouldFailOrDegradeWhenContextUnavailable            |
| PRE-04  | 前置     | Given 图未构建或已有环 When ExecuteTaskGraph Then 不执行           | executeTaskGraph_shouldNotRunWhenGraphNotBuiltOrHasCycle          |
| POST-01 | 后置     | Given 对话分支成功 When 完成 Then 会话中多一条助理消息             | handleChat_shouldAppendOneAssistantMessage                        |
| POST-02 | 后置     | Given 图执行完成 When 完成 Then 所有节点为 Completed 或 Failed     | executeTaskGraph_shouldLeaveAllNodesInTerminalState               |
| POST-03 | 后置     | Given 启用总结且执行完成 When GenerateSummary Then 返回总结内容    | generateSummary_shouldReturnSummaryWhenEnabled                    |
| EXC-01  | 例外     | 同 PRE-01                                                          | 见 PRE-01                                                         |
| EXC-02  | 例外     | Given 意图不清晰 When 分类 Then 默认 Chat + 可提示澄清             | intentClassifier_shouldDefaultToChatWhenUnclear                   |
| EXC-03  | 例外     | Given 规划失败 When 返回 Then 错误信息+建议                        | generatePlan_shouldReturnErrorAndSuggestion                       |
| EXC-04  | 例外     | Given 依赖成环 When 构建图 Then 返回依赖错误                       | buildGraph_shouldReturnErrorWhenCycleDetected                     |
| EXC-05  | 例外     | Given 节点执行异常 When 处理 Then 节点 Failed、图策略决定继续/终止 | executeNode_shouldSetFailedAndApplyPolicy                         |

## 规则-测试追踪矩阵

与 **docs/ddd.md** 中业务规则（BR-*）、前置/后置/例外（PRE/POST/EXC）对应，便于追踪完整性：

| 规则ID       | 规则描述                                   | 来源            | 测试类                                 | 测试方法（建议）                             | 状态 |
| ------------ | ------------------------------------------ | --------------- | -------------------------------------- | -------------------------------------------- | ---- |
| BR-INTENT-01 | 任务类型仅限 Query/Chat/Execute            | US-04           | IntentTest 或 IntentClassifierTest     | shouldRestrictTypeToQueryChatExecute         | [ ]  |
| BR-INTENT-02 | 复杂度仅限 simple/complex                  | US-04           | IntentTest 或 规划输入测试             | shouldRestrictComplexityToSimpleComplex      | [ ]  |
| BR-ROUTE-01  | simple→对话/直接执行；complex→规划与图执行 | US-01, US-04    | RoutingTest 或 ProcessConversationTest | shouldRouteSimpleToChatAndComplexToExecution | [ ]  |
| BR-ROUTE-02  | 意图不清晰时默认 Chat 并可提示澄清         | US-05           | IntentClassifierTest                   | shouldDefaultToChatWhenIntentUnclear         | [ ]  |
| BR-GRAPH-01  | 执行图无环                                 | US-01 执行分支  | ExecutionGraphTest                     | shouldRejectOrDetectCycle                    | [ ]  |
| BR-GRAPH-02  | 节点按依赖顺序执行                         | US-01           | GraphExecutorServiceTest               | shouldExecuteOnlyWhenDependenciesTerminal    | [ ]  |
| BR-STATE-01  | 节点 Pending→Running→Completed             | US-01           | TaskNodeTest 或 NodeStateTest          | shouldTransitionPendingRunningCompleted      | [ ]  |
| BR-STATE-02  | 节点 Pending/Running→Failed                | US-06           | TaskNodeTest 或 NodeStateTest          | shouldTransitionToFailedOnException          | [ ]  |
| BR-CONV-01   | 会话存在时消息顺序可追加                   | US-01           | ConversationTest                       | shouldAppendMessagesInOrder                  | [ ]  |
| BR-CONV-02   | 新建会话时 messages 为空                   | US-02           | ConversationTest                       | shouldHaveEmptyMessagesAfterCreate           | [ ]  |
| BR-CONV-03   | 清空会话后 messages 重置为空               | US-03           | ConversationTest                       | shouldHaveEmptyMessagesAfterClear            | [ ]  |
| BR-PLAN-01   | 规划含 goal、tasks、dependencies 引用有效  | US-01           | TODOPlanTest 或 PlanGeneratorTest      | shouldProduceValidPlanWithGoalAndTasks       | [ ]  |
| BR-VAL-01    | 用户输入长度与字符合法                     | US-01           | MessageValidatorTest                   | shouldRejectOverLengthOrInvalidChars         | [ ]  |
| PRE-01～04   | 前置条件                                   | US-01 等        | 见上表「按前置/后置/例外」             | 见上表                                       | [ ]  |
| POST-01～03  | 后置条件                                   | US-01, US-02 等 | 同上                                   | 同上                                         | [ ]  |
| EXC-01～05   | 例外处理                                   | US-05, US-06    | 同上                                   | 同上                                         | [ ]  |

当所有规则都有对应测试时，即形成可追溯的规则-测试映射。

## 重构阶段与领域纯洁性

- 重构时**始终跑全量相关测试**，保证行为不变。
- **领域层**不依赖基础设施（DB、HTTP、配置 IO）：通过端口接口依赖，测试时用内存实现或 Mock，这样领域逻辑可单测、易重构。
- 若发现某段逻辑依赖外部或难以单测，优先考虑是否应下沉到基础设施层或通过接口隔离，而不是在领域内写死实现。

## 开发追踪（TODO 列表）

按限界上下文或用户故事分组，每项任务与「红-绿-重构」对齐。**具体测试用例与建议方法名**见上文「对应测试用例」与「规则-测试追踪矩阵」（与 docs/ddd.md 的 US-*、BR-*、PRE/POST/EXC 一致）。

```markdown
## 限界上下文：对话
### 意图识别
- [ ] 测试：BR-ROUTE-02 意图不明默认 Chat → messageValidator_shouldRejectWhenInputInvalid → 红
- [ ] 实现：IntentClassifier 最简实现 → 绿
- [ ] 重构：抽取关键词配置，补 BR-INTENT-01/02 测试
```

更完整的 Todo 结构示例见 **`ddd-cleancode-tdd.mdc`** 第 6 节「建立追踪文档」。

## 与文档体系的衔接

- **战略/战术设计**（ddd-3-*、ddd-5-*）→ 产出限界上下文、聚合、实体、值对象、行为归属、规则。
- **用例到应用层**（ddd-6-1）→ 产出应用服务接口与 DTO。
- **本文档 + ddd-cleancode-tdd** → 从上述产出出发，用 TDD 实现领域层与应用层，并保持可追溯（AC↔测试↔实现）。

后续若补充测试策略、集成测试规范，可继续扩展为 ddd-7-4-* 等。

## 通过测试驱动领域模型演化

### TDD 循环与模型

- **红**：新需求 → 新测试（常暴露缺失规则或概念）。
- **绿**：最简实现。
- **重构**：模型完善主要发生在此；新概念/新类型的引入多始于红阶段。

### 测试反馈 → 模型改进

| 测试暴露的现象 | 可能的模型问题 | 改进措施 |
|----------------|----------------|----------|
| 需要大量 Mock 或准备数据 | 职责过重 | 拆成领域服务或实体 |
| 多处相同条件判断 | 规则分散 | 抽到值对象或规范类 |
| 某概念频繁出现 | 未显式建模 | 新建值对象或实体 |
| 依赖关系复杂 | 聚合边界不清 | 重划聚合根与边界 |
| 代码难以理解 | 命名/语义不清 | 引入通用语言、重构命名 |
| 测试脆弱、易因实现改动失败 | 测了实现细节 | 只测公共行为与结果 |

### 从测试到模型完善的步骤

1. **绿**：跑全量测试，确保全过再改。
2. **审视**：对照规则清单/行为矩阵，看已覆盖与未覆盖规则。
3. **红**：为下一条规则写失败测试（方法名体现规则）。
4. **绿**：最简实现通过。
5. **重构**：用 DDD 战术完善模型（规则策略、值对象、聚合、领域服务、规范），再跑全量测试。
6. **重复**：继续下一条规则。

### 重构时应用的 DDD 战术

- **值对象**：一组相关属性频繁出现 → 封装为值对象。
- **聚合边界**：多实体需一致修改 → 划入同一聚合，明确聚合根。
- **领域服务**：操作跨多领域对象且不属于任一实体 → 领域服务。
- **规范（Specification）**：复杂布尔条件 → 用规范封装。

### 同步与原则

- 每次重构后跑全量测试；失败则回退或修正。
- 测试代码重复或难读时也可重构测试，保持覆盖不变。
- 规则清单 ↔ 测试 ↔ 实现 可追溯，模型在测试引导下演进。

