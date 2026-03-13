---
alwaysApply: false
---
# DDD 第四阶段步骤1：限界上下文到目录结构转换

## 输出约定

本阶段输出写入 `docs/ddd.md` 第4部分（目录结构设计）。输入从同文件第2、3部分读取。

---

## 输入
- `docs/ddd.md` 第3部分（限界上下文设计）
- `docs/ddd.md` 第2部分（用例标准化）

## 输出
写入 `docs/ddd.md` 第4部分：目录结构设计

---

## 规则1：基础映射

### 核心规则
**一个限界上下文 = 一个顶级模块目录**

### 映射示例

| 限界上下文                      | 目录路径             |
| ------------------------------- | -------------------- |
| 订单管理 (Order Management)     | `modules/order/`     |
| 用户管理 (User Management)      | `modules/user/`      |
| 库存管理 (Inventory Management) | `modules/inventory/` |
| 支付处理 (Payment Processing)   | `modules/payment/`   |

### 命名转换规则

**业务术语 → 目录命名**：
- 订单管理 → `order`
- 用户管理 → `user`
- 库存管理 → `inventory`
- 支付处理 → `payment`
- 报告生成 → `reporting`

**命名规范**：
- 使用小写字母
- 使用下划线分隔单词（可选）
- 简洁明了，体现业务领域

---

## 规则2：内部结构标准化

### 双层基础设施架构设计

**核心原则**: 区分共享技术组件和业务特定基础设施

#### 🏛️ 共享基础设施层（`internal/infrastructure/`）
**职责**: 跨上下文使用的通用技术组件

```
internal/infrastructure/
├── shared/              # 共享技术组件
│   ├── cache/           # 缓存服务（被多个模块使用）
│   ├── logging/         # 日志服务（全局使用）
│   ├── metrics/         # 监控服务（跨模块监控）
│   └── config/          # 配置服务（全局配置管理）
├── external/            # 外部系统适配器
│   ├── aws/            # AWS 服务适配（跨模块使用）
│   ├── database/       # 数据库连接池（共享）
│   └── messaging/      # 消息队列连接（共享）
└── di/                 # 依赖注入容器（全局）
    ├── container.go
    └── providers/
```

#### 📦 模块基础设施层（`modules/[context]/infrastructure/`）
**职责**: 业务特定的外部依赖和技术实现

```
modules/[context-name]/
├── module.go             # 模块入口文件（对象构造，类似于容器）
├── ports/                # 端口目录（对外接口）
│   ├── services/         # 领域服务接口（供外部调用）
│   ├── repositories/     # 仓储接口（供外部实现，通常较少）
│   └── events/           # 领域事件（供外部订阅）
├── application/          # 应用层：用例实现
│   ├── commands/         # 命令用例（改变状态）
│   ├── queries/          # 查询用例（读取状态）
│   ├── services/         # 编排服务（可选）
│   ├── events/           # 事件处理（可选）
│   └── dtos/             # 数据传输对象（可选）
├── domain/               # 领域层
│   ├── entities/         # 实体
│   ├── valueobjects/     # 值对象
│   ├── repositories/     # 仓储接口
│   ├── services/         # 领域服务接口
│   ├── events/           # 领域事件
│   └── exceptions/       # 领域异常（可选）
├── infrastructure/       # 📦 模块基础设施层（业务特定）
│   ├── adapters/         # 适配器（模块特有的外部依赖）
│   │   ├── aws_collector_adapter.go     # AWS数据收集适配器
│   │   └── external_api_adapter.go      # 外部API适配器
│   ├── services/         # 业务服务实现
│   │   ├── threat_detection_service.go # 威胁检测服务实现
│   │   └── data_processor_service.go   # 数据处理服务实现
│   ├── persistence/      # 数据持久化（可选，特定聚合使用）
│   │   ├── repositories/ # 仓储接口的具体实现
│   │   ├── models/       # 数据库ORM模型（与领域实体不同）
│   │   └── migrations/   # 数据库迁移脚本
│   └── config/           # 模块特定配置（可选）
└── interfaces/           # 接口适配层（可选）
    ├── grpc/
    ├── http/
    └── events/
```

**关键文件说明**：

