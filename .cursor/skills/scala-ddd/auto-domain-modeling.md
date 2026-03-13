---
alwaysApply: false
---

# 阶段1：DDD 领域建模（基于业务流程）

**参考文档**：本文档是 `@.cursor/rules/ddd-auto-coding.mdc` 的阶段1详细说明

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

---

## 1.1 用例提取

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

---

## 1.2 名词提取（实体、值对象）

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

---

## 1.3 动词提取（命令、查询）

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

---

## 1.4 聚合识别（关键决策点1：确定Domain聚合目录）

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

---

## 1.5 限界上下文识别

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

---

## 1.6 目录结构确定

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

## 检查清单

- [ ] 用例已提取并分类
- [ ] 名词已提取并分类（实体、值对象）
- [ ] 动词已提取并分类（命令、查询）
- [ ] 聚合已识别（聚合根、内部实体、不变条件）
- [ ] 限界上下文已识别
- [ ] 目录结构已确定
- [ ] 所有文档已更新
- [ ] 对话进度已更新

---

## 下一步

完成阶段1后，进入阶段2：用例实现设计（参考 `@.cursor/rules/ddd-auto-02-use-case-design.mdc`）
