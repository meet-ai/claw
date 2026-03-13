# 项目文档结构指南

**创建时间**：2025-01-27  
**最后更新**：2025-01-27  
**目的**：定义项目应包含的文档类型和结构，明确每个目录和文件的作用

---

## 📁 完整文档结构

```
docs/
├── README.md                          # 项目总览文档
│
├── ddd/                               # DDD 设计文档（核心）
│   ├── README.md                      # DDD 文档导航和阅读指南
│   ├── 00-对话进度/                   # 对话进度追踪
│   │   └── conversation-progress.md   # 当前对话进度记录
│   ├── 1-业务流程分析/                # 阶段0：业务流程分析
│   │   ├── 00-agent-task-execution-process.md  # Agent 任务执行完整流程
│   │   ├── 01-agent-message-processing-process.md  # 消息处理流程
│   │   ├── 02-conversation-orchestration-process.md  # 对话编排流程
│   │   ├── 03-planning-generation-process.md  # 规划生成流程
│   │   ├── 04-graph-execution-process.md  # 任务执行流程
│   │   └── 05-business-rules.md       # 核心业务规则清单
│   ├── 2-战略设计/                    # 阶段1：限界上下文设计（与 ddd-3-* 对应）
│   │   ├── 01-bounded-contexts-from-aggregates.md  # 限界上下文识别
│   │   ├── 02-context-relationships-analysis.md  # 上下文关系分析
│   │   ├── 03-context-dependency-design.md  # 上下文依赖设计
│   │   └── 04-ubiquitous-language.md  # 统一语言词汇表
│   ├── 3-领域建模分析/                # 阶段2：领域建模分析（与 ddd-5-* 对应）
│   │   ├── 01-domain-nouns-analysis.md  # 名词分析（实体、值对象）
│   │   ├── 02-domain-verbs-analysis.md  # 动词分析（命令、查询）
│   │   ├── 03-domain-aggregates-analysis.md  # 聚合分析（聚合边界、不变条件）
│   │   └── 04-domain-events-analysis.md  # 领域事件分析
│   ├── 4-战术设计/                    # 阶段3：聚合、实体、值对象设计
│   │   └── [context-name]/            # 每个限界上下文的设计文档
│   │       ├── 01-entities.md         # 实体定义
│   │       ├── 02-value-objects.md    # 值对象定义
│   │       ├── 02-application-services.md  # 应用服务设计
│   │       ├── 03-commands.md         # 命令对象定义
│   │       ├── 04-aggregates.md       # 聚合详细规格
│   │       ├── 05-domain-events.md    # 领域事件定义
│   │       ├── 06-domain-services.md  # 领域服务接口设计
│   │       ├── 08-interface-contracts.md  # 接口契约定义
│   │       └── 09-ports-interfaces.md # Ports 对外服务接口
│   ├── 5-实现准备/                    # 阶段4：实现准备（YAML流程定义）
│   │   ├── 00-main-process.agent-message-processing.yaml  # 主流程定义
│   │   └── sub-processes/             # 子流程定义
│   │       ├── 01-conversation-management.process.yaml
│   │       ├── 02-planning-management.process.yaml
│   │       └── 03-execution-management.process.yaml
│   ├── 6-代码设计/                    # 阶段5：代码实现设计
│   │   ├── 01-[context]-directory-structure.md  # 目录结构设计
│   │   ├── 02-[context]-implementation-checklist.md  # 实现检查清单
│   │   └── 03-[context]-code-implementation-design.md  # 代码实现设计
│   ├── 7-迁移计划/                    # 阶段6：迁移计划
│   │   ├── 01-migration-strategy.md   # 迁移策略
│   │   ├── 02-migration-phases.md     # 迁移阶段
│   │   └── 05-graph-service-event-driven-solution.md  # 事件驱动解决方案
│   ├── 8-架构演进与优化/              # 阶段7：架构优化计划
│   │   ├── 01-planning-architecture-optimization-plan.md  # Planning 模块优化计划
│   │   └── 02-graph-execution-architecture-optimization-plan.md  # Graph Execution 优化计划
│   └── issues/                        # DDD 设计过程中的复杂难题记录
│       ├── README.md                  # Issues 目录说明和模板
│       └── [问题编号]-[问题名称].md  # 具体问题的记录文档
│
├── business/                          # 业务知识文档（所有业务知识统一管理）
│   ├── README.md                      # 业务知识文档说明
│   ├── requirements/                  # 业务需求文档
│   │   ├── README.md                  # 需求文档索引
│   │   ├── user-stories.md            # 用户故事列表
│   │   ├── feature-requirements.md    # 功能需求详细说明
│   │   └── non-functional-requirements.md  # 非功能需求
│   ├── analysis/                      # 业务分析文档
│   │   ├── README.md                  # 分析文档索引
│   │   ├── market-analysis.md         # 市场分析
│   │   ├── competitor-analysis.md     # 竞品分析
│   │   └── business-value-analysis.md # 业务价值分析
│   ├── concepts/                      # 业务概念文档
│   │   ├── README.md                  # 概念文档索引
│   │   ├── domain-concepts.md         # 领域概念
│   │   ├── business-terms.md          # 业务术语
│   │   └── business-models.md         # 业务模型
│   ├── glossary/                      # 业务词汇表
│   │   ├── README.md                  # 词汇表索引
│   │   ├── security-glossary.md       # 安全领域词汇表
│   │   ├── aws-glossary.md            # AWS 相关词汇表
│   │   └── attack-chain-glossary.md   # 攻击链相关词汇表
│   └── agent/                         # Agent 业务知识文档（Agent 系统要处理的业务内容）
│       ├── guide.md                   # Agent 使用指南（业务知识说明）
│       ├── knowledge/                 # 知识库文档（攻击链知识、资产类型、攻击路径）
│       │   ├── reconnaissance/        # 侦察阶段攻击规则
│       │   │   └── [目标资产]/[源资产]-攻击详细.md  # 具体攻击路径文档
│       │   ├── initial-access/        # 初始访问阶段攻击规则
│       │   └── [其他阶段]/            # 其他攻击链阶段
│       ├── modules/                   # 模块调用流程文档（业务视角）
│       │   ├── planning/callflow.md   # Planning 模块调用流程
│       │   ├── knowledge/callflow.md  # Knowledge 模块调用流程
│       │   └── [其他模块]/callflow.md
│       └── rules/                     # 业务规则文档
│           └── [规则文档].md
│
├── development/                       # 开发文档（开发者指南和设计思路）
│   ├── README.md                      # 开发文档说明
│   ├── setup.md                       # 开发环境搭建指南
│   ├── coding-standards.md            # 编码规范
│   ├── testing.md                     # 测试指南
│   ├── contributing.md                # 贡献指南
│   ├── architecture.md                # 架构概述（非DDD，技术架构）
│   ├── design-decisions/              # 设计决策文档（记录"为什么这样选择"）
│   │   ├── README.md                  # 设计决策文档说明和模板
│   │   └── [问题名称]-design-decision.md  # 具体问题的设计决策
│   ├── problem-solving/               # 问题解决思路文档（记录"如何解决复杂问题"）
│   │   ├── README.md                  # 问题解决思路文档说明和模板
│   │   └── [问题名称]-problem-solving.md  # 具体问题的解决思路
│   ├── issues/                        # 问题追踪文档（记录"遇到的问题和思路"）
│   │   ├── README.md                  # 问题追踪文档说明和模板
│   │   └── [问题编号]-[问题名称].md  # 具体问题的追踪文档
│   └── architecture-notes/            # 架构设计思路文档（记录"如何设计架构"）
│       ├── README.md                  # 架构设计思路文档说明和模板
│       └── [模块名称]-architecture-notes.md  # 具体模块的架构设计思路
│
├── api/                               # API 文档（可选）
│   ├── REST-API.md                    # REST API 文档
│   ├── GraphQL-API.md                 # GraphQL API 文档（如有）
│   └── gRPC-API.md                    # gRPC API 文档（如有）
│
├── deployment/                        # 部署文档
│   ├── installation.md                # 安装指南
│   ├── configuration.md               # 配置说明
│   ├── deployment.md                  # 部署指南
│   └── troubleshooting.md             # 故障排查
│
├── user-guide/                        # 用户指南
│   ├── getting-started.md             # 快速开始
│   ├── features.md                    # 功能说明
│   ├── tutorials/                     # 教程
│   └── faq.md                         # 常见问题
│
└── [其他业务文档]                     # 项目特定文档
    ├── Agent业务知识文档与DDD文档区别说明.md  # Agent 文档与 DDD 文档的区别
    ├── 业务知识文档组织原则.md        # 业务知识文档组织原则
    └── [其他项目特定文档].md
```