- **`module.go`**：模块入口文件，提供模块的统一访问接口，封装模块内部实现细节，类似于容器管理模块内部依赖。
  - **职责**：
    - 封装模块内部依赖（Domain 服务、Ports 适配器等）
    - 提供模块对外的统一接口（通过 Ports）
    - 隐藏模块内部实现细节
    - 管理模块级别的依赖注入
  - **与 `application_container.go` 的关系**：
    - `application_container.go`：应用级 DI 容器，管理全局依赖（数据库、外部服务、配置等）
    - `module.go`：模块级入口，封装模块内部依赖，只暴露 Ports 接口
    - 两者配合使用：`application_container.go` 注册模块实例，`module.go` 封装模块边界
  - **依赖注入模式**：
    - 通过 `NewModuleFromDI()` 构造函数接收依赖
    - 从应用级 DI 容器获取模块内部依赖
    - 创建 Ports 适配器，将 Domain 服务适配为 Ports 接口
  - **职责**：
    - 封装模块内部依赖（Domain 服务、Ports 适配器等）
    - 提供模块对外的统一接口（通过 Ports）
    - 隐藏模块内部实现细节
    - 管理模块级别的依赖注入
  - **与 `application_container.go` 的关系**：
    - `application_container.go`：应用级 DI 容器，管理全局依赖（数据库、外部服务、配置等）
    - `module.go`：模块级入口，封装模块内部依赖，只暴露 Ports 接口
    - 两者配合使用：`application_container.go` 注册模块实例，`module.go` 封装模块边界
  - **依赖注入模式**：
    - 通过 `NewModuleFromDI()` 构造函数接收依赖
    - 从应用级 DI 容器获取模块内部依赖
    - 创建 Ports 适配器，将 Domain 服务适配为 Ports 接口
  - **示例代码**：
    ```go
    // module.go 示例
    package resource
    
    import (
        domainServices "ghawkeye/internal/modules/resource/domain/services"
        portsServices "ghawkeye/internal/modules/resource/ports/services"
    )
    
    // Module Resource 模块入口
    type Module struct {
        // Domain 层服务（内部使用）
        assetPairAnalyzer domainServices.AssetPairAnalyzer
    
        // Ports（对外暴露）
        assetQueryService  portsServices.IAssetQueryService
        assetRiskEvaluator portsServices.IAssetRiskEvaluator
    }
    
    // NewModuleFromDI 从 DI 容器创建模块入口
    func NewModuleFromDI(
        assetPairAnalyzer domainServices.AssetPairAnalyzer,
    ) (*Module, error) {
        return &Module{
            assetPairAnalyzer: assetPairAnalyzer,
            assetQueryService: NewAssetQueryServiceAdapter(assetPairAnalyzer),
            assetRiskEvaluator: NewAssetRiskEvaluatorAdapter(assetPairAnalyzer),
        }, nil
    }
    
    // AssetQueryService 获取资产查询服务（对外暴露）
    func (m *Module) AssetQueryService() portsServices.IAssetQueryService {
        return m.assetQueryService
    }
    ```
  - **在 DI 容器中注册模块**：
    ```go
    // 在 providers 中注册模块
    func RegisterModuleProviders(container *do.Injector) error {
        // 注册 Resource 模块
        do.Provide(container, func(i *do.Injector) (*resource.Module, error) {
            assetPairAnalyzer := do.MustInvoke[domainServices.AssetPairAnalyzer](i)
            return resource.NewModuleFromDI(assetPairAnalyzer)
        })
        
        // 注册 Security 模块
        do.Provide(container, func(i *do.Injector) (*security.Module, error) {
            vulnerabilityService := do.MustInvoke[domainServices.VulnerabilityAnalysisService](i)
            return security.NewModuleFromDI(vulnerabilityService)
        })
        
        return nil
    }
    
    // 在其他地方使用模块
    resourceModule := do.MustInvoke[*resource.Module](container)
    assetQueryService := resourceModule.AssetQueryService()
    ```

- **`ports/`**：端口目录，定义模块对外提供的接口和事件，使用四步分析法确定端口内容（参考 `@.cursor/rules/ddd-3-context-ports.mdc`）。
  - `ports/services/`：领域服务接口（供外部调用）
  - `ports/repositories/`：仓储接口（供外部实现，通常较少）
  - `ports/events/`：领域事件（供外部订阅）

---

## 模块设计原则

### 模块边界封装

**核心原则**：模块应该封装内部实现，只通过 Ports 暴露接口。

**设计模式**：
- **模块门面（Module Facade）**：`module.go` 作为模块的统一入口
- **依赖倒置**：模块依赖 Domain 层接口，不依赖具体实现
- **接口隔离**：通过 Ports 接口暴露功能，隐藏内部细节

### 依赖注入层级

```
应用级 DI 容器 (application_container.go)
  ↓ 注册和提供
模块实例 (module.go)
  ↓ 封装和适配
Domain 服务 (domain/services/)
  ↓ 实现
Ports 接口 (ports/services/)
```

