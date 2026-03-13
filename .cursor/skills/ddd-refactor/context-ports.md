# DDD 限界上下文端口设计规则

## 输入
- 限界上下文设计文档（`docs/UC-<ID>-限界上下文设计.md`）
- 用例标准化清单文档（`docs/UC-<ID>-用例标准化清单.md`）
- 目录结构设计文档（`docs/UC-<ID>-目录结构设计.md`）

## 输出
- 端口设计文档（`docs/UC-<ID>-端口设计.md`）
- 端口接口文件（`internal/modules/{context}/ports/services/*.go`）
- 端口事件文件（`internal/modules/{context}/ports/events/*.go`）
- 模块入口文件（`internal/modules/{context}/module.go`）

---

## 核心目标

为每个限界上下文设计清晰的端口（Ports），定义模块对外提供的接口和事件，确保模块边界清晰、依赖方向正确。

## 目录结构规范

### 标准结构

每个限界上下文应包含以下结构：

```
internal/modules/{context}/
├── module.go                    # 模块入口文件（对象构造，类似于容器）
├── domain/                      # 领域层
│   ├── entities/
│   ├── valueobjects/
│   ├── repositories/
│   └── services/
├── ports/                       # 端口目录（对外接口）
│   ├── services/                # 领域服务接口（供外部调用）
│   ├── repositories/            # 仓储接口（供外部实现）
│   └── events/                  # 领域事件（供外部订阅）
└── application/                 # 应用层
```

### module.go 职责

**职责**：
- ✅ 提供模块的统一访问接口
- ✅ 提供模块的初始化函数（如 `NewModuleFromDI()`）
- ✅ 封装模块内部的实现细节
- ✅ 类似于容器，管理模块内部依赖

**不包含**：
- ❌ 业务逻辑实现（业务逻辑在 Domain 层）
- ❌ 技术实现细节（技术实现在 Infrastructure 层）

### ports/ 目录职责

**职责**：
- ✅ 定义模块对外提供的接口（供其他模块调用）
- ✅ 定义领域事件（供其他模块订阅）
- ✅ 隐藏模块内部实现细节

**组织方式**：
- `ports/services/` - 领域服务接口（供外部调用）
- `ports/repositories/` - 仓储接口（供外部实现，通常较少）
- `ports/events/` - 领域事件（供外部订阅）

---

## 🧭 四步分析法确定端口内容

### 步骤1：外部需要我提供"数据"吗？

**关键问题**：哪些模块需要读取我的核心领域数据？

**对应端口类型**：查询服务接口（`ports/services/I{Context}QueryService.go`）

**设计原则**：
- ✅ 提供只读的、面向特定场景的数据查询
- ✅ 返回 DTO 而非领域实体
- ✅ 接口方法命名体现业务场景（如 `GetAssetsForRiskAssessment`）

**示例**：
```go
// ports/services/IAssetQueryService.go
type IAssetQueryService interface {
    // GetHighRiskAssets 获取高风险资产列表（用于安全报告）
    GetHighRiskAssets(ctx context.Context) ([]AssetDTO, error)
    
    // GetAssetsForRiskAssessment 获取用于风险评估的资产数据
    GetAssetsForRiskAssessment(ctx context.Context, criteria RiskCriteria) ([]AssetDTO, error)
}
```

---

### 步骤2：外部需要我执行"操作"吗？

**关键问题**：哪些模块需要我执行某个核心业务操作，而不仅仅是获取数据？

**对应端口类型**：领域服务接口（`ports/services/I{Context}{Capability}Service.go`）

**设计原则**：
- ✅ 提供体现业务能力的领域服务接口
- ✅ 接口方法命名体现业务能力（如 `EvaluateRisk`、`AnalyzeVulnerability`）
- ✅ 返回 DTO 而非领域实体

**示例**：
```go
// ports/services/IAssetRiskEvaluator.go
type IAssetRiskEvaluator interface {
    // EvaluateRisk 评估资产风险（核心业务能力）
    EvaluateRisk(ctx context.Context, assetID string) (*RiskAssessmentDTO, error)
    
    // EvaluateTargetSuitability 评估资产是否适合作为攻击模拟目标
    EvaluateTargetSuitability(ctx context.Context, assetID string) (*SuitabilityDTO, error)
}
```

---

### 步骤3：外部需要订阅我的"变化"吗？

**关键问题**：我内部状态发生哪些重要变化时，需要主动通知外部？

**对应端口类型**：领域事件（`ports/events/{EventName}.go`）

**设计原则**：
- ✅ 定义领域事件，供外部模块订阅
- ✅ 事件命名体现业务含义（如 `AssetRiskLevelChangedEvent`）
- ✅ 事件包含必要的上下文信息

**示例**：
```go
// ports/events/AssetRiskLevelChangedEvent.go
type AssetRiskLevelChangedEvent struct {
    AssetID     string
    OldRiskLevel string
    NewRiskLevel string
    Timestamp   time.Time
    Reason      string
}
```

---

### 步骤4：外部需要"持久化"我的数据吗？

