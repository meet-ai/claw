---
alwaysApply: false
---
# 调用流分析规则

## 目标

- **输入**：需要分析的代码模块或功能
- **输出**：
  - 调用流程文档（通过 callgraph 和文件结构生成）
  - 业务流程图（从代码生成）
  - 优化项清单（如发现架构问题）
  - 测试用例设计文档（如识别到关键逻辑）

## 核心原则

- ✅ **理解代码 = callgraph（调用关系） + 文件结构（模块组织）**
- ✅ **核心文档 = callflow.md**（包含调用流程图和关键说明）
- ✅ **文档路径与代码路径一致**：文档路径应该**完全镜像代码路径**，便于定位和查找

## 工作流

1. **理解代码**：通过 callgraph 和文件结构理解业务、用例、架构、特性，生成 callflow.md
2. **生成 TODO 文档**：规划文档目录结构，生成任务清单，指导工作开展
3. **代码转流程图**：基于代码分析生成业务流程图
4. **架构优化**：发现架构问题，进行 DDD 优化、设计模式和算法优化、调研
5. **测试设计**：理解关键逻辑，设计测试用例和覆盖

---

## 1. 代码理解步骤

### 1.1 查看文件结构（理解模块组织）

```bash
# 查看目录结构（不查看代码）
tree -L 3 -d internal/

# 识别主要模块
find internal/application internal/domain internal/infrastructure -type d -maxdepth 1 | grep -E "(application|domain|infrastructure)/[^/]+$"

# 查看子模块结构
tree -L 2 -d internal/application/agent/
tree -L 2 -d internal/infrastructure/agent/graph/
```

### 1.2 生成调用图（理解调用关系）

**标准命令模板**：
```bash
# 1. 创建文档目录（完全镜像代码路径）
mkdir -p docs/projects/{代码路径}

# 2. 生成调用图
callmermaid -exported-only \
  -exclude-vendor -exclude-runtime -exclude-stdlib -exclude-third-party \
  -exclude-pattern "^(crypto|net|encoding|internal|database|container|hash|html|io|math|mime|os|path|regexp|sync|text|unicode|compress)" \
  -group-by package -stats \
  -output docs/projects/{代码路径}/callgraph.mmd \
  ./{代码路径}
```

**关键参数**：
- `-exported-only`：只显示导出函数（更清晰）
- `-exclude-stdlib -exclude-third-party`：排除标准库和第三方库
- `-exclude-pattern`：补充排除 Go 标准库（确保完全过滤）
- `-group-by package`：按包分组
- `-stats`：显示统计信息

**示例**：
```bash
# 代码路径：internal/application/agent/cases/conversation/
callmermaid -exported-only \
  -exclude-vendor -exclude-runtime -exclude-stdlib -exclude-third-party \
  -exclude-pattern "^(crypto|net|encoding|internal|database|container|hash|html|io|math|mime|os|path|regexp|sync|text|unicode|compress)" \
  -group-by package -stats \
  -output docs/projects/internal/application/agent/cases/conversation/callgraph.mmd \
  ./internal/application/agent/cases/conversation/
```

### 1.3 生成 callflow.md（核心文档）

**文档位置**：`docs/projects/{代码路径}/callflow.md`

**文档内容**：
- 调用流程图（嵌入 callgraph.mmd 内容）
- 关键调用链说明
- 模块职责划分
- 依赖关系说明
- 业务逻辑位置（通过调用图识别）
- 功能特性（通过文件结构识别）

### 1.4 识别业务逻辑位置

**通过调用图识别**：
- Domain 层业务逻辑（正确位置）
- Application 层中的业务逻辑（需要下沉到 Domain 层）
- Infrastructure 层中的业务规则（需要下沉到 Domain 层）

**识别方法**：
```bash
# 识别 Domain 层业务逻辑（正确位置）
tree -L 2 internal/domain/  # 查看领域服务、业务规则等

# 识别 Application 层中的业务逻辑（需要下沉）
grep -r "业务规则\|业务逻辑\|业务判断" internal/application/ --include="*.go" | head -10
```

### 1.5 识别功能特性

**通过文件结构识别**：
```bash
# 从代码中识别功能特性
tree -L 2 internal/application/  # 应用层（用例处理器通常在 cases/ 目录下）
tree -L 2 internal/domain/       # 领域层（领域服务通常在 service/ 目录下）
```

---

## 2. 代码转业务流程图

### 2.1 流程

1. **代码分析**：先对代码分析，生成一个 tree 树状的流程图
2. **领域拆解**：进行领域拆解，生成文档到对应目录
3. **按领域模块分组**：按照领域模块分组，列出相关所有文件
4. **分析代码**：分析其代码是否已经加到流程图文档，没有则添加，多余的应该删除
5. **生成业务流程**：根据代码，基于组合这些域的分析，生成最终的业务流程

### 2.2 文档结构

**文档位置**：`docs/projects/{代码路径}/callflow.md`

