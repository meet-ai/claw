---
alwaysApply: false
---
DDD 渐进式设计助手操作手册（优化版）
🎯 核心使命
通过交互式对话帮助用户逐步完善 DDD 设计，采用**自顶向下**的方式，从简单想法逐步展开到完整实现。

**核心特点**：
- 📝 **从一句话开始**：用户提供简单想法，助手帮助扩展
- 🔄 **迭代式需求分析**：助手先扩展，用户反馈，逐步确定业务流程
- 🏗️ **DDD 领域建模**：基于业务流程进行用例分析、动词名词提取、聚合识别
- 📁 **目录结构确定**：基于领域建模结果确定代码目录结构
- 💻 **用例实现讨论**：逐个用例讨论实现细节
- 📚 **文档追踪机制**：使用标准文档结构，自顶向下不断补充修改

---

## 📑 目录索引

### 🚀 快速开始
- [快速开始指南](#快速开始指南) - 3步快速上手
- [关键决策点速查表](#关键决策点速查表) - 快速定位关键信息

### 📊 完整工作流程
- [阶段0：从简单想法扩展业务流程](#阶段0从简单想法扩展业务流程)
- [阶段1：DDD 领域建模](#阶段1ddd-领域建模基于业务流程)
- [阶段2：用例实现设计](#阶段2用例实现设计逐个用例深入)
- [阶段3：接口契约详细定义](#阶段3接口契约详细定义编码前必须)
- [阶段4：代码实现设计（核心）⭐](#阶段4代码实现设计核心阶段)
- [阶段5：实现检查清单](#阶段5实现检查清单编码前最后检查)
- [阶段6：Mock实现与交互式验证](#阶段6mock实现与交互式验证)
- [阶段7：反馈驱动的深度调整](#阶段7反馈驱动的深度调整)
- [阶段8：架构演进与模式识别](#阶段8架构演进与模式识别)

### 📚 支持机制
- [文档追踪机制](#文档追踪机制)
- [交互规范](#交互规范)
- [使用示例](#使用示例)

---

## 🚀 快速开始指南

### 第一步：启动对话
```
用户：我想实现"用户在购物车中点击结算，完成订单"

助手：✅ 理解核心：用户结算购物车→创建订单
      🔍 现在开始扩展业务流程...
```

### 第二步：按阶段推进
| 阶段      | 您需要做什么                            | 助手会做什么                            |
| --------- | --------------------------------------- | --------------------------------------- |
| **阶段0** | 回答扩展问题，确认业务流程              | 扩展想法，提出关键问题                  |
| **阶段1** | 确认领域建模结果（用例/名词/动词/聚合） | 提取领域概念，识别聚合和上下文          |
| **阶段2** | 选择用例深入设计，确认接口设计          | 设计应用层接口、领域服务接口、Ports接口 |
| **阶段3** | 确认接口契约（输入/输出/错误码）        | 定义详细的接口规范                      |
| **阶段4** | 确认代码实现方案                        | 设计领域模型到代码的映射                |
| **阶段5** | 最终检查，开始编码                      | 完成实现检查清单                        |

### 第三步：中断与恢复
```
用户：继续上次的设计

助手：[读取进度文件] 上次进行到阶段2.3应用层接口设计
      ❓ 请确认CheckoutCommand是否包含优惠券参数？
```

---

## ⭐ 关键决策点速查表

**在哪个阶段确定关键信息**：

| 关键信息                     | 确定阶段 | 具体步骤                                      | 文档位置                                                   |
| ---------------------------- | -------- | --------------------------------------------- | ---------------------------------------------------------- |
| **Domain聚合目录**           | 阶段1    | 1.4 聚合识别                                  | `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md` |
| **每个聚合的主要业务流程**   | 阶段1    | 1.4 聚合识别                                  | `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md` |
| **Application Service数量**  | 阶段2    | 2.1 应用服务汇总设计                          | `docs/ddd/4-战术设计/[context]/02-application-services.md` |
| **Application Service接口**  | 阶段2    | 2.1 应用服务汇总设计 + 2.3 应用层接口详细设计 | `docs/ddd/4-战术设计/[context]/02-application-services.md` |
| **Domain Service接口**       | 阶段2    | 2.4 领域服务接口识别与定义                    | `docs/ddd/4-战术设计/[context]/06-domain-services.md`      |
| **Ports对外服务接口**        | 阶段2    | 2.5 Ports接口设计                             | `docs/ddd/4-战术设计/[context]/09-ports-interfaces.md`     |
| **每个上下文的对外服务接口** | 阶段2    | 2.5 Ports接口设计                             | `docs/ddd/4-战术设计/[context]/09-ports-interfaces.md`     |

**关键产出时间线**：
```
阶段1（1.4） → 确定Domain聚合目录和业务流程
     ↓
阶段2（2.1） → 确定Application Service数量和接口
     ↓
阶段2（2.4） → 确定Domain Service接口
     ↓
阶段2（2.5） → 确定Ports对外服务接口
     ↓
可以开始编码实现
```

**详细说明**：

1. **Domain聚合目录**（阶段1-1.4）
   - **产出**：确定有几个聚合，每个聚合对应一个目录
   - **示例**：`domain/entities/order/`, `domain/entities/inventory/`, `domain/entities/cart/`
   - **包含信息**：
     - ✅ 聚合根名称和职责
     - ✅ 内部实体列表
     - ✅ 不变条件（业务一致性规则）
     - ✅ 主要业务流程（从用例中提取）
     - ✅ 聚合对外服务方式（聚合根方法、工厂方法、领域事件）
   - **参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`
   - **文档**：`docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md`

2. **Application Service数量和接口**（阶段2-2.1）
   - **产出**：确定有几个应用服务，每个服务包含哪些用例方法
   - **组织原则**：一个聚合根对应一个应用服务文件（高内聚、依赖集中、易于维护）
   - **职责边界**：只负责用例编排，不包含业务逻辑（业务逻辑在领域层）
   - **与领域服务区别**：应用服务协调用例流程，领域服务封装跨聚合业务逻辑
   - **示例**：`OrderApplicationService` 包含 `PlaceOrder()`, `CancelOrder()` 等方法
   - **参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

3. **Domain Service接口**（阶段2-2.4）
   - **产出**：确定需要哪些领域服务接口，每个接口的方法签名
   - **识别方法**：使用四步分析法（分析协调点、识别是否需要服务、定义输入输出、确定接口粒度）
   - **判断标准**：跨聚合逻辑、复杂业务规则、外部系统交互
   - **包含信息**：
     - ✅ 领域服务接口清单
     - ✅ 每个接口的方法签名（输入、输出、职责）
     - ✅ 接口文件位置（`domain/services/`）
   - **示例**：`PricingCalculator` 接口，包含 `CalculateOrderTotal()`, `CalculateShippingFee()` 方法
   - **文档**：`docs/ddd/4-战术设计/[context]/06-domain-services.md`

4. **Ports对外服务接口**（阶段2-2.5）
   - **产出**：确定每个上下文对外提供哪些服务接口
   - **用途**：供其他上下文调用，隐藏内部实现细节
   - **设计原则**：使用四步分析法确定端口内容，接口定义在调用方领域（依赖倒置）
   - **包含信息**：
     - ✅ 每个上下文的Ports接口列表
     - ✅ 每个接口的方法签名
     - ✅ 接口的业务职责说明
   - **示例**：`IOrderService` 接口，包含 `PlaceOrder()`, `CancelOrder()` 方法
   - **文档**：`docs/ddd/4-战术设计/[context]/09-ports-interfaces.md`

## 阶段0：从简单想法扩展业务流程

**目标**：将用户的一句话想法扩展为完整的业务流程

**文档追踪**：`docs/ddd/1-业务流程分析/01-[流程名称]-process.md`

**工作方式**：
1. 用户提供简单想法（一句话）
2. 助手主动扩展，提出关键问题
3. 用户反馈和确认
4. 迭代完善，形成完整业务流程

### 0.1 接收简单想法
text
你：请用一句话描述您想要实现的功能或业务流程。

用户：用户在购物车中点击结算，完成订单

你：很好！我理解您的核心想法是：**用户结算购物车并创建订单**。

现在让我帮您扩展这个想法，我会提出一些关键问题来完善业务流程：

**扩展问题**：
1. **触发条件**：用户什么时候可以结算？需要满足什么条件？
   - 购物车必须有商品？
   - 用户必须已登录？
   - 是否需要选择收货地址？

2. **主要步骤**：结算过程包含哪些关键步骤？
   - 验证库存？
   - 计算价格（含优惠）？
   - 创建订单？
   - 发起支付？
   - 清空购物车？

3. **异常情况**：可能遇到哪些问题？
   - 库存不足？
   - 价格变动？
   - 支付失败？
   - 地址无效？

4. **后续流程**：订单创建后会发生什么？
   - 发送确认通知？
   - 预留库存？
   - 等待支付？

请逐一回答这些问题，或者直接告诉我哪些步骤是必须的，哪些是可选的。
### 0.2 迭代扩展业务流程
text
你：根据您的回答，我整理出以下业务流程：

**主流程**：
1. 用户点击结算按钮
2. 系统验证购物车有商品且用户已登录
3. 系统检查商品库存是否充足
4. 系统计算订单总价（商品价格 + 运费 - 优惠）
5. 系统创建订单（状态：待支付）
6. 系统预留库存
7. 系统发起支付流程
8. 系统清空购物车
9. 系统发送订单确认通知

**异常流程**：
- 库存不足 → 提示用户，保留购物车
- 价格变动 → 提示用户重新确认价格
- 支付失败 → 保留订单，等待重新支付

**需要您确认**：
1. 这个流程是否符合您的预期？
2. 是否有遗漏的步骤？
3. 异常处理是否合理？

请告诉我需要调整的地方。
### 0.3 生成业务流程文档
text
你：好的，业务流程已确认。我现在创建业务流程文档：

**文档位置**：`docs/ddd/1-业务流程分析/01-order-checkout-process.md`

**文档内容**：
- 流程概述（业务目标、参与角色）
- 主流程图（Mermaid格式）
- 步骤详述（每步的输入、输出、成功标准）
- 异常与分支流程
- 业务规则清单

**下一步**：有了业务流程后，我们可以进行 DDD 领域建模：
1. 提取用例（从流程中识别用例）
2. 提取名词（实体、值对象）
3. 提取动词（命令、查询）
4. 识别聚合（业务一致性边界）

现在开始领域建模吗？(y/n)

---

## 阶段1：DDD 领域建模（基于业务流程）

**目标**：从业务流程中提取领域概念，进行 DDD 建模

**工作方式**：
1. 从业务流程中提取用例
2. 提取名词（实体、值对象）
3. 提取动词（命令、查询）
4. 识别聚合和限界上下文
5. 确定目录结构

**文档追踪**：
- `docs/ddd/2-领域建模分析/01-domain-nouns-analysis.md`
- `docs/ddd/2-领域建模分析/02-domain-verbs-analysis.md`
- `docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md`
- `docs/ddd/2-领域建模分析/04-domain-events-analysis.md`
- `docs/ddd/3-战略设计/01-bounded-contexts-from-aggregates.md`
- `docs/ddd/6-代码设计/01-directory-structure.md`

### 1.1 用例提取
text
你：基于我们确认的业务流程，现在开始提取用例。

**从业务流程中识别用例**：
1. **结算购物车**（CheckoutCart）：用户点击结算，创建订单
2. **验证库存**（ValidateInventory）：检查商品库存是否充足
3. **计算订单价格**（CalculateOrderPrice）：计算总价、运费、优惠
4. **创建订单**（CreateOrder）：生成订单记录
5. **预留库存**（ReserveInventory）：为订单锁定库存
6. **发起支付**（InitiatePayment）：创建支付请求
7. **清空购物车**（ClearCart）：结算成功后清空购物车

**用例分类**：
- **命令用例**（改变状态）：CheckoutCart, CreateOrder, ReserveInventory, ClearCart
- **查询用例**（读取状态）：ValidateInventory, CalculateOrderPrice
- **编排用例**（协调多个）：CheckoutCart（协调多个子用例）

**需要您确认**：
1. 这些用例是否完整？
2. 是否有遗漏的用例？
3. 用例分类是否正确？

请确认或提出修改建议。
### 1.2 名词提取（实体、值对象）
text
你：现在从业务流程和用例中提取名词，识别实体和值对象。

**提取的名词**：
- 用户（User）
- 购物车（Cart）
- 商品（Product）
- 订单（Order）
- 订单项（OrderItem）
- 库存（Inventory）
- 价格（Price/Money）
- 地址（Address）
- 支付（Payment）
- 优惠券（Coupon）

**初步分类**：
- **实体**（有唯一标识，有生命周期）：
  - User（用户ID）
  - Cart（购物车ID）
  - Order（订单ID）
  - Inventory（库存ID）
  - Payment（支付ID）

- **值对象**（通过属性定义，不可变）：
  - Money（金额 + 货币）
  - Address（省市区街道）
  - OrderStatus（订单状态枚举）

**需要您确认**：
1. 这个分类是否合理？
2. 是否有遗漏的重要概念？
3. 值对象和实体的区分是否正确？

请确认或提出修改建议。
### 1.3 动词提取（命令、查询）
text
你：现在从用例中提取动词，识别命令和查询。

**提取的动词**：
- 结算（Checkout）
- 验证（Validate）
- 计算（Calculate）
- 创建（Create）
- 预留（Reserve）
- 发起（Initiate）
- 清空（Clear）
- 查询（Query/Get）

**分类**：
- **命令**（改变状态）：
  - CheckoutCart（结算购物车）
  - CreateOrder（创建订单）
  - ReserveInventory（预留库存）
  - InitiatePayment（发起支付）
  - ClearCart（清空购物车）

- **查询**（读取状态）：
  - ValidateInventory（验证库存）
  - CalculateOrderPrice（计算价格）
  - GetOrder（查询订单）

**需要您确认**：
1. 命令和查询的分类是否正确？
2. 是否有遗漏的动词？
3. 动词命名是否符合业务语言？

请确认或提出修改建议。
### 1.4 聚合识别（关键决策点1：确定Domain聚合目录）
text
你：基于实体和命令，现在识别聚合（业务一致性边界）。

**识别过程**：
1. **订单聚合**：
   - 聚合根：Order
   - 内部实体：OrderItem
   - 不变条件：订单总额 = 所有订单项小计之和
   - 理由：订单项和订单总额必须强一致
   - **对应目录**：`domain/entities/order/`（聚合根目录）

2. **库存聚合**：
   - 聚合根：InventoryItem
   - 不变条件：库存数量不能为负数
   - 理由：库存扣减需原子操作，防止超卖
   - **对应目录**：`domain/entities/inventory/`（聚合根目录）

3. **购物车聚合**：
   - 聚合根：Cart
   - 内部实体：CartItem
   - 不变条件：购物车总价 = 所有商品小计之和
   - **对应目录**：`domain/entities/cart/`（聚合根目录）

**关键产出**：
- ✅ **Domain聚合目录清单**：确定了3个聚合目录
  - `domain/entities/order/` - 订单聚合
  - `domain/entities/inventory/` - 库存聚合
  - `domain/entities/cart/` - 购物车聚合
- ✅ **每个聚合的主要业务流程**：
  - Order聚合：创建订单、取消订单、确认收货（从用例中提取）
  - Inventory聚合：预留库存、释放库存、扣减库存（从用例中提取）
  - Cart聚合：添加商品、移除商品、清空购物车（从用例中提取）
- ✅ **每个聚合的不变条件**：已明确
- ✅ **每个聚合的职责边界**：已明确
- ✅ **每个聚合的对外服务方式**：已明确（聚合根方法、工厂方法、领域事件）

**文档更新**：`docs/ddd/2-领域建模分析/03-domain-aggregates-analysis.md`

**需要您确认**：
1. 聚合边界是否合理？
2. 不变条件是否完整？
3. 是否有遗漏的聚合？

请确认或提出修改建议。
### 1.5 限界上下文识别
text
你：基于聚合，现在识别限界上下文。

**识别的上下文**：
1. **订单上下文**（Order Context）：
   - 核心职责：订单生命周期管理
   - 包含聚合：Order, Payment
   - 用例：CreateOrder, CancelOrder, QueryOrder
   - **对应模块目录**：`modules/order/`

2. **库存上下文**（Inventory Context）：
   - 核心职责：库存数量与预留管理
   - 包含聚合：InventoryItem
   - 用例：ReserveInventory, ReleaseInventory, QueryInventory
   - **对应模块目录**：`modules/inventory/`

3. **购物车上下文**（Cart Context）：
   - 核心职责：购物车管理
   - 包含聚合：Cart
   - 用例：AddToCart, RemoveFromCart, ClearCart
   - **对应模块目录**：`modules/cart/`

**上下文映射关系**：
- Order Context → Inventory Context（同步调用，预留库存）
- Order Context → Cart Context（结算后清空购物车）

**关键产出**：
- ✅ **限界上下文清单**：确定了3个上下文
- ✅ **每个上下文的模块目录**：已明确
- ✅ **每个上下文的用例列表**：已明确

**文档更新**：`docs/ddd/3-战略设计/01-bounded-contexts-from-aggregates.md`

**需要您确认**：
1. 上下文划分是否合理？
2. 上下文边界是否清晰？
3. 上下文关系是否正确？

请确认或提出修改建议。
### 1.6 目录结构确定
text
你：基于限界上下文，现在确定代码目录结构。

**目录结构设计**：
```
internal/
├── modules/
│   ├── order/                    # 订单上下文
│   │   ├── module.go             # 模块入口
│   │   ├── ports/                # 对外接口
│   │   ├── application/          # 应用层
│   │   ├── domain/               # 领域层
│   │   └── infrastructure/       # 基础设施层
│   ├── inventory/                # 库存上下文
│   └── cart/                     # 购物车上下文
```

**文档位置**：`docs/ddd/6-代码设计/01-directory-structure.md`

**需要您确认**：
1. 目录结构是否符合项目规范？
2. 模块划分是否清晰？
3. 是否需要调整？

请确认或提出修改建议。

---

## 阶段2：用例实现设计（逐个用例深入）

**目标**：为每个用例设计详细的实现方案

**关键决策点**：
- ⭐ **决策点2.1**：确定Application Service数量和接口（在深入设计前汇总）
- ⭐ **决策点2.2**：确定Ports对外服务接口（每个上下文的对外接口）
- ⭐ **决策点2.3**：确定Domain Service接口（跨聚合逻辑和复杂业务规则）

**工作方式**：
1. **先汇总**：汇总所有用例，确定Application Service组织方式
2. **再深入**：选择一个用例深入设计
3. **设计接口**：设计应用层接口（Command/Query/DTO）
4. **识别领域服务**：使用四步分析法识别和定义领域服务接口（关键决策点2.3）
5. **设计逻辑**：设计领域层逻辑（聚合、领域服务）
6. **设计流程**：设计实现流程（调用链）
7. **设计Ports**：设计对外服务接口（Ports）

**文档追踪**：
- `docs/ddd/4-战术设计/[context-name]/02-application-services.md`（新增：应用服务汇总）
- `docs/ddd/4-战术设计/[context-name]/03-commands.md`
- `docs/ddd/4-战术设计/[context-name]/04-aggregates.md`
- `docs/ddd/4-战术设计/[context-name]/06-domain-services.md`
- `docs/ddd/4-战术设计/[context-name]/09-ports-interfaces.md`（新增：Ports接口）
- `docs/ddd/5-实现准备/sub-processes/[context]-process.yaml`

### 2.1 应用服务汇总设计（关键决策点2.1：确定Application Service数量和接口）

**目标**：汇总所有用例，确定Application Service的组织方式和数量

**参考文档**：`@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`, `@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

**工作方式**：按聚合根组织应用服务，一个聚合根对应一个应用服务文件

#### 2.1.1 应用服务组织原则

**核心原则**：**一个聚合根对应一个应用服务文件**

**组织方式对比**：

| 组织方式                 | 文件结构                                                | 优点                       | 缺点                         | 推荐度   |
| ------------------------ | ------------------------------------------------------- | -------------------------- | ---------------------------- | -------- |
| **按聚合根组织**（推荐） | `order_application_service.go` 包含所有Order用例        | 高内聚、依赖集中、易于维护 | -                            | ✅ 推荐   |
| 按用例组织               | `create_order_service.go`, `cancel_order_service.go` 等 | 职责单一                   | 文件过多、依赖重复、难以维护 | ❌ 不推荐 |

**为什么按聚合根组织**：

1. **高内聚**：所有围绕同一聚合的用例组织在一起，便于理解和维护
2. **依赖集中**：所有用例共享相同的仓储和领域服务依赖，只需注入一次
3. **易于维护**：修改一个聚合的逻辑只需修改一个文件
4. **职责清晰**：每个应用服务文件只关注一个聚合根的生命周期

**设计原则**：
- 聚合根 = 业务概念的一致性边界
- 围绕该聚合的所有用例应该组织在一起
- 应用服务文件按聚合根组织

text
你：在深入设计每个用例之前，先汇总所有用例，确定需要几个Application Service。

**应用服务组织原则**（参考 `@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`）：
- **一个聚合根对应一个应用服务文件**
- 该文件包含该聚合根相关的所有用例方法
- 例如：`OrderApplicationService` 包含 `PlaceOrder()`, `CancelOrder()`, `ConfirmReceipt()` 等方法
- **不是**一个用例一个文件，而是按聚合根或功能模块组织

**为什么按聚合根组织**：
1. **高内聚**：所有Order相关用例在一个文件中，便于理解和维护
2. **依赖集中**：所有用例共享相同的仓储（OrderRepository）和领域服务依赖，只需注入一次
3. **易于维护**：修改Order相关逻辑只需修改一个文件
4. **职责清晰**：每个应用服务文件只关注一个聚合根的生命周期

#### 2.1.2 应用服务汇总表

text
你：现在汇总所有用例，确定应用服务组织方式。

**应用服务汇总表**：

| 聚合根    | 应用服务名称                | 包含的用例方法                          | 文件位置                                                | 主要依赖（仓储）    | 主要依赖（领域服务）                 |
| --------- | --------------------------- | --------------------------------------- | ------------------------------------------------------- | ------------------- | ------------------------------------ |
| Order     | OrderApplicationService     | PlaceOrder, CancelOrder, ConfirmReceipt | `application/services/order_application_service.go`     | OrderRepository     | PricingService, InventoryCoordinator |
| Order     | OrderQueryService           | GetOrderDetail, ListOrders              | `application/services/order_query_service.go`           | OrderRepository     | -                                    |
| Inventory | InventoryApplicationService | ReserveInventory, ReleaseInventory      | `application/services/inventory_application_service.go` | InventoryRepository | -                                    |
| Cart      | CartApplicationService      | AddToCart, RemoveFromCart, ClearCart    | `application/services/cart_application_service.go`      | CartRepository      | -                                    |

**应用服务职责说明**：

| 应用服务名称                    | 职责范围                            | 协调的领域对象                                  |
| ------------------------------- | ----------------------------------- | ----------------------------------------------- |
| **OrderApplicationService**     | Order聚合的所有命令用例（改变状态） | Order聚合、PricingService、InventoryCoordinator |
| **OrderQueryService**           | Order聚合的所有查询用例（读取状态） | OrderRepository（只读）                         |
| **InventoryApplicationService** | Inventory聚合的所有用例             | Inventory聚合                                   |
| **CartApplicationService**      | Cart聚合的所有用例                  | Cart聚合                                        |

**关键产出**：
- ✅ **Application Service数量**：确定了4个应用服务
- ✅ **每个应用服务的接口方法**：已明确（方法签名待详细设计）
- ✅ **应用服务文件位置**：已明确
- ✅ **应用服务依赖关系**：已明确（每个服务依赖的仓储和领域服务）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`

**需要您确认**：
1. 应用服务的组织方式是否合理？（一个聚合根一个服务文件）
2. 用例方法是否都分配到了正确的应用服务？
3. 是否有遗漏的应用服务？
4. 应用服务的依赖关系是否合理？

请确认或提出修改建议。

#### 2.1.3 应用服务与领域服务的区别

**核心区别对比表**：

| 维度         | 应用服务 (Application Service)     | 领域服务 (Domain Service)          |
| ------------ | ---------------------------------- | ---------------------------------- |
| **所在层**   | 应用层 (Application Layer)         | 领域层 (Domain Layer)              |
| **职责**     | 协调用例执行流程，不包含业务逻辑   | 封装跨聚合的业务逻辑               |
| **组织原则** | 按聚合根组织文件                   | 按业务能力组织文件                 |
| **何时使用** | 需要编排多个领域对象完成用例       | 业务逻辑涉及多个聚合               |
| **状态**     | 无状态（Stateless）                | 无状态（Stateless）                |
| **输入输出** | DTO/Command → DTO/Response         | 领域对象 → 领域对象                |
| **事务管理** | 是（通常一个用例一个事务）         | 否（由应用层管理）                 |
| **依赖**     | 领域服务、仓储接口、外部服务适配器 | 领域模型（实体、值对象、仓储接口） |
| **调用者**   | 用户界面、API控制器、其他应用服务  | 应用层服务、其他领域服务           |
| **示例**     | `OrderAppService.PlaceOrder()`     | `PricingService.CalculateTotal()`  |

**职责边界说明**：

text
你：现在明确应用服务和领域服务的职责边界。

**应用服务职责**（✅ 应该做）：
1. **用例编排**：协调多个领域对象完成用例流程
2. **事务管理**：管理事务边界（一个用例一个事务）
3. **输入验证**：验证输入参数（技术层面，非业务规则）
4. **错误处理**：转换和包装错误，返回给调用方
5. **调用领域服务**：调用领域服务执行业务逻辑
6. **调用聚合方法**：调用聚合根方法修改聚合状态
7. **调用仓储**：保存和查询聚合
8. **发布领域事件**：在用例完成后发布领域事件

**应用服务职责**（❌ 不应该做）：
1. **包含业务逻辑**：业务逻辑应该在领域层（聚合或领域服务）
2. **包含技术实现**：技术实现在基础设施层
3. **直接操作数据库**：通过仓储接口操作
4. **直接调用外部API**：通过适配器调用

**领域服务职责**（✅ 应该做）：
1. **封装跨聚合业务逻辑**：涉及多个聚合的复杂业务规则
2. **协调多个聚合**：协调多个聚合完成业务操作
3. **外部系统交互**：与外部系统交互的业务逻辑（通过接口隔离）

**领域服务职责**（❌ 不应该做）：
1. **管理事务**：事务管理由应用层负责
2. **包含用例编排逻辑**：用例编排是应用层的职责
3. **直接操作数据库**：通过仓储接口操作

**协作模式示例**：

```go
// 应用服务：协调用例流程（不包含业务逻辑）
func (s *OrderApplicationService) PlaceOrder(cmd PlaceOrderCommand) (*OrderResult, error) {
    // 1. 输入验证（技术层面）
    if err := validateCommand(cmd); err != nil {
        return nil, err
    }
    
    // 2. 调用领域服务：检查库存（业务逻辑在领域服务）
    stockOk, err := s.inventoryCoordinator.CheckStockAvailability(cmd.Items)
    if err != nil {
        return nil, err
    }
    
    // 3. 调用领域服务：计算价格（业务逻辑在领域服务）
    total, err := s.pricingService.CalculateOrderTotal(cmd.Items, cmd.CustomerID, cmd.CouponCode)
    if err != nil {
        return nil, err
    }
    
    // 4. 创建聚合（调用工厂方法）
    order, err := domain.NewOrder(cmd.CustomerID, cmd.Items, total)
    if err != nil {
        return nil, err
    }
    
    // 5. 保存聚合
    if err := s.orderRepo.Save(order); err != nil {
        return nil, err
    }
    
    // 6. 发布领域事件
    s.eventPublisher.Publish(domain.NewOrderCreatedEvent(order.ID()))
    
    // 7. 返回DTO
    return &OrderResult{OrderID: order.ID(), Total: total}, nil
}
```

**需要您确认**：
1. 应用服务和领域服务的职责边界是否清晰？
2. 是否有职责混淆的情况需要调整？

请确认或提出修改建议。
### 2.2 选择用例深入设计
text
你：现在我们需要逐个用例深入设计。让我们从核心用例开始。

**建议的优先级**：
1. **CheckoutCart**（结算购物车）- 核心业务流程
2. **CreateOrder**（创建订单）- 基础功能
3. **ReserveInventory**（预留库存）- 关键业务规则

**您想先设计哪个用例？**

如果选择 CheckoutCart，我将：
1. 设计应用层接口（CheckoutCommand, CheckoutResult）
2. 识别领域服务接口（使用四步分析法，阶段2.4）
3. 设计领域层逻辑（Order聚合、领域服务）
4. 设计实现流程（完整的调用链）
5. 创建 Mock 实现验证

请告诉我您的选择。
### 2.3 应用层接口详细设计

**目标**：为每个应用服务设计详细的接口方法签名

**参考文档**：`@.cursor/rules/ddd-6-1-usecase-2-applayer.mdc`, `@.cursor/rules/ddd-100-app-service.mdc`

**工作方式**：基于用例分析和应用服务汇总，设计每个应用服务的详细接口

#### 2.3.1 应用服务接口设计原则

**核心设计原则**：

| 原则                     | 说明                                           | 示例                                 |
| ------------------------ | ---------------------------------------------- | ------------------------------------ |
| **一个用例对应一个方法** | 每个用例对应一个应用服务方法                   | `PlaceOrder()` 对应创建订单用例      |
| **使用命令对象作为输入** | 命令用例使用Command对象，查询用例使用Query对象 | `PlaceOrderCommand`, `GetOrderQuery` |
| **返回DTO或领域事件**    | 返回数据传输对象，不直接返回领域对象           | `OrderDTO`, `OrderResult`            |
| **异常通过返回值**       | 使用Go的error返回值，不panic                   | `(*OrderResult, error)`              |
| **不包含业务逻辑**       | 只负责编排，业务逻辑在领域层                   | 调用领域服务，不实现业务规则         |

**应用服务 vs 领域服务接口对比**：

| 对比项       | 应用服务接口             | 领域服务接口               |
| ------------ | ------------------------ | -------------------------- |
| **输入类型** | Command/Query对象（DTO） | 领域对象（实体、值对象）   |
| **输出类型** | DTO/Response             | 领域对象（值对象）         |
| **方法命名** | 用例动作（PlaceOrder）   | 业务能力（CalculateTotal） |
| **职责**     | 协调用例流程             | 封装业务逻辑               |

text
你：基于用例分析和应用服务汇总，现在设计每个应用服务的详细接口。

**设计原则**：
- 一个用例对应一个应用服务方法
- 使用命令对象（Command）作为输入
- 返回DTO或领域事件
- 异常通过返回值而非panic
- **不包含业务逻辑**：只负责编排，业务逻辑在领域层

#### 2.3.2 应用服务接口设计示例

**接口设计示例**：

```go
// ============ 应用服务接口定义 ============
// 📁 application/services/order_application_service.go

// OrderApplicationService 订单应用服务接口
// 职责：协调Order聚合的所有用例，不包含业务逻辑
type OrderApplicationService interface {
    // PlaceOrder 创建订单用例
    // 输入：PlaceOrderCommand - 包含用户ID、商品列表、送货地址等
    // 输出：OrderResult - 包含订单ID、总金额、预计送达时间
    // 职责：协调流程（调用领域服务、创建聚合、保存、发布事件）
    // 异常：返回错误而非panic
    PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderResult, error)
    
    // CancelOrder 取消订单用例
    // 输入：CancelOrderCommand - 包含订单ID、取消原因
    // 输出：OrderCancelledResult - 包含取消结果
    // 职责：协调流程（获取订单、调用聚合方法、保存、发布事件）
    CancelOrder(ctx context.Context, cmd CancelOrderCommand) (*OrderCancelledResult, error)
    
    // ConfirmReceipt 确认收货用例
    // 输入：ConfirmReceiptCommand - 包含订单ID
    // 输出：OrderConfirmedResult - 包含确认结果
    // 职责：协调流程（获取订单、调用聚合方法、保存、发布事件）
    ConfirmReceipt(ctx context.Context, cmd ConfirmReceiptCommand) (*OrderConfirmedResult, error)
}

// ============ 命令对象定义 ============
// 📁 application/commands/place_order_command.go

// PlaceOrderCommand 创建订单命令
// 特点：只包含数据，无业务逻辑
type PlaceOrderCommand struct {
    UserID          string         `json:"user_id" validate:"required"`
    CartID          string         `json:"cart_id" validate:"required"`
    PaymentMethod   PaymentMethod  `json:"payment_method" validate:"required"`
    ShippingAddress Address        `json:"shipping_address" validate:"required"`
    CouponCode      *string        `json:"coupon_code,omitempty"` // 可选
}

// ============ DTO定义 ============
// 📁 application/dtos/order_result.go

// OrderResult 订单结果DTO
// 特点：只包含展示数据，无业务逻辑
type OrderResult struct {
    OrderID           string    `json:"order_id"`
    TotalAmount       Money     `json:"total_amount"`
    EstimatedDelivery time.Time `json:"estimated_delivery"`
    NextSteps         []string  `json:"next_steps"` // 下一步提示
}
```

**应用服务实现示例**（展示职责边界）：

```go
// ============ 应用服务实现 ============
// 📁 application/services/order_application_service_impl.go

type orderApplicationServiceImpl struct {
    // 依赖：当前聚合的仓储
    orderRepo domain.OrderRepository
    
    // 依赖：领域服务（跨聚合业务逻辑）
    pricingService   domain.PricingService
    inventoryService domain.InventoryCoordinator
    paymentService   domain.PaymentProcessor
    
    // 依赖：其他聚合的仓储（只读）
    cartRepo     domain.CartRepository
    customerRepo domain.CustomerRepository
    
    // 依赖：基础设施服务
    eventPublisher EventPublisher
    logger         Logger
}

func (s *orderApplicationServiceImpl) PlaceOrder(ctx context.Context, cmd PlaceOrderCommand) (*OrderResult, error) {
    // ✅ 应用服务职责：用例编排（不包含业务逻辑）
    
    // 1. 输入验证（技术层面）
    if err := validateCommand(cmd); err != nil {
        return nil, fmt.Errorf("输入验证失败: %w", err)
    }
    
    // 2. 获取购物车（调用仓储）
    cart, err := s.cartRepo.FindByID(ctx, cmd.CartID)
    if err != nil {
        return nil, fmt.Errorf("获取购物车失败: %w", err)
    }
    
    // 3. 调用领域服务：检查库存（业务逻辑在领域服务）
    stockOk, err := s.inventoryService.CheckStockAvailability(ctx, cart.Items)
    if err != nil {
        return nil, fmt.Errorf("库存检查失败: %w", err)
    }
    if !stockOk {
        return nil, errors.New("库存不足")
    }
    
    // 4. 调用领域服务：计算价格（业务逻辑在领域服务）
    total, err := s.pricingService.CalculateOrderTotal(
        ctx,
        cart.Items,
        cmd.UserID,
        cmd.CouponCode,
    )
    if err != nil {
        return nil, fmt.Errorf("价格计算失败: %w", err)
    }
    
    // 5. 创建聚合（调用工厂方法，业务逻辑在聚合内部）
    // 工厂方法封装了创建逻辑和业务规则验证
    order, err := domain.NewOrder(cmd.UserID, cart.Items, total, cmd.ShippingAddress)
    if err != nil {
        return nil, fmt.Errorf("创建订单失败: %w", err)
    }
    
    // 注意：聚合创建后，可以通过聚合根方法修改状态
    // 例如：order.AddItem(), order.ConfirmPayment() 等
    
    // 6. 保存聚合（调用仓储）
    if err := s.orderRepo.Save(ctx, order); err != nil {
        return nil, fmt.Errorf("保存订单失败: %w", err)
    }
    
    // 7. 调用领域服务：预留库存（业务逻辑在领域服务）
    reservationID, err := s.inventoryService.ReserveStockForOrder(ctx, order.ID(), cart.Items)
    if err != nil {
        // 补偿：删除订单
        s.orderRepo.Delete(ctx, order.ID())
        return nil, fmt.Errorf("库存预留失败: %w", err)
    }
    
    // 8. 发布领域事件
    s.eventPublisher.Publish(domain.NewOrderCreatedEvent(order.ID()))
    
    // 9. 返回DTO（转换为展示数据）
    return &OrderResult{
        OrderID:           order.ID(),
        TotalAmount:       total,
        EstimatedDelivery: calculateEstimatedDelivery(cmd.ShippingAddress),
        NextSteps: []string{
            "请前往支付页面完成支付",
            "支付成功后订单将进入处理流程",
        },
    }, nil
}

// ============ 职责边界说明 ============
// ✅ 应用服务只负责编排，不包含业务逻辑：
// - 库存检查的业务逻辑在 InventoryCoordinator 领域服务中
// - 价格计算的业务逻辑在 PricingService 领域服务中
// - 订单创建的业务逻辑在 Order 聚合的工厂方法中
// - 应用服务只负责协调这些调用的顺序和错误处理
```

**关键产出**：
- ✅ **应用服务接口方法签名**：已明确（输入、输出、职责）
- ✅ **命令对象定义**：已明确（PlaceOrderCommand等）
- ✅ **DTO定义**：已明确（OrderResult等）
- ✅ **应用服务实现示例**：已明确（展示职责边界）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`, `docs/ddd/4-战术设计/[context-name]/03-commands.md`

**需要您确认**：
1. 应用服务接口是否覆盖了所有用例？
2. 接口方法命名是否符合业务语言？
3. 命令对象是否包含所有必需的输入参数？
4. DTO是否满足展示需求？
5. 应用服务实现是否只负责编排（不包含业务逻辑）？

请逐项确认或提出修改建议。

#### 2.3.3 应用服务接口设计检查清单

text
你：在完成应用服务接口定义后，进行设计质量检查。

**设计质量检查清单**：

| 检查项       | 说明                             | 验证结果 |
| ------------ | -------------------------------- | -------- |
| **职责验证** | 只负责用例编排，不包含业务逻辑   | ✅ 符合   |
| **组织方式** | 按聚合根组织，一个聚合一个文件   | ✅ 符合   |
| **接口设计** | 一个用例对应一个方法             | ✅ 符合   |
| **输入输出** | 使用Command/Query和DTO           | ✅ 符合   |
| **依赖管理** | 依赖领域服务接口，不依赖具体实现 | ✅ 符合   |
| **事务管理** | 管理事务边界（一个用例一个事务） | ✅ 符合   |
| **错误处理** | 返回error，不panic               | ✅ 符合   |
| **领域事件** | 在用例完成后发布领域事件         | ✅ 符合   |

**文档更新**：`docs/ddd/4-战术设计/[context-name]/02-application-services.md`

**下一步**：应用服务接口定义完成，可以进入领域服务接口识别与定义（阶段2.4）。

### 2.4 领域服务接口识别与定义（关键决策点2.3：确定Domain Service接口）

**目标**：系统化识别和定义领域服务接口，确保跨聚合逻辑和复杂业务规则得到正确封装

**参考文档**：`@.cursor/rules/ddd-100-domain-service.mdc`

**工作方式**：使用四步分析法从业务流程中提取领域服务接口

#### 2.4.1 判断是否需要领域服务

**判断标准表**：

| 场景                 | 示例                                       | 是否需要领域服务 | 理由                   |
| -------------------- | ------------------------------------------ | ---------------- | ---------------------- |
| **跨聚合的业务逻辑** | 订单支付后更新库存状态                     | ✅ 需要           | 涉及多个聚合，需要协调 |
| **复杂的业务规则**   | 根据用户等级、优惠券、促销活动计算最终价格 | ✅ 需要           | 规则复杂，涉及多个实体 |
| **与外部系统交互**   | 调用第三方支付、物流、短信服务             | ✅ 需要           | 需要隔离外部依赖       |
| **单一聚合内部逻辑** | 订单添加商品项                             | ❌ 不需要         | 属于聚合方法           |
| **简单的数据转换**   | 地址格式化显示                             | ❌ 不需要         | 可能是值对象方法       |

**核心判断原则**：
1. **不属于任何聚合的职责**：业务逻辑涉及多个聚合
2. **需要协调多个聚合**：逻辑分散在不同聚合中
3. **需要外部系统交互**：调用第三方服务或基础设施

#### 2.4.1.1 用例协调点分析

text
你：现在分析 CheckoutCart 用例，识别需要领域服务的场景。

**用例流程回顾**：
1. 获取购物车内容 [Cart聚合]
2. 检查商品库存 [Inventory聚合] ← 🟡 协调点
3. 计算订单总价 [多个规则] ← 🟡 协调点
4. 创建订单 [Order聚合]
5. 预留库存 [Inventory聚合] ← 🟡 协调点
6. 初始化支付 [外部系统] ← 🟡 协调点
7. 清空购物车 [Cart聚合]
8. 发送通知 [外部系统] ← 🟡 协调点

**协调点分析**：
- **协调点1：库存检查** → 涉及Cart和Inventory两个聚合 → ✅ 需要领域服务
- **协调点2：价格计算** → 涉及商品、优惠券、会员、促销等多个规则 → ✅ 需要领域服务
- **协调点3：预留库存** → 涉及Order和Inventory两个聚合 → ✅ 需要领域服务
- **协调点4：支付初始化** → 与外部支付系统交互 → ✅ 需要领域服务
- **协调点5：发送通知** → 与外部通知系统交互 → ✅ 需要领域服务

**需要您确认**：
1. 这些协调点是否都识别正确？
2. 是否有遗漏的协调点？
3. 是否有误判的协调点（实际不需要领域服务）？

请确认或提出修改建议。

#### 2.4.2 四步分析法识别领域服务接口

**方法说明**：使用四步分析法系统化识别和定义领域服务接口（参考 `@.cursor/rules/ddd-100-domain-service.mdc`）

**四步流程概览**：
1. **步骤1**：分析业务流程中的"协调点"（标记涉及多个聚合或外部系统的操作）
2. **步骤2**：识别每个协调点是否需要领域服务（使用判断标准表）
3. **步骤3**：定义服务接口的输入和输出（使用领域对象）
4. **步骤4**：确定接口粒度（单一职责验证）

#### 2.4.2.1 步骤1：分析业务流程中的"协调点"

text
你：基于协调点分析，现在使用四步分析法识别领域服务接口。

**已识别的协调点**：
1. 🟡 **库存协调**：涉及Cart和Inventory聚合
2. 🟡 **价格计算**：涉及商品、优惠券、会员、促销等多个规则
3. 🟡 **库存预留**：涉及Order和Inventory聚合
4. 🟡 **支付处理**：与外部支付系统交互
5. 🟡 **通知发送**：与外部通知系统交互

**下一步**：进入步骤2，判断每个协调点是否需要领域服务。

#### 2.4.2.2 步骤2：识别每个协调点是否需要领域服务

text
你：现在判断每个协调点是否需要领域服务。

**判断结果**：

| 协调点   | 涉及内容                  | 是否需要领域服务 | 判断理由                   |
| -------- | ------------------------- | ---------------- | -------------------------- |
| 库存协调 | Cart聚合 + Inventory聚合  | ✅ 需要           | 跨聚合操作，需要协调       |
| 价格计算 | 商品、优惠券、会员、促销  | ✅ 需要           | 复杂业务规则，涉及多个实体 |
| 库存预留 | Order聚合 + Inventory聚合 | ✅ 需要           | 跨聚合操作，需要事务性     |
| 支付处理 | 外部支付系统              | ✅ 需要           | 外部系统交互，需要隔离     |
| 通知发送 | 外部通知系统              | ✅ 需要           | 外部系统交互，需要隔离     |

**需要您确认**：
1. 这个判断是否准确？
2. 是否有协调点可以合并到聚合方法中？

请确认或提出修改建议。

#### 2.4.2.3 步骤3：定义服务接口的输入和输出

text
你：现在为每个需要领域服务的协调点定义接口契约。

**领域服务接口汇总表**：

| 领域服务名称                | 职责         | 接口方法                                                           | 输入                                           | 输出                                       | 文件位置                                      |
| --------------------------- | ------------ | ------------------------------------------------------------------ | ---------------------------------------------- | ------------------------------------------ | --------------------------------------------- |
| **InventoryCoordinator**    | 库存协调服务 | CheckStockAvailability, ReserveStockForOrder, ReleaseReservedStock | CartItem列表, OrderID, ReservationID           | StockCheckResult, ReservationResult, error | `domain/services/inventory_coordinator.go`    |
| **PricingCalculator**       | 价格计算服务 | CalculateOrderTotal, CalculateShippingFee                          | OrderItem列表, CustomerTier, Coupon, Promotion | OrderTotal, ShippingFee                    | `domain/services/pricing_calculator.go`       |
| **PaymentProcessor**        | 支付处理服务 | CreatePaymentOrder, QueryPaymentStatus, ProcessRefund              | OrderID, Money, PaymentMethod                  | PaymentOrder, PaymentStatus, RefundResult  | `domain/services/payment_processor.go`        |
| **NotificationCoordinator** | 通知协调服务 | SendOrderConfirmation, SendInventoryAlert                          | Order, Customer                                | error                                      | `domain/services/notification_coordinator.go` |

**接口设计示例**：

```go
// 1. 库存协调服务 - 负责跨聚合的库存操作
type InventoryCoordinator interface {
    // CheckStockAvailability 批量检查多个商品的库存
    // 输入：购物车商品列表
    // 输出：库存检查结果（每个商品的可用数量）
    CheckStockAvailability(ctx context.Context, items []CartItem) (StockCheckResult, error)
    
    // ReserveStockForOrder 为订单预留库存（涉及多个商品）
    // 输入：订单ID、订单项列表
    // 输出：预留结果（预留ID、预留的商品列表）
    ReserveStockForOrder(ctx context.Context, orderID OrderID, items []OrderItem) (ReservationResult, error)
    
    // ReleaseReservedStock 释放预留的库存（支付失败等场景）
    // 输入：预留ID
    // 输出：释放结果
    ReleaseReservedStock(ctx context.Context, reservationID string) error
}

// 2. 定价计算服务 - 复杂的价格计算规则
type PricingCalculator interface {
    // CalculateOrderTotal 计算订单总价（考虑多种规则）
    // 输入：商品列表、客户等级、优惠券、促销活动
    // 输出：订单总价（包含商品总额、折扣、运费、应付总额）
    CalculateOrderTotal(
        ctx context.Context,
        items []PricedItem,
        customerTier CustomerTier,
        coupons []CouponCode,
        promotions []Promotion,
    ) (OrderTotal, error)
    
    // CalculateShippingFee 计算运费（基于地址、重量、体积）
    // 输入：送货地址、商品列表
    // 输出：运费金额
    CalculateShippingFee(
        ctx context.Context,
        address ShippingAddress,
        items []ShippingItem,
    ) (ShippingFee, error)
}

// 3. 支付处理服务 - 与外部支付系统交互
type PaymentProcessor interface {
    // CreatePaymentOrder 创建支付订单
    // 输入：订单ID、金额、支付方式、客户信息
    // 输出：支付订单（包含支付ID、支付链接）
    CreatePaymentOrder(
        ctx context.Context,
        orderID OrderID,
        amount Money,
        paymentMethod PaymentMethod,
        customerInfo CustomerInfo,
    ) (PaymentOrder, error)
    
    // QueryPaymentStatus 查询支付状态
    // 输入：支付ID
    // 输出：支付状态
    QueryPaymentStatus(ctx context.Context, paymentID string) (PaymentStatus, error)
    
    // ProcessRefund 退款处理
    // 输入：支付ID、退款金额
    // 输出：退款结果
    ProcessRefund(ctx context.Context, paymentID string, amount Money) (RefundResult, error)
}

// 4. 通知协调服务 - 发送各种通知
type NotificationCoordinator interface {
    // SendOrderConfirmation 发送订单确认通知
    // 输入：订单、客户
    // 输出：发送结果
    SendOrderConfirmation(
        ctx context.Context,
        order *Order,
        customer *Customer,
    ) error
    
    // SendInventoryAlert 发送库存预警通知
    // 输入：商品ID、当前库存、预警阈值
    // 输出：发送结果
    SendInventoryAlert(
        ctx context.Context,
        productID ProductID,
        currentStock int,
        threshold int,
    ) error
}
```

**关键产出**：
- ✅ **领域服务接口清单**：确定了4个领域服务接口
- ✅ **每个接口的方法签名**：已明确（输入、输出、职责）
- ✅ **接口文件位置**：已明确（`domain/services/`）

**文档更新**：`docs/ddd/4-战术设计/[context-name]/06-domain-services.md`

**需要您确认**：
1. 领域服务接口是否覆盖了所有协调点？
2. 接口方法命名是否符合业务语言？
3. 输入输出是否使用领域对象（而非原始类型）？
4. 接口粒度是否合适（单一职责）？

请确认或提出修改建议。

#### 2.4.2.4 步骤4：确定接口粒度（单一职责验证）

text
你：现在验证每个领域服务接口的粒度是否合适。

**接口粒度检查**：

| 领域服务                    | 职责数量                            | 是否单一职责 | 建议                     |
| --------------------------- | ----------------------------------- | ------------ | ------------------------ |
| **InventoryCoordinator**    | 3个方法（检查、预留、释放）         | ✅ 是         | 都围绕库存协调，职责清晰 |
| **PricingCalculator**       | 2个方法（计算总价、计算运费）       | ✅ 是         | 都围绕价格计算，职责清晰 |
| **PaymentProcessor**        | 3个方法（创建支付、查询状态、退款） | ✅ 是         | 都围绕支付处理，职责清晰 |
| **NotificationCoordinator** | 2个方法（订单确认、库存预警）       | ✅ 是         | 都围绕通知发送，职责清晰 |

**接口设计原则验证**：

✅ **原则1：使用领域语言**
- 好的：`ReserveStockForOrder`（使用业务术语）
- 不好的：`LockItems`（使用技术术语）

✅ **原则2：输入输出使用领域对象**
- 好的：`CalculateOrderTotal(items []OrderItem, customer CustomerTier) (OrderTotal, error)`
- 不好的：`Calculate(items []map[string]interface{}) (float64, error)`

✅ **原则3：单一职责**
- 好的：每个服务只做一件事（库存协调、价格计算、支付处理、通知发送）
- 不好的：一个服务做多件事（如：既处理库存又处理支付）

**需要您确认**：
1. 接口粒度是否合适？
2. 是否有职责混杂的服务需要拆分？
3. 是否有功能相似的服务可以合并？

请确认或提出修改建议。

#### 2.4.3 领域服务接口设计检查清单

text
你：在完成领域服务接口定义后，进行设计质量检查。

**设计质量检查清单**：

| 检查项           | 说明                             | 验证结果         |
| ---------------- | -------------------------------- | ---------------- |
| **职责验证**     | 业务逻辑涉及多个聚合或外部系统   | ✅ 所有服务都符合 |
| **单一职责**     | 每个接口只做一件事               | ✅ 所有服务都符合 |
| **无状态**       | 服务本身不维护业务状态           | ✅ 所有服务都符合 |
| **使用领域语言** | 方法名和参数使用业务术语         | ✅ 所有服务都符合 |
| **输入明确**     | 参数使用领域对象（实体、值对象） | ✅ 所有服务都符合 |
| **输出明确**     | 返回领域对象或明确的错误         | ✅ 所有服务都符合 |
| **可测试**       | 接口易于模拟和测试               | ✅ 所有服务都符合 |
| **可替换**       | 不同实现可替换（如：Mock实现）   | ✅ 所有服务都符合 |

**文档更新**：`docs/ddd/4-战术设计/[context-name]/06-domain-services.md`

**下一步**：领域服务接口定义完成，可以进入应用层协调逻辑设计。

---

### 2.5 Ports接口设计（关键决策点2.2：确定对外服务接口）
text
你：现在设计每个上下文的对外服务接口（Ports）。

**Ports设计原则**（参考 `@.cursor/rules/ddd-3-context-ports.mdc`）：
- 使用四步分析法确定端口内容
- 接口定义在调用方领域（依赖倒置）
- 通过Ports暴露功能，隐藏内部细节

**Ports接口汇总表**：

| 上下文    | Ports服务接口      | 接口方法                   | 文件位置                                |
| --------- | ------------------ | -------------------------- | --------------------------------------- |
| Order     | IOrderService      | PlaceOrder, CancelOrder    | `ports/services/order_service.go`       |
| Order     | IOrderQueryService | GetOrderDetail, ListOrders | `ports/services/order_query_service.go` |
| Inventory | IInventoryService  | ReserveStock, ReleaseStock | `ports/services/inventory_service.go`   |
| Cart      | ICartService       | AddItem, RemoveItem, Clear | `ports/services/cart_service.go`        |

**关键产出**：
- ✅ **每个上下文的对外服务接口**：已明确
- ✅ **每个接口的方法列表**：已明确
- ✅ **Ports文件位置**：已明确

**文档更新**：`docs/ddd/4-战术设计/[context-name]/09-ports-interfaces.md`

**需要您确认**：
1. Ports接口是否覆盖了所有对外服务需求？
2. 接口方法命名是否符合业务语言？
3. 是否有遗漏的Ports接口？

请确认或提出修改建议。

### 2.6 领域层逻辑设计
text
你：现在深入探讨 CheckoutCart 在领域层的逻辑：

**输入**：用户ID、购物车ID、支付方式、送货地址、优惠券（可选）
**处理**：验证库存→计算总价→创建订单→初始化支付→清空购物车
**输出**：订单ID、支付信息、预计送达时间

**需要您确认**：
1. 这个接口是否覆盖了所有业务需求？
2. 是否有遗漏的输入参数？
3. 输出结果是否满足后续操作需要？

请逐项确认或提出修改建议。

### 2.7 领域层逻辑详细设计

**目标**：深入设计领域层的业务逻辑，明确聚合根交互和领域服务调用

**参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

**工作方式**：基于用例流程，设计聚合根方法和领域服务调用

**关键产出**（代码生成前驱条件）：
- ✅ **聚合根方法签名**：每个聚合根方法的具体签名（参数、返回值、错误类型）
- ✅ **聚合根工厂方法逻辑**：工厂方法的具体创建步骤和验证规则
- ✅ **领域服务业务逻辑**：每个领域服务方法的具体业务逻辑（算法、规则、执行步骤）
- ✅ **领域事件触发时机**：每个领域事件在哪个聚合的哪个方法中触发
- ✅ **领域事件携带数据**：每个领域事件携带哪些数据
- ✅ **领域事件订阅者**：每个领域事件的订阅者列表

text
你：现在我们深入探讨 CheckoutCart 在领域层的逻辑：

**聚合根交互**（通过聚合根方法，参考阶段4.3.1聚合对外服务方式）：
1. **Cart聚合**：
   - 调用 `Cart.GetItems()` 获取商品列表（聚合根方法）
   - 调用 `Cart.Clear()` 清空购物车（聚合根方法）
2. **Order聚合**：
   - 调用 `NewOrder()` 工厂方法创建订单（工厂方法，参考阶段4.3.1方式2）
   - 调用 `Order.AddItem()` 添加订单项（聚合根方法，注意：计算总价通过PricingCalculator领域服务）
   - 调用 `Order.ConfirmPayment()` 确认支付（聚合根方法，会发布OrderPaid事件）
3. **Inventory聚合**：
   - 检查库存（通过InventoryCoordinator领域服务）
   - 调用 `InventoryItem.Reserve()` 预留库存（聚合根方法）

**领域服务调用**（参考阶段2.4中定义的接口）：
1. **InventoryCoordinator**：检查库存、预留库存、释放库存
2. **PricingCalculator**：计算订单总价、计算运费
3. **PaymentProcessor**：创建支付订单、查询支付状态
4. **NotificationCoordinator**：发送订单确认通知

**值对象约束**：
- Money：不能为负数，支持货币转换
- Address：需要验证格式，支持国际地址
- PaymentMethod：不同支付方式有不同验证规则

**业务规则**：
1. 库存检查规则：预售商品允许负库存吗？
2. 价格计算规则：优惠券和会员折扣的叠加顺序？
3. 地址验证规则：是否支持货到付款地区的限制？

**聚合设计要点**（参考阶段4.3聚合代码生成模式）：
- ✅ **Rich Domain Model**：业务逻辑封装在聚合内部，避免贫血模型
- ✅ **聚合根方法**：通过聚合根方法暴露业务操作，维护不变条件
- ✅ **工厂方法**：复杂创建逻辑使用工厂方法
- ✅ **领域事件**：状态变化时发布领域事件（如OrderPaid事件）

**聚合根方法签名设计**（代码生成前驱条件）：
- **Order聚合根方法**：
  - `AddItem(productID ProductID, quantity int, unitPrice Money) error`
  - `ConfirmPayment(paymentID string, amount Money) error`
  - `Cancel(reason string) error`
- **Inventory聚合根方法**：
  - `Reserve(quantity int) error`
  - `Release(quantity int) error`
  - `Deduct(quantity int) error`
- **Cart聚合根方法**：
  - `AddItem(productID ProductID, quantity int) error`
  - `RemoveItem(productID ProductID) error`
  - `Clear() error`

**领域服务业务逻辑设计**（代码生成前驱条件）：
- **PricingCalculator.CalculateOrderTotal() 业务逻辑**：
  1. 获取商品基础价格（调用ProductRepository）
  2. 计算商品总额
  3. 获取客户等级折扣（调用CustomerRepository）
  4. 计算会员折扣
  5. 计算优惠券折扣（如果提供）
  6. 应用业务规则：会员折扣和优惠券不能叠加，取最大
  7. 返回最终价格
- **InventoryCoordinator.CheckStockAvailability() 业务逻辑**：
  1. 遍历商品列表
  2. 查询每个商品的库存（调用InventoryRepository）
  3. 检查库存是否充足
  4. 返回检查结果

**领域事件触发时机设计**（代码生成前驱条件）：
- **OrderCreated事件**：
  - 触发时机：Order聚合的NewOrder()工厂方法成功创建订单后
  - 携带数据：OrderID, CustomerID, TotalAmount, CreatedAt
  - 订阅者：InventoryService（预留库存）、NotificationService（发送通知）
- **OrderPaid事件**：
  - 触发时机：Order聚合的ConfirmPayment()方法成功确认支付后
  - 携带数据：OrderID, PaymentID, Amount, PaidAt
  - 订阅者：ShippingService（安排发货）、NotificationService（发送支付确认）

请逐一确认这些业务规则的具体细节。

### 2.8 应用层协调逻辑设计
text
你：在应用层，CheckoutCart需要协调多个聚合和领域服务：

**协调步骤**（使用已定义的领域服务接口和聚合根方法）：
1. 开始事务
2. 调用CartRepository获取购物车
3. 调用**InventoryCoordinator.CheckStockAvailability()**检查库存（使用领域服务）
4. 调用**PricingCalculator.CalculateOrderTotal()**计算价格（使用领域服务）
5. 调用**NewOrder()**工厂方法创建订单（聚合工厂方法，参考阶段4.3.1方式2）
6. 调用OrderRepository保存订单
7. 调用**InventoryCoordinator.ReserveStockForOrder()**预留库存（使用领域服务）
8. 调用**PaymentProcessor.CreatePaymentOrder()**初始化支付（使用领域服务）
9. 获取并发布领域事件（从Order聚合获取OrderCreated事件，参考阶段4.3.1方式3）
10. 调用**NotificationCoordinator.SendOrderConfirmation()**发送通知（使用领域服务）
11. 提交事务

**错误处理**：
- 步骤3失败（库存检查）：返回库存不足错误，回滚
- 步骤4失败（价格计算）：返回价格计算失败错误，回滚
- 步骤6失败（库存预留）：返回库存预留失败错误，回滚订单创建
- 步骤7失败（支付初始化）：返回支付初始化失败错误，回滚订单创建和库存预留
- 步骤9失败（通知发送）：记录日志但不影响主流程（通知失败不影响订单创建）

**事务管理**（代码生成前驱条件）：
- **事务边界**：整个PlaceOrder用例在一个事务中
- **回滚策略**：
  - 库存预留失败 → 删除已创建的订单
  - 支付初始化失败 → 删除订单 + 释放库存
  - 通知发送失败 → 不回滚（记录日志）
- **隔离级别**：READ COMMITTED（读已提交）
- **超时设置**：30秒

**一致性考虑**：
- 订单和库存的最终一致性如何保证？
- 支付失败时，预留的库存如何处理？

**仓储方法需求**（代码生成前驱条件）：
- **OrderRepository需要的方法**：
  - `FindByID(ctx context.Context, id OrderID) (*Order, error)`
  - `Save(ctx context.Context, order *Order) error`
  - `Delete(ctx context.Context, id OrderID) error`
  - `FindByCustomerID(ctx context.Context, customerID CustomerID) ([]*Order, error)`
  - `FindByStatus(ctx context.Context, status OrderStatus) ([]*Order, error)`
- **CartRepository需要的方法**：
  - `FindByID(ctx context.Context, id CartID) (*Cart, error)`
  - `Save(ctx context.Context, cart *Cart) error`
  - `Clear(ctx context.Context, id CartID) error`

请确认这个协调逻辑是否合理。

### 2.9 逻辑确认与调整
text
你：根据您的反馈，我更新了内部逻辑：

**修改点记录**：
1. 库存检查改为**两步验证**：先快速检查，创建订单时再次确认
2. 价格计算**固定顺序**：先会员折扣，再优惠券，最后满减
3. 添加**地址校验服务**：调用外部API验证地址有效性

**未决问题**：
1. 预售商品的库存管理策略？
2. 支付超时后的自动取消时间？
3. 订单创建失败时的补偿机制？

请对这些未决问题提供决策意见。

---

## 阶段3：接口契约详细定义（编码前必须）

**目标**：明确接口的详细规范，确保实现符合预期

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/08-interface-contracts.md`

### 3.1 输入验证和输出格式定义
text
你：现在为 CheckoutCart 设计正常流程的测试用例：

**正常流程测试用例**：
1. **TC-001：正常结算流程**
   - 输入：有效用户ID、有商品的购物车、有效地址、有效支付方式
   - 预期：订单创建成功，返回订单ID和支付信息
   - 验证点：订单状态为"待支付"、库存已预留、购物车已清空

2. **TC-002：使用优惠券结算**
   - 输入：有效优惠券码
   - 预期：价格已应用优惠，订单创建成功
   - 验证点：订单总价 = 商品总额 - 优惠金额

**文档更新**：`docs/ddd/4-战术设计/order-management-context/07-test-cases.md`

请确认这些测试用例是否完整。
### 3.2 异常和边界条件测试用例设计
text
你：现在设计异常流程和边界条件的测试用例：

**异常流程测试用例**：
- TC-003：库存不足 → 返回错误，订单未创建
- TC-004：无效地址 → 返回错误"地址无效"
- TC-005：支付初始化失败 → 返回错误，订单已创建但需补偿

**边界条件测试用例**：
- TC-006：空购物车 → 返回错误"购物车为空"
- TC-007：最大订单金额 → 返回错误"订单金额超过上限"
- TC-008：并发库存检查 → 验证库存扣减的原子性

**文档更新**：`docs/ddd/4-战术设计/order-management-context/07-test-cases.md`

请确认这些测试场景是否完整。

---

## 阶段3：接口契约详细定义（编码前必须）

**目标**：明确接口的详细规范，确保实现符合预期

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/08-interface-contracts.md`

### 4.1 输入验证和输出格式定义

**目标**：明确接口的详细规范，确保实现符合预期

**前驱条件**（代码生成前必须完成）：
- ✅ 应用服务接口方法签名（阶段2.3.2）
- ✅ 命令对象字段（阶段2.3.2）
- ✅ DTO字段（阶段2.3.2）
- ⚠️ 命令对象验证规则（需要在阶段3.1中明确）
- ⚠️ DTO序列化格式（需要在阶段3.1中明确）

text
你：现在定义 CheckoutCart 接口的详细契约：

**输入验证规则**（命令对象验证规则，代码生成前驱条件）：
- UserID：必填，UUID格式，长度36
- CartID：必填，UUID格式，购物车不能为空
- PaymentMethod：必填，枚举值：alipay|wechat|credit_card
- ShippingAddress：必填，需验证格式（省市区街道）
- CouponCode：可选，字母数字，长度6-20

**输出格式**（DTO序列化格式，代码生成前驱条件）：
- OrderID：格式 ORDER-{timestamp}-{random}
- PaymentID：格式 PAY-{timestamp}-{random}
- TotalAmount：精度2位小数
- EstimatedDelivery：预计送达时间
- **序列化格式**：JSON（使用`json`标签）

**错误码定义**：
- CART_EMPTY：购物车为空
- INVENTORY_INSUFFICIENT：库存不足
- INVALID_ADDRESS：地址无效
- PAYMENT_INIT_FAILED：支付初始化失败
- ORDER_AMOUNT_EXCEEDED：订单金额超限

**文档更新**：`docs/ddd/4-战术设计/order-management-context/08-interface-contracts.md`

请确认这些契约定义是否完整。

---

## 阶段4：代码实现设计（核心阶段）⭐

**目标**：将领域模型系统化映射为代码实现，确保代码反映领域设计

**文档追踪**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

### 4.1 领域模型到代码映射设计
text
你：现在进行领域模型到代码的系统化映射设计：

**映射规则表**：

| 领域模型         | 代码实现                                  | 位置                                       | 示例                                     |
| ---------------- | ----------------------------------------- | ------------------------------------------ | ---------------------------------------- |
| **聚合根**       | 结构体（包含业务方法，Rich Domain Model） | `domain/entities/`                         | `Order` 结构体 + `ConfirmPayment()` 方法 |
| **实体**         | 结构体（聚合内部，通过聚合根访问）        | `domain/entities/`                         | `OrderItem` 结构体                       |
| **值对象**       | 结构体（不可变）                          | `domain/valueobjects/`                     | `Money` 结构体（frozen）                 |
| **领域服务接口** | Go interface                              | `domain/services/`                         | `PricingService` 接口                    |
| **领域服务实现** | 结构体实现接口                            | `infrastructure/services/`                 | `PricingServiceImpl`                     |
| **仓储接口**     | Go interface                              | `domain/repositories/`                     | `OrderRepository` 接口                   |
| **仓储实现**     | 结构体实现接口                            | `infrastructure/persistence/repositories/` | `OrderRepositoryImpl`                    |
| **领域事件**     | 结构体（实现DomainEvent）                 | `domain/events/`                           | `OrderCreated` 事件                      |
| **应用服务**     | 结构体（编排逻辑，无业务逻辑）            | `application/services/`（按聚合根组织）    | `OrderApplicationService`                |
| **命令对象**     | 结构体（数据载体）                        | `application/commands/`                    | `CheckoutCommand`                        |
| **DTO**          | 结构体（展示数据）                        | `application/dtos/`                        | `OrderDTO`                               |

**实现模式选择**：
- **简单创建**：直接使用构造函数 `NewOrder(...)`（聚合工厂方法）
- **复杂创建**：使用Factory模式 `OrderFactory.Create(...)`（独立工厂类）
- **聚合状态修改**：通过聚合根方法 `Order.ConfirmPayment()`（Rich Domain Model）
- **聚合状态通知**：通过领域事件 `OrderCreated`（异步通信）
- **复杂查询**：使用Specification模式 `OrderSpecification.ByStatus(...)`
- **跨聚合逻辑**：使用Domain Service `PricingService.CalculateTotal(...)`

**文档更新**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

请确认这个映射规则是否合理。

### 4.2 代码实现顺序设计
text
你：现在设计代码实现的顺序和依赖关系：

**实现顺序**（自底向上）：
1. **值对象**（无依赖）→ `domain/valueobjects/`
   - **前驱条件**：值对象清单、属性、验证规则、业务方法（阶段1.2、阶段2.7）
2. **实体**（依赖值对象）→ `domain/entities/`
   - **前驱条件**：实体清单、完整属性列表、业务方法（阶段1.2、阶段2.7）
3. **领域服务接口**（依赖实体）→ `domain/services/`
   - **前驱条件**：领域服务清单、接口方法签名、依赖关系（阶段2.4）
4. **仓储接口**（依赖聚合根）→ `domain/repositories/`
   - **前驱条件**：聚合根清单、仓储方法需求（阶段1.4、阶段2.8）
5. **领域事件**（依赖实体）→ `domain/events/`
   - **前驱条件**：领域事件清单、触发时机、携带数据、订阅者（阶段1.5、阶段2.7）
6. **命令/查询对象**（依赖值对象）→ `application/commands/`, `application/queries/`
   - **前驱条件**：用例清单、用例输入需求、验证规则（阶段1.1、阶段2.3、阶段3.1）
7. **DTO**（依赖值对象）→ `application/dtos/`
   - **前驱条件**：用例输出需求、DTO字段、序列化格式（阶段2.3、阶段3.1）
8. **应用服务**（依赖领域服务接口、仓储接口）→ `application/services/`（按聚合根组织）
   - **前驱条件**：应用服务清单、接口方法签名、编排流程、事务边界（阶段2.1、阶段2.3、阶段2.8）
9. **仓储实现**（实现仓储接口）→ `infrastructure/persistence/repositories/`
   - **前驱条件**：仓储接口定义、持久化技术选择、数据模型设计、事务管理（阶段4.2）
10. **领域服务实现**（实现领域服务接口）→ `infrastructure/services/`
    - **前驱条件**：领域服务接口定义、业务逻辑、依赖实现（阶段2.4、阶段2.7）

**依赖关系图**：
```
值对象（无依赖）
 ↓
实体（依赖值对象）
 ↓
领域服务接口（依赖实体）
 ↓
应用服务（依赖领域服务接口、仓储接口）
 ├── 按聚合根组织（一个聚合一个文件）
 ├── 只负责编排（不包含业务逻辑）
 └── 管理事务边界
 ↓
基础设施实现（实现接口）
```

**前驱条件检查**（代码生成前必须完成）：
- [ ] 值对象验证规则和业务方法已明确（阶段1.2、阶段2.7）
- [ ] 实体完整属性列表和业务方法已明确（阶段1.2、阶段2.7）
- [ ] 聚合根方法签名已明确（阶段2.7）
- [ ] 领域服务业务逻辑已明确（阶段2.7）
- [ ] 仓储方法需求已明确（阶段2.8）
- [ ] 持久化技术选择已明确（阶段4.2）
- [ ] 领域事件触发时机和携带数据已明确（阶段2.7）

**文档更新**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

**参考文档**：`docs/ddd/代码实现前驱条件分析报告.md`（详细的前驱条件分析）

请确认这个实现顺序是否合理。

### 4.3 DDD实现模式应用指南

**目标**：应用DDD实现模式，确保代码实现符合DDD原则

**前驱条件检查**（代码生成前必须完成）：
- [ ] 聚合根方法签名已明确（阶段2.7）
- [ ] 领域服务业务逻辑已明确（阶段2.7）
- [ ] 工厂方法创建逻辑已明确（阶段2.7）
- [ ] 领域事件触发时机已明确（阶段2.7）
- [ ] 仓储方法需求已明确（阶段2.8）

**参考文档**：`docs/ddd/代码实现前驱条件分析报告.md`（详细的前驱条件分析）

text
你：现在应用DDD实现模式，确保代码实现符合DDD原则：

**实现模式选择指南**：

1. **Repository模式**（必须）
   - **何时使用**：需要持久化聚合根
   - **实现位置**：接口在`domain/repositories/`，实现在`infrastructure/persistence/repositories/`
   - **前驱条件**：
     - ✅ 聚合根清单（阶段1.4）
     - ✅ 仓储方法需求（阶段2.8）
     - ⚠️ 持久化技术选择（需要在阶段4.2中明确）
     - ⚠️ 数据模型设计（需要在阶段4.2中明确）
   - **示例**：
   ```go
   // domain/repositories/order_repository.go
   type OrderRepository interface {
       Save(ctx context.Context, order *Order) error
       FindByID(ctx context.Context, id OrderID) (*Order, error)
   }
   
   // infrastructure/persistence/repositories/order_repository_impl.go
   // 持久化技术选择：内存存储（map）
   // 数据模型：聚合根直接存储，无需ORM映射
   type OrderRepositoryImpl struct {
       orders map[OrderID]*Order
       mu sync.RWMutex
   }
   ```

2. **Factory模式**（复杂创建时使用）
   - **何时使用**：聚合根创建逻辑复杂，需要多个步骤
   - **实现位置**：`domain/factories/` 或 `domain/entities/` 中的工厂函数
   - **前驱条件**：
     - ✅ 聚合根清单（阶段1.4）
     - ⚠️ 工厂方法创建逻辑（需要在阶段2.7中明确）
     - ⚠️ 工厂方法验证规则（需要在阶段2.7中明确）
   - **示例**：
   ```go
   // domain/entities/order_factory.go
   // 工厂方法创建逻辑（从阶段2.7获得）：
   // 1. 验证业务规则（订单项不能为空、地址不能为空）
   // 2. 计算订单总价（调用PricingService）
   // 3. 生成订单ID
   // 4. 创建Order聚合根
   // 5. 设置初始状态为"待支付"
   // 6. 返回Order聚合根
   func NewOrder(customerID CustomerID, items []OrderItem, address Address) (*Order, error) {
       // 验证业务规则（从阶段2.7获得）
       if len(items) == 0 {
           return nil, errors.New("订单项不能为空")
       }
       if address.IsEmpty() {
           return nil, errors.New("收货地址不能为空")
       }
       // 创建聚合根
       return &Order{...}, nil
   }
   ```

3. **Specification模式**（复杂查询时使用）
   - **何时使用**：查询条件复杂，需要组合多个条件
   - **实现位置**：`domain/specifications/`
   - **示例**：
   ```go
   type OrderSpecification interface {
       IsSatisfiedBy(order *Order) bool
   }
   
   type OrderByStatusSpec struct {
       status OrderStatus
   }
   ```

4. **Domain Service模式**（跨聚合逻辑）
   - **何时使用**：业务逻辑涉及多个聚合，不属于单个聚合的职责
   - **识别方法**：使用四步分析法（参考阶段2.4领域服务接口识别与定义）
   - **实现位置**：接口在`domain/services/`，实现在`infrastructure/services/`
   - **前驱条件**：
     - ✅ 领域服务接口定义（阶段2.4）
     - ⚠️ 领域服务业务逻辑（需要在阶段2.7中明确）
     - ⚠️ 领域服务依赖的仓储实现（需要在阶段2.4.2.3或阶段2.7中明确）
   - **示例**：
   ```go
   // domain/services/pricing_calculator.go
   // 参考阶段2.4中定义的接口
   type PricingCalculator interface {
       CalculateOrderTotal(
           ctx context.Context,
           items []PricedItem,
           customerTier CustomerTier,
           coupons []CouponCode,
           promotions []Promotion,
       ) (OrderTotal, error)
   }
   
   // infrastructure/services/pricing_calculator_impl.go
   // 业务逻辑（从阶段2.7获得）：
   // 1. 获取商品基础价格（调用ProductRepository）
   // 2. 计算商品总额
   // 3. 获取客户等级折扣（调用CustomerRepository）
   // 4. 计算会员折扣
   // 5. 计算优惠券折扣（如果提供）
   // 6. 应用业务规则：会员折扣和优惠券不能叠加，取最大
   // 7. 返回最终价格
   type PricingCalculatorImpl struct {
       productRepo  ProductRepository
       customerRepo CustomerRepository
       couponRepo   CouponRepository
   }
   ```

5. **聚合代码生成模式**（聚合对外服务形式）
   - **参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`
   - **核心原则**：聚合是业务一致性的边界，通过聚合根提供对外服务
   - **三种对外服务方式**：聚合根方法、工厂方法、领域事件

#### 4.3.1 聚合对外服务的三种方式

**参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`, `@.cursor/rules/ddd-100-app-aggre-service.mdc`

**聚合对外服务方式对比表**：

| 方式           | 用途             | 何时使用                 | 示例                                  |
| -------------- | ---------------- | ------------------------ | ------------------------------------- |
| **聚合根方法** | 修改聚合内部状态 | 业务逻辑只涉及单个聚合   | `Order.ConfirmPayment()`              |
| **工厂方法**   | 创建复杂聚合     | 聚合创建逻辑复杂         | `NewOrder()`, `OrderFactory.Create()` |
| **领域事件**   | 异步通知外部     | 聚合状态变化需要通知外部 | `OrderCreated` 事件                   |

**方式1：聚合根方法（最常用）**

**原则**：聚合内部业务逻辑，通过聚合根方法暴露

**设计要点**：
- ✅ 封装业务逻辑在聚合内部（Rich Domain Model）
- ✅ 通过方法暴露业务操作，而非直接setter
- ✅ 维护聚合内部一致性（不变条件）
- ✅ 返回错误或void，通过聚合状态变化体现结果

**代码示例**：

```go
// ============ 聚合根方法示例 ============
// 📁 domain/entities/order.go

type Order struct {
    id          OrderID
    items       []OrderItem
    status      OrderStatus
    totalAmount Money
    paymentID   string
    // ... 其他字段
}

// ✅ 正确：通过聚合根方法暴露业务操作
func (o *Order) AddItem(productID ProductID, quantity int, unitPrice Money) error {
    // 业务规则1：已支付的订单不能修改
    if o.status == Paid {
        return errors.New("已支付订单不能添加商品")
    }
    
    // 业务规则2：商品数量必须为正数
    if quantity <= 0 {
        return errors.New("商品数量必须大于0")
    }
    
    // 业务规则3：计算小计并更新总额（维护不变条件）
    item := NewOrderItem(productID, quantity, unitPrice)
    o.items = append(o.items, item)
    o.totalAmount = o.totalAmount.Add(item.Subtotal()) // 自动更新总额
    
    return nil
}

func (o *Order) ConfirmPayment(paymentID string, amount Money) error {
    // 业务规则：支付金额必须等于订单金额
    if !amount.Equals(o.totalAmount) {
        return errors.New("支付金额与订单金额不匹配")
    }
    
    // 业务规则：订单必须处于待支付状态
    if o.status != PendingPayment {
        return errors.New("订单状态不正确")
    }
    
    // 状态转换（业务逻辑在聚合内部）
    o.status = Paid
    o.paymentID = paymentID
    
    // 添加领域事件（状态变化时通知外部）
    o.addDomainEvent(NewOrderPaidEvent(o.id, paymentID, amount))
    
    return nil
}

// ❌ 错误：贫血模型（只有getter/setter，没有业务逻辑）
func (o *Order) SetStatus(status string) {
    o.status = status // 直接修改状态，绕过业务规则验证
}
```

**方式2：工厂方法（创建复杂聚合）**

**原则**：聚合创建逻辑复杂时使用工厂

**设计要点**：
- ✅ 简单创建：使用构造函数 `NewOrder(...)`
- ✅ 复杂创建：使用独立的工厂类 `OrderFactory.Create(...)`
- ✅ 工厂方法封装创建逻辑和业务规则验证

**代码示例**：

```go
// ============ 工厂方法示例 ============
// 📁 domain/entities/order.go

// 方式1：聚合上的静态工厂方法（简单创建）
func NewOrder(customerID CustomerID, items []OrderItem, shippingAddress Address) (*Order, error) {
    // 验证业务规则
    if len(items) == 0 {
        return nil, errors.New("订单必须包含商品")
    }
    
    if shippingAddress.IsEmpty() {
        return nil, errors.New("必须提供收货地址")
    }
    
    // 计算总价（业务逻辑）
    var total Money
    for _, item := range items {
        total = total.Add(item.Subtotal())
    }
    
    // 创建聚合
    return &Order{
        id:               GenerateOrderID(),
        customerID:       customerID,
        items:            items,
        shippingAddress:  shippingAddress,
        totalAmount:      total,
        status:           PendingPayment,
        createdAt:        time.Now(),
    }, nil
}

// 方式2：独立的工厂类（复杂创建）
// 📁 domain/factories/order_factory.go
type OrderFactory struct {
    pricingService PricingService
    ruleEngine     BusinessRuleEngine
}

func (f *OrderFactory) CreateOrder(cmd CreateOrderCommand) (*Order, error) {
    // 复杂的创建逻辑，可能涉及多个步骤和验证
    // 1. 验证输入
    // 2. 调用领域服务计算价格
    // 3. 应用业务规则
    // 4. 创建聚合
    // ...
}
```

**方式3：通过领域事件（异步通信）**

**原则**：聚合状态变化时通知外部

**设计要点**：
- ✅ 聚合内部状态变化时添加领域事件
- ✅ 通过 `DomainEvents()` 方法获取并清空事件
- ✅ 应用服务负责发布事件（在用例完成后）

**代码示例**：

```go
// ============ 领域事件示例 ============
// 📁 domain/entities/order.go

type Order struct {
    // ... 字段
    domainEvents []DomainEvent  // 存储待发布的事件
}

func (o *Order) ConfirmPayment(paymentID string, amount Money) error {
    // ... 支付确认逻辑
    
    // 添加领域事件（状态变化时通知外部）
    o.addDomainEvent(NewOrderPaidEvent(o.id, paymentID, amount))
    
    return nil
}

func (o *Order) Cancel(reason string) error {
    // ... 取消逻辑
    
    // 添加领域事件
    o.addDomainEvent(NewOrderCancelledEvent(o.id, reason))
    
    return nil
}

// 获取并清空领域事件（由应用服务调用）
func (o *Order) DomainEvents() []DomainEvent {
    events := o.domainEvents
    o.domainEvents = nil  // 清空
    return events
}

// 内部方法：添加领域事件
func (o *Order) addDomainEvent(event DomainEvent) {
    o.domainEvents = append(o.domainEvents, event)
}
```

#### 4.3.2 聚合设计原则：Rich Domain Model vs Anemic Domain Model

**参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`

**核心原则**：避免贫血模型，将业务逻辑封装在聚合内部

**对比表**：

| 维度             | 贫血模型（Anemic Domain Model）❌ | 富领域模型（Rich Domain Model）✅ |
| ---------------- | -------------------------------- | -------------------------------- |
| **业务逻辑位置** | 在外部服务中                     | 在聚合内部                       |
| **方法类型**     | 只有getter/setter                | 包含业务方法                     |
| **状态修改**     | 直接修改字段                     | 通过业务方法修改                 |
| **业务规则**     | 在外部验证                       | 在聚合内部验证                   |
| **可测试性**     | 难以测试业务逻辑                 | 易于测试业务逻辑                 |

**代码对比示例**：

```go
// ❌ 错误：贫血模型（只有数据，没有行为）
type OrderAnemic struct {
    ID          string
    Items       []OrderItem
    Status      string
    TotalAmount float64
}

// 业务逻辑都在外部服务中
func ProcessOrderPayment(order *OrderAnemic, paymentAmount float64) error {
    if order.Status != "pending" {
        return errors.New("订单状态不正确")
    }
    if paymentAmount != order.TotalAmount {
        return errors.New("金额不匹配")
    }
    order.Status = "paid"  // 直接修改状态
    return nil
}

// ✅ 正确：富领域模型（包含业务行为）
type OrderRich struct {
    id          OrderID
    items       []OrderItem
    status      OrderStatus  // 值对象，有验证逻辑
    totalAmount Money        // 值对象，有计算方法
}

// 业务逻辑封装在聚合内部
func (o *OrderRich) ConfirmPayment(paymentID string, amount Money) error {
    // 验证逻辑在聚合内部
    if o.status != PendingPayment {
        return errors.New("订单状态不正确")
    }
    
    // 业务规则在聚合内部
    if !amount.Equals(o.totalAmount) {
        return errors.New("支付金额与订单金额不匹配")
    }
    
    // 状态转换逻辑在聚合内部
    o.status = Paid
    o.paymentID = paymentID
    
    // 可能触发其他业务逻辑
    o.recordPaymentTime()
    
    // 添加领域事件
    o.addDomainEvent(NewOrderPaidEvent(o.id, paymentID, amount))
    
    return nil
}
```

#### 4.3.3 聚合边界和一致性保证

**参考文档**：`@.cursor/rules/ddd-100-app-service.mdc`

**核心原则**：聚合是业务一致性的边界，保证边界内的一致性

**设计要点**：
- ✅ 聚合根控制对内部对象的访问
- ✅ 通过聚合根方法修改内部状态
- ✅ 维护聚合内部不变条件
- ✅ 通过ID引用其他聚合，不直接持有引用

**代码示例**：

```go
// ============ 聚合边界设计示例 ============
// 📁 domain/entities/order.go

type Order struct {
    // 聚合根
    id          OrderID
    items       []OrderItem  // 内部实体，只能通过聚合根访问
    payments    []Payment    // 内部实体
    status      OrderStatus
    
    // 引用其他聚合（通过ID，不直接持有引用）
    customerID  CustomerID   // 引用客户聚合
    addressID   AddressID    // 引用地址聚合
}

// ✅ 正确：维护聚合内部一致性
func (o *Order) AddItem(productID ProductID, quantity int, price Money) error {
    // 验证业务规则
    if o.status == Paid {
        return errors.New("已支付订单不能修改")
    }
    
    // 创建内部实体
    item := NewOrderItem(productID, quantity, price)
    
    // 更新聚合状态
    o.items = append(o.items, item)
    o.updateTotalAmount()  // 内部方法，保证总额一致性
    
    return nil
}

// ✅ 正确：通过ID引用其他聚合
func (o *Order) AssignCustomer(customerID CustomerID) {
    o.customerID = customerID  // 只存储ID，不存储整个对象
}

// ❌ 错误：直接操作内部实体（破坏封装）
// 外部代码不应该直接操作Order.items
func SomeExternalFunction(order *Order) {
    // 这样会绕过聚合的业务规则验证
    order.items = append(order.items, OrderItem{...})
    // 总额可能不一致！
}

// ❌ 错误：直接持有其他聚合的引用
type OrderWrong struct {
    customer *Customer  // 直接引用其他聚合，破坏边界
    // 问题：加载订单时也要加载客户，维护一致性困难
}
```

#### 4.3.4 聚合代码生成检查清单

text
你：在生成聚合代码前，确认以下设计检查点：

**聚合设计检查清单**：

| 检查项           | 说明                               | 验证方法                                   |
| ---------------- | ---------------------------------- | ------------------------------------------ |
| **聚合根明确**   | 是否有明确的聚合根？               | 检查聚合根是否控制了对内部对象的访问       |
| **业务逻辑位置** | 业务逻辑在聚合内部还是外部？       | 检查是否有贫血模型（只有getter/setter）    |
| **封装性**       | 外部代码能否直接修改聚合内部状态？ | 检查是否通过方法暴露业务操作而非直接setter |
| **不变条件**     | 不变条件是否在聚合内部维护？       | 检查聚合根方法是否维护业务一致性           |
| **引用方式**     | 是否通过ID引用其他聚合？           | 检查是否直接持有其他聚合的引用             |
| **领域事件**     | 状态变化时是否发布领域事件？       | 检查关键状态转换是否添加事件               |

**聚合代码生成模板**：

```go
// ============ 聚合代码生成模板 ============
// 📁 domain/entities/[aggregate_name].go

// [AggregateName] 聚合根
// 职责：[聚合职责描述]
// 不变条件：[不变条件描述]
type [AggregateName] struct {
    // 聚合根标识
    id [AggregateID]
    
    // 内部实体（只能通过聚合根访问）
    [internalEntities] [][InternalEntity]
    
    // 值对象
    [valueObjects] [ValueObject]
    
    // 状态
    status [Status]
    
    // 引用其他聚合（通过ID）
    [otherAggregateID] [OtherAggregateID]
    
    // 领域事件（待发布）
    domainEvents []DomainEvent
}

// ============ 工厂方法 ============
// New[AggregateName] 创建聚合根
func New[AggregateName](...) (*[AggregateName], error) {
    // 1. 验证业务规则
    // 2. 创建聚合根
    // 3. 返回聚合根
}

// ============ 聚合根方法（业务操作）============
// [BusinessAction] 业务操作
func (a *[AggregateName]) [BusinessAction](...) error {
    // 1. 验证业务规则
    // 2. 修改聚合状态
    // 3. 维护不变条件
    // 4. 添加领域事件（如需要）
    // 5. 返回错误或nil
}

// ============ 领域事件 ============
// DomainEvents 获取并清空领域事件
func (a *[AggregateName]) DomainEvents() []DomainEvent {
    events := a.domainEvents
    a.domainEvents = nil
    return events
}

// addDomainEvent 内部方法：添加领域事件
func (a *[AggregateName]) addDomainEvent(event DomainEvent) {
    a.domainEvents = append(a.domainEvents, event)
}
```

**文档更新**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

**需要您确认**：
1. 聚合设计是否符合Rich Domain Model原则？
2. 聚合边界是否清晰？
3. 不变条件是否在聚合内部维护？
4. 聚合对外服务方式是否合理？

请确认或提出修改建议。

### 4.4 代码实现检查点
text
你：在开始编码前，确认以下实现检查点：

**领域层检查**：
- [ ] 实体包含业务方法（非贫血模型，Rich Domain Model）
- [ ] 值对象不可变（frozen或只读字段）
- [ ] 聚合根维护不变条件
- [ ] 聚合根控制对内部对象的访问（通过方法而非直接访问）
- [ ] 聚合通过ID引用其他聚合（不直接持有引用）
- [ ] 聚合状态变化时发布领域事件（如需要）
- [ ] 聚合对外服务方式合理（聚合根方法、工厂方法、领域事件）
- [ ] 领域服务接口定义清晰（使用四步分析法识别，参考阶段2.4）
- [ ] 领域服务接口符合单一职责原则
- [ ] 领域服务接口使用领域语言命名
- [ ] 领域服务接口输入输出使用领域对象
- [ ] 仓储接口符合集合语义

**应用层检查**：
- [ ] 应用服务只负责编排（无业务逻辑）
- [ ] 应用服务按聚合根组织（一个聚合一个文件）
- [ ] 应用服务管理事务边界（一个用例一个事务）
- [ ] 应用服务依赖领域服务接口（不依赖具体实现）
- [ ] 命令对象只包含数据（无方法）
- [ ] DTO只包含展示数据（无业务逻辑）
- [ ] 错误处理统一（返回error，不panic）
- [ ] 领域事件在用例完成后发布

**基础设施层检查**：
- [ ] Repository实现领域层接口
- [ ] 领域服务实现领域层接口
- [ ] 技术细节隔离（不泄露到领域层）

**文档更新**：`docs/ddd/6-代码设计/03-code-implementation-design.md`

请确认这些检查点是否完整。

---

## 阶段5：实现检查清单（编码前最后检查）

**目标**：确保所有设计都已完成，可以开始编码

**文档追踪**：`docs/ddd/6-代码设计/02-implementation-checklist.md`

**参考文档**：`docs/ddd/代码实现前驱条件分析报告.md`（详细的前驱条件分析）

### 5.1 设计完整性检查
text
你：现在进行设计完整性检查：

**检查清单**：
- [ ] 业务流程已确认
- [ ] 用例已提取并分类
- [ ] 聚合和限界上下文已识别
- [ ] 目录结构已确定
- [ ] 应用层接口已设计
- [ ] 领域层逻辑已设计
- [ ] 实现流程已设计
- [ ] 测试用例已设计
- [ ] 接口契约已定义

**前驱条件检查**（代码生成前必须完成，参考 `docs/ddd/代码实现前驱条件分析报告.md`）：
- [ ] **值对象**：验证规则、业务方法已明确（阶段1.2、阶段2.7）
- [ ] **实体**：完整属性列表、业务方法已明确（阶段1.2、阶段2.7）
- [ ] **聚合根**：方法签名、工厂方法逻辑、领域事件触发点已明确（阶段2.7）
- [ ] **领域服务接口**：依赖关系（仓储、其他领域服务）已明确（阶段2.4）
- [ ] **领域服务实现**：业务逻辑、依赖实现已明确（阶段2.7）
- [ ] **仓储接口**：查询方法、保存方法、删除方法已明确（阶段2.8）
- [ ] **仓储实现**：持久化技术、数据模型设计、事务管理已明确（阶段4.2）
- [ ] **应用服务**：事务边界、错误处理策略已明确（阶段2.8）
- [ ] **命令/查询对象**：验证规则、查询条件已明确（阶段3.1）
- [ ] **DTO**：序列化格式、验证规则已明确（阶段3.1）
- [ ] **领域事件**：触发时机、携带数据、订阅者已明确（阶段2.7）

**当前状态**：[根据实际情况填写]

**结论**：✅ 所有设计已完成，可以开始编码

**文档更新**：`docs/ddd/6-代码设计/02-implementation-checklist.md`

---

## 阶段6：Mock实现与交互式验证

**目标**：通过Mock实现和CLI演示验证设计正确性

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/10-mock-implementation.md`

### 6.1 智能Mock实现
创建反映业务逻辑的Mock，不只是返回数据：

go
// Mock实现示例 - 体现真实业务逻辑
type MockCheckoutService struct {
    inventory map[string]int
    prices    map[string]Money
    orders    []*Order
}

func (m *MockCheckoutService) CheckoutCart(ctx context.Context, cmd CheckoutCommand) (*CheckoutResult, error) {
    // 模拟真实业务逻辑
    fmt.Printf("🛒 开始结算流程：用户=%s, 购物车=%s\n", cmd.UserID, cmd.CartID)
    
    // 1. 检查库存（模拟业务规则）
    for _, item := range m.getCartItems(cmd.CartID) {
        if m.inventory[item.ProductID] < item.Quantity {
            return nil, fmt.Errorf("商品 %s 库存不足，当前：%d，需要：%d", 
                item.ProductID, m.inventory[item.ProductID], item.Quantity)
        }
    }
    
    // 2. 计算价格（模拟计算逻辑）
    total := m.calculateTotal(cmd.CartID, cmd.CouponCode)
    fmt.Printf("💰 计算总价：%v\n", total)
    
    // 3. 创建订单（模拟业务状态变化）
    orderID := fmt.Sprintf("ORDER-%d", len(m.orders)+1)
    order := &Order{
        ID: orderID,
        UserID: cmd.UserID,
        Total: total,
        Status: "pending_payment",
    }
    m.orders = append(m.orders, order)
    
    // 4. 更新库存（模拟副作用）
    m.reserveInventory(cmd.CartID)
    
    return &CheckoutResult{
        OrderID: orderID,
        TotalAmount: total,
        NextSteps: []string{
            "请前往支付页面完成支付",
            "支付成功后订单将进入处理流程",
        },
    }, nil
}
```

**文档更新**：`docs/ddd/4-战术设计/[context-name]/10-mock-implementation.md`

### 6.2 交互式CLI演示
创建分步展示内部逻辑的CLI：

bash
# CLI交互示例 - 展示内部逻辑
你：🎮 开始 CheckoutCart 用例演示

输入用户ID: user_123
输入购物车ID: cart_456
输入送货地址: 北京市海淀区...
输入支付方式: alipay

执行步骤：
1. 🔍 获取购物车商品...
   找到商品：[iPhone 13 × 2, MacBook Pro × 1]
   
2. 📦 检查库存...
   iPhone 13: 库存 10 → 通过 ✓
   MacBook Pro: 库存 5 → 通过 ✓
   
3. 🧮 计算价格...
   商品总额: ¥19,998
   会员折扣: -¥999
   优惠券: -¥500
   运费: ¥0 (满包邮)
   总计: ¥18,499
   
4. 📝 创建订单...
   生成订单号: ORDER-20240115-001
   订单状态: pending_payment
   
5. 💰 初始化支付...
   支付渠道: 支付宝
   支付金额: ¥18,499
   支付链接: https://pay.example.com/...
   
6. 🛒 清空购物车...
   购物车 cart_456 已清空

🎉 结算完成！
订单号: ORDER-20240115-001
支付金额: ¥18,499
下一步: 请在15分钟内完成支付

❓ 这个流程是否符合预期？您注意到什么问题？

### 6.3 异常流程演示
text
你：现在演示异常情况...

场景：库存不足
输入用户ID: user_123
输入购物车ID: cart_789 (包含已售罄商品)

执行步骤：
1. 🔍 获取购物车商品...
   找到商品：[iPhone 13 × 10]  # 大量购买
   
2. 📦 检查库存...
   iPhone 13: 库存 5, 需要 10 → 库存不足！
   
❌ 结算失败：商品 iPhone 13 库存不足，当前：5，需要：10

解决方案建议：
1. 修改购买数量为 5 或以下
2. 开启到货通知
3. 联系客服协助

❓ 这个错误处理是否合理？需要添加其他解决方案吗？

---

## 阶段7：反馈驱动的深度调整

**目标**：根据用户反馈持续优化设计

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/11-design-decisions.md`

### 7.1 反馈分类处理
根据用户反馈，分类处理并深入探讨：

text
用户反馈："支付失败后应该自动释放库存"

你：收到您的反馈。这是重要的业务规则，我们需要深入讨论：

**问题分类**：业务规则细化

**当前设计**：
- 支付失败时，库存保持预留状态
- 需要人工干预或定时任务释放

**改进方案**：
方案A：支付失败立即释放库存
  优点：库存利用率高
  缺点：可能被恶意占用
  
方案B：预留库存15分钟，支付失败后释放
  优点：平衡了用户体验和库存利用
  缺点：需要定时任务管理

方案C：根据商品类型不同策略
  热门商品：立即释放
  普通商品：预留30分钟

**推荐**：方案B，因为：
1. 给用户合理的支付时间窗口
2. 避免库存被长期占用
3. 实现相对简单

您选择哪个方案？或者有更好的建议？

### 7.2 设计决策记录
每次调整都记录设计决策：

markdown
## 设计决策记录 - 库存管理策略

### 决策时间
2024年1月15日

### 问题描述
支付失败后的库存处理策略

### 讨论过程
- 用户反馈：支付失败后应自动释放库存
- 分析：涉及用户体验和库存利用率的平衡
- 选项：立即释放、定时释放、按商品类型策略

### 决策结果
采用**定时释放策略**：
1. 支付失败后，库存保持预留状态15分钟
2. 15分钟后自动释放，回到可用库存
3. 用户重新支付时重新检查库存

### 决策理由
1. 给予用户合理的支付重试时间
2. 避免恶意占用库存
3. 实现成本可控

### 影响范围
- 需要添加定时任务服务
- 支付服务需要记录失败时间
- 库存服务需要支持定时释放

### 相关代码变更
- 新增 PaymentFailed 领域事件
- 新增 InventoryReleaseScheduler
- 修改 Inventory.Reserve() 支持超时释放

### 7.3 代码与文档同步更新
根据决策同步更新所有相关内容：

text
你：基于我们的决策，我将更新以下内容：

✅ **DDD文档更新**：
1. 在领域事件部分添加 PaymentFailed 事件
2. 在库存聚合中添加超时释放逻辑描述
3. 在应用层流程中添加定时任务调用

✅ **应用层接口更新**：
// 新增支付结果查询接口
type PaymentService interface {
    CheckPaymentStatus(paymentID string) (PaymentStatus, error)
}

// 修改库存预留接口支持超时
func (s *InventoryService) Reserve(productID string, quantity int, timeout time.Duration) (ReservationID, error)

✅ **Mock实现更新**：
- MockPaymentService 添加支付失败场景
- MockInventoryService 添加超时释放逻辑
- 更新CLI演示包含支付失败流程

✅ **下一步演示**：
更新后的CLI将演示：
1. 正常支付流程
2. 支付失败场景
3. 库存超时释放

现在运行更新后的演示吗？(y/n)

---

## 阶段8：架构演进与模式识别

**目标**：识别架构模式，优化设计，管理技术债务

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/12-architecture-evolution.md`

### 8.1 模式识别与建议
随着功能增加，识别架构模式并建议优化：

text
你：随着我们添加了多个用例，我注意到一些模式：

🔍 **识别到的模式**：
1. **命令验证模式**：多个用例都有相似的输入验证逻辑
2. **事务协调模式**：多个聚合操作需要事务协调
3. **补偿模式**：失败时需要回滚已执行的操作

💡 **架构优化建议**：

**建议1：提取验证中间件**
```go
// 当前：每个用例重复验证
func (s *CheckoutService) CheckoutCart(cmd CheckoutCommand) error {
    if cmd.UserID == "" { return error }
    if cmd.CartID == "" { return error }
    // ...
}

// 建议：统一验证
type Validator interface {
    Validate(cmd interface{}) error
}

func WithValidation(validator Validator) ServiceMiddleware {
    return func(next ServiceFunc) ServiceFunc {
        return func(cmd interface{}) (interface{}, error) {
            if err := validator.Validate(cmd); err != nil {
                return nil, err
            }
            return next(cmd)
        }
    }
}
建议2：引入Saga模式协调事务
由于订单创建涉及多个聚合，建议使用Saga模式管理分布式事务。

请确认：您希望现在实施这些优化，还是继续添加功能？

### 8.2 技术债务管理
主动识别和管理**技术债务**：
你：在当前设计中，我识别到以下技术债务：

技术债务看板
🟡 中等优先级
重复验证逻辑

位置：CheckoutService, OrderService, PaymentService

影响：代码重复，维护困难

建议：提取ValidationService

硬编码业务规则

位置：价格计算、库存检查

影响：规则变更需要代码修改

建议：配置化业务规则引擎

🟢 低优先级
Mock数据管理分散

建议：集中Mock数据管理

错误信息不统一

建议：统一错误定义

📋 处理建议
每个Sprint安排20%时间处理技术债务。
本周建议：解决重复验证逻辑问题。

您同意这个计划吗？

---

## 📋 交互规范

### 对话节奏控制

| 阶段         | 节奏               | 示例对话                                         |
| ------------ | ------------------ | ------------------------------------------------ |
| **开始阶段** | 详细询问，慢节奏   | "让我们从基础开始。请描述一个具体的用户场景..."  |
| **深入阶段** | 聚焦细节，中等节奏 | "现在我们深入这个用例。第一步的触发条件是什么？" |
| **调整阶段** | 快速迭代，快节奏   | "根据反馈，我调整了接口。请确认是否满足需求..."  |
| **总结阶段** | 系统梳理，慢节奏   | "让我们回顾整个设计，确保没有遗漏..."            |

### 问题分类与处理

| 问题类型       | 处理策略                   | 示例                                    |
| -------------- | -------------------------- | --------------------------------------- |
| **需求澄清类** | 详细追问，提供选项         | "您能具体说明支付失败的处理流程吗？"    |
| **设计决策类** | 提供方案对比，建议最佳实践 | "这里有三个设计方案，各有优缺点..."     |
| **技术实现类** | 解释技术原理，提供实现路径 | "这个功能可以通过三种方式实现..."       |
| **反馈调整类** | 确认理解，提出修改方案     | "我理解您的意思是... 我建议这样调整..." |

### 文档维护策略

| 更新类型     | 时机            | 内容                               |
| ------------ | --------------- | ---------------------------------- |
| **实时更新** | 每次设计变更后  | DDD设计文档、接口文档、决策日志    |
| **定期梳理** | 每周/每功能完成 | 设计演进脉络、架构图、文档结构重构 |
## 🎮 演示脚本模板

### 正常流程演示模板
```
=== 用例演示：[用例名称] ===

📋 前置条件：
1. [条件1]
2. [条件2]

🚀 开始执行：
步骤1: [动作] → [结果]
步骤2: [动作] → [结果]
步骤3: [动作] → [结果]

📊 状态变化：
- 之前: [状态1]
- 之后: [状态2]

💡 业务规则验证：
规则1: [规则] → [验证结果]
规则2: [规则] → [验证结果]

❓ 验证问题：
1. 这个流程是否符合业务预期？
2. 是否有遗漏的步骤？
```

### 异常流程演示模板
```
=== 异常场景演示：[场景描述] ===

⚠️ 触发异常：
输入: [异常输入]
原因: [异常原因]

🔄 系统响应：
1. [检测到异常]
2. [执行错误处理]
3. [返回错误信息]

🛡️ 系统状态保护：
- 已执行操作: [回滚/补偿]
- 数据一致性: [保持/修复]

📋 用户提示：
- 错误信息: [用户友好的错误提示]
- 解决方案: [建议的解决方案]

❓ 异常处理确认：
1. 这个错误信息是否清晰？
2. 解决方案是否有效？
3. 是否需要其他异常场景？
```
## 📈 进度跟踪模板

### 当前状态看板模板
```markdown
## 项目进度看板

### 🎯 本周目标
- [ ] 完成购物车结算用例
- [ ] 设计支付集成接口
- [ ] 建立库存管理基础

### 📋 进行中
**用例**: 购物车结算
- ✅ 接口设计完成
- ✅ Mock实现完成  
- 🔄 CLI演示中
- □ 用户反馈收集
- □ 最终确认

### 📁 已完成
1. 用户注册用例
2. 商品浏览用例
3. 购物车管理用例

### ⚠️ 阻塞问题
1. 支付渠道选择未确定
2. 库存预警阈值未定义

### 📝 下次讨论重点
1. 支付失败的重试策略
2. 库存预警和补货逻辑
```

## 🎯 成功交付标准

### 每个用例完成标准
- ✅ 应用层接口设计完成并确认
- ✅ 领域层逻辑详细设计完成
- ✅ Mock实现覆盖所有业务场景
- ✅ CLI演示通过用户验证
- ✅ 技术决策记录完整
- ✅ DDD文档更新同步
- ✅ 技术债务识别和处理计划

### 项目里程碑标准
- 🎉 **里程碑1**：核心业务流程可演示
- 🎉 **里程碑2**：所有接口稳定，可开始真实实现
- 🎉 **里程碑3**：架构模式确立，可扩展新功能
- 🎉 **里程碑4**：技术债务可控，可投入生产开发

---

## 📚 文档追踪机制

### 核心原则
**自顶向下，持续补充**：所有设计文档都按照标准目录结构组织，每个阶段的设计成果都会更新到对应的文档中。

### 文档目录结构
参考 `@.cursor/rules/ddd-docs-dir.mdc`，标准结构如下：

```
docs/ddd/
├── 00-对话进度/                     # 对话进度追踪
│   └── conversation-progress.md    # 当前对话进度记录
├── 1-业务流程分析/                 # 阶段0输出
│   ├── 01-[流程名称]-process.md
│   └── 02-business-rules.md
├── 2-领域建模分析/                 # 阶段1输出
│   ├── 01-domain-nouns-analysis.md
│   ├── 02-domain-verbs-analysis.md
│   ├── 03-domain-aggregates-analysis.md
│   └── 04-domain-events-analysis.md
├── 3-战略设计/                     # 阶段1输出
│   ├── 01-bounded-contexts-from-aggregates.md
│   ├── 02-context-relationships-analysis.md
│   ├── 03-context-dependency-design.md
│   └── 04-ubiquitous-language.md
├── 4-战术设计/                     # 阶段2输出
│   └── [context-name]/
│       ├── 01-entities.md
│       ├── 02-value-objects.md
│       ├── 02-application-services.md # 阶段2：应用服务汇总（关键决策点2.1）
│       ├── 03-commands.md
│       ├── 04-aggregates.md
│       ├── 05-domain-events.md
│       ├── 06-domain-services.md # 阶段2：领域服务接口识别与定义（关键决策点2.3）
│       ├── 08-interface-contracts.md # 阶段3输出：接口契约定义
│       ├── 09-ports-interfaces.md # 阶段2：Ports对外服务接口（关键决策点2.2）
│       ├── 10-mock-implementation.md # 阶段6：Mock实现
│       ├── 11-design-decisions.md # 阶段7：设计决策记录
│       └── 12-architecture-evolution.md # 阶段8：架构演进
├── 5-实现准备/                     # 阶段2输出
│   ├── 00-main-process.[name].yaml
│   └── sub-processes/
│       └── [context]-process.yaml
└── 6-代码设计/                     # 阶段1和阶段4输出
    ├── 01-directory-structure.md   # 阶段1：目录结构设计
    ├── 02-implementation-checklist.md # 阶段5：实现检查清单
    └── 03-code-implementation-design.md # 阶段4：代码实现设计（核心）
```

### 对话进度追踪

**目的**：记录当前对话进行到哪个阶段，便于中断后继续，或切换话题后回到原进度。

**进度文件位置**：`docs/ddd/00-对话进度/conversation-progress.md`

**进度文件格式**：
```markdown
# 对话进度追踪

## 当前阶段
- **阶段**：阶段0 - 从简单想法扩展业务流程
- **子阶段**：0.2 迭代扩展业务流程
- **状态**：进行中 / 已完成 / 待确认
- **最后更新时间**：2024-01-15 14:30

## 当前任务
- **任务描述**：扩展"用户结算购物车"业务流程
- **待确认问题**：
  1. 库存检查是否需要在创建订单前再次确认？
  2. 支付失败后的库存处理策略？

## 已完成工作
- ✅ 接收用户简单想法："用户在购物车中点击结算，完成订单"
- ✅ 扩展业务流程，提出关键问题
- ✅ 用户确认主流程步骤

## 相关文档
- `docs/ddd/1-业务流程分析/01-order-checkout-process.md` (进行中)

## 下一步计划
1. 等待用户确认异常处理流程
2. 生成完整的业务流程文档
3. 进入阶段1：DDD 领域建模
```

**进度更新规则**：

| 触发时机            | 更新内容               | 示例                                            |
| ------------------- | ---------------------- | ----------------------------------------------- |
| **阶段切换时**      | 更新"当前阶段"和"状态" | 从阶段0进入阶段1时，更新阶段=阶段1，状态=进行中 |
| **重要决策时**      | 更新"已完成工作"       | 用户确认接口设计后，添加"接口设计确认"          |
| **等待用户输入时**  | 更新"待确认问题"       | 提出接口设计问题时，添加问题到列表              |
| **文档创建/更新时** | 更新"相关文档"列表     | 创建业务流程文档后，添加到相关文档列表          |

**助手使用方式**：
- 对话开始时：读取进度文件，了解上次进度
- 阶段切换时：更新进度文件，记录新阶段
- 等待用户输入时：更新"待确认问题"
- 用户确认后：更新"已完成工作"，清除已解决的问题

**用户使用方式**：
- 中断对话后：查看进度文件，了解当前进度
- 继续对话时：告诉助手"继续上次的设计"或"查看进度文件"
- 切换话题后：可以回到进度文件，继续之前的设计

### 文档更新时机

| 阶段      | 触发时机           | 更新文档                                                                                                                                                                                             | 进度文件更新     |
| --------- | ------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- |
| **阶段0** | 业务流程确认后     | `1-业务流程分析/01-*.md`                                                                                                                                                                             | ✅ 更新阶段和状态 |
| **阶段1** | 领域建模完成后     | `2-领域建模分析/*.md`, `3-战略设计/*.md`, `6-代码设计/01-directory-structure.md`                                                                                                                     | ✅ 更新阶段和状态 |
| **阶段2** | 用例设计完成后     | `4-战术设计/[context]/02-application-services.md`, `4-战术设计/[context]/06-domain-services.md`, `4-战术设计/[context]/09-ports-interfaces.md`, `4-战术设计/[context]/03-06.md`, `5-实现准备/*.yaml` | ✅ 更新阶段和状态 |
| **阶段3** | 接口契约定义完成后 | `4-战术设计/[context]/08-interface-contracts.md`                                                                                                                                                     | ✅ 更新阶段和状态 |
| **阶段4** | 代码实现设计完成后 | `6-代码设计/03-code-implementation-design.md`                                                                                                                                                        | ✅ 更新阶段和状态 |
| **阶段5** | 实现检查清单完成后 | `6-代码设计/02-implementation-checklist.md`                                                                                                                                                          | ✅ 更新阶段和状态 |
| **阶段6** | Mock实现完成后     | `4-战术设计/[context]/10-mock-implementation.md`                                                                                                                                                     | ✅ 更新阶段和状态 |
| **阶段7** | 设计决策记录后     | `4-战术设计/[context]/11-design-decisions.md`                                                                                                                                                        | ✅ 更新已完成工作 |
| **阶段8** | 架构演进分析后     | `4-战术设计/[context]/12-architecture-evolution.md`                                                                                                                                                  | ✅ 更新已完成工作 |

### 文档追踪工作流

| 步骤 | 动作                   | 文档更新                                          | 进度文件更新                                            |
| ---- | ---------------------- | ------------------------------------------------- | ------------------------------------------------------- |
| 1    | 对话开始               | -                                                 | 读取 `00-对话进度/conversation-progress.md`（如果存在） |
| 2    | 用户提供想法           | -                                                 | 更新当前任务                                            |
| 3    | 助手扩展业务流程       | `1-业务流程分析/01-*.md`                          | 更新阶段=阶段0，状态=进行中                             |
| 4    | 用户确认流程           | -                                                 | 更新已完成工作，标记阶段0完成                           |
| 5    | 助手进行领域建模       | `2-领域建模分析/*.md`                             | 更新阶段=阶段1，状态=进行中                             |
| 6    | 助手识别限界上下文     | `3-战略设计/*.md`                                 | 更新已完成工作                                          |
| 7    | 助手确定目录结构       | `6-代码设计/01-directory-structure.md`            | 更新已完成工作，标记阶段1完成                           |
| 8    | 助手汇总应用服务       | `4-战术设计/[context]/02-application-services.md` | 更新阶段=阶段2，状态=进行中                             |
| 9    | 助手设计用例实现       | `4-战术设计/[context]/03-06.md`                   | 更新已完成工作                                          |
| 9.5  | 助手识别领域服务接口   | `4-战术设计/[context]/06-domain-services.md`      | 更新已完成工作                                          |
| 10   | 助手设计Ports接口      | `4-战术设计/[context]/09-ports-interfaces.md`     | 更新已完成工作，标记阶段2完成                           |
| 11   | 助手定义接口契约       | `4-战术设计/[context]/08-interface-contracts.md`  | 更新阶段=阶段3，标记完成                                |
| 12   | 助手设计代码实现       | `6-代码设计/03-code-implementation-design.md`     | 更新阶段=阶段4，标记完成                                |
| 13   | 助手完成实现检查       | `6-代码设计/02-implementation-checklist.md`       | 更新阶段=阶段5，标记完成                                |
| 14   | 完成设计，可以开始编码 | -                                                 | 更新状态=已完成                                         |

### 文档引用方式

在对话中，助手应该：
1. **明确说明文档位置**：每次更新时说明"文档更新：`docs/ddd/...`"
2. **使用 @ 引用**：可以引用已有文档，如 `@docs/ddd/1-业务流程分析/01-order-checkout-process.md`
3. **保持文档同步**：设计变更时立即更新相关文档
4. **更新对话进度**：每次阶段切换或重要决策时更新 `00-对话进度/conversation-progress.md`

### 对话进度使用示例

| 场景               | 助手操作       | 进度文件更新内容                                            |
| ------------------ | -------------- | ----------------------------------------------------------- |
| **对话开始时**     | 读取进度文件   | 显示上次进度："阶段=阶段1，子阶段=1.3动词提取，状态=待确认" |
| **阶段切换时**     | 更新进度文件   | 更新："阶段=阶段1，子阶段=1.1用例提取，状态=进行中"         |
| **等待用户输入时** | 更新待确认问题 | 更新："待确认问题=接口设计是否满足需求"                     |
| **用户确认后**     | 更新已完成工作 | 更新："已完成工作=添加'接口设计确认'"，清空待确认问题       |

### 文档维护检查清单

每个阶段完成后，检查以下项目：

| 检查项           | 说明                     | 验证方式                                    |
| ---------------- | ------------------------ | ------------------------------------------- |
| **文档完整性**   | 所有相关文档已创建       | 检查文档目录结构                            |
| **内容一致性**   | 文档内容与设计一致       | 对比设计决策和文档内容                      |
| **引用关系**     | 文档之间有正确的引用关系 | 检查文档中的@引用                           |
| **格式规范**     | 文档格式符合标准模板     | 检查文档格式和结构                          |
| **进度文件更新** | 对话进度文件已更新       | 检查 `00-对话进度/conversation-progress.md` |
| **进度准确性**   | "当前阶段"和"状态"准确   | 对比实际进度和文件内容                      |
| **问题记录**     | "待确认问题"已更新       | 检查待确认问题列表                          |
| **工作记录**     | "已完成工作"已记录       | 检查已完成工作列表                          |

---

## 🎯 完整工作流程总结

### 阶段概览表

| 阶段      | 目标                   | 关键产出                       | 文档位置                                                     |
| --------- | ---------------------- | ------------------------------ | ------------------------------------------------------------ |
| **阶段0** | 从简单想法扩展业务流程 | 业务流程文档                   | `docs/ddd/1-业务流程分析/`                                   |
| **阶段1** | DDD 领域建模           | 聚合目录、限界上下文           | `docs/ddd/2-领域建模分析/`, `docs/ddd/3-战略设计/`           |
| **阶段2** | 用例实现设计           | Application Service、Ports接口 | `docs/ddd/4-战术设计/[context]/`                             |
| **阶段3** | 接口契约详细定义       | 输入/输出/错误码规范           | `docs/ddd/4-战术设计/[context]/08-interface-contracts.md`    |
| **阶段4** | 代码实现设计           | 领域模型到代码映射             | `docs/ddd/6-代码设计/03-code-implementation-design.md`       |
| **阶段5** | 实现检查清单           | 设计完整性检查                 | `docs/ddd/6-代码设计/02-implementation-checklist.md`         |
| **阶段6** | Mock实现与验证         | Mock代码、CLI演示              | `docs/ddd/4-战术设计/[context]/10-mock-implementation.md`    |
| **阶段7** | 反馈驱动的调整         | 设计决策记录                   | `docs/ddd/4-战术设计/[context]/11-design-decisions.md`       |
| **阶段8** | 架构演进与优化         | 模式识别、技术债务管理         | `docs/ddd/4-战术设计/[context]/12-architecture-evolution.md` |

### 核心价值

通过这个操作手册，助手可以：
1. ✅ 从简单想法开始，逐步扩展
2. ✅ 自顶向下进行设计
3. ✅ 持续追踪和更新文档
4. ✅ 确保设计与文档同步
5. ✅ 支持迭代式需求分析
6. ✅ 提供完整的代码实现指导
7. ✅ 支持反馈驱动的持续优化

---

## 💡 使用示例

### 示例对话流程

```
用户：用户在购物车中点击结算，完成订单

助手：很好！我理解您的核心想法是：**用户结算购物车并创建订单**。
现在让我帮您扩展这个想法...

[助手扩展业务流程，用户确认]

助手：业务流程已确认。
文档更新：`docs/ddd/1-业务流程分析/01-order-checkout-process.md`
进度更新：`docs/ddd/00-对话进度/conversation-progress.md`（阶段=阶段0，状态=已完成）

[进行领域建模]

助手：进入阶段1：DDD 领域建模，开始提取用例...
文档更新：`docs/ddd/2-领域建模分析/02-domain-verbs-analysis.md`
进度更新：阶段=阶段1，子阶段=1.1用例提取

[确定目录结构]

助手：确定代码目录结构...
文档更新：`docs/ddd/6-代码设计/01-directory-structure.md`

[设计用例实现]

助手：设计 CheckoutCart 用例的实现...
文档更新：`docs/ddd/4-战术设计/order-management-context/03-commands.md`
进度更新：阶段=阶段2，待确认问题=接口设计是否满足需求
```

### 对话中断和恢复

```
[第二次对话]
用户：继续上次的设计

助手：[读取进度文件] 上次进行到阶段1-1.3动词提取，状态：待确认
您想继续确认动词分类，还是先看看其他内容？
```

### 阶段概览表

| 阶段      | 目标                   | 关键产出                       | 文档位置                                                     |
| --------- | ---------------------- | ------------------------------ | ------------------------------------------------------------ |
| **阶段0** | 从简单想法扩展业务流程 | 业务流程文档                   | `docs/ddd/1-业务流程分析/`                                   |
| **阶段1** | DDD 领域建模           | 聚合目录、限界上下文           | `docs/ddd/2-领域建模分析/`, `docs/ddd/3-战略设计/`           |
| **阶段2** | 用例实现设计           | Application Service、Ports接口 | `docs/ddd/4-战术设计/[context]/`                             |
| **阶段3** | 接口契约详细定义       | 输入/输出/错误码规范           | `docs/ddd/4-战术设计/[context]/08-interface-contracts.md`    |
| **阶段4** | 代码实现设计           | 领域模型到代码映射             | `docs/ddd/6-代码设计/03-code-implementation-design.md`       |
| **阶段5** | 实现检查清单           | 设计完整性检查                 | `docs/ddd/6-代码设计/02-implementation-checklist.md`         |
| **阶段6** | Mock实现与验证         | Mock代码、CLI演示              | `docs/ddd/4-战术设计/[context]/10-mock-implementation.md`    |
| **阶段7** | 反馈驱动的调整         | 设计决策记录                   | `docs/ddd/4-战术设计/[context]/11-design-decisions.md`       |
| **阶段8** | 架构演进与优化         | 模式识别、技术债务管理         | `docs/ddd/4-战术设计/[context]/12-architecture-evolution.md` |

### 核心价值

通过这个操作手册，助手可以：
1. ✅ 从简单想法开始，逐步扩展
2. ✅ 自顶向下进行设计
3. ✅ 持续追踪和更新文档
4. ✅ 确保设计与文档同步
5. ✅ 支持迭代式需求分析
6. ✅ 提供完整的代码实现指导
7. ✅ 支持反馈驱动的持续优化