---

## 📋 文档类型详细说明

### 1. DDD 设计文档（`docs/ddd/`）

**目的**：系统化的领域驱动设计文档，从业务流程到代码实现的完整映射

**核心作用**：
- 指导系统架构设计和代码实现
- 提供领域模型的完整设计
- 记录设计决策和架构演进

**目录结构说明**：

| 目录                | 作用                         | 主要文件                                               | 文件作用                                       |
| ------------------- | ---------------------------- | ------------------------------------------------------ | ---------------------------------------------- |
| `README.md`         | DDD 文档导航                 | -                                                      | 提供文档阅读指南和导航                         |
| `00-对话进度/`      | 对话进度追踪                 | `conversation-progress.md`                             | 记录当前对话进度，便于中断后继续               |
| `1-业务流程分析/`   | 业务流程分析                 | `00-agent-task-execution-process.md`                   | Agent 任务执行完整流程（从用户输入到任务总结） |
|                     |                              | `01-agent-message-processing-process.md`               | 消息处理主流程                                 |
|                     |                              | `02-conversation-orchestration-process.md`             | 对话编排流程                                   |
|                     |                              | `03-planning-generation-process.md`                    | 规划生成流程                                   |
|                     |                              | `04-graph-execution-process.md`                        | 任务执行流程                                   |
|                     |                              | `05-business-rules.md`                                 | 核心业务规则清单（BR-XXX-001格式）             |
| `2-战略设计/`       | 限界上下文设计               | `01-bounded-contexts-from-aggregates.md`               | 限界上下文识别和边界定义                       |
|                     |                              | `02-context-relationships-analysis.md`                 | 上下文关系分析（依赖关系）                     |
|                     |                              | `03-context-dependency-design.md`                      | 上下文依赖设计（接口契约）                     |
|                     |                              | `04-ubiquitous-language.md`                            | 统一语言词汇表（领域术语定义）                 |
| `3-领域建模分析/`   | 领域建模分析                 | `01-domain-nouns-analysis.md`                          | 名词分析（识别实体、值对象）                   |
|                     |                              | `02-domain-verbs-analysis.md`                          | 动词分析（识别命令、查询）                     |
|                     |                              | `03-domain-aggregates-analysis.md`                     | 聚合分析（识别聚合边界、不变条件）             |
|                     |                              | `04-domain-events-analysis.md`                         | 领域事件分析（识别领域事件）                   |
| `4-战术设计/`       | 聚合、实体、值对象设计       | `[context-name]/01-entities.md`                        | 实体定义（实体属性、方法）                     |
|                     |                              | `[context-name]/02-value-objects.md`                   | 值对象定义（值对象属性、验证规则）             |
|                     |                              | `[context-name]/02-application-services.md`            | 应用服务设计（用例编排）                       |
|                     |                              | `[context-name]/03-commands.md`                        | 命令对象定义（用例输入）                       |
|                     |                              | `[context-name]/04-aggregates.md`                      | 聚合详细规格（聚合根、不变条件）               |
|                     |                              | `[context-name]/05-domain-events.md`                   | 领域事件定义（事件结构、触发时机）             |
|                     |                              | `[context-name]/06-domain-services.md`                 | 领域服务接口设计（跨聚合业务逻辑）             |
|                     |                              | `[context-name]/08-interface-contracts.md`             | 接口契约定义（输入验证、输出格式、错误码）     |
|                     |                              | `[context-name]/09-ports-interfaces.md`                | Ports 对外服务接口（跨上下文接口）             |
| `5-实现准备/`       | 实现准备（YAML流程定义）     | `00-main-process.*.yaml`                               | 主流程定义（YAML格式）                         |
|                     |                              | `sub-processes/*.yaml`                                 | 子流程定义（各模块的流程）                     |
| `6-代码设计/`       | 代码实现设计                 | `01-[context]-directory-structure.md`                  | 目录结构设计（代码组织方式）                   |
|                     |                              | `02-[context]-implementation-checklist.md`             | 实现检查清单（编码前检查）                     |
|                     |                              | `03-[context]-code-implementation-design.md`           | 代码实现设计（领域模型到代码映射）             |
| `7-迁移计划/`       | 迁移计划                     | `01-migration-strategy.md`                             | 迁移策略（整体迁移方案）                       |
|                     |                              | `02-migration-phases.md`                               | 迁移阶段（分阶段迁移计划）                     |
|                     |                              | `05-graph-service-event-driven-solution.md`            | 事件驱动解决方案（具体迁移方案）               |
| `8-架构演进与优化/` | 架构优化计划                 | `01-planning-architecture-optimization-plan.md`        | Planning 模块架构优化计划                      |
|                     |                              | `02-graph-execution-architecture-optimization-plan.md` | Graph Execution 模块架构优化计划               |
| `issues/`           | DDD 设计过程中的复杂难题记录 | `README.md`                                            | Issues 目录说明和模板                          |
|                     |                              | `[问题编号]-[问题名称].md`                             | 具体问题的记录文档（DDD 设计过程中的复杂难题） |

