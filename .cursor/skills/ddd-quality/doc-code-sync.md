# DDD 文档与代码同步规则

## 🎯 核心目标

确保 DDD 设计文档与代码实现保持一致，通过逐文件对比和更新，保障文档准确反映实际的代码结构。

## 📋 同步检查流程

### 第一步：识别代码实现结构

**目标**：扫描实际代码，识别已实现的模块、接口、类、方法

**检查项**：
1. **目录结构**：实际代码的目录组织
2. **接口定义**：领域层和应用层的接口（注意：接口可能定义在使用方，而非实现方）
3. **实现类**：基础设施层的实现
4. **聚合根**：领域实体和聚合根
5. **领域服务**：领域服务的接口和实现
6. **应用服务**：应用服务的接口和实现

**重要说明**：
- 接口可能定义在使用方（依赖倒置原则）
- 例如：`Planner` 接口定义在 `conversation/service/orchestrator.go`，实现 in `planning/planner.go`
- 检查时需要同时检查接口定义位置和实现位置

**工具**：
```bash
# 扫描领域层结构
find internal/domain -type f -name "*.go" | grep -E "(entity|aggregate|service|repository)" | sort

# 扫描应用层结构
find internal/application -type f -name "*.go" | grep -E "(service|command|query)" | sort

# 扫描基础设施层结构
find internal/infrastructure -type f -name "*.go" | grep -E "(repository|service|adapter)" | sort
```

### 第二步：对比文档与代码

**目标**：逐文件对比文档描述与实际代码实现

**对比维度**：

| 维度             | 文档位置                                  | 代码位置                           | 检查方法         |
| ---------------- | ----------------------------------------- | ---------------------------------- | ---------------- |
| **目录结构**     | `6-代码设计/*-directory-structure.md`     | `internal/` 实际目录               | 对比目录树       |
| **聚合根**       | `4-战术设计/*/04-aggregates.md`           | `internal/domain/*/entities/`      | 对比结构体和方法 |
| **领域服务接口** | `4-战术设计/*/06-domain-services.md`      | `internal/domain/*/services/`      | 对比接口定义     |
| **应用服务接口** | `4-战术设计/*/02-application-services.md` | `internal/application/*/services/` | 对比接口和方法   |
| **值对象**       | `4-战术设计/*/02-value-objects.md`        | `internal/domain/*/valueobjects/`  | 对比结构体定义   |
| **仓储接口**     | `4-战术设计/*/07-repositories.md`         | `internal/domain/*/repositories/`  | 对比接口定义     |
| **领域事件**     | `4-战术设计/*/05-domain-events.md`        | `internal/domain/*/events/`        | 对比事件定义     |

### 第三步：识别差异

**差异类型**：

1. **代码已实现，文档未记录**
   - 新添加的接口、方法、类
   - 重构后的新结构
   - 需要更新文档

2. **文档已设计，代码未实现**
   - 设计文档中的接口/类在代码中不存在
   - 需要标记为"待实现"或更新设计

3. **代码与文档不一致**
   - 接口签名不同
   - 方法名不同
   - 结构体字段不同
   - 需要同步更新

### 第四步：逐文件更新文档

**更新策略**：

#### 策略1：代码优先（已实现的代码）

**原则**：如果代码已实现，以代码为准更新文档

**步骤**：
1. 读取实际代码文件
2. 提取关键信息（接口、方法、字段）
3. 更新对应的文档
4. 标记更新时间和原因

**示例**：
```go
// 代码：internal/domain/agent/graph/entities/task_graph.go
type TaskGraph struct {
    ID TaskGraphID
    Nodes []TaskNode
    Edges []GraphEdge
    Status GraphStatus
}

func (g *TaskGraph) AddNode(node TaskNode) error { ... }
func (g *TaskGraph) AddEdge(edge GraphEdge) error { ... }
```

```markdown
<!-- 文档：docs/ddd/4-战术设计/graph-execution-context/04-aggregates.md -->
## TaskGraph 聚合根

### 结构体定义
```go
type TaskGraph struct {
    ID TaskGraphID
    Nodes []TaskNode
    Edges []GraphEdge
    Status GraphStatus
}
```

### 聚合根方法
- `AddNode(node TaskNode) error` - 添加任务节点
- `AddEdge(edge GraphEdge) error` - 添加图边

**最后更新**：2025-01-27（同步代码实现）
```

#### 策略2：设计优先（未实现的文档）

**原则**：如果文档已设计但代码未实现，在文档中标记状态

**步骤**：
1. 检查代码中是否存在对应实现
2. 如果不存在，在文档中标记为"待实现"
3. 记录设计意图和实现计划

