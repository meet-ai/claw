---
alwaysApply: false
---

# 阶段0：业务流程分析与流程Demo

**参考文档**：本文档是 `@.cursor/rules/ddd-auto-coding.mdc` 的阶段0详细说明

**目标**：将用户的一句话想法扩展为完整的业务流程，并生成可运行的流程模拟代码

**文档追踪**：`docs/ddd/1-业务流程分析/01-[流程名称]-process.md`

**工作方式**：
1. 用户提供简单想法（一句话）
2. 助手主动扩展，提出关键问题
3. 用户反馈和确认
4. 迭代完善，形成完整业务流程
5. **生成流程Demo代码**（可运行的流程模拟）

---

## 0.1 接收简单想法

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

---

## 0.2 迭代扩展业务流程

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

---

## 0.3 生成业务流程文档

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

## 0.4 生成流程Demo代码

**目标**：生成可运行的流程模拟代码，验证业务流程逻辑

**代码产出**：
- `cmd/demo/process/[流程名称]_demo.go` - 可运行的流程模拟程序

**代码结构**：
```go
package main

import (
    "fmt"
    "context"
)

// ProcessDemo 流程模拟Demo
// 使用场景：验证业务流程逻辑是否正确
// 示例：运行 demo 验证订单结算流程
func main() {
    ctx := context.Background()
    
    fmt.Println("=== 订单结算流程Demo ===")
    
    // 步骤1：验证购物车
    fmt.Println("\n步骤1：验证购物车...")
    cart := validateCart(ctx)
    if cart == nil {
        fmt.Println("❌ 购物车验证失败")
        return
    }
    fmt.Println("✅ 购物车验证成功")
    
    // 步骤2：检查库存
    fmt.Println("\n步骤2：检查库存...")
    if !checkInventory(ctx, cart.Items) {
        fmt.Println("❌ 库存不足")
        return
    }
    fmt.Println("✅ 库存充足")
    
    // 步骤3：计算价格
    fmt.Println("\n步骤3：计算订单总价...")
    total := calculateTotal(ctx, cart.Items)
    fmt.Printf("✅ 订单总价：%.2f\n", total)
    
    // 步骤4：创建订单
    fmt.Println("\n步骤4：创建订单...")
    orderID := createOrder(ctx, cart, total)
    fmt.Printf("✅ 订单创建成功，订单号：%s\n", orderID)
    
    // 步骤5：预留库存
    fmt.Println("\n步骤5：预留库存...")
    reserveInventory(ctx, orderID, cart.Items)
    fmt.Println("✅ 库存预留成功")
    
    // 步骤6：发起支付
    fmt.Println("\n步骤6：发起支付...")
    paymentID := initiatePayment(ctx, orderID, total)
    fmt.Printf("✅ 支付发起成功，支付号：%s\n", paymentID)
    
    // 步骤7：清空购物车
    fmt.Println("\n步骤7：清空购物车...")
    clearCart(ctx, cart.ID)
    fmt.Println("✅ 购物车已清空")
    
    // 步骤8：发送通知
    fmt.Println("\n步骤8：发送订单确认通知...")
    sendNotification(ctx, orderID)
    fmt.Println("✅ 通知发送成功")
    
    fmt.Println("\n🎉 订单结算流程完成！")
}

// Mock函数：模拟业务流程步骤
func validateCart(ctx context.Context) *Cart { /* ... */ }
func checkInventory(ctx context.Context, items []Item) bool { /* ... */ }
func calculateTotal(ctx context.Context, items []Item) float64 { /* ... */ }
func createOrder(ctx context.Context, cart *Cart, total float64) string { /* ... */ }
func reserveInventory(ctx context.Context, orderID string, items []Item) { /* ... */ }
func initiatePayment(ctx context.Context, orderID string, amount float64) string { /* ... */ }
func clearCart(ctx context.Context, cartID string) { /* ... */ }
func sendNotification(ctx context.Context, orderID string) { /* ... */ }
```

**验证方式**：
1. 编译代码：`go build -o demo cmd/demo/process/[流程名称]_demo.go`
2. 运行Demo：`./demo`
3. 验证输出：检查流程步骤是否正确执行

**Demo输出示例**：
```
=== 订单结算流程Demo ===

步骤1：验证购物车...
✅ 购物车验证成功

步骤2：检查库存...
✅ 库存充足

步骤3：计算订单总价...
✅ 订单总价：199.00

步骤4：创建订单...
✅ 订单创建成功，订单号：ORDER-20240115-001

步骤5：预留库存...
✅ 库存预留成功

步骤6：发起支付...
✅ 支付发起成功，支付号：PAY-20240115-001

步骤7：清空购物车...
✅ 购物车已清空

步骤8：发送订单确认通知...
✅ 通知发送成功

🎉 订单结算流程完成！
```

**异常流程Demo**：
```go
// 演示异常情况
func demoExceptionFlow() {
    fmt.Println("\n=== 异常流程Demo：库存不足 ===")
    
    // 模拟库存不足场景
    items := []Item{{ProductID: "PROD-001", Quantity: 100}} // 大量购买
    
    if !checkInventory(ctx, items) {
        fmt.Println("❌ 库存不足，流程终止")
        fmt.Println("💡 建议：提示用户修改购买数量或开启到货通知")
        return
    }
}
```

**代码生成步骤**：
1. 根据业务流程文档，识别所有流程步骤
2. 为每个步骤创建Mock函数
3. 在主函数中按顺序调用这些步骤
4. 添加异常流程处理
5. 生成可运行的Demo程序

**检查清单**：
- [ ] 流程Demo代码已生成
- [ ] 所有流程步骤都有对应的Mock函数
- [ ] 异常流程已包含在Demo中
- [ ] Demo程序可以编译和运行
- [ ] Demo输出清晰，便于验证流程逻辑

---

## 检查清单

- [ ] 业务流程主流程已确认
- [ ] 异常流程已明确
- [ ] 业务规则已提取
- [ ] 业务流程文档已生成
- [ ] **流程Demo代码已生成**
- [ ] **Demo程序可以编译和运行**
- [ ] **Demo输出验证了流程逻辑**
- [ ] 对话进度已更新

---

## 下一步

完成阶段0后，进入阶段1：值对象与实体识别 + 基础代码生成（参考 `@.cursor/rules/ddd-auto-01-value-objects-entities.mdc`）
