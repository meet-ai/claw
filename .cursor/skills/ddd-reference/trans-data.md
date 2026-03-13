---
alwaysApply: false
---
# DDD 数据流转与目录结构设计

## 一、数据流转的"模块"对应关系

### 1. 领域层内（同一限界上下文）
- **聚合 ↔ 聚合**：通过ID引用或值对象传递
- **聚合 ↔ 领域服务**：领域服务协调多个聚合，接收值对象或ID
- **示例**：订单聚合 → 支付领域服务 → 库存聚合

### 2. 跨限界上下文
- **领域事件**：异步通知（首选）
- **API/服务调用**：同步调用（需谨慎）
- **消息队列**：异步传递
- **示例**：销售上下文 →（发布OrderCreated事件）→ 物流上下文

### 3. 判断标准
- **业务相关性**：是否反映核心业务规则？→ 领域层内 vs 跨上下文
- **数据形态**：实体/值对象 → 领域层内；DTO/事件 → 跨上下文
- **依赖方向**：符合依赖倒置原则，通过接口/事件解耦

---

## 二、聚合间数据结构的归属

### 核心原则
**聚合间传递的数据结构不属于任何聚合，而是属于交互的契约。**

### 数据流转的正确形态

| 数据类型 | 归属 | 特点 | 示例 |
| --- | --- | --- | --- |
| **值对象** | 领域层共享 | 独立、不可变、无生命周期 | `ProductInfo`, `PaymentRequest` |
| **聚合ID** | 目标聚合 | 仅标识，不包含状态 | `ProductId`, `OrderId` |
| **领域事件** | 事件本身 | 不可变的快照数据 | `OrderCreatedEvent` |
| **命令/参数对象** | 应用层/交互契约 | 临时传输，不持久化 | `CreateOrderCommand` |

### 设计规则

**规则1**：如果数据结构包含聚合内部状态 → 设计有问题
```go
// ❌ 错误：暴露内部状态
type PaymentData struct {
    CardNumber string  // 内部敏感数据
    Balance    float64 // 内部状态
}

// ✅ 正确：只传递必要信息
type PaymentRequest struct {
    PaymentID PaymentID
    Amount    Money
    Token     PaymentToken // 值对象
}
```

**规则2**：如果数据结构是操作的参数 → 创建专门的值对象
```go
// 独立的值对象，不属于任何聚合
type ProductInfo struct {
    ProductID ProductID
    Name      string
    Price     Money // 下单时的价格快照
}
```

**规则3**：如果一个聚合需要频繁访问另一个聚合的数据 → 重新评估边界
- 合并聚合
- 提取共享值对象
- 使用领域事件

### 验证测试
- **一致性边界**：是否需要同时、原子性地变更？→ 是则合并
- **信息隐藏**：需要内部状态还是计算结果？→ 只需结果则用值对象
- **变更频率**：数据结构是否频繁变化？→ 频繁则考虑合并或防腐层

---

## 三、目录结构设计

### 核心原则
**按业务能力组织，而非按技术角色**

### 聚合间共享值对象的定义位置

```
order/
└── domain/
    └── models/
        └── value_object/
            └── shared/              # 聚合间共享值对象
                ├── ProductInfo.java      # 订单↔库存共享
                └── PaymentDetails.java   # 订单↔支付共享
```

**关键点**：
- ✅ 不放在任何聚合包内，而是放在 `shared/` 目录
- ✅ 值对象独立存在，通过工厂方法从源聚合创建快照
- ✅ 不可变，无生命周期

### 数据结构定义位置表

| 数据类型 | 定义位置 | 示例 |
| --- | --- | --- |
| 聚合私有数据 | `domain/models/aggregate/<聚合名>/` | `Order.java` 中的内部字段 |
| **聚合间共享值对象** | `domain/models/value_object/shared/` | `ProductInfo.java` |
| 领域事件数据 | `domain/events/` | `OrderCreatedEvent.java` |
| 应用层命令 | `application/commands/<用例>/` | `CreateOrderCommand.java` |
| 跨上下文集成事件 | `shared/kernel/messaging/integration_events/` | `OrderCreatedIntegrationEvent.java` |

### 设计模式

**模式A：快照值对象**
```go
// 从Product聚合创建快照，避免直接引用
type ProductInfo struct {
    ProductID ProductID
    Name      string
    Price     Money // 价格快照
}

func ProductInfoFromProduct(product *Product) *ProductInfo {
    return &ProductInfo{
        ProductID: product.ID(),
        Name:      product.Name(),
        Price:     product.CurrentPrice(), // 获取当前价格快照
    }
}
```

**模式B：领域事件**
```go
// 事件携带值对象数据
type OrderCreatedEvent struct {
    OrderID     OrderID
    CustomerID  CustomerID
    Items       []OrderItemData // 值对象列表
    TotalAmount Money
}
```

---

## 四、关键要点总结

1. **数据结构不属于任何聚合**：是交互契约，独立的值对象
2. **优先使用值对象**：而非直接传递实体引用
3. **事件是跨聚合通信的首选**：异步、解耦
4. **目录结构反映业务边界**：`shared/` 目录存放聚合间共享值对象
5. **聚合是一致性边界**：不是数据拥有者的边界
