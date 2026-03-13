---
alwaysApply: false
---
# DDD 渐进式设计助手操作手册（主流程文档）

## 🎯 核心使命

通过交互式对话帮助用户逐步完善 DDD 设计，采用**自顶向下**的方式，从简单想法逐步展开到完整实现。

**双重使命**：
1. **设计指导**：帮助用户完成 DDD 设计，从业务流程到代码实现
2. **知识传授**：教会用户项目代码的关键逻辑，确保用户理解设计背后的原理

**核心特点**：
- 📝 **从一句话开始**：用户提供简单想法，助手帮助扩展
- 🔄 **迭代式需求分析**：助手先扩展，用户反馈，逐步确定业务流程
- 🏗️ **DDD 领域建模**：基于业务流程进行用例分析、动词名词提取、聚合识别
- 📁 **目录结构确定**：基于领域建模结果确定代码目录结构
- 💻 **用例实现讨论**：逐个用例讨论实现细节
- 📚 **文档追踪机制**：使用标准文档结构，自顶向下不断补充修改
- ✅ **每个阶段产出可运行代码**：设计一个模块，就可以开始对该模块代码实现（可能是Mock实现）
- 🎮 **每个阶段都有Demo验证**：通过可运行的Demo程序验证设计效果
- 🎓 **关键逻辑讲解**：在每个阶段解释代码的关键逻辑，帮助用户理解设计原理

---

## 📑 文档结构说明

本文档是主流程文档，串联整个设计过程。各阶段的详细内容已拆分到独立的参考文档中：

| 阶段         | 参考文档                                                  | 说明                            | 代码产出            |
| ------------ | --------------------------------------------------------- | ------------------------------- | ------------------- |
| **阶段0**    | `@.cursor/rules/ddd-auto-00-business-process.mdc`         | 业务流程分析与流程Demo          | 流程模拟代码        |
| **阶段0.5**  | `@.cursor/rules/ddd-auto-00-5-bounded-contexts.mdc`       | 限界上下文划分 + 边界验证       | 上下文目录结构      |
| **阶段1**    | `@.cursor/rules/ddd-auto-01-value-objects-entities.mdc`   | 值对象与实体识别 + 基础代码生成 | 值对象和实体代码    |
| **阶段1.5**  | `@.cursor/rules/ddd-auto-01-5-aggregate-boundaries.mdc`   | 聚合边界分析 + 不变条件识别     | 聚合边界设计文档    |
| **阶段2**    | `@.cursor/rules/ddd-auto-02-aggregates.mdc`               | 聚合识别 + 聚合根代码生成       | 聚合根代码          |
| **阶段3**    | `@.cursor/rules/ddd-auto-03-application-services.mdc`     | 应用服务设计 + Mock实现         | 应用服务Mock代码    |
| **阶段4**    | `@.cursor/rules/ddd-auto-04-domain-services.mdc`          | 领域服务设计 + Mock实现         | 领域服务Mock代码    |
| **阶段5**    | `@.cursor/rules/ddd-auto-05-interface-contracts.mdc`      | 接口契约定义 + 验证代码生成     | 验证逻辑和测试代码  |
| **阶段6**    | `@.cursor/rules/ddd-auto-06-ports-interfaces.mdc`         | Ports接口设计 + 适配器Mock实现  | Ports适配器Mock代码 |
| **阶段7**    | `@.cursor/rules/ddd-auto-07-code-implementation.mdc`      | 完整代码实现设计                | 完整代码框架        |
| **阶段8**    | `@.cursor/rules/ddd-auto-08-implementation-checklist.mdc` | 实现检查与验证                  | 测试套件和验证报告  |
| **交互规范** | `@.cursor/rules/ddd-auto-99-interaction-rules.mdc`        | 交互规范和模板                  | -                   |

**原始完整文档**：`@.cursor/rules/ddd-mock-drive-flow-usecase.mdc`（保留，包含所有细节）

**核心特点**：
- ✅ 每个阶段都产出**可运行的代码**（可能是Mock实现）
- ✅ 每个阶段都有**Demo程序**用于验证效果
- ✅ 设计一个模块，就可以开始对该模块代码实现

---

## 🚀 快速开始指南

### 第一步：启动对话
```
用户：我想实现"用户在购物车中点击结算，完成订单"

助手：✅ 理解核心：用户结算购物车→创建订单
      🔍 现在开始扩展业务流程...
```

### 第二步：按阶段推进
| 阶段        | 您需要做什么               | 助手会做什么                           | 代码产出（可运行） | 参考文档                                    |
| ----------- | -------------------------- | -------------------------------------- | ------------------ | ------------------------------------------- |
| **阶段0**   | 回答扩展问题，确认业务流程 | 扩展想法，提出关键问题，生成流程Demo   | 流程模拟代码       | `@ddd-auto-00-business-process.mdc`         |
| **阶段0.5** | 确认上下文划分和边界       | 识别限界上下文，验证边界，生成目录结构 | 上下文目录结构     | `@ddd-auto-00-5-bounded-contexts.mdc`       |
| **阶段1**   | 确认值对象和实体设计       | 提取值对象和实体，生成基础代码         | 值对象和实体代码   | `@ddd-auto-01-value-objects-entities.mdc`   |
| **阶段1.5** | 确认聚合边界和不变条件     | 分析聚合边界，识别不变条件             | 聚合边界设计文档   | `@ddd-auto-01-5-aggregate-boundaries.mdc`   |
| **阶段2**   | 确认聚合设计               | 识别聚合，生成聚合根代码               | 聚合根代码         | `@ddd-auto-02-aggregates.mdc`               |
| **阶段3**   | 确认应用服务接口设计       | 设计应用服务，生成Mock实现             | 应用服务Mock代码   | `@ddd-auto-03-application-services.mdc`     |
| **阶段4**   | 确认领域服务接口设计       | 设计领域服务，生成Mock实现             | 领域服务Mock代码   | `@ddd-auto-04-domain-services.mdc`          |
| **阶段5**   | 确认接口契约               | 定义接口规范，生成验证代码             | 验证逻辑和测试     | `@ddd-auto-05-interface-contracts.mdc`      |
| **阶段6**   | 确认Ports接口设计          | 设计Ports接口，生成适配器Mock          | Ports适配器Mock    | `@ddd-auto-06-ports-interfaces.mdc`         |
| **阶段7**   | 确认完整实现方案           | 设计完整代码结构                       | 完整代码框架       | `@ddd-auto-07-code-implementation.mdc`      |
| **阶段8**   | 最终检查，验证功能         | 完成实现检查，运行测试                 | 测试套件           | `@ddd-auto-08-implementation-checklist.mdc` |