**依赖方向**：
- 应用级容器 → 模块实例（注册和创建）
- 模块实例 → Domain 服务（封装和调用）
- Ports 适配器 → Domain 服务（适配接口）

### 基础设施分层职责

#### 🏛️ 共享基础设施职责划分

| 层级             | 职责                     | 示例                                      |
| ---------------- | ------------------------ | ----------------------------------------- |
| **共享基础设施** | 通用技术组件，跨模块使用 | `internal/infrastructure/shared/cache/`   |
| **外部适配器**   | 共享外部系统连接         | `internal/infrastructure/external/aws/`   |
| **全局DI容器**   | 应用级依赖管理           | `internal/infrastructure/di/container.go` |

#### 📦 模块基础设施职责划分

| 层级           | 职责                     | 示例                       |
| -------------- | ------------------------ | -------------------------- |
| **应用级容器** | 管理全局依赖、注册模块   | `application_container.go` |
| **模块入口**   | 封装模块边界、暴露 Ports | `module.go`                |
| **Domain 层**  | 业务逻辑、领域服务       | `domain/services/`         |
| **Ports 层**   | 对外接口定义             | `ports/services/`          |
| **业务适配器** | 模块特定外部依赖适配     | `infrastructure/adapters/` |
| **业务服务**   | 领域服务实现             | `infrastructure/services/` |

### 基础设施依赖关系

```
业务模块 Infrastructure 层
        ↓ (可选依赖)
    共享 Infrastructure 层
        ↓ (封装调用)
        外部系统 (AWS, DB, MQ等)
```

**依赖方向**：
1. **模块基础设施** → **共享基础设施**（可选，使用共享服务）
2. **模块基础设施** → **外部系统**（直接调用外部API）
3. **共享基础设施** → **外部系统**（封装通用外部调用）

### 最佳实践

1. **单一职责**：每个模块只负责一个限界上下文的业务能力
2. **接口优先**：通过 Ports 接口暴露功能，避免直接暴露 Domain 服务
3. **依赖注入**：模块依赖通过构造函数注入，便于测试和替换
4. **边界清晰**：模块内部实现细节不泄露到外部
5. **组合根**：在应用启动时组装所有模块依赖
6. **基础设施分层**：共享技术组件放在 `internal/infrastructure/`，业务特定适配放在模块内

---

## 规则3：用例到文件的映射规则

### 映射规则

| 用例类型 | 用例名                       | 文件位置                              | 文件命名                   |
| -------- | ---------------------------- | ------------------------------------- | -------------------------- |
| 命令用例 | `CreateOrderUseCase`         | `modules/order/application/commands/` | `create_order.go`          |
| 查询用例 | `GetOrderDetailsUseCase`     | `modules/order/application/queries/`  | `get_order_details.go`     |
| 编排用例 | `ProcessOrderPaymentUseCase` | `modules/order/application/services/` | `process_order_payment.go` |
| 事件处理 | `OrderCreatedHandler`        | `modules/order/application/events/`   | `order_created_handler.go` |

### 命名转换规则

**用例类型 → 子目录**：
- 命令用例 → `commands/`
- 查询用例 → `queries/`
- 事件处理 → `events/`
- 编排服务 → `services/`

**用例命名 → 文件命名**：
- `CreateOrderUseCase` → `create_order.go`
- `GetOrderDetailsUseCase` → `get_order_details.go`
- `ProcessOrderPaymentUseCase` → `process_order_payment.go`

**转换规则**：
- 去掉 `UseCase` 后缀
- 使用下划线分隔单词
- 全部小写

### 文件命名规范（详细）

**用例文件**：
- 命令用例：`create_order.go` → `commands/create_order.go`
- 查询用例：`get_order_details.go` → `queries/get_order_details.go`
- 格式：`[动词][业务对象]_use_case.go`
- 示例：`collect_all_assets_use_case.go`

**实体文件**：
- `order_entity.go` → `domain/entities/order_entity.go`
- 格式：`[实体名]_entity.go`
- 示例：`asset_entity.go`

**值对象文件**：
- `order_status_vo.go` → `domain/valueobjects/order_status_vo.go`

**Go 命名约定**：
- 文件名使用下划线命名（snake_case）：`order_application_service.go`
- 类型名使用驼峰命名（PascalCase）：`OrderApplicationService`
- 字段名使用驼峰命名（PascalCase），JSON 标签使用下划线：`OrderID int64 \`json:"order_id"\``

### 包导入规范