**特点**：
- 结构化、系统化（按阶段组织）
- 遵循 DDD 方法论（从业务到代码的完整映射）
- 从业务流程到代码实现的完整设计

**详细说明**：参考 `docs/ddd/README.md`

---

### 2. 业务知识文档（`docs/business/`）

**目的**：统一管理所有业务知识文档（业务需求、业务分析、业务概念、业务词汇表、Agent 业务知识等）

**核心作用**：
- 记录业务需求和用户需求（作为 DDD 建模的输入材料）
- 支持业务决策和规划（市场分析、竞品分析等）
- 提供业务概念和词汇表（通用业务知识，与 DDD 统一语言区分）
- 为 Agent 系统提供业务知识支持（攻击链知识、资产类型等）

**与 DDD 文档的关系**：
- **`requirements/`**：业务需求是 DDD 建模的**输入材料**，DDD 文档中的业务流程分析基于这些需求
- **`analysis/`**：业务分析（市场、竞品）与 DDD 建模无关，主要用于业务决策支持
- **`concepts/`** 和 **`glossary/`**：通用业务概念和词汇表，与 DDD 统一语言的区别：
  - **`docs/business/concepts/` 和 `glossary/`**：**通用业务知识**（跨领域、跨项目，不特定于系统设计）
  - **`docs/ddd/2-战略设计/04-ubiquitous-language.md`**：**领域建模统一语言**（特定于当前系统的领域建模，用于指导系统设计）

