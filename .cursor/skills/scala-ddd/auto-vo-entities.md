---
alwaysApply: false
---

# 阶段1：值对象与实体识别 + 基础代码生成

**参考文档**：本文档是 `@.cursor/rules/ddd-auto-coding.mdc` 的阶段1详细说明

**目标**：识别值对象和实体，生成基础代码结构（可运行）

**工作方式**：
1. 名词提取（实体、值对象）
2. 值对象设计（属性、验证规则、业务方法）
3. 实体设计（标识、属性、基础方法）
4. **生成值对象和实体代码**（基础结构，可编译运行）
5. **生成Demo程序**（验证值对象和实体的使用）

**文档追踪**：
- `docs/ddd/2-领域建模分析/01-domain-nouns-analysis.md`
- `docs/ddd/2-领域建模分析/02-value-objects-design.md`
- `docs/ddd/2-领域建模分析/03-entities-design.md`

---

## 1.1 名词提取（实体、值对象）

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

## 1.2 值对象设计

**目标**：设计值对象的属性、验证规则和业务方法

### 1.2.1 值对象属性设计

text
你：现在设计值对象的详细属性。

**Money值对象**：
- `amount` (float64) - 金额
- `currency` (string) - 货币类型（CNY, USD等）
- 验证规则：金额必须 >= 0，货币必须符合ISO标准

**Address值对象**：
- `province` (string) - 省份
- `city` (string) - 城市
- `district` (string) - 区县
- `street` (string) - 街道
- `postalCode` (string) - 邮编
- 验证规则：省份、城市、区县不能为空

**OrderStatus值对象**：
- 枚举类型：PENDING_PAYMENT, PAID, SHIPPED, DELIVERED, CANCELLED
- 验证规则：必须是有效的状态值

**需要您确认**：
1. 属性是否完整？
2. 验证规则是否合理？

### 1.2.2 值对象业务方法设计

text
你：现在设计值对象的业务方法。

**Money值对象方法**：
- `Add(other Money) (Money, error)` - 相加
- `Subtract(other Money) (Money, error)` - 相减
- `Multiply(factor float64) (Money, error)` - 乘法
- `IsZero() bool` - 是否为零
- `IsNegative() bool` - 是否为负数

**Address值对象方法**：
- `FullAddress() string` - 获取完整地址
- `IsValid() bool` - 验证地址有效性

**需要您确认**：
1. 业务方法是否满足需求？
2. 是否有遗漏的方法？

---

## 1.3 实体设计

**目标**：设计实体的标识、属性和基础方法

### 1.3.1 实体标识和属性设计

text
你：现在设计实体的标识和属性。

**User实体**：
- 标识：`UserID` (string)
- 属性：`Name` (string), `Email` (string), `CreatedAt` (time.Time)

**Cart实体**：
- 标识：`CartID` (string)
- 属性：`UserID` (string), `Items` ([]CartItem), `CreatedAt` (time.Time)

**需要您确认**：
1. 实体属性是否完整？
2. 标识设计是否合理？

### 1.3.2 实体基础方法设计

text
你：现在设计实体的基础方法。

**User实体方法**：
- `NewUser(id, name, email string) (*User, error)` - 创建用户
- `UpdateEmail(email string) error` - 更新邮箱

**Cart实体方法**：
- `NewCart(id, userID string) (*Cart, error)` - 创建购物车
- `AddItem(item CartItem) error` - 添加商品
- `RemoveItem(productID string) error` - 移除商品

**需要您确认**：
1. 基础方法是否满足需求？

---

## 1.4 生成值对象和实体代码

**目标**：生成可编译运行的值对象和实体代码

### 1.4.1 值对象代码生成

**代码产出**：
- `internal/[context]/domain/valueobjects/money.go`
- `internal/[context]/domain/valueobjects/address.go`
- `internal/[context]/domain/valueobjects/order_status.go`

**代码示例**：
```go
// internal/order/domain/valueobjects/money.go
package valueobjects

import (
    "errors"
    "fmt"
)

// Money 金额值对象
// 使用场景：表示订单金额、商品价格等货币值
// 示例：total := Money{Amount: 199.00, Currency: "CNY"}
type Money struct {
    Amount   float64
    Currency string
}

// NewMoney 创建金额值对象
func NewMoney(amount float64, currency string) (*Money, error) {
    if amount < 0 {
        return nil, errors.New("金额不能为负数")
    }
    if currency == "" {
        return nil, errors.New("货币类型不能为空")
    }
    // 验证货币类型是否符合ISO标准
    if !isValidCurrency(currency) {
        return nil, fmt.Errorf("无效的货币类型: %s", currency)
    }
    return &Money{Amount: amount, Currency: currency}, nil
}

// Add 相加
func (m Money) Add(other Money) (*Money, error) {
    if m.Currency != other.Currency {
        return nil, errors.New("货币类型不一致，不能相加")
    }
    return NewMoney(m.Amount+other.Amount, m.Currency)
}

// Subtract 相减
func (m Money) Subtract(other Money) (*Money, error) {
    if m.Currency != other.Currency {
        return nil, errors.New("货币类型不一致，不能相减")
    }
    return NewMoney(m.Amount-other.Amount, m.Currency)
}

// IsZero 是否为零
func (m Money) IsZero() bool {
    return m.Amount == 0
}

// IsNegative 是否为负数
func (m Money) IsNegative() bool {
    return m.Amount < 0
}

// isValidCurrency 验证货币类型
func isValidCurrency(currency string) bool {
    validCurrencies := []string{"CNY", "USD", "EUR", "JPY"}
    for _, c := range validCurrencies {
        if c == currency {
            return true
        }
    }
    return false
}
```