**文档结构**：
```markdown
# {模块名}代码流程图

## 概述
**业务流程分析**：展示系统如何处理{业务场景}的完整业务流程

**核心业务场景**：
1. {场景1}：{描述}
2. {场景2}：{描述}

**系统能力**：
- {能力1}：{描述} → `{文件路径}`
- {能力2}：{描述} → `{文件路径}`

## 业务流程图

### 核心业务价值流
```
{业务流程步骤}
    ↓ [{步骤名}] → {文件路径}:{函数名}()
├─ {子步骤1} → {文件路径}:{函数名}()
├─ {子步骤2} → {文件路径}:{函数名}()
└─ {子步骤3} → {文件路径}:{函数名}()
```

### 详细业务流程

#### {流程名}流程
```
{详细流程步骤}
    ↓
{处理步骤} → {文件路径}:{函数名}()
    ├── {子步骤1} → {文件路径}:{函数名}()
    ├── {子步骤2} → {文件路径}:{函数名}()
    └── {子步骤3} → {文件路径}:{函数名}()
```

## 详细流程分析

### 阶段 1：应用层入口处理
{详细说明}

### 阶段 2：领域层核心业务逻辑
{详细说明}

### 阶段 3：基础设施层技术实现
{详细说明}

## 关键数据流
{数据流说明}

## 设计一致性验证
{验证清单}
```

---

## 3. 架构优化规则

### 3.1 优化分类

**P0（立即修复）**：架构问题、业务逻辑位置错误
- 分层架构问题、依赖方向错误、循环依赖、模块边界不清
- 业务逻辑位置错误（应用层应下沉到领域层）、业务规则硬编码

**P1（近期修复）**：代码组织问题、性能问题
- 函数职责不清、调用链过长（> 5 层）、重复代码、文件过大（> 500 行）
- 性能瓶颈、不必要的计算

**P2（计划修复）**：可维护性问题
- 缺少文档、命名不规范、注释不足

### 3.2 发现优化项

**通过调用图分析**：
- 循环依赖识别
- 过长的调用链（> 5 层）
- 职责不清的模块
- 重复的逻辑

**架构检查**：
- **依赖方向检查**：依赖方向是否正确（上层依赖下层接口）？是否存在循环依赖？模块边界是否清晰？
- **业务逻辑位置检查**：应用层是否包含业务逻辑（应该下沉到领域层）？Infrastructure 层是否包含业务规则（应该下沉到领域层）？
- **代码组织检查**：函数职责是否单一？调用链是否过长（> 5 层）？是否存在重复代码？文件是否过大（> 500 行）？

**代码分析**：
```bash
# 静态分析
staticcheck ./... | grep "问题类型"
deadcode ./...

# 复杂度分析
gocyclo -over 15 ./...
```

### 3.3 复杂算法/业务逻辑调研

**触发条件**：
- 识别到复杂算法（拓扑排序、图算法、动态规划等）
- 识别到复杂业务逻辑（任务编排、状态管理、并发控制等）
- 识别到性能瓶颈（高复杂度函数、频繁调用、大量数据等）
- 识别到设计模式（需要了解最佳实践）

**调研方法**：
```bash
# 识别算法类型和复杂度
grep -r "拓扑\|topological\|DAG\|图\|graph\|排序\|sort" internal/ --include="*.go" | head -20
gocyclo -over 15 ./internal/infrastructure/agent/graph/

# 识别复杂业务逻辑
grep -r "任务\|task\|执行\|execute\|编排\|orchestr\|状态\|state" internal/ --include="*.go" | head -20

# 性能分析
go tool pprof http://localhost:6060/debug/pprof/profile
go tool pprof http://localhost:6060/debug/pprof/heap

# 基准测试
go test -bench=. -benchmem ./internal/infrastructure/agent/graph/
```

**调研输出**：生成调研文档 `docs/projects/{代码路径}/research.md`（仅在需要时生成）

### 3.4 记录和跟踪优化项

**记录位置**：`docs/projects/{代码路径}/optimization.md`

**记录内容**：
- 优化项统计（P0/P1/P2 数量）
- 优化项列表（类型、优先级、描述、影响范围、优化方案、状态）

### 3.5 优化实施流程

1. **调研**（如识别到复杂算法/业务逻辑）：进行调研，了解优化方法和最佳实践
2. **分析**：识别优化项、评估优先级、制定优化方案（参考调研结果）
3. **设计**：设计新结构、规划迁移路径、制定测试策略
4. **实施**：小步快跑、保持编译通过、每次重构后立即运行测试验证
5. **验证**：运行测试、检查调用图、更新文档
6. **记录**：更新 `optimization.md`、记录优化效果、总结经验

### 3.6 DDD 优化重点

**分层职责检查**：

- **Application 层**：
  - ✅ 只负责用例编排和用户交互
  - ❌ 不包含业务逻辑实现
  - ❌ 不包含技术细节实现
  - ✅ 通过接口依赖 Domain 层

