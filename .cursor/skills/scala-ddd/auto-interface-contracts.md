---
alwaysApply: false
---

# 阶段3：接口契约详细定义（编码前必须）

**参考文档**：本文档是 `@.cursor/rules/ddd-auto-coding.mdc` 的阶段3详细说明

**目标**：明确接口的详细规范，确保实现符合预期

**文档追踪**：`docs/ddd/4-战术设计/[context-name]/08-interface-contracts.md`

---

## 3.1 输入验证和输出格式定义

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

## 3.2 异常和边界条件测试用例设计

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

## 检查清单

- [ ] 输入验证规则已明确
- [ ] 输出格式已明确
- [ ] 错误码已定义
- [ ] 异常流程测试用例已设计
- [ ] 边界条件测试用例已设计
- [ ] 接口契约文档已更新
- [ ] 对话进度已更新

---

## 下一步

完成阶段3后，进入阶段4：代码实现设计（参考 `@.cursor/rules/ddd-auto-04-code-implementation.mdc`）