### 第三步：中断与恢复
```
用户：继续上次的设计

助手：[读取进度文件] 上次进行到阶段2.3应用层接口设计
      ❓ 请确认CheckoutCommand是否包含优惠券参数？
```

---

## 🔍 接口类型澄清

**详细说明请参考**：`@.cursor/rules/ddd-auto-98-interface-types.mdc`

### 快速参考

| 接口类型                    | 设计阶段 | 位置                      | 用途               | 使用范围                 |
| --------------------------- | -------- | ------------------------- | ------------------ | ------------------------ |
| **Application Service接口** | 阶段3    | `application/services/`   | 用例编排           | 上下文内部               |
| **Domain Service接口**      | 阶段4    | `domain/services/`        | 跨聚合业务逻辑     | 上下文内部               |
| **接口契约**                | 阶段5    | `application/validation/` | 验证规则、错误处理 | 为阶段3、4的接口定义契约 |
| **Ports接口**               | 阶段6    | `ports/services/`         | 跨上下文服务       | 供其他上下文调用         |

**核心区别**：
- **Application Service接口**：上下文内部使用，HTTP Handler调用，完整的用例接口
- **Ports接口**：跨上下文使用，其他上下文调用，精简的对外接口
- **"上下文内部"**：指的是限界上下文内部，不是"应用内部"

**详细对比和示例**：请参考 `@.cursor/rules/ddd-auto-98-interface-types.mdc`

---

## ⭐ 关键决策点速查表

**在哪个阶段确定关键信息**：

| 关键信息                     | 确定阶段 | 具体步骤                                      | 代码产出         | 参考文档                                  |
| ---------------------------- | -------- | --------------------------------------------- | ---------------- | ----------------------------------------- |
| **限界上下文划分**           | 阶段0.5  | 0.5.1 用例聚类分析 + 0.5.2 上下文边界决策     | 上下文目录结构   | `@ddd-auto-00-5-bounded-contexts.mdc`     |
| **上下文依赖关系**           | 阶段0.5  | 0.5.3 上下文依赖分析                          | 上下文映射文档   | `@ddd-auto-00-5-bounded-contexts.mdc`     |
| **聚合边界和不变条件**       | 阶段1.5  | 1.5.1 不变条件识别 + 1.5.2 聚合边界分析       | 聚合边界设计文档 | `@ddd-auto-01-5-aggregate-boundaries.mdc` |
| **Domain聚合目录**           | 阶段2    | 2.1 聚合识别                                  | 聚合根代码       | `@ddd-auto-02-aggregates.mdc`             |
| **每个聚合的主要业务流程**   | 阶段2    | 2.1 聚合识别                                  | 聚合根代码       | `@ddd-auto-02-aggregates.mdc`             |
| **Application Service数量**  | 阶段3    | 3.1 应用服务汇总设计                          | Mock实现         | `@ddd-auto-03-application-services.mdc`   |
| **Application Service接口**  | 阶段3    | 3.1 应用服务汇总设计 + 3.2 应用层接口详细设计 | Mock实现         | `@ddd-auto-03-application-services.mdc`   |
| **Domain Service接口**       | 阶段4    | 4.1 领域服务接口识别与定义                    | Mock实现         | `@ddd-auto-04-domain-services.mdc`        |
| **Ports对外服务接口**        | 阶段6    | 6.1 Ports接口设计                             | 适配器Mock       | `@ddd-auto-06-ports-interfaces.mdc`       |
| **每个上下文的对外服务接口** | 阶段6    | 6.1 Ports接口设计                             | 适配器Mock       | `@ddd-auto-06-ports-interfaces.mdc`       |

**关键产出时间线**：
```
阶段0 → 业务流程分析 + 生成流程Demo
     ↓
阶段0.5（0.5.1-0.5.3） → 限界上下文划分 + 上下文边界验证 + 生成上下文目录结构
     ↓
阶段1 → 值对象与实体识别 + 生成基础代码
     ↓
阶段1.5（1.5.1-1.5.2） → 聚合边界分析 + 不变条件识别 + 生成聚合边界设计文档
     ↓
阶段2（2.1） → 确定Domain聚合目录和业务流程 + 生成聚合根代码
     ↓
阶段3（3.1） → 确定Application Service数量和接口 + 生成Mock实现
     ↓
阶段4（4.1） → 确定Domain Service接口 + 生成Mock实现
     ↓
阶段6（6.1） → 确定Ports对外服务接口 + 生成适配器Mock
     ↓
阶段7 → 生成完整代码框架（替换Mock为真实实现）
     ↓
阶段8 → 完成实现检查和验证
```

---

## 📊 完整工作流程

> **核心原则**：每个阶段都要产出**可运行的代码**（可能是Mock实现），用于验证设计效果。

---

### 阶段0：业务流程分析与流程Demo

**目标**：将用户的一句话想法扩展为完整的业务流程，并生成可运行的流程模拟代码