**目录结构说明**：

| 目录            | 作用                               | 主要文件                         | 文件作用                                                                            |
| --------------- | ---------------------------------- | -------------------------------- | ----------------------------------------------------------------------------------- |
| `README.md`     | 业务知识文档说明                   | -                                | 业务知识文档的说明和索引                                                            |
| `requirements/` | 业务需求文档（DDD 建模的输入材料） | `README.md`                      | 需求文档索引                                                                        |
|                 |                                    | `user-stories.md`                | 用户故事列表（作为[角色]，我想要[功能]，以便于[价值]）                              |
|                 |                                    | `feature-requirements.md`        | 功能需求详细说明                                                                    |
|                 |                                    | `non-functional-requirements.md` | 非功能需求（性能、安全等）                                                          |
|                 | **与 DDD 文档关系**                |                                  | **业务需求是 DDD 建模的输入**，DDD 文档中的业务流程分析基于这些需求                 |
| `analysis/`     | 业务分析文档（业务决策支持）       | `README.md`                      | 分析文档索引                                                                        |
|                 |                                    | `market-analysis.md`             | 市场分析                                                                            |
|                 |                                    | `competitor-analysis.md`         | 竞品分析                                                                            |
|                 |                                    | `business-value-analysis.md`     | 业务价值分析                                                                        |
|                 | **与 DDD 文档关系**                |                                  | **与 DDD 建模无关**，主要用于业务决策支持                                           |
| `concepts/`     | 业务概念文档（通用业务知识）       | `README.md`                      | 概念文档索引                                                                        |
|                 |                                    | `domain-concepts.md`             | 领域概念（通用业务概念定义，不特定于系统设计）                                      |
|                 |                                    | `business-terms.md`              | 业务术语（通用业务术语说明，不特定于系统设计）                                      |
|                 |                                    | `business-models.md`             | 业务模型（通用业务模型描述，不特定于系统设计）                                      |
|                 | **与 DDD 文档关系**                |                                  | **通用业务知识**，与 DDD 统一语言区分（DDD 统一语言是特定于系统设计的领域建模语言） |
| `glossary/`     | 业务词汇表（通用业务词汇）         | `README.md`                      | 词汇表索引                                                                          |
|                 |                                    | `security-glossary.md`           | 安全领域词汇表（通用安全术语，跨领域、跨项目）                                      |
|                 |                                    | `aws-glossary.md`                | AWS 相关词汇表（通用 AWS 术语，跨领域、跨项目）                                     |
|                 |                                    | `attack-chain-glossary.md`       | 攻击链相关词汇表（通用攻击链术语，跨领域、跨项目）                                  |
|                 | **与 DDD 文档关系**                |                                  | **通用业务词汇**，与 DDD 统一语言区分（DDD 统一语言是特定于系统设计的领域建模语言） |
| `agent/`        | Agent 业务知识文档                 | `guide.md`                       | Agent 使用指南（业务知识说明，如"为什么 Organizations 不是 Initial Access 目标？"） |
|                 |                                    | `knowledge/`                     | 知识库文档（攻击链知识、资产类型、攻击路径）                                        |
|                 |                                    |                                  | `[阶段]/[目标资产]/[源资产]-攻击详细.md`                                            | 具体攻击路径文档（如"公开信息 → EC2实例"的攻击路径）   |
|                 |                                    |                                  | `reconnaissance/ec2-instance/public-info.md`                                        | 侦察阶段：从公开信息收集EC2实例信息的攻击路径          |
|                 |                                    |                                  | `initial-access/[目标资产]/[源资产]-攻击详细.md`                                    | 初始访问阶段的攻击路径                                 |
|                 |                                    | `modules/`                       | 模块调用流程文档（业务视角）                                                        |
|                 |                                    |                                  | `[模块名]/callflow.md`                                                              | 模块调用流程（业务视角，如 Planning 模块如何生成规划） |
|                 |                                    |                                  | `planning/callflow.md`                                                              | Planning 模块调用流程（业务视角）                      |
|                 |                                    |                                  | `knowledge/callflow.md`                                                             | Knowledge 模块调用流程（业务视角）                     |
|                 |                                    | `rules/`                         | 业务规则文档                                                                        |
|                 |                                    |                                  | `[规则文档].md`                                                                     | 业务规则说明（Agent 要遵循的业务规则）                 |