**关键问题**：是否有模块需要直接、灵活地操作我的领域对象集合？

**对应端口类型**：仓储接口（`ports/repositories/I{Entity}Repository.go`）

**设计原则**：
- ⚠️ **通常不推荐**：仓储接口通常优先给模块内部的用例使用
- ✅ **如果外部需要**：提供特定的查询服务接口（步骤1），而非直接暴露仓储接口
- ✅ **如果必须暴露**：确保接口方法返回 DTO 而非领域实体

**注意**：大多数情况下，外部模块应该通过领域服务接口（步骤2）或查询服务接口（步骤1）与模块交互，而不是直接操作仓储。

---

## 📝 端口清单模板

针对一个模块，通过回答下表快速生成初始清单：

| 外部消费者模块 | 它需要我做什么？ (一句话描述) | 交互模式 (读/操作/通知) | 建议的端口 (接口/事件)                                            |
| -------------- | ----------------------------- | ----------------------- | ----------------------------------------------------------------- |
| {module1}      | {需求描述1}                   | 读 (特定查询)           | `ports/services/I{Context}QueryService` → `{MethodName}()`        |
| {module2}      | {需求描述2}                   | 通知 (订阅变化)         | `ports/events/{EventName}`                                        |
| {module3}      | {需求描述3}                   | 操作 (执行业务规则)     | `ports/services/I{Context}{Capability}Service` → `{MethodName}()` |

---

## 🎯 核心原则与检查清单

### 设计原则

1. **稳定性第一**：端口接口一旦公布，应尽量保持稳定。变更需谨慎。

2. **最小化暴露**：只暴露必需的，绝不暴露"以防万一"的接口。宁可后续根据需求增加。

3. **面向领域，而非CRUD**：优先设计体现业务能力的领域服务接口（如 `EvaluateRisk`），而非直接的数据存取接口（如 `UpdateAsset`）。后者更多是模块内部用例使用的。

4. **DTO而非实体**：端口接口的方法应接收和返回专用的数据传输对象或原始类型，而非内部的领域实体。这保证了内部模型的独立演化。

### ✅ 端口设计检查清单

- [ ] **是否必需？** 每个接口/事件是否都有明确的外部消费者？
- [ ] **是否稳定？** 接口方法签名是否使用了抽象、通用的参数和返回类型？
- [ ] **是否安全？** 返回的DTO是否只包含外部需要知道的字段，隐藏了内部敏感逻辑？
- [ ] **是否完整？** 接口方法的错误情况是否有明确定义并包含在返回值中？

---

## module.go 实现模式

### 模式1：简单模块（直接封装 Domain 服务）

```go
// internal/modules/{context}/module.go
package {context}

import (
    "context"
    "ghawkeye/internal/modules/{context}/domain/services"
    "ghawkeye/internal/modules/{context}/ports/services"
)

// Module {Context} 模块入口
type Module struct {
    // Domain 层服务（内部使用）
    domainService services.{Domain}Service
    
    // Ports（对外暴露）
    queryService ports.services.I{Context}QueryService
    capabilityService ports.services.I{Context}{Capability}Service
}

// NewModuleFromDI 从 DI 容器创建模块入口
func NewModuleFromDI(
    domainService services.{Domain}Service,
) (*Module, error) {
    return &Module{
        domainService: domainService,
        queryService: NewQueryServiceAdapter(domainService),
        capabilityService: NewCapabilityServiceAdapter(domainService),
    }, nil
}

// QueryService 获取查询服务（对外暴露）
func (m *Module) QueryService() ports.services.I{Context}QueryService {
    return m.queryService
}

// CapabilityService 获取能力服务（对外暴露）
func (m *Module) CapabilityService() ports.services.I{Context}{Capability}Service {
    return m.capabilityService
}
```

### 模式2：复杂模块（使用 Application Service）

```go
// internal/modules/{context}/module.go
package {context}

import (
    "ghawkeye/internal/modules/{context}/application/services"
    "ghawkeye/internal/modules/{context}/ports/services"
)

// Module {Context} 模块入口
type Module struct {
    // Application 层服务（内部使用）
    appService *application.services.{Context}Service
    
    // Ports（对外暴露）
    queryService ports.services.I{Context}QueryService
    capabilityService ports.services.I{Context}{Capability}Service
}

// NewModuleFromDI 从 DI 容器创建模块入口
func NewModuleFromDI(
    appService *application.services.{Context}Service,
) (*Module, error) {
    return &Module{
        appService: appService,
        queryService: NewQueryServiceAdapter(appService),
        capabilityService: NewCapabilityServiceAdapter(appService),
    }, nil
}

// QueryService 获取查询服务（对外暴露）
func (m *Module) QueryService() ports.services.I{Context}QueryService {
    return m.queryService
}

// CapabilityService 获取能力服务（对外暴露）
func (m *Module) CapabilityService() ports.services.I{Context}{Capability}Service {
    return m.capabilityService
}
```

---

## 端口适配器模式

### 适配器职责