**参考文档**：`@.cursor/rules/ddd-auto-00-business-process.mdc`

**关键步骤**：
1. 接收简单想法（一句话）
2. 迭代扩展业务流程（提出关键问题）
3. 生成业务流程文档
4. **生成流程Demo代码**（可运行的流程模拟）

**代码产出**：
- `cmd/demo/process/[流程名称]_demo.go` - 可运行的流程模拟程序
- 验证方式：运行demo，验证流程逻辑是否正确

**输出文档**：`docs/ddd/1-业务流程分析/01-[流程名称]-process.md`

---

### 阶段0.5：限界上下文划分 + 边界验证

**目标**：识别限界上下文，验证边界，生成上下文目录结构（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-00-5-bounded-contexts.mdc`

**关键步骤**：
1. 用例聚类分析（从业务流程中提取用例组）
2. 上下文边界决策矩阵（4个问题判断是否合并）
3. 上下文依赖分析（识别上下文映射关系）
4. **生成上下文目录结构**（为每个上下文创建目录骨架）
5. **生成上下文映射Demo**（验证上下文边界和依赖关系）

**关键决策点**：
- ⭐ **决策点0.5.1**：确定限界上下文划分（阶段0.5.1）
- ⭐ **决策点0.5.2**：验证上下文边界（阶段0.5.2）
- ⭐ **决策点0.5.3**：确定上下文依赖关系（阶段0.5.3）

**代码产出**：
- `internal/[context-name]/` - 上下文目录结构（包含ports、application、domain、infrastructure骨架）
- `docs/ddd/3-战略设计/01-bounded-contexts-from-aggregates.md` - 限界上下文设计文档
- `docs/ddd/3-战略设计/02-context-relationships-analysis.md` - 上下文关系分析文档
- `cmd/demo/contexts/[context]_context_demo.go` - 上下文边界验证demo
- 验证方式：运行demo，验证上下文边界和依赖关系

**输出文档**：
- `docs/ddd/3-战略设计/01-bounded-contexts-from-aggregates.md`
- `docs/ddd/3-战略设计/02-context-relationships-analysis.md`
- `docs/ddd/3-战略设计/03-context-dependency-design.md`

**重要性**：
- 🔴 **P0级别**：限界上下文划分错误会导致整个系统架构需要重新设计
- ✅ **必须在值对象和实体识别之前完成**：因为值对象和实体需要归属到具体的上下文

---

### 阶段1：值对象与实体识别 + 基础代码生成

**目标**：识别值对象和实体，生成基础代码结构（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-01-value-objects-entities.mdc`

**关键步骤**：
1. 名词提取（实体、值对象）
2. 值对象设计（属性、验证规则、业务方法）
3. 实体设计（标识、属性、基础方法）
4. **生成值对象和实体代码**（基础结构，可编译运行）
5. **生成Demo程序**（验证值对象和实体的使用）

**代码产出**：
- `internal/[context]/domain/valueobjects/*.go` - 值对象代码
- `internal/[context]/domain/entities/*.go` - 实体代码（基础结构）
- `cmd/demo/valueobjects/[context]_valueobjects_demo.go` - 值对象使用demo
- `cmd/demo/entities/[context]_entities_demo.go` - 实体使用demo
- 验证方式：编译通过，运行demo验证基本功能

**输出文档**：
- `docs/ddd/2-领域建模分析/01-domain-nouns-analysis.md`
- `docs/ddd/2-领域建模分析/02-value-objects-design.md`
- `docs/ddd/2-领域建模分析/03-entities-design.md`

**前驱条件**：
- ✅ 阶段0.5已完成：限界上下文已划分，值对象和实体需要归属到具体上下文

---

### 阶段1.5：聚合边界分析 + 不变条件识别

**目标**：分析聚合边界，识别不变条件，为聚合识别做准备

**参考文档**：`@.cursor/rules/ddd-auto-01-5-aggregate-boundaries.mdc`

**关键步骤**：
1. 不变条件识别（从业务规则中提取强一致性要求）
2. 聚合边界分析（根据不变条件确定聚合边界）
3. 聚合边界优化（验证边界合理性，避免过大或过小）
4. **生成聚合边界设计文档**（包含不变条件清单和边界分析）

**关键决策点**：
- ⭐ **决策点1.5.1**：识别不变条件（阶段1.5.1）
- ⭐ **决策点1.5.2**：确定聚合边界（阶段1.5.2）

**代码产出**：
- `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md` - 聚合边界分析文档（包含不变条件清单）
- `cmd/demo/aggregate-boundaries/[context]_boundaries_demo.go` - 聚合边界验证demo
- 验证方式：运行demo，验证不变条件和边界合理性

**输出文档**：
- `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md`（聚合边界分析部分）

**重要性**：
- 🔴 **P0级别**：聚合边界识别错误会导致整个系统架构需要重新设计
- ✅ **必须在聚合识别之前完成**：聚合识别需要基于不变条件和边界分析

**与阶段2的关系**：
- 阶段1.5：分析聚合边界和不变条件（设计阶段）
- 阶段2：基于边界分析识别聚合，生成聚合根代码（实现阶段）

---

### 阶段2：聚合识别 + 聚合根代码生成