**特点**：
- **统一管理所有业务知识**：包括通用业务知识和 Agent 特定业务知识
- **分类清晰**：按用途分类（需求、分析、概念、词汇、Agent知识）
- **面向不同受众**：产品经理、业务分析师、业务专家、Agent 系统（LLM）

**业务知识文档的分类**：
- **通用业务知识**（`docs/business/requirements/`, `analysis/`, `concepts/`, `glossary/`）：业务需求、分析、概念、词汇
- **Agent 业务知识**（`docs/business/agent/`）：Agent 系统要处理的业务内容（攻击链知识、资产类型、攻击路径等）
- **领域建模知识**（`docs/ddd/`）：用于指导领域建模的业务知识（统一语言、业务规则、业务流程）

**与 DDD 文档的关系和区别**：

| 维度         | 业务知识文档（`docs/business/`）                                | DDD 文档（`docs/ddd/`）                              |
| ------------ | --------------------------------------------------------------- | ---------------------------------------------------- |
| **本质**     | **业务内容**（What）                                            | **系统设计**（How）                                  |
| **目的**     | 业务需求、分析、通用概念、词汇、Agent 知识                      | 系统设计和实现                                       |
| **内容**     | 需求、分析、通用概念、词汇、攻击链知识                          | 领域模型、接口设计、代码实现                         |
| **受众**     | 产品经理、业务分析师、业务专家、Agent 系统（LLM）               | 架构师、开发者                                       |
| **关系**     | 业务知识文档是 DDD 文档的**输入**（特别是 `requirements/`）     | DDD 文档基于业务知识文档进行**设计**                 |
| **重叠说明** | `concepts/` 和 `glossary/` 是**通用业务知识**（跨领域、跨项目） | DDD 统一语言是**领域建模语言**（特定于当前系统设计） |

**重叠部分说明**：
- **`docs/business/concepts/` 和 `glossary/`** vs **`docs/ddd/2-战略设计/04-ubiquitous-language.md`**：
  - `docs/business/concepts/` 和 `glossary/`：**通用业务概念和词汇**（跨领域、跨项目，不特定于系统设计）
  - `docs/ddd/2-战略设计/04-ubiquitous-language.md`：**领域建模统一语言**（特定于当前系统的领域建模，用于指导系统设计）
  - **示例区别**：
    - `docs/business/glossary/security-glossary.md`：通用安全术语（如"漏洞"、"攻击"的定义）
    - `docs/ddd/2-战略设计/04-ubiquitous-language.md`：系统设计中的术语（如"Conversation"、"TaskNode"的定义，包含"所属上下文"、"聚合根"等设计信息）

**详细说明**：参考 `docs/business/README.md` 和 `docs/业务知识文档组织原则.md`

---

### 4. 开发文档（`docs/development/`）

**目的**：开发者指南和设计思路文档

**核心作用**：
- 提供开发环境搭建和编码规范
- 记录设计思路和问题解决经验
- 支持知识传承和经验分享

**目录结构说明**：