**示例**：
```markdown
## ExecutionGraphService 领域服务

### 接口定义
```go
type ExecutionGraphService interface {
    BuildGraph(plan TODOPlan) (*TaskGraph, error)
    ExecuteGraph(graph *TaskGraph) error
}
```

**实现状态**：⏳ 待实现  
**设计时间**：2025-01-25  
**计划实现时间**：2025-01-30
```

#### 策略3：双向同步（不一致的情况）

**原则**：代码和文档都需要更新，优先更新代码以符合设计

**步骤**：
1. 识别不一致点
2. 判断哪个更合理（设计 vs 实现）
3. 如果设计更合理，更新代码
4. 如果实现更合理，更新文档
5. 记录变更原因

### 第五步：生成同步报告

**报告内容**：

1. **同步统计**
   - 已同步文件数
   - 待更新文档数
   - 待实现代码数
   - 不一致项数

2. **差异清单**
   - 代码已实现，文档未记录
   - 文档已设计，代码未实现
   - 代码与文档不一致

3. **更新建议**
   - 优先更新的文档
   - 优先实现的代码
   - 需要重构的部分

## 🔍 逐文件检查清单

### 领域层检查

#### 聚合根检查
- [ ] 文档中的聚合根在代码中存在
- [ ] 代码中的聚合根在文档中有记录
- [ ] 聚合根的方法签名一致
- [ ] 聚合根的字段定义一致
- [ ] 不变条件在代码中实现

#### 值对象检查
- [ ] 文档中的值对象在代码中存在
- [ ] 值对象的验证规则已实现
- [ ] 值对象的业务方法已实现
- [ ] 值对象的不可变性已保证

#### 领域服务接口检查
- [ ] 文档中的接口在代码中定义
- [ ] 接口的方法签名一致
- [ ] 接口的注释说明一致
- [ ] 接口的实现已存在（基础设施层）

### 应用层检查

#### 应用服务检查
- [ ] 文档中的应用服务在代码中存在
- [ ] 应用服务的方法签名一致
- [ ] Command/Query 对象定义一致
- [ ] DTO 定义一致
- [ ] 用例流程在代码中实现

### 基础设施层检查

#### 仓储实现检查
- [ ] 仓储接口已实现
- [ ] 实现类的方法签名与接口一致
- [ ] 持久化逻辑符合设计

#### 领域服务实现检查
- [ ] 领域服务接口已实现
- [ ] 实现逻辑符合设计文档
- [ ] 依赖注入配置正确

## 📝 文档更新模板

### 更新标记格式

```markdown
## [组件名称]

### [描述]

[内容]

**最后同步**：YYYY-MM-DD  
**同步状态**：✅ 已同步 / ⏳ 待实现 / ⚠️ 不一致  
**代码位置**：`internal/...`  
**文档位置**：`docs/ddd/...`
```

### 差异记录格式

```markdown
## 差异记录

### 差异1：[组件名称]

**类型**：代码已实现，文档未记录 / 文档已设计，代码未实现 / 不一致

**详情**：
- 文档描述：[描述]
- 代码实现：[描述]
- 差异原因：[原因]

**处理方案**：
- [ ] 更新文档
- [ ] 更新代码
- [ ] 标记为待实现

**优先级**：P0 / P1 / P2
```

## 🚀 自动化同步工具

### 检查脚本

```bash
#!/bin/bash
# scripts/sync-ddd-docs.sh

# 1. 扫描代码结构
echo "扫描代码结构..."
find internal/domain -name "*.go" > /tmp/code-files.txt
find internal/application -name "*.go" >> /tmp/code-files.txt

# 2. 提取接口和方法
echo "提取接口和方法..."
grep -h "type.*interface" internal/domain/**/*.go > /tmp/interfaces.txt

# 3. 对比文档
echo "对比文档..."
# 对比逻辑...

# 4. 生成报告
echo "生成同步报告..."
```

## ✅ 同步完成标准

### 完成标准

- [ ] 所有已实现的代码在文档中有记录
- [ ] 所有文档中的设计在代码中实现或标记为待实现
- [ ] 代码和文档的接口签名一致
- [ ] 代码和文档的方法名一致
- [ ] 代码和文档的结构体字段一致
- [ ] 所有差异已记录和处理

### 验证方法

1. **代码扫描**：扫描所有代码文件，提取关键信息
2. **文档解析**：解析所有文档，提取设计信息
3. **对比分析**：逐项对比，识别差异
4. **人工审查**：审查差异报告，确认处理方案

## 📚 参考文档

- `docs/ddd/6-代码设计/*-code-implementation-design.md` - 代码实现设计
- `docs/ddd/4-战术设计/*/04-aggregates.md` - 聚合设计
- `docs/ddd/4-战术设计/*/06-domain-services.md` - 领域服务设计
- `docs/ddd/4-战术设计/*/02-application-services.md` - 应用服务设计