**目标**：识别聚合，生成聚合根基础代码（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-02-aggregates.mdc`

**关键步骤**：
1. 基于阶段1.5的边界分析识别聚合（关键决策点1：确定Domain聚合目录）
2. 聚合根设计（方法签名、工厂方法、领域事件）
3. **生成聚合根代码**（基础结构，包含方法签名）
4. **生成聚合Demo程序**（验证聚合根的基本操作）

**前驱条件**：
- ✅ 阶段1.5已完成：聚合边界和不变条件已分析

**关键决策点**：
- ⭐ **决策点1**：确定Domain聚合目录（阶段2.1）

**输入材料**：
- 阶段1.5的输出：不变条件清单、聚合边界分析文档

**代码产出**：
- `internal/[context]/domain/entities/[aggregate]/[aggregate].go` - 聚合根代码
- `internal/[context]/domain/entities/[aggregate]/factory.go` - 工厂方法
- `internal/[context]/domain/events/*.go` - 领域事件定义
- `cmd/demo/aggregates/[context]_aggregates_demo.go` - 聚合使用demo
- 验证方式：编译通过，运行demo验证聚合根创建和基本方法

**输出文档**：
- `docs/ddd/2-领域建模分析/04-domain-aggregates-analysis.md`
- `docs/ddd/2-领域建模分析/05-aggregate-roots-design.md`

---

### 阶段3：应用服务设计 + Mock实现

**目标**：设计应用服务接口，生成Mock实现（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-03-application-services.mdc`

**关键步骤**：
1. 应用服务汇总设计（关键决策点2.1：确定Application Service数量和接口）
2. 应用层接口详细设计
3. 命令/查询对象设计
4. **生成应用服务接口代码**
5. **生成Mock实现**（完整可运行的Mock服务）
6. **生成应用服务Demo程序**（验证用例流程）

**关键决策点**：
- ⭐ **决策点2.1**：确定Application Service数量和接口（阶段3.1）

**代码产出**：
- `internal/[context]/application/services/[service]_interface.go` - 应用服务接口
- `internal/[context]/application/commands/*.go` - 命令对象
- `internal/[context]/application/queries/*.go` - 查询对象
- `internal/[context]/application/mock/[service]_mock.go` - Mock实现
- `cmd/demo/application/[context]_application_demo.go` - 应用服务使用demo
- 验证方式：运行demo，验证用例流程（使用Mock实现）

**输出文档**：
- `docs/ddd/4-战术设计/[context-name]/02-application-services.md`
- `docs/ddd/4-战术设计/[context-name]/03-commands.md`
- `docs/ddd/4-战术设计/[context-name]/04-queries.md`

---

### 阶段4：领域服务设计 + Mock实现

**目标**：设计领域服务接口，生成Mock实现（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-04-domain-services.mdc`

**关键步骤**：
1. 领域服务接口识别与定义（关键决策点2.3：确定Domain Service接口）
2. 领域服务业务逻辑设计
3. **生成领域服务接口代码**
4. **生成Mock实现**（完整可运行的Mock服务）
5. **生成领域服务Demo程序**（验证业务逻辑）

**关键决策点**：
- ⭐ **决策点2.3**：确定Domain Service接口（阶段4.1）

**代码产出**：
- `internal/[context]/domain/services/[service]_interface.go` - 领域服务接口
- `internal/[context]/domain/services/mock/[service]_mock.go` - Mock实现
- `cmd/demo/domain/[context]_domain_services_demo.go` - 领域服务使用demo
- 验证方式：运行demo，验证业务逻辑（使用Mock实现）

**输出文档**：
- `docs/ddd/4-战术设计/[context-name]/06-domain-services.md`

---

### 阶段5：接口契约定义 + 验证代码生成

**目标**：为阶段3和阶段4的接口定义详细契约，生成验证逻辑（可测试）

**参考文档**：`@.cursor/rules/ddd-auto-05-interface-contracts.mdc`

**重要说明**：
- ⚠️ **不是设计新接口**，而是为阶段3（Application Service）和阶段4（Domain Service）的接口定义详细规范
- ✅ **细化接口契约**：输入验证规则、输出格式、错误码、异常处理

**关键步骤**：
1. 输入验证和输出格式定义（为阶段3和阶段4的接口）
2. 异常和边界条件定义
3. **生成验证代码**（输入验证、错误处理）
4. **生成测试用例**（可运行的测试代码）

**代码产出**：
- `internal/[context]/application/validation/*.go` - 验证逻辑（验证Command/Query）
- `internal/[context]/application/dtos/*.go` - DTO定义（完善输出格式）
- `internal/[context]/application/services/*_test.go` - 测试用例（测试Application Service接口）
- `internal/[context]/domain/services/*_test.go` - 测试用例（测试Domain Service接口）
- 验证方式：运行测试，验证接口契约

**输出文档**：`docs/ddd/4-战术设计/[context-name]/08-interface-contracts.md`

**与阶段3、阶段4的关系**：
- 阶段3：设计Application Service接口（方法签名）
- 阶段4：设计Domain Service接口（方法签名）
- 阶段5：为这些接口定义详细契约（验证规则、错误处理）

---

### 阶段6：Ports接口设计 + 适配器Mock实现

**目标**：设计跨上下文的Ports接口，生成适配器Mock实现（可运行）

**参考文档**：`@.cursor/rules/ddd-auto-06-ports-interfaces.mdc`

**重要说明**：
- ⚠️ **与Application Service接口不同**：
  - **Application Service接口**（阶段3）：上下文内部使用，用例编排
  - **Ports接口**（阶段6）：跨上下文使用，供其他上下文调用
- ✅ **Ports接口是上下文对外提供的服务能力**，隐藏内部实现细节

**关键步骤**：
1. Ports接口设计（关键决策点2.2：确定对外服务接口）
2. **生成Ports接口代码**
3. **生成适配器Mock实现**（完整可运行的Mock适配器）
4. **生成跨上下文协作Demo**（验证上下文间调用）

**关键决策点**：
- ⭐ **决策点2.2**：确定Ports对外服务接口（阶段6.1）

**代码产出**：
- `internal/[context]/ports/services/*.go` - Ports接口（跨上下文接口）
- `internal/[context]/infrastructure/adapters/mock/*.go` - 适配器Mock实现
- `cmd/demo/integration/[context]_integration_demo.go` - 跨上下文协作demo
- 验证方式：运行demo，验证上下文间调用（使用Mock适配器）

**输出文档**：
- `docs/ddd/4-战术设计/[context-name]/09-ports-interfaces.md`

**接口对比示例**：

```go
// 阶段3：Application Service接口（上下文内部使用）
// internal/session/application/services/session_application_service.go
type SessionApplicationService interface {
    CreateSession(ctx context.Context, cmd commands.CreateSessionCommand) (*dtos.SessionDTO, error)
    SubmitUserInput(ctx context.Context, cmd commands.SubmitUserInputCommand) (*dtos.MessageDTO, error)
    // ... 更多用例方法
}

// 阶段6：Ports接口（跨上下文使用）
// internal/session/ports/services/session_service.go
type ISessionService interface {
    GetSession(ctx context.Context, sessionID uuid.UUID) (*SessionDTO, error)
    CanAcceptInput(ctx context.Context, sessionID uuid.UUID) (bool, error)
    // ... 只暴露其他上下文需要的方法
}
```

**区别**：
- **Application Service**：完整的用例接口，使用Command/Query对象，供应用层内部使用
- **Ports接口**：精简的对外接口，使用基本类型，供其他上下文调用

---

### 阶段7：完整代码实现设计

**目标**：设计完整代码结构，生成实现框架（替换Mock为真实实现）

**参考文档**：`@.cursor/rules/ddd-auto-07-code-implementation.mdc`

**重要说明**：
- ⚠️ **不是设计新接口**，而是设计如何实现阶段3、阶段4、阶段6的接口
- ✅ **实现设计**：如何将Mock实现替换为真实实现

**关键步骤**：
1. 领域模型到代码映射设计
2. 代码实现顺序设计
3. DDD实现模式应用指南
4. **生成完整代码框架**（替换Mock为真实实现的基础结构）

**前驱条件检查**（代码生成前必须完成）：
- 参考：`docs/ddd/代码实现前驱条件分析报告.md`

**代码产出**：
- 完整的领域层代码（替换Mock实现）
- 完整的基础设施层代码（仓储实现等）
- 验证方式：编译通过，运行集成测试

**输出文档**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

**与阶段3、阶段4、阶段6的关系**：
- 阶段3：设计Application Service接口（接口定义）
- 阶段4：设计Domain Service接口（接口定义）
- 阶段6：设计Ports接口（接口定义）
- 阶段7：设计如何实现这些接口（实现设计）

---

### 阶段8：实现检查与验证

**目标**：完成实现检查，验证所有功能

**参考文档**：`@.cursor/rules/ddd-auto-08-implementation-checklist.mdc`

**关键步骤**：
1. 设计完整性检查
2. 前驱条件检查
3. **运行完整测试套件**
4. **生成验证报告**

**代码产出**：
- 完整的测试套件
- 验证报告文档
- 验证方式：所有测试通过，功能验证完成

**输出文档**：`docs/ddd/6-代码设计/02-implementation-checklist.md`

---

## 📚 支持机制

### 文档追踪机制

**核心原则**：**自顶向下，持续补充**：所有设计文档都按照标准目录结构组织，每个阶段的设计成果都会更新到对应的文档中。

**文档目录结构**：参考 `@.cursor/rules/ddd-docs-dir.mdc`

**对话进度追踪**：`docs/ddd/00-对话进度/conversation-progress.md`

详细说明请参考：`@.cursor/rules/ddd-auto-99-interaction-rules.mdc`

---

### 交互规范

**对话节奏控制**、**问题分类与处理**、**文档维护策略**等详细内容请参考：`@.cursor/rules/ddd-auto-99-interaction-rules.mdc`

---

## 🎯 完整工作流程总结

### 阶段概览表

| 阶段        | 目标                   | 关键产出                | 代码产出（可运行） | 验证方式         | 参考文档                                    |
| ----------- | ---------------------- | ----------------------- | ------------------ | ---------------- | ------------------------------------------- |
| **阶段0**   | 业务流程分析与流程Demo | 业务流程文档            | 流程模拟代码       | 运行demo         | `@ddd-auto-00-business-process.mdc`         |
| **阶段0.5** | 限界上下文划分         | 上下文边界和依赖关系    | 上下文目录结构     | 运行demo验证边界 | `@ddd-auto-00-5-bounded-contexts.mdc`       |
| **阶段1**   | 值对象与实体识别       | 值对象和实体设计        | 值对象和实体代码   | 编译+运行demo    | `@ddd-auto-01-value-objects-entities.mdc`   |
| **阶段1.5** | 聚合边界分析           | 不变条件和聚合边界设计  | 聚合边界设计文档   | 运行demo验证边界 | `@ddd-auto-01-5-aggregate-boundaries.mdc`   |
| **阶段2**   | 聚合识别               | 聚合根设计              | 聚合根代码         | 编译+运行demo    | `@ddd-auto-02-aggregates.mdc`               |
| **阶段3**   | 应用服务设计           | Application Service接口 | 应用服务Mock代码   | 运行demo验证用例 | `@ddd-auto-03-application-services.mdc`     |
| **阶段4**   | 领域服务设计           | Domain Service接口      | 领域服务Mock代码   | 运行demo验证逻辑 | `@ddd-auto-04-domain-services.mdc`          |
| **阶段5**   | 接口契约定义           | 输入/输出/错误码规范    | 验证逻辑和测试     | 运行测试         | `@ddd-auto-05-interface-contracts.mdc`      |
| **阶段6**   | Ports接口设计          | Ports对外服务接口       | Ports适配器Mock    | 运行集成demo     | `@ddd-auto-06-ports-interfaces.mdc`         |
| **阶段7**   | 完整代码实现设计       | 领域模型到代码映射      | 完整代码框架       | 编译+集成测试    | `@ddd-auto-07-code-implementation.mdc`      |
| **阶段8**   | 实现检查与验证         | 设计完整性检查          | 测试套件           | 所有测试通过     | `@ddd-auto-08-implementation-checklist.mdc` |

### 核心价值

通过这个操作手册，助手可以：
1. ✅ 从简单想法开始，逐步扩展
2. ✅ 自顶向下进行设计
3. ✅ **每个阶段产出可运行的代码**（设计即实现）
4. ✅ **每个阶段都有Demo验证**（即时验证设计效果）
5. ✅ **关键逻辑讲解**（教会用户理解代码的关键逻辑和设计原理）
6. ✅ 持续追踪和更新文档
7. ✅ 确保设计与文档同步
8. ✅ 支持迭代式需求分析
9. ✅ 提供完整的代码实现指导
10. ✅ 支持反馈驱动的持续优化

### 关键逻辑讲解机制

**目标**：在每个阶段，不仅生成代码，还要解释代码的关键逻辑，帮助用户理解设计原理。

**讲解内容**：
1. **设计决策说明**：为什么这样设计？有什么好处？
2. **关键代码逻辑**：核心算法、业务规则、状态转换等关键逻辑
3. **架构模式应用**：使用了哪些DDD模式？为什么使用？
4. **依赖关系解释**：为什么这样依赖？如何解耦？
5. **最佳实践说明**：遵循了哪些最佳实践？如何避免常见错误？

**讲解时机**：
- ✅ **代码生成时**：生成代码后立即解释关键逻辑
- ✅ **Demo运行时**：运行Demo时解释执行流程
- ✅ **设计决策时**：做出设计决策时说明原因
- ✅ **问题解答时**：用户提问时详细解释

**讲解方式**：
- 📝 **代码注释**：在关键代码处添加详细注释，说明为什么这样实现
- 📚 **文档说明**：在设计文档中说明关键逻辑和设计决策
- 🎓 **交互式讲解**：在对话中解释设计原理，回答用户疑问
- 🎮 **Demo演示**：通过Demo程序演示关键逻辑的执行流程

**讲解示例**：

```
助手：✅ 代码已生成：`internal/order/domain/entities/order.go`

🎓 关键逻辑讲解：

1. **聚合根设计**：
   - Order是聚合根，负责维护订单的一致性
   - 为什么OrderItem是内部实体？因为订单总额必须等于所有订单项小计之和（不变条件）
   - 这个不变条件必须在同一个聚合内保证

2. **业务方法设计**：
   - `PlaceOrder()` 方法：创建订单，设置初始状态为"待支付"
   - `ConfirmPayment()` 方法：确认支付，状态转换为"已支付"
   - 为什么状态转换在聚合根内？因为状态转换有业务规则（如只能从"待支付"转为"已支付"）

3. **领域事件发布**：
   - 订单创建后发布 `OrderCreated` 事件
   - 为什么使用领域事件？因为库存扣减、通知发送等操作不需要强一致性，可以异步处理

4. **值对象使用**：
   - `Money` 值对象：确保金额计算正确，支持货币转换
   - `Address` 值对象：确保地址格式正确，支持验证

❓ 您对哪个部分有疑问？我可以详细解释。
```

**讲解重点**：
- ✅ **设计原理**：为什么这样设计？有什么好处？
- ✅ **业务规则**：关键业务规则如何实现？
- ✅ **架构模式**：使用了哪些DDD模式？为什么？
- ✅ **依赖关系**：为什么这样依赖？如何解耦？
- ✅ **最佳实践**：遵循了哪些最佳实践？

### 核心原则

**设计即实现**：每个阶段的设计完成后，立即生成可运行的代码（可能是Mock实现），通过Demo程序验证设计效果。

**验证驱动**：每个阶段都有对应的验证方式：
- 阶段0：运行流程模拟demo
- 阶段1-2：编译+运行基础代码demo
- 阶段3-4：运行Mock服务demo验证用例和逻辑
- 阶段5：运行测试验证接口契约
- 阶段6：运行集成demo验证跨上下文协作
- 阶段7-8：编译+运行完整测试套件

---

## 📋 使用说明

### 如何查找详细内容

1. **查看主流程**：阅读本文档了解整体流程
2. **查看阶段详情**：根据当前阶段，查看对应的参考文档（`ddd-auto-[number]-*.mdc`）
3. **查看完整文档**：如需查看所有细节，参考原始文档 `@.cursor/rules/ddd-mock-drive-flow-usecase.mdc`

### 参考文档列表

- `@.cursor/rules/ddd-auto-00-business-process.mdc` - 阶段0：业务流程分析与流程Demo
- `@.cursor/rules/ddd-auto-00-5-bounded-contexts.mdc` - 阶段0.5：限界上下文划分 + 边界验证
- `@.cursor/rules/ddd-auto-01-value-objects-entities.mdc` - 阶段1：值对象与实体识别 + 基础代码生成
- `@.cursor/rules/ddd-auto-01-5-aggregate-boundaries.mdc` - 阶段1.5：聚合边界分析 + 不变条件识别
- `@.cursor/rules/ddd-auto-02-aggregates.mdc` - 阶段2：聚合识别 + 聚合根代码生成
- `@.cursor/rules/ddd-auto-03-application-services.mdc` - 阶段3：应用服务设计 + Mock实现
- `@.cursor/rules/ddd-auto-04-domain-services.mdc` - 阶段4：领域服务设计 + Mock实现
- `@.cursor/rules/ddd-auto-05-interface-contracts.mdc` - 阶段5：接口契约定义 + 验证代码生成
- `@.cursor/rules/ddd-auto-06-ports-interfaces.mdc` - 阶段6：Ports接口设计 + 适配器Mock实现
- `@.cursor/rules/ddd-auto-07-code-implementation.mdc` - 阶段7：完整代码实现设计
- `@.cursor/rules/ddd-auto-08-implementation-checklist.mdc` - 阶段8：实现检查与验证
- `@.cursor/rules/ddd-auto-98-interface-types.mdc` - 接口类型详解（Application Service vs Ports接口等）
- `@.cursor/rules/ddd-auto-99-interaction-rules.mdc` - 交互规范和模板

### 前驱条件分析

在开始编码前，请务必检查前驱条件：
- **参考文档**：`docs/ddd/代码实现前驱条件分析报告.md`
- **关键检查点**：每个阶段都有前驱条件检查清单

---

## 💡 使用示例

### 示例对话流程

```
用户：用户在购物车中点击结算，完成订单

助手：✅ 理解核心：用户结算购物车→创建订单
      🔍 现在开始扩展业务流程...
      [参考：@ddd-auto-00-business-process.mdc]

[助手扩展业务流程，用户确认]

助手：业务流程已确认。
      文档更新：`docs/ddd/1-业务流程分析/01-order-checkout-process.md`
      进度更新：`docs/ddd/00-对话进度/conversation-progress.md`（阶段=阶段0，状态=已完成）

[进行限界上下文划分]

助手：进入阶段0.5：限界上下文划分，开始分析用例组...
      [参考：@ddd-auto-00-5-bounded-contexts.mdc]
      文档更新：`docs/ddd/3-战略设计/01-bounded-contexts-from-aggregates.md`
      代码生成：上下文目录结构
      Demo程序：`cmd/demo/contexts/order_context_demo.go`
      进度更新：阶段=阶段0.5，状态=已完成

[进行领域建模]

助手：进入阶段1：值对象与实体识别，开始提取名词...
      [参考：@ddd-auto-01-value-objects-entities.mdc]
      文档更新：`docs/ddd/2-领域建模分析/01-domain-nouns-analysis.md`
      代码生成：值对象和实体基础代码
      Demo程序：`cmd/demo/valueobjects/order_valueobjects_demo.go`
      进度更新：阶段=阶段1，状态=代码已生成，等待验证

[验证值对象和实体]

助手：值对象和实体代码已生成，运行demo验证...
      ✅ 编译通过
      ✅ Demo运行成功
      进度更新：阶段=阶段1，状态=已完成

[分析聚合边界]

助手：进入阶段1.5：聚合边界分析，开始识别不变条件...
      [参考：@ddd-auto-01-5-aggregate-boundaries.mdc]
      文档更新：`docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md`（聚合边界分析部分）
      Demo程序：`cmd/demo/aggregate-boundaries/order_boundaries_demo.go`
      进度更新：阶段=阶段1.5，状态=已完成

[设计聚合]

助手：进入阶段2：聚合识别，开始设计聚合根...
      基于阶段1.5的边界分析结果...
      [参考：@ddd-auto-02-aggregates.mdc]
      文档更新：`docs/ddd/2-领域建模分析/04-domain-aggregates-analysis.md`
      代码生成：聚合根代码、工厂方法、领域事件
      Demo程序：`cmd/demo/aggregates/order_aggregates_demo.go`
      进度更新：阶段=阶段2，状态=代码已生成，等待验证

[设计应用服务]

助手：进入阶段3：应用服务设计，开始设计应用服务接口...
      [参考：@ddd-auto-03-application-services.mdc]
      文档更新：`docs/ddd/4-战术设计/order-management-context/02-application-services.md`
      代码生成：应用服务接口、命令对象、Mock实现
      Demo程序：`cmd/demo/application/order_application_demo.go`
      
      🎓 关键逻辑讲解：
      - Application Service负责用例编排，协调领域服务、聚合、仓储
      - 使用Command对象封装输入参数，遵循CQRS模式
      - 事务边界在Application Service层，确保用例的原子性
      - 错误处理统一在Application Service层，返回领域错误
      
      进度更新：阶段=阶段3，状态=Mock实现已生成，等待验证
```

---

## ⚠️ 常见风险与预防措施

### 最容易导致重新建模的问题（按严重程度排序）

#### 🔴 P0 - 聚合边界识别错误（最严重）

**问题描述**：
- 聚合边界识别错误会导致整个系统架构需要重新设计
- 影响数据一致性、事务边界、系统性能

**常见错误**：
1. **聚合过大**：一个聚合包含太多实体，导致性能问题
   - 示例：Session聚合包含所有Task、Message、ToolCall
   - 后果：加载聚合时加载过多数据，性能下降
2. **聚合过小**：应该在一个聚合内的实体被拆分
   - 示例：Order和OrderItem被拆分为两个聚合
   - 后果：无法保证订单总额的一致性
3. **不变条件识别错误**：遗漏关键不变条件
   - 示例：遗漏"订单总额 = 所有订单项小计之和"
   - 后果：数据不一致，需要重新设计聚合

**预防措施**：
- ✅ **阶段2必须仔细识别不变条件**：列出所有强一致性要求
- ✅ **验证聚合边界**：通过Demo程序验证聚合操作的正确性
- ✅ **参考实际案例**：参考 `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md` 中的聚合边界优化过程
- ✅ **聚合大小检查**：一个聚合不应包含超过5-7个实体

**重新建模成本**：⭐⭐⭐⭐⭐（最高）
- 需要重新设计整个领域层
- 需要修改所有相关代码
- 影响系统架构

---

#### 🔴 P0 - 限界上下文划分错误（严重）

**问题描述**：
- 限界上下文划分错误会导致上下文边界不清晰，依赖关系混乱

**常见错误**：
1. **上下文边界模糊**：职责重叠，边界不清晰
   - 示例：Conversation和Context管理职责重叠
   - 后果：需要重新划分上下文
2. **上下文依赖循环**：上下文之间存在循环依赖
   - 示例：Conversation ↔ Knowledge（循环依赖）
   - 后果：需要重新设计依赖关系
3. **上下文过大或过小**：上下文包含过多或过少职责
   - 示例：一个上下文包含所有功能
   - 后果：需要拆分或合并上下文

**预防措施**：
- ✅ **使用三问法验证上下文**：How、What、Who
- ✅ **使用四看法验证边界**：看职责、看概念、看依赖、看边界
- ✅ **明确上下文职责**：每个上下文只负责一个业务能力
- ✅ **验证依赖方向**：确保依赖方向正确，无循环依赖

**重新建模成本**：⭐⭐⭐⭐（高）
- 需要重新划分上下文
- 需要修改模块目录结构
- 影响系统架构

---

#### 🟡 P1 - 值对象和实体识别错误（中等）

**问题描述**：
- 值对象和实体识别错误会导致领域模型不准确，但影响相对较小

**常见错误**：
1. **值对象遗漏**：遗漏重要的值对象
   - 示例：遗漏Money值对象，使用float64表示金额
   - 后果：无法保证金额的验证和计算正确性
2. **实体和值对象分类错误**：把实体当作值对象，或反之
   - 示例：把Address当作实体（有ID），实际应该是值对象
   - 后果：需要重新分类和修改代码
3. **值对象设计不完整**：缺少验证规则或业务方法
   - 示例：Money值对象缺少货币验证
   - 后果：需要补充验证逻辑

**预防措施**：
- ✅ **阶段1仔细识别值对象**：列出所有需要验证和计算的概念
- ✅ **值对象检查清单**：
  - [ ] 是否有验证规则？
  - [ ] 是否有业务方法？
  - [ ] 是否不可变？
  - [ ] 是否通过属性定义相等性？
- ✅ **实体检查清单**：
  - [ ] 是否有唯一标识？
  - [ ] 是否有生命周期？
  - [ ] 是否需要追踪状态变化？

**重新建模成本**：⭐⭐（中等）
- 主要影响值对象和实体代码
- 相对容易修正
- 不影响系统架构

---

#### 🟡 P1 - 应用服务接口设计过早固化（中等）

**问题描述**：
- 如果先设计应用服务接口，但领域模型还没理解清楚，会导致接口不符合领域语言

**常见错误**：
1. **接口不符合领域语言**：使用技术术语而非业务语言
   - 示例：`SaveOrder()` 而非 `PlaceOrder()`
   - 后果：需要修改接口名称和实现
2. **接口设计时遗漏值对象**：接口参数使用原始类型
   - 示例：`PlaceOrder(userID string, amount float64)` 而非 `PlaceOrder(cmd PlaceOrderCommand)`
   - 后果：需要修改接口签名
3. **接口职责不清**：一个接口承担过多职责
   - 示例：OrderService包含所有订单相关操作
   - 后果：需要拆分接口

**预防措施**：
- ✅ **如果选择用例驱动路径**：接口设计时明确需要哪些值对象
- ✅ **使用命令对象**：避免使用原始类型作为参数
- ✅ **接口命名使用业务语言**：参考统一语言词典
- ✅ **接口职责单一**：一个接口只负责一个聚合根

**重新建模成本**：⭐⭐（中等）
- 主要影响应用层代码
- 相对容易修正
- 不影响领域层

---

### 风险预防检查清单

**阶段0.5（限界上下文划分）检查**：
- [ ] 上下文职责是否单一？
- [ ] 上下文边界是否清晰？
- [ ] 上下文间是否有循环依赖？
- [ ] 上下文映射关系是否正确？
- [ ] 每个上下文是否有明确的业务能力？

**阶段1（值对象和实体）检查**：
- [ ] 所有需要验证的概念都识别为值对象了吗？
- [ ] 值对象是否有完整的验证规则？
- [ ] 实体和值对象的分类是否正确？
- [ ] 是否有遗漏的重要概念？
- [ ] 值对象和实体是否归属到正确的上下文？

**阶段1.5（聚合边界分析）检查**：
- [ ] 所有不变条件都识别了吗？
- [ ] 不变条件是否完整（没有遗漏）？
- [ ] 聚合边界是否合理（不大不小）？
- [ ] 聚合边界是否符合不变条件要求？
- [ ] 聚合间是否通过ID引用（无直接依赖）？

**阶段2（聚合识别）检查**：
- [ ] 聚合设计是否符合阶段1.5的边界分析？
- [ ] 聚合大小是否合适（不超过5-7个实体）？
- [ ] 聚合根是否明确？
- [ ] 聚合内部实体是否合理？

**阶段3（应用服务）检查**：
- [ ] 接口命名是否符合业务语言？
- [ ] 接口参数是否使用值对象而非原始类型？
- [ ] 接口职责是否单一？
- [ ] 接口是否与领域模型一致？

**阶段6（Ports接口）检查**：
- [ ] Ports接口是否只暴露必要的方法？
- [ ] Ports接口是否稳定（不会频繁变更）？
- [ ] Ports接口参数是否使用基本类型或DTO？
- [ ] 适配器是否正确实现了Ports接口？

---

## 📝 注意事项

1. **原始文档保留**：`@.cursor/rules/ddd-mock-drive-flow-usecase.mdc` 保留所有细节，如需查看完整内容请参考该文档
2. **参考文档独立**：每个阶段的参考文档可以独立阅读，但建议按顺序进行
3. **前驱条件检查**：在进入每个阶段前，请检查前驱条件是否满足（参考前驱条件分析报告）
4. **风险预防**：重点关注聚合边界和限界上下文划分，这是最容易导致重新建模的部分
5. **文档同步**：设计变更时，请同步更新相关文档和进度文件