#### 导入顺序
1. 标准库
2. 第三方库
3. 项目内部包

#### 导入示例
```go
package attackchain

import (
    // 标准库
    "context"
    "fmt"
    
    // 第三方库
    "github.com/samber/do"
    
    // 项目内部包
    "project/internal/modules/shared/kernel/entities"
    "project/internal/modules/assetcollection/domain/services"
)
```

#### 注意事项
- ✅ 包导入避免循环依赖
- ✅ 测试文件与源文件对应
- ✅ 配置文件集中管理
- ✅ 模块边界清晰，每个模块是独立的业务单元

---

## 完整转换流程

### 第一步：上下文 → 目录骨架

**输入**：限界上下文列表

**步骤**：
1. 为每个上下文创建顶级目录：`modules/[context-name]/`
2. 创建 `module.go` 文件（模块入口）
3. 创建 `ports/` 目录结构（services、repositories、events）
4. 创建标准内部结构（application、domain、infrastructure）
5. 创建子目录（commands、queries、services等）

**输出**：目录骨架结构

### 第二步：用例 → 具体文件

**输入**：用例标准化清单

**步骤**：
1. 确定用例所属上下文
2. 确定用例类型（命令/查询/编排）
3. 确定文件路径和文件名
4. 创建文件模板

**输出**：用例文件列表

---

## 转换决策表

| 用例特征     | 上下文决策       | 目录位置                    |
| ------------ | ---------------- | --------------------------- |
| 操作同一实体 | 合并到同一上下文 | `modules/[entity]/`         |
| 高频变更     | 独立上下文       | `modules/[独立模块]/`       |
| 多个团队负责 | 按团队分上下文   | `modules/[团队领域]/`       |
| 外部系统集成 | 防腐层上下文     | `modules/[system]-adapter/` |
| 复杂业务流程 | 编排上下文       | `modules/orchestration/`    |

---

## 完整示例：电商系统

### 输入：用例清单

```yaml
use_cases:
  - name: CreateOrder
    description: 创建订单
    type: command
    context: order
    
  - name: CancelOrder  
    description: 取消订单
    type: command
    context: order
    
  - name: GetOrderDetails
    description: 获取订单详情
    type: query
    context: order
    
  - name: ProcessPayment
    description: 处理支付
    type: command
    context: payment
    
  - name: UpdateInventory
    description: 更新库存
    type: command
    context: inventory
    
  - name: CheckStock
    description: 检查库存
    type: query
    context: inventory
```

### 输出：目录结构

```
modules/
├── order/                      # 订单上下文
│   ├── module.go               # 模块入口文件
│   ├── ports/                  # 端口目录（对外接口）
│   │   ├── services/
│   │   │   └── iorder_query_service.go      # IOrderQueryService
│   │   └── events/
│   │       └── order_created_event.go      # OrderCreatedEvent
│   ├── application/
│   │   ├── commands/
│   │   │   ├── create_order.go      # CreateOrderUseCase
│   │   │   └── cancel_order.go      # CancelOrderUseCase
│   │   └── queries/
│   │       └── get_order_details.go # GetOrderDetailsUseCase
│   ├── domain/
│   │   ├── entities/
│   │   ├── valueobjects/
│   │   ├── repositories/
│   │   └── services/
│   └── infrastructure/
│       ├── persistence/
│       └── adapters/           # 端口适配器
│           └── order_query_service_adapter.go
├── payment/                    # 支付上下文
│   ├── module.go               # 模块入口文件
│   ├── ports/                  # 端口目录（对外接口）
│   │   ├── services/
│   │   │   └── ipayment_service.go          # IPaymentService
│   │   └── events/
│   │       └── payment_completed_event.go   # PaymentCompletedEvent
│   ├── application/
│   │   └── commands/
│   │       └── process_payment.go   # ProcessPaymentUseCase
│   ├── domain/
│   └── infrastructure/
└── inventory/                  # 库存上下文
    ├── module.go               # 模块入口文件
    ├── ports/                  # 端口目录（对外接口）
    │   ├── services/
    │   │   ├── iinventory_query_service.go  # IInventoryQueryService
    │   │   └── istock_evaluator.go           # IStockEvaluator
    │   └── events/
    │       └── stock_level_changed_event.go # StockLevelChangedEvent
    ├── application/
    │   ├── commands/
    │   │   └── update_inventory.go  # UpdateInventoryUseCase
    │   └── queries/
    │       └── check_stock.go       # CheckStockUseCase
    ├── domain/
    └── infrastructure/
```

---

## 目录说明