### 1.4.2 实体代码生成

**代码产出**：
- `internal/[context]/domain/entities/user.go`
- `internal/[context]/domain/entities/cart.go`

**代码示例**：
```go
// internal/order/domain/entities/user.go
package entities

import (
    "errors"
    "time"
)

// User 用户实体
// 使用场景：表示系统中的用户
// 示例：user := NewUser("user-001", "张三", "zhangsan@example.com")
type User struct {
    ID        string
    Name      string
    Email     string
    CreatedAt time.Time
}

// NewUser 创建用户
func NewUser(id, name, email string) (*User, error) {
    if id == "" {
        return nil, errors.New("用户ID不能为空")
    }
    if name == "" {
        return nil, errors.New("用户名不能为空")
    }
    if email == "" {
        return nil, errors.New("邮箱不能为空")
    }
    // 验证邮箱格式
    if !isValidEmail(email) {
        return nil, errors.New("邮箱格式无效")
    }
    return &User{
        ID:        id,
        Name:      name,
        Email:     email,
        CreatedAt: time.Now(),
    }, nil
}

// UpdateEmail 更新邮箱
func (u *User) UpdateEmail(email string) error {
    if email == "" {
        return errors.New("邮箱不能为空")
    }
    if !isValidEmail(email) {
        return errors.New("邮箱格式无效")
    }
    u.Email = email
    return nil
}

// isValidEmail 验证邮箱格式（简化版）
func isValidEmail(email string) bool {
    return len(email) > 0 && contains(email, "@")
}

func contains(s, substr string) bool {
    return len(s) >= len(substr) && (s == substr || len(substr) == 0 || indexOf(s, substr) >= 0)
}

func indexOf(s, substr string) int {
    for i := 0; i <= len(s)-len(substr); i++ {
        if s[i:i+len(substr)] == substr {
            return i
        }
    }
    return -1
}
```

---

## 1.5 生成Demo程序

**目标**：生成可运行的Demo程序，验证值对象和实体的使用

**代码产出**：
- `cmd/demo/valueobjects/order_valueobjects_demo.go`
- `cmd/demo/entities/order_entities_demo.go`

**Demo代码示例**：
```go
// cmd/demo/valueobjects/order_valueobjects_demo.go
package main

import (
    "fmt"
    "github.com/meetai/godex/internal/order/domain/valueobjects"
)

func main() {
    fmt.Println("=== 值对象使用Demo ===")
    
    // 创建金额值对象
    fmt.Println("\n1. 创建金额值对象...")
    price1, err := valueobjects.NewMoney(100.00, "CNY")
    if err != nil {
        fmt.Printf("❌ 创建失败: %v\n", err)
        return
    }
    fmt.Printf("✅ 金额1: %.2f %s\n", price1.Amount, price1.Currency)
    
    price2, err := valueobjects.NewMoney(99.00, "CNY")
    if err != nil {
        fmt.Printf("❌ 创建失败: %v\n", err)
        return
    }
    fmt.Printf("✅ 金额2: %.2f %s\n", price2.Amount, price2.Currency)
    
    // 金额相加
    fmt.Println("\n2. 金额相加...")
    total, err := price1.Add(*price2)
    if err != nil {
        fmt.Printf("❌ 相加失败: %v\n", err)
        return
    }
    fmt.Printf("✅ 总金额: %.2f %s\n", total.Amount, total.Currency)
    
    // 验证金额
    fmt.Println("\n3. 验证金额...")
    fmt.Printf("金额1是否为零: %v\n", price1.IsZero())
    fmt.Printf("金额1是否为负数: %v\n", price1.IsNegative())
    
    // 创建地址值对象
    fmt.Println("\n4. 创建地址值对象...")
    address, err := valueobjects.NewAddress("北京市", "海淀区", "中关村街道", "中关村大街1号", "100080")
    if err != nil {
        fmt.Printf("❌ 创建失败: %v\n", err)
        return
    }
    fmt.Printf("✅ 完整地址: %s\n", address.FullAddress())
    
    fmt.Println("\n🎉 值对象Demo完成！")
}
```

**验证方式**：
1. 编译代码：`go build -o demo cmd/demo/valueobjects/order_valueobjects_demo.go`
2. 运行Demo：`./demo`
3. 验证输出：检查值对象的使用是否正确

**Demo输出示例**：
```
=== 值对象使用Demo ===

1. 创建金额值对象...
✅ 金额1: 100.00 CNY
✅ 金额2: 99.00 CNY

2. 金额相加...
✅ 总金额: 199.00 CNY

3. 验证金额...
金额1是否为零: false
金额1是否为负数: false

4. 创建地址值对象...
✅ 完整地址: 北京市海淀区中关村街道中关村大街1号 100080

🎉 值对象Demo完成！
```

---

## 检查清单

- [ ] 值对象和实体已识别
- [ ] 值对象属性、验证规则、业务方法已设计
- [ ] 实体标识、属性、基础方法已设计
- [ ] **值对象代码已生成**
- [ ] **实体代码已生成**
- [ ] **Demo程序已生成**
- [ ] **代码可以编译通过**
- [ ] **Demo程序可以运行**
- [ ] **Demo输出验证了值对象和实体的使用**
- [ ] 文档已更新
- [ ] 对话进度已更新

---

## 下一步

完成阶段1后，进入阶段2：聚合识别 + 聚合根代码生成（参考 `@.cursor/rules/ddd-auto-02-aggregates.mdc`）