| 目录                  | 作用             | 主要文件                                                   | 文件作用                                     |
| --------------------- | ---------------- | ---------------------------------------------------------- | -------------------------------------------- |
| `README.md`           | 开发文档说明     | -                                                          | 开发文档的说明和索引                         |
| 基础开发文档          | 基础开发指南     | `setup.md`                                                 | 开发环境搭建指南                             |
|                       |                  | `coding-standards.md`                                      | 编码规范（代码风格、命名规范等）             |
|                       |                  | `testing.md`                                               | 测试指南（单元测试、集成测试等）             |
|                       |                  | `contributing.md`                                          | 贡献指南（如何贡献代码）                     |
|                       |                  | `architecture.md`                                          | 架构概述（非DDD，技术架构）                  |
| `design-decisions/`   | 设计决策文档     | `README.md`                                                | 设计决策文档说明和模板                       |
|                       |                  | `[问题名称]-design-decision.md`                            | 具体问题的设计决策（记录"为什么这样选择"）   |
|                       |                  | 示例：`dependency-injection-framework-decision.md`         | 依赖注入框架选择决策                         |
|                       |                  | 示例：`event-driven-architecture-decision.md`              | 事件驱动架构设计决策                         |
| `problem-solving/`    | 问题解决思路文档 | `README.md`                                                | 问题解决思路文档说明和模板                   |
|                       |                  | `[问题名称]-problem-solving.md`                            | 具体问题的解决思路（记录"如何解决复杂问题"） |
|                       |                  | 示例：`graph-service-dependency-problem-solving.md`        | Graph Service 依赖问题解决                   |
|                       |                  | 示例：`performance-issue-investigation-problem-solving.md` | 性能问题排查                                 |
| `architecture-notes/` | 架构设计思路文档 | `README.md`                                                | 架构设计思路文档说明和模板                   |
|                       |                  | `[模块名称]-architecture-notes.md`                         | 具体模块的架构设计思路（记录"如何设计架构"） |
|                       |                  | 示例：`planning-module-architecture-notes.md`              | Planning 模块架构设计思路                    |
|                       |                  | 示例：`graph-execution-architecture-notes.md`              | Graph Execution 架构设计思路                 |
| `issues/`             | 问题追踪文档     | `README.md`                                                | 问题追踪文档说明和模板                       |
|                       |                  | `[问题编号]-[问题名称].md`                                 | 具体问题的追踪文档（记录"遇到的问题和思路"） |
|                       |                  | 示例：`001-graph-service-dependency-issue.md`              | Graph Service 依赖问题                       |
|                       |                  | 示例：`002-performance-optimization-issue.md`              | 性能优化问题                                 |

**特点**：
- 面向开发者
- 包含开发流程和规范
- **包含设计思路和问题解决经验**（便于知识传承和经验分享）

**设计思路文档说明**：
- **设计决策文档**：记录"为什么这样选择"（方案对比、权衡考虑、选择理由）
- **问题解决思路文档**：记录"如何解决复杂问题"（问题分析、解决思路、实施过程、经验总结）
- **架构设计思路文档**：记录"如何设计架构"（设计思路、关键决策、演进路径）
- **问题追踪文档**：记录"遇到的问题和思路"（问题描述、分析思路、解决方案、状态追踪）

**问题追踪文档 vs 问题解决思路文档**：
- **`issues/`**：轻量级问题追踪，记录问题的发现、分析思路、解决方案和状态（包括未解决、进行中、已解决）
- **`problem-solving/`**：详细的问题解决思路文档，记录复杂问题的完整解决过程（问题分析、根本原因、解决思路、实施过程、经验总结）

**详细说明**：参考 `docs/development/README.md`

---

### 5. API 文档（`docs/api/`）

**目的**：API 接口文档

**核心作用**：
- 为 API 使用者提供接口说明
- 包含请求/响应示例和错误码说明

**目录结构说明**：

| 文件             | 作用                                     |
| ---------------- | ---------------------------------------- |
| `REST-API.md`    | REST API 文档（接口定义、请求/响应示例） |
| `GraphQL-API.md` | GraphQL API 文档（如有）                 |
| `gRPC-API.md`    | gRPC API 文档（如有）                    |

**特点**：
- 面向 API 使用者
- 包含请求/响应示例
- 包含错误码说明

---

### 6. 部署文档（`docs/deployment/`）

**目的**：系统部署和运维文档

**核心作用**：
- 为运维人员提供部署和运维指南
- 包含详细的步骤说明和故障排查

**目录结构说明**：

| 文件                 | 作用                           |
| -------------------- | ------------------------------ |
| `installation.md`    | 安装指南（系统安装步骤）       |
| `configuration.md`   | 配置说明（配置文件说明）       |
| `deployment.md`      | 部署指南（部署流程和步骤）     |
| `troubleshooting.md` | 故障排查（常见问题和解决方案） |

**特点**：
- 面向运维人员
- 包含详细的步骤说明
- 包含常见问题解决方案

---

### 7. 用户指南（`docs/user-guide/`）

**目的**：最终用户使用指南

**核心作用**：
- 为最终用户提供使用指南
- 包含快速开始和功能说明

**目录结构说明**：

| 文件/目录            | 作用                     |
| -------------------- | ------------------------ |
| `getting-started.md` | 快速开始（用户入门指南） |
| `features.md`        | 功能说明（功能详细介绍） |
| `tutorials/`         | 教程（使用教程）         |
| `faq.md`             | 常见问题（FAQ）          |

**特点**：
- 面向最终用户
- 简单易懂
- 包含使用示例

---

## 🎯 文档分类原则

### 文档分类矩阵