### cmd/ 目录
**职责**: 应用入口和 CLI 命令

**组织方式**: 按限界上下文分组 CLI 命令

**结构**：
```
cmd/
└── main/
    ├── [app-name]/                    # 主程序入口
    │   └── main.go
    ├── command/                       # CLI 命令（按上下文分组）
    │   ├── [context1]/                # 上下文1的命令
    │   ├── [context2]/                # 上下文2的命令
    │   └── command.go                # 根命令
    └── container/
        └── container.go               # DI 容器初始化
```

### internal/infrastructure/ 目录
**职责**: 🏛️ 共享基础设施层

**组织方式**: 提供跨上下文使用的通用技术组件

**包含**:
- **shared/**: 共享技术组件（cache、logging、metrics、config）
- **external/**: 外部系统适配器（AWS、database、messaging）
- **di/**: 依赖注入容器

### internal/modules/ 目录
**职责**: 📦 业务模块层（限界上下文）

**组织方式**: 每个限界上下文作为一个独立模块，包含完整三层架构

**基础设施分层**:
- **模块基础设施**: 业务特定的外部依赖适配
- **共享基础设施**: 跨上下文使用的通用技术组件

### 注意事项

- ✅ **推荐使用 DeepSeek 方案**：按模块组织（`internal/modules/`），每个模块包含完整三层
- ✅ **基础设施分层设计**：共享基础设施放在 `internal/infrastructure/`，模块基础设施放在模块内
- ✅ **依赖方向正确**：模块基础设施可依赖共享基础设施，共享基础设施封装外部系统调用
- ✅ 目录命名遵循项目技术栈规范
- ✅ 包导入避免循环依赖
- ✅ 测试文件与源文件对应
- ✅ 配置文件集中管理
- ✅ 模块边界清晰，每个模块是独立的业务单元

### 执行方法

```bash
# 创建目录结构设计文档
# 编辑 docs/ddd.md 第4部分
# 使用 tree 工具生成实际目录结构（如需要）
tree -L 3 -d internal/modules/
```

### 文档模板

```markdown
# 第4部分：目录结构设计

## 1. 项目目录树
```
[项目目录树]
```

## 2. 目录说明

### cmd/
**职责**: [职责描述]
**包含**: [包含内容]

### internal/modules/
**职责**: [职责描述]
**包含**: [包含内容]

## 3. 文件命名规范

### 用例文件
- 格式: `[动词][业务对象]_use_case.go`
- 示例: `collect_all_assets_use_case.go`

### 实体文件
- 格式: `[实体名]_entity.go`
- 示例: `asset_entity.go`

## 4. 包导入规范

### 导入顺序
1. 标准库
2. 第三方库
3. 项目内部包
```

---

## 检查清单

### 目录结构检查
- [ ] 目录命名是否一致？
- [ ] 包导入是否避免循环？
- [ ] 测试文件是否与源文件对应？
- [ ] 配置文件是否集中管理？
- [ ] 模块边界是否清晰？

### 模块结构检查
- [ ] 每个限界上下文是否对应一个目录？
- [ ] 是否创建了 `module.go` 文件？
- [ ] `module.go` 是否实现了 `NewModuleFromDI()` 构造函数？
- [ ] `module.go` 是否封装了模块内部依赖？
- [ ] `module.go` 是否只暴露 Ports 接口？
- [ ] 是否创建了 `ports/` 目录结构？
- [ ] 目录结构是否标准化？
- [ ] 用例文件是否映射到正确位置？
- [ ] 文件命名是否规范？

### 基础设施分层检查
- [ ] 是否创建了 `internal/infrastructure/shared/` 目录？
- [ ] 是否创建了 `internal/infrastructure/external/` 目录？
- [ ] 是否创建了 `internal/infrastructure/di/` 目录？
- [ ] 共享基础设施是否只包含通用技术组件？
- [ ] 模块基础设施是否只包含业务特定适配？
- [ ] 依赖关系是否正确（模块层 → 共享层 → 外部系统）？

### 接口与依赖检查
- [ ] 端口接口是否使用四步分析法设计？（参考 `@.cursor/rules/ddd-3-context-ports.mdc`）
- [ ] 是否在 DI 容器中注册了模块实例？（参考 `application_container.go`）
- [ ] 模块依赖是否正确注入？（Domain 服务 → Module → Ports 适配器）
- [ ] 共享基础设施是否被多个模块使用？

---

## 下一步

完成上下文到目录结构转换后，进入步骤2：生成完整项目结构（参考 `@.cursor/rules/ddd-4-directory-structure.mdc`）