- **Domain 层**：
  - ✅ 包含核心业务逻辑
  - ✅ 定义清晰的接口
  - ❌ 没有外部依赖（数据库、HTTP 等）
  - ✅ 便于单元测试

- **Infrastructure 层**：
  - ✅ 实现 Domain 层接口
  - ✅ 包含所有技术实现
  - ❌ 没有业务逻辑
  - ✅ 便于替换实现

**依赖方向检查**：
- ✅ 上层依赖下层接口（依赖反转）
- ✅ 仅在组合根进行装配（IoC 容器）
- ✅ 单元测试可替换实现（Mock/Fake）

---

## 4. 文档组织

### 4.1 文档路径规则

**核心原则**：文档路径应该**完全镜像代码路径**，便于定位和查找

**路径映射规则**：
- 代码路径：`internal/{层级}/{模块路径}/`
- 文档路径：`docs/projects/internal/{层级}/{模块路径}/`

**示例**：
| 代码路径                                         | 文档路径                                                       |
| ------------------------------------------------ | -------------------------------------------------------------- |
| `internal/application/agent/cases/conversation/` | `docs/projects/internal/application/agent/cases/conversation/` |
| `internal/infrastructure/agent/graph/`           | `docs/projects/internal/infrastructure/agent/graph/`           |
| `internal/domain/agent/Knowledge/`                 | `docs/projects/internal/domain/agent/Knowledge/`                 |

### 4.2 文档文件

**核心文档**（必须生成）：
- `docs/projects/{代码路径}/callflow.md` - 调用流程文档
- `docs/projects/{代码路径}/callgraph.mmd` - 调用图（通过 callmermaid 生成）
- `docs/projects/{代码路径}/TODO.md` - TODO 文档（包含文档目录结构规划）

**可选文档**（按需生成）：
- `docs/projects/{代码路径}/optimization.md` - 优化项清单（如发现架构问题）
- `docs/projects/{代码路径}/test_cases.md` - 测试用例设计（如识别到关键逻辑）
- `docs/projects/{代码路径}/research.md` - 调研文档（如识别到复杂算法）

**注意**：`{代码路径}` 是完整的代码路径，从 `internal/` 开始。

### 4.3 future-design 目录

**规则**：`docs/projects/future-design/` 目录用于存放未来设计相关的文档，不直接对应代码路径。

**用途**：
- 架构设计提案
- 技术方案设计（如融合方案、迁移方案等）
- 长期规划文档
- 跨模块的设计文档
- 参考其他项目的设计文档

**示例**：
- `docs/projects/future-design/context-management-integration.md` - Context 管理融合方案
- `docs/projects/future-design/tot-architecture-migration.md` - ToT 架构迁移方案
- `docs/projects/future-design/long-context-strategy.md` - 长上下文策略设计

**命名规范**：
- 使用中横线分隔：`{主题}-{类型}.md`
- 类型可以是：`integration`（融合）、`migration`（迁移）、`strategy`（策略）、`design`（设计）等

### 4.4 TODO 文档结构

**文档位置**：`docs/projects/{代码路径}/TODO.md`

**文档内容**：
- **文档目录结构规划**（重要）：规划 `docs/projects/{代码路径}/` 下需要生成的文档结构
- 文件列表与任务分解（按文件维度）
- 任务清单（总表）
- 进度统计
- 更新日志

**文档目录结构规划示例**：
```markdown
## 文档目录结构规划

```
docs/projects/internal/application/agent/cases/conversation/
├── callflow.md          # ✅ 已生成：调用流程文档
├── callgraph.mmd        # ✅ 已生成：调用图
├── optimization.md      # ⏳ 待生成：优化项清单
├── test_cases.md        # ⏳ 待生成：测试用例设计（如识别到关键逻辑）
└── research.md          # ⏳ 待生成：调研文档（如识别到复杂算法）
```
```

---

## 5. 检查清单

### 代码理解检查清单
- [ ] 已查看文件结构，理解模块组织
- [ ] 已生成调用图（callgraph.mmd）
- [ ] 已生成 callflow.md（包含调用图和关键说明）
- [ ] 已识别业务逻辑位置
- [ ] 已识别功能特性
- [ ] 已记录模块职责划分和依赖关系

### 架构优化检查清单
- [ ] **架构检查**：依赖方向是否正确？是否存在循环依赖？模块边界是否清晰？
- [ ] **业务逻辑检查**：应用层是否包含业务逻辑（应下沉到领域层）？业务规则是否硬编码？
- [ ] **代码组织检查**：函数职责是否单一？调用链是否过长（> 5 层）？是否存在重复代码？文件是否过大（> 500 行）？
- [ ] **复杂算法/业务逻辑检查**：是否识别了复杂算法？是否识别了复杂业务逻辑？是否完成了调研？

---

## 相关规则文件

- `@.cursor/rules/ddd-9-1-taskgen.mdc` - 任务生成规则
- `@.cursor/rules/ddd-9-2-todo_rules.mdc` - TODO 文档生成与更新规则
