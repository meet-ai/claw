---
alwaysApply: false
---
# DDD 接口类型快速参考

## 🎯 核心目标

快速区分DDD中各种接口类型，重点解决**Application Service vs Ports接口**的混淆问题。

**参考位置**：主流程文档 `@.cursor/rules/ddd-auto-coding.mdc` 的"接口类型澄清"章节

---

## 📊 接口类型速查表

| 接口类型                    | 设计阶段 | 位置                      | 用途               | 使用范围                 | 示例                      |
| --------------------------- | -------- | ------------------------- | ------------------ | ------------------------ | ------------------------- |
| **Application Service接口** | 阶段3    | `application/services/`   | 用例编排           | 上下文内部               | `OrderApplicationService` |
| **Domain Service接口**      | 阶段4    | `domain/services/`        | 跨聚合业务逻辑     | 上下文内部               | `PricingCalculator`       |
| **接口契约**                | 阶段5    | `application/validation/` | 验证规则、错误处理 | 为阶段3、4的接口定义契约 | 输入验证、错误码          |
| **Ports接口**               | 阶段6    | `ports/services/`         | 跨上下文服务       | 供其他上下文调用         | `ISessionService`         |

---

## ⚠️ 核心混淆点：Application Service vs Ports接口

### 🔑 关键理解

**最容易混淆的问题**：
- ❌ **错误理解**：Application Service是"内部"的，Ports是"外部"的
- ✅ **正确理解**：
  - **Application Service**：对**表现层（HTTP Handler）**对外，但在**限界上下文内部**
  - **Ports接口**：对**其他限界上下文**对外，是**跨上下文的边界**

### 📋 核心区别对比

| 维度 | Application Service接口 | Ports接口 |
| --- | --- | --- |
| **使用范围** | 上下文内部（表现层→应用层） | 跨上下文（其他上下文调用） |
| **接口粒度** | 完整用例（所有方法） | 精简接口（只暴露需要的） |
| **参数类型** | Command/Query对象 | 基本类型或DTO |
| **调用者** | HTTP Handler、本上下文内部 | 其他限界上下文 |
| **职责** | 用例编排、事务管理 | 跨上下文通信、防腐层 |

### 🎯 判断标准（决策树）

```
需要设计接口
  ↓
问：谁调用这个接口？
  ├── HTTP Handler / 本上下文内部 → Application Service接口
  └── 其他限界上下文 → Ports接口
```

### 💡 代码对比示例

```go
// ========== Application Service接口（上下文内部） ==========
// internal/session/application/services/session_application_service.go
type SessionApplicationService interface {
    // 完整的用例接口，使用Command对象
    CreateSession(ctx context.Context, cmd commands.CreateSessionCommand) (*dtos.SessionDTO, error)
    SubmitUserInput(ctx context.Context, cmd commands.SubmitUserInputCommand) (*dtos.MessageDTO, error)
    GetSession(ctx context.Context, query queries.GetSessionQuery) (*dtos.SessionDTO, error)
    // ... 所有用例方法
}

// ========== Ports接口（跨上下文使用） ==========
// internal/session/ports/services/session_service.go
type ISessionService interface {
    // 精简的对外接口，只暴露其他上下文需要的方法
    GetSession(ctx context.Context, sessionID uuid.UUID) (*SessionDTO, error)
    CanAcceptInput(ctx context.Context, sessionID uuid.UUID) (bool, error)
    // 注意：CreateSession、SubmitUserInput等不对外暴露
}

// ========== 适配器实现（将Application Service适配为Ports接口） ==========
// internal/session/infrastructure/adapters/session_service_adapter.go
type sessionServiceAdapter struct {
    appService application.SessionApplicationService
}

func (a *sessionServiceAdapter) GetSession(ctx context.Context, sessionID uuid.UUID) (*SessionDTO, error) {
    // 将Ports接口调用转换为Application Service调用
    query := queries.GetSessionQuery{SessionID: sessionID}
    dto, err := a.appService.GetSession(ctx, query)
    if err != nil {
        return nil, err
    }
    return convertToPortsDTO(dto), nil
}
```

### 🏗️ 架构层次图

```
┌─────────────────────────────────────────┐
│     限界上下文A（Session上下文）          │
│                                          │
│  HTTP Handler（表现层）                  │
│    ↓ 调用                                │
│  Application Service（应用层）          │  ← 上下文内部
│    ↓ 调用                                │
│  Domain Service（领域层）                │
│                                          │
│  Ports接口（端口层）                     │  ← 跨上下文边界
└─────────────────────────────────────────┘
         ↑ 其他上下文通过这里调用
         │
┌─────────────────────────────────────────┐
│     限界上下文B（Task上下文）            │
│  Application Service                     │
│    ↓ 需要调用Session上下文                │
│  通过Ports接口（ISessionService）调用     │
└─────────────────────────────────────────┘
```

### ✅ 使用场景判断

**使用Application Service接口**：
- ✅ 本限界上下文的HTTP Handler调用
- ✅ 本限界上下文的用例编排
- ✅ 本限界上下文的测试代码

**使用Ports接口**：
- ✅ 其他限界上下文需要调用本上下文的服务
- ✅ 跨上下文的集成测试
- ✅ 外部系统需要访问本上下文的功能

---

## 🔑 其他接口类型快速说明

### Domain Service接口 vs Application Service接口

| 维度 | Domain Service接口 | Application Service接口 |
| --- | --- | --- |
| **职责** | 跨聚合业务逻辑 | 用例编排 |
| **输入输出** | 领域对象 → 领域对象 | Command/Query → DTO |
| **状态** | 无状态 | 无状态 |
| **事务** | 不关心事务 | 管理事务边界 |

### 接口契约（阶段5）

**作用**：为阶段3、4的接口定义详细契约（验证规则、错误码、测试用例）

**不是**：设计新接口，而是对已有接口的补充和细化

---

## ⚠️ 常见错误

1. **混淆"上下文内部"的含义**
   - ❌ 错误：认为Application Service是"内部"的，不能对外
   - ✅ 正确：Application Service对表现层对外，但在限界上下文内部

2. **直接暴露Application Service给其他上下文**
   - ❌ 错误：其他上下文直接调用Application Service
   - ✅ 正确：通过Ports接口暴露，使用适配器转换

3. **Ports接口包含所有Application Service方法**
   - ❌ 错误：Ports接口暴露所有方法
   - ✅ 正确：Ports接口只暴露其他上下文需要的方法

---

## 📚 参考文档

- 主流程文档：`@.cursor/rules/ddd-auto-coding.mdc`
- 阶段3参考文档：`@.cursor/rules/ddd-auto-03-application-services.mdc`
- 阶段4参考文档：`@.cursor/rules/ddd-auto-04-domain-services.mdc`
- 阶段6参考文档：`@.cursor/rules/ddd-auto-06-ports-interfaces.mdc`