端口适配器将 Domain 层服务适配为 Ports 接口，负责：
- ✅ 转换 Domain 实体为 DTO
- ✅ 处理错误转换
- ✅ 隐藏内部实现细节

### 适配器示例

```go
// internal/modules/{context}/ports/adapters/query_service_adapter.go
package adapters

import (
    "context"
    "ghawkeye/internal/modules/{context}/domain/services"
    "ghawkeye/internal/modules/{context}/ports/services"
)

// QueryServiceAdapter 查询服务适配器
type QueryServiceAdapter struct {
    domainService services.{Domain}Service
}

// NewQueryServiceAdapter 创建查询服务适配器
func NewQueryServiceAdapter(domainService services.{Domain}Service) ports.services.I{Context}QueryService {
    return &QueryServiceAdapter{
        domainService: domainService,
    }
}

// GetHighRiskAssets 获取高风险资产列表（实现端口接口）
func (a *QueryServiceAdapter) GetHighRiskAssets(ctx context.Context) ([]ports.services.AssetDTO, error) {
    // 调用 Domain 层服务
    assets, err := a.domainService.GetHighRiskAssets(ctx)
    if err != nil {
        return nil, err
    }
    
    // 转换为 DTO
    dtos := make([]ports.services.AssetDTO, len(assets))
    for i, asset := range assets {
        dtos[i] = toAssetDTO(asset)
    }
    
    return dtos, nil
}

// toAssetDTO 转换为 DTO（隐藏内部实现）
func toAssetDTO(asset *domain.entities.Asset) ports.services.AssetDTO {
    return ports.services.AssetDTO{
        ID: asset.ID,
        Name: asset.Name,
        RiskLevel: asset.RiskLevel.String(),
        // 只暴露外部需要的字段
    }
}
```

---

## 实际应用示例

### 示例1：asset_analysis 模块端口设计

**四步分析**：

1. **外部需要我提供"数据"吗？**
   - ✅ `security_analysis` 需要获取高风险资产列表 → `ports/services/IAssetQueryService.GetHighRiskAssets()`
   - ✅ `planning` 需要获取资产列表用于规划 → `ports/services/IAssetQueryService.GetAssetsForPlanning()`

2. **外部需要我执行"操作"吗？**
   - ✅ `security_analysis` 需要评估资产风险 → `ports/services/IAssetRiskEvaluator.EvaluateRisk()`
   - ✅ `planning` 需要评估资产是否适合作为目标 → `ports/services/IAssetRiskEvaluator.EvaluateTargetSuitability()`

3. **外部需要订阅我的"变化"吗？**
   - ✅ `security_analysis` 需要订阅资产风险等级变化 → `ports/events/AssetRiskLevelChangedEvent`

4. **外部需要"持久化"我的数据吗？**
   - ❌ 不需要，外部应通过查询服务接口获取数据

**端口清单**：

| 外部消费者模块    | 它需要我做什么？             | 交互模式            | 建议的端口                                                       |
| ----------------- | ---------------------------- | ------------------- | ---------------------------------------------------------------- |
| security_analysis | 获取高风险资产列表           | 读 (特定查询)       | `ports/services/IAssetQueryService.GetHighRiskAssets()`          |
| security_analysis | 资产风险等级变化时告警       | 通知 (订阅变化)     | `ports/events/AssetRiskLevelChangedEvent`                        |
| planning          | 评估资产是否适合作为攻击目标 | 操作 (执行业务规则) | `ports/services/IAssetRiskEvaluator.EvaluateTargetSuitability()` |

---

## 检查清单

### module.go 检查

- [ ] 是否提供了模块的统一访问接口？
- [ ] 是否提供了初始化函数（如 `NewModuleFromDI()`）？
- [ ] 是否封装了模块内部的实现细节？
- [ ] 是否不包含业务逻辑实现？
- [ ] 是否不包含技术实现细节？

### ports/ 目录检查

- [ ] 是否使用四步分析法确定了端口内容？
- [ ] 是否只暴露必需的接口？
- [ ] 接口是否返回 DTO 而非领域实体？
- [ ] 接口方法命名是否体现业务能力？
- [ ] 是否定义了必要的领域事件？

### 端口设计检查

- [ ] 每个接口/事件是否都有明确的外部消费者？
- [ ] 接口方法签名是否使用了抽象、通用的参数和返回类型？
- [ ] 返回的DTO是否只包含外部需要知道的字段？
- [ ] 接口方法的错误情况是否有明确定义？

---

## 相关规则文件

- `@.cursor/rules/ddd-3-architecture-design.mdc` - 架构设计规则
- `@.cursor/rules/ddd-4-1-context-to-directory.mdc` - 目录结构转换规则
- `@.cursor/rules/ddd.mdc` - DDD 实践规则

---

## 下一步

完成端口设计后，进入下一阶段：
- 实现端口适配器（`internal/modules/{context}/infrastructure/adapters/`）
- 实现模块入口文件（`internal/modules/{context}/module.go`）
- 在应用层使用端口接口（参考 `@.cursor/rules/ddd-4-directory-structure.mdc`）

---

**最后更新**: 2025-01-08