| 文档类型         | 位置                | 目的               | 受众                                              | 核心作用                                                  |
| ---------------- | ------------------- | ------------------ | ------------------------------------------------- | --------------------------------------------------------- |
| **DDD 设计文档** | `docs/ddd/`         | 领域建模和架构设计 | 架构师、高级开发者                                | 指导系统架构设计和代码实现                                |
| **业务知识文档** | `docs/business/`    | 业务知识和规则     | 产品经理、业务分析师、业务专家、Agent 系统（LLM） | 统一管理所有业务知识（需求、分析、概念、词汇、Agent知识） |
| **开发文档**     | `docs/development/` | 开发指南和设计思路 | 开发者                                            | 提供开发指南和设计思路                                    |
| **API 文档**     | `docs/api/`         | API 接口说明       | API 使用者                                        | 为 API 使用者提供接口说明                                 |
| **部署文档**     | `docs/deployment/`  | 部署和运维         | 运维人员                                          | 为运维人员提供部署和运维指南                              |
| **用户指南**     | `docs/user-guide/`  | 使用指南           | 最终用户                                          | 为最终用户提供使用指南                                    |

---

## 🔗 文档之间的关系

### 1. 业务知识文档的分类

**核心概念**：所有业务知识文档统一放在 `docs/business/` 目录下，根据用途和受众，业务知识文档分为三类：

| 类型                   | 位置                                                                 | 用途                       | 受众                           | 内容                           |
| ---------------------- | -------------------------------------------------------------------- | -------------------------- | ------------------------------ | ------------------------------ |
| **通用业务知识文档**   | `docs/business/requirements/`, `analysis/`, `concepts/`, `glossary/` | 业务需求、分析、概念、词汇 | 产品经理、业务分析师、业务专家 | 需求、分析、概念、词汇         |
| **Agent 业务知识文档** | `docs/business/agent/`                                               | Agent 系统要处理的业务内容 | Agent 系统（LLM）、业务专家    | 攻击链知识、资产类型、攻击路径 |
| **领域建模知识**       | `docs/ddd/`                                                          | 指导领域建模和系统设计     | 架构师、开发者                 | 统一语言、业务规则、业务流程   |

**详细说明**：参考 `docs/业务知识文档组织原则.md`

---

### 2. 设计思路文档 vs DDD 文档

| 维度     | 设计思路文档（`docs/development/`） | DDD 文档（`docs/ddd/`）            |
| -------- | ----------------------------------- | ---------------------------------- |
| **目的** | 记录设计思路和思考过程              | 系统化的领域建模和设计             |
| **内容** | 设计思路、权衡考虑、问题解决        | 业务流程、领域模型、接口设计       |
| **受众** | 架构师、高级开发者                  | 架构师、开发者                     |
| **关系** | 设计思路文档是**设计过程的记录**    | DDD 文档是**设计结果的系统化文档** |

**示例**：
- **设计思路文档**：`docs/development/architecture-notes/planning-module-architecture-notes.md` - 记录 Planning 模块的设计思路和权衡考虑
- **DDD 文档**：`docs/ddd/4-战术设计/planning-context/02-application-services.md` - 系统化的应用服务设计文档

---

### 3. 架构优化计划 vs 设计思路文档

| 维度     | 架构优化计划（`docs/ddd/8-架构演进与优化/`） | 设计思路文档（`docs/development/architecture-notes/`） |
| -------- | -------------------------------------------- | ------------------------------------------------------ |
| **目的** | 架构优化计划和实施建议                       | 架构设计的思考过程                                     |
| **内容** | 优化目标、实施任务、验收标准                 | 设计思路、关键决策、演进路径                           |
| **受众** | 架构师、开发者                               | 架构师、高级开发者                                     |
| **关系** | 架构优化计划是**优化任务的清单**             | 设计思路文档是**设计过程的记录**                       |

---

### 4. DDD Issues vs Development Issues

| 维度     | DDD Issues（`docs/ddd/issues/`）                       | Development Issues（`docs/development/issues/`） |
| -------- | ------------------------------------------------------ | ------------------------------------------------ |
| **目的** | 记录 DDD 设计过程中的复杂难题                          | 记录开发过程中的问题和思路                       |
| **内容** | DDD 设计难题、领域建模问题、架构设计挑战               | 开发问题、技术难题、实现问题                     |
| **受众** | 架构师、领域建模专家                                   | 开发者                                           |
| **范围** | 聚焦于 DDD 设计阶段的问题                              | 聚焦于代码实现和开发阶段的问题                   |
| **示例** | 聚合边界识别难题、限界上下文划分问题、领域模型设计挑战 | 性能问题、依赖问题、代码重构问题                 |

**区别说明**：
- **`docs/ddd/issues/`**：记录在 DDD 设计过程中遇到的复杂难题，如聚合边界识别、限界上下文划分、领域模型设计等设计层面的问题
- **`docs/development/issues/`**：记录在代码实现和开发过程中遇到的问题，如性能优化、依赖管理、代码重构等技术实现层面的问题

**示例**：
- **DDD Issues**：`docs/ddd/issues/001-aggregate-boundary-identification-issue.md` - 聚合边界识别难题
- **Development Issues**：`docs/development/issues/001-graph-service-dependency-issue.md` - Graph Service 依赖问题

---

## 📝 文档命名规范

### DDD 文档命名

**规则**：
- 使用阶段编号：`1-业务流程分析/`, `2-战略设计/`, `3-领域建模分析/`
- 使用模块名称：`planning-context/`, `graph-execution-context/`
- 使用描述性名称：`01-domain-nouns-analysis.md`

**示例**：
- `docs/ddd/1-业务流程分析/01-planning-process.md`
- `docs/ddd/4-战术设计/planning-context/02-application-services.md`

---

### 其他文档命名

**规则**：
- 使用简洁的英文名称：`getting-started.md`, `api-reference.md`
- 使用描述性名称：`installation.md`, `troubleshooting.md`
- 设计思路文档：`[问题名称]-design-decision.md`, `[问题名称]-problem-solving.md`, `[模块名称]-architecture-notes.md`

**示例**：
- `docs/development/design-decisions/dependency-injection-framework-decision.md`
- `docs/development/problem-solving/graph-service-dependency-problem-solving.md`
- `docs/development/issues/001-graph-service-dependency-issue.md`
- `docs/development/architecture-notes/planning-module-architecture-notes.md`

---

## 🔄 文档维护原则

### 1. DDD 文档维护

**更新时机**：
- 设计变更时立即更新
- 代码变更时同步更新文档

**同步机制**：
- 代码变更时同步更新文档
- 使用 Git 管理文档版本

---

### 2. 其他文档维护

**更新时机**：
- 功能变更时更新相关文档
- 定期审查文档的准确性

**维护方式**：
- 根据用户反馈更新文档
- 定期审查文档的准确性

---

## ✅ 文档完整性检查清单

### DDD 文档

- [ ] 业务流程分析完整
- [ ] 领域建模分析完整
- [ ] 限界上下文设计完整
- [ ] 聚合、实体、值对象设计完整
- [ ] 接口设计完整
- [ ] 代码实现设计完整
- [ ] 架构优化计划完整（从行动建议转换）
- [ ] DDD 设计过程中的复杂难题已记录（`docs/ddd/issues/`）

### 其他文档

- [ ] API 文档完整
- [ ] 部署文档完整
- [ ] 开发文档完整
- [ ] 用户指南完整

---

## 📚 相关文档

- **DDD 文档导航**：`docs/ddd/README.md` - DDD 文档的详细导航和阅读指南
- **Agent 业务知识文档与 DDD 文档区别说明**：`docs/Agent业务知识文档与DDD文档区别说明.md` - 详细区别说明
- **业务知识文档组织原则**：`docs/业务知识文档组织原则.md` - 业务知识组织原则
- **业务知识文档说明**：`docs/business/README.md` - 业务知识文档的详细说明
- **开发文档说明**：`docs/development/README.md` - 开发文档的详细说明

---

## 📝 重要变更说明

### Agent 业务知识文档合并（2025-01-27）

**变更内容**：将 `docs/agent/` 合并到 `docs/business/agent/`，统一管理所有业务知识文档。

**变更原因**：
- Agent 业务知识文档和 Business 业务知识文档都是业务知识，应该统一管理
- 统一管理便于查找和维护
- 符合"业务知识文档统一放在 `docs/business/` 目录下"的原则

**迁移状态**：
- ✅ 目录已移动：`docs/agent/` → `docs/business/agent/`（2025-01-27）
- ✅ 备份已创建：`.trash/agent-backup-20250127/`
- ✅ 主要文档路径引用已更新
- ⚠️ 待办：更新代码中的路径引用（如有）
- ⚠️ 待办：更新 `docs/business/agent/` 内部文档中的路径引用（移动后批量更新）

---

### DDD Issues 目录添加（2025-01-27）

**变更内容**：在 `docs/ddd/` 目录下添加 `issues/` 目录，用于记录 DDD 设计过程中的复杂难题以及解决思路和沉淀。

**变更原因**：
- DDD 设计过程中会遇到很多复杂的设计难题（如聚合边界识别、限界上下文划分等）
- 需要记录这些难题的解决思路和沉淀，便于知识传承和经验分享
- 与 `docs/development/issues/` 区分，聚焦于 DDD 设计阶段的问题

**目录结构**：
- `docs/ddd/issues/README.md` - Issues 目录说明和模板
- `docs/ddd/issues/[问题编号]-[问题名称].md` - 具体问题的记录文档

**与 Development Issues 的区别**：
- **`docs/ddd/issues/`**：聚焦于 DDD 设计阶段的问题（聚合边界、限界上下文、领域模型设计等）
- **`docs/development/issues/`**：聚焦于代码实现和开发阶段的问题（性能、依赖、代码重构等）

---

**最后更新**：2025-01-27

