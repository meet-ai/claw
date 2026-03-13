---
alwaysApply: false
---
# 代码冗余检测与优化规则

## 核心目标

通过系统化的方法检测和消除代码冗余（语法冗余和语义冗余），提升代码质量和可维护性。

## 冗余类型

### 语法冗余（工具可检测）

- ✅ **未使用代码**：未使用的函数、变量、字段、导入
- ✅ **重复代码**：完全相同的代码块
- ✅ **高复杂度**：圈复杂度过高的函数

### 语义冗余（需人工分析）

- ❌ **功能重复**：功能相同但实现不同、职责重叠的服务/接口
- ❌ **接口重复**：功能相同但定义不同的接口
- ❌ **服务重复**：职责重叠的领域服务

---

## 第一部分：语法冗余检测

### 1. 未使用代码检测（U1000）

**工具**: `staticcheck`

**检测命令**：
```bash
# 安装工具
go install honnef.co/go/tools/cmd/staticcheck@latest

# 检测未使用代码
~/go/bin/staticcheck -checks=U1000 ./internal/...
```

**检测内容**：
- 未使用的函数（U1000）
- 未使用的变量
- 未使用的字段
- 未使用的导入

**处理原则**：
- ✅ **立即删除**：确认未使用的代码
- ⚠️ **保留评估**：计划中的功能添加 `// TODO: 待实现` 注释
- ⚠️ **测试辅助**：移动到 `_test.go` 文件

---

### 2. 圈复杂度检测

**工具**: `gocyclo`

**检测命令**：
```bash
# 安装工具
go install github.com/fzipp/gocyclo/cmd/gocyclo@latest

# 检测高复杂度函数（阈值：15）
find internal -name "*.go" -type f | xargs ~/go/bin/gocyclo -over 15
```

**复杂度阈值**：
- ✅ **推荐**：复杂度 ≤ 15
- ⚠️ **警告**：15 < 复杂度 ≤ 30（考虑拆分）
- ❌ **必须拆分**：复杂度 > 30

**拆分策略**：
1. **提取子函数**：将复杂逻辑提取为独立函数
2. **按职责拆分**：一个函数一个职责
3. **使用策略模式**：用策略模式替代大量 if-else

---

### 3. 重复代码检测

**工具**: `dupl`（可选）

**检测命令**：
```bash
# 安装工具
go install github.com/mibk/dupl@latest

# 检测重复代码块（阈值：50 行）
dupl -t 50 ./internal/...
```

**检测内容**：
- 完全相同的代码块（> 50 行）
- 结构相似的代码块

**处理原则**：
- **三次法则**：相同代码出现 3 次或以上，必须提取为函数
- **两次考虑**：相同代码出现 2 次，考虑提取（如果未来可能再次出现）

---

### 4. 手动分析

**检测方法**：
1. **语义搜索**：使用 `codebase_search` 查找相似模式
2. **grep 搜索**：使用 `grep` 查找重复模式
3. **代码审查**：手动审查关键模块

**常见重复模式**：
- 重复的类型定义
- 重复的日志模式
- 重复的验证逻辑
- 重复的错误处理

---

## 第二部分：语义冗余检测

### 核心原则

- ✅ **语法冗余**（工具可以发现）：完全相同的代码块、未使用的函数
- ❌ **语义冗余**（工具难以发现）：功能相同但实现不同、职责重叠的服务/接口
- ✅ **检测 = 接口对比 + 限界上下文分析**
- ✅ **优化 = 统一接口 + 合并服务**

### 工作流

1. **提取接口和函数签名**：提取所有接口定义、结构体定义和函数签名
2. **接口对比分析**：对比相似函数名、参数类型、返回类型，识别功能重复
3. **语义验证**：阅读代码实现，分析使用场景，验证功能一致性
4. **限界上下文分析**（可选，但推荐）：分析功能是否跨越上下文边界
5. **生成 TODO 文档**：按文件拆分优化任务，生成任务清单
6. **生成优化方案**：统一接口或合并服务，更新所有调用方
7. **生成分析文档**：创建分析报告和优化建议文档

---

### 步骤1：提取接口和函数签名

**目标**：收集所有接口定义、结构体定义和函数签名

**操作**：
1. 创建中间文件目录：`docs/temp/semantic-redundancy/`
2. 提取所有接口定义（interface）：
   ```bash
   grep -r "^type [A-Za-z_][A-Za-z0-9_]* interface" {代码路径} --include="*.go" > docs/temp/semantic-redundancy/01-interfaces.txt
   ```
3. 提取所有结构体定义（struct）：
   ```bash
   grep -r "^type [A-Za-z_][A-Za-z0-9_]* struct" {代码路径} --include="*.go" > docs/temp/semantic-redundancy/02-structs.txt
   ```
4. 提取所有方法定义（func (receiver)）：
   ```bash
   grep -r "^func (" {代码路径} --include="*.go" > docs/temp/semantic-redundancy/03-methods.txt
   ```
5. 提取所有函数定义（func FunctionName）：
   ```bash
   grep -r "^func [A-Z]" {代码路径} --include="*.go" > docs/temp/semantic-redundancy/04-functions.txt
   ```
6. 生成统计信息：
   ```bash
   echo "统计信息：" > docs/temp/semantic-redundancy/00-summary.txt
   echo "接口数量: $(wc -l < docs/temp/semantic-redundancy/01-interfaces.txt)" >> docs/temp/semantic-redundancy/00-summary.txt
   echo "结构体数量: $(wc -l < docs/temp/semantic-redundancy/02-structs.txt)" >> docs/temp/semantic-redundancy/00-summary.txt
   echo "方法数量: $(wc -l < docs/temp/semantic-redundancy/03-methods.txt)" >> docs/temp/semantic-redundancy/00-summary.txt
   echo "函数数量: $(wc -l < docs/temp/semantic-redundancy/04-functions.txt)" >> docs/temp/semantic-redundancy/00-summary.txt
   ```

**输出文件**：
- `docs/temp/semantic-redundancy/00-summary.txt` - 统计信息
- `docs/temp/semantic-redundancy/01-interfaces.txt` - 接口定义列表
- `docs/temp/semantic-redundancy/02-structs.txt` - 结构体定义列表
- `docs/temp/semantic-redundancy/03-methods.txt` - 方法定义列表
- `docs/temp/semantic-redundancy/04-functions.txt` - 函数定义列表

---

### 步骤2：接口对比分析

**目标**：识别功能重复的接口和函数

**操作**：
1. 提取接口名称列表：
   ```bash
   grep -oE "type [A-Za-z_][A-Za-z0-9_]* interface" docs/temp/semantic-redundancy/01-interfaces.txt | sed 's/type //' | sed 's/ interface//' | sort > docs/temp/semantic-redundancy/05-interface-names.txt
   ```
2. 查找重复的接口名称：
   ```bash
   sort docs/temp/semantic-redundancy/05-interface-names.txt | uniq -d > docs/temp/semantic-redundancy/06-duplicate-interface-names.txt
   ```
3. 提取方法名称列表：
   ```bash
   grep -oE "func \([^)]+\) [A-Za-z_][A-Za-z0-9_]*" docs/temp/semantic-redundancy/03-methods.txt | sed 's/func ([^)]*) //' | sort > docs/temp/semantic-redundancy/07-method-names.txt
   ```
4. 查找重复的方法名称：
   ```bash
   sort docs/temp/semantic-redundancy/07-method-names.txt | uniq -d > docs/temp/semantic-redundancy/08-duplicate-method-names.txt
   ```
5. 提取函数名称列表：
   ```bash
   grep -oE "func [A-Za-z_][A-Za-z0-9_]*" docs/temp/semantic-redundancy/04-functions.txt | sed 's/func //' | sort > docs/temp/semantic-redundancy/09-function-names.txt
   ```
6. 查找重复的函数名称：
   ```bash
   sort docs/temp/semantic-redundancy/09-function-names.txt | uniq -d > docs/temp/semantic-redundancy/10-duplicate-function-names.txt
   ```
7. 分析相似名称（使用语义搜索或手动分析）

**输出文件**：
- `docs/temp/semantic-redundancy/05-interface-names.txt` - 接口名称列表
- `docs/temp/semantic-redundancy/06-duplicate-interface-names.txt` - 重复接口名称
- `docs/temp/semantic-redundancy/07-method-names.txt` - 方法名称列表
- `docs/temp/semantic-redundancy/08-duplicate-method-names.txt` - 重复方法名称
- `docs/temp/semantic-redundancy/09-function-names.txt` - 函数名称列表
- `docs/temp/semantic-redundancy/10-duplicate-function-names.txt` - 重复函数名称
- `docs/temp/semantic-redundancy/11-similar-names-analysis.txt` - 相似名称分析（手动生成）

---

### 步骤3：语义验证

**目标**：确认功能是否真正重复

**操作**：
1. 对于每个重复/相似的接口/函数，阅读代码实现
2. 使用 `codebase_search` 查找调用方和使用场景
3. 对比实现逻辑，记录到验证清单
4. 生成语义冗余确认清单：
   ```bash
   # 手动创建文件，记录验证结果
   # 格式：接口/函数名 | 文件路径 | 功能描述 | 使用场景 | 是否冗余 | 合并建议
   ```

**输出文件**：
- `docs/temp/semantic-redundancy/12-semantic-validation.txt` - 语义验证清单（手动生成）

---

### 步骤4：限界上下文分析（可选，但推荐）

**目标**：分析语义冗余是否与限界上下文边界不清有关

**操作**：
1. 识别限界上下文：通过目录结构识别限界上下文
   ```bash
   tree -L 3 -d {代码路径} > docs/temp/semantic-redundancy/13-bounded-contexts.txt
   ```
2. 提取服务/接口的包路径：
   ```bash
   grep -h "internal/domain" docs/temp/semantic-redundancy/01-interfaces.txt | sed 's/:.*//' | sort | uniq > docs/temp/semantic-redundancy/14-interface-packages.txt
   ```
3. 分析功能归属：分析功能重复的函数是否属于不同上下文
4. 分析函数调用关系：使用 `codebase_search` 查找跨上下文调用
5. 生成限界上下文分析报告：
   ```bash
   # 手动创建文件，记录分析结果
   # 格式：上下文名称 | 服务/接口列表 | 职责描述 | 依赖关系 | 边界问题
   ```

**输出文件**：
- `docs/temp/semantic-redundancy/13-bounded-contexts.txt` - 限界上下文目录结构
- `docs/temp/semantic-redundancy/14-interface-packages.txt` - 接口包路径列表
- `docs/temp/semantic-redundancy/15-context-analysis.txt` - 限界上下文分析报告（手动生成）

---

### 步骤5：生成 TODO 文档

**目标**：按文件拆分优化任务，生成任务清单

**操作**：
1. **任务拆分**：
   - 按"文件"维度拆分任务，每个任务指向具体文件或文件组
   - 每个任务保持原子性，可独立完成与验证
   - 使用动词+目标的短句描述（≤14 字）
2. **创建 TODO 文档**：
   - 文件列表与任务分解（按文件维度列出所有任务）
   - 任务清单（总表，汇总所有任务）
   - 进度统计（完成任务数、已完成文件数）
   - 更新日志（每完成5个任务更新一次）

**输出**：
- TODO 文档：`docs/T-<ID>-代码冗余优化-任务清单.md`
- 参考：`@.cursor/rules/ddd-9-2-todo_rules.mdc`

---

### 步骤6：生成优化方案

**目标**：制定统一接口或合并服务的方案

**操作**：
1. 基于语义验证和限界上下文分析结果，制定优化方案
2. 统一接口：
   - 选择一个作为标准接口（通常是 Domain 层的接口）
   - 删除冗余接口
   - 更新所有调用方
3. 合并服务：
   - 识别功能重复的服务
   - 合并到一个服务
   - 更新所有调用方
4. 生成优化方案文档：
   ```bash
   # 手动创建文件，记录优化方案
   # 格式：冗余项 | 标准接口/服务 | 需要更新的文件 | 优化步骤
   ```

**输出文件**：
- `docs/temp/semantic-redundancy/16-optimization-plan.txt` - 优化方案（手动生成）

---

### 步骤7：生成分析文档

**目标**：创建分析报告和优化建议文档

**操作**：
1. 汇总所有中间文件的分析结果
2. 创建语义冗余分析报告（基于步骤1-4的中间文件）
3. 创建优化建议文档（基于步骤5-6的中间文件）

**输出文件**：
- `docs/代码冗余检测报告-{日期}.md` - 分析报告（汇总所有中间文件）
- `docs/代码冗余优化建议-{日期}.md` - 优化建议文档（基于优化方案）

---

## 优化方法

### 方法1：删除未使用代码

**步骤**：
1. 确认代码未被使用（检查调用关系）
2. 删除未使用的函数/变量/字段
3. 验证编译和测试通过

**示例**：
```go
// ❌ 删除前：未使用的函数
func (b *Builder) resetVerificationTaskDepth() {
    // ... 未使用的代码
}

// ✅ 删除后：直接删除
```

---

### 方法2：提取重复类型

**步骤**：
1. 识别重复的类型定义
2. 创建共享包（如 `errors/`、`types/`）
3. 移动类型定义到共享包
4. 更新所有导入

**示例**：
```go
// ❌ 删除前：重复定义
// file1.go
type DomainError struct {
    Code    string
    Message string
}

// file2.go
type DomainError struct {
    Code    string
    Message string
}

// ✅ 删除后：提取到共享包
// errors/domain_error.go
package errors

type DomainError struct {
    Code    string
    Message string
}

// file1.go 和 file2.go
import "ghawkeye/internal/infrastructure/agent/graph/errors"
```

---

### 方法3：提取重复日志模式

**步骤**：
1. 识别重复的日志构建代码
2. 创建日志构建器函数
3. 替换所有重复代码

**示例**：
```go
// ❌ 删除前：重复的日志模式（出现 8 次）
log.Info().
    Str("main_logic", "TaskExecution").
    Str("module", "TaskExecutor").
    Str("function", "ExecuteTask").
    Str("task_id", task.ID).
    Msg("[TaskExecution][TaskExecutor][ExecuteTask] ...")

// ✅ 删除后：提取日志构建器
func (b *RuntimeGraphBuilder) buildTaskExecutionLogEntry(taskID string) *zerolog.Event {
    return log.Info().
        Str("main_logic", "TaskExecution").
        Str("module", "TaskExecutor").
        Str("function", "ExecuteTask").
        Str("task_id", taskID)
}

// 使用示例
b.buildTaskExecutionLogEntry(task.ID).
    Str("from", string(oldState)).
    Str("to", string(newState)).
    Msg("[TaskExecution][TaskExecutor][ExecuteTask] 更新任务状态")
```

---

### 方法4：提取重复验证逻辑

**步骤**：
1. 识别重复的验证代码
2. 创建验证函数
3. 替换所有重复代码

**示例**：
```go
// ❌ 删除前：重复的验证逻辑（出现 3 次）
if node == nil {
    return nil, fmt.Errorf("节点不能为空")
}
if node.GetID() == "" {
    return fmt.Errorf("节点ID不能为空")
}

// ✅ 删除后：提取验证函数
func validateNode(node Node) error {
    if node == nil {
        return fmt.Errorf("节点不能为空")
    }
    if node.GetID() == "" {
        return fmt.Errorf("节点ID不能为空")
    }
    return nil
}

// 使用示例
if err := validateNode(node); err != nil {
    return nil, err
}
```

---

### 方法5：拆分高复杂度函数

**步骤**：
1. 识别高复杂度函数（> 30）
2. 分析函数职责
3. 按职责拆分为多个小函数
4. 确保每个函数复杂度 < 15

**示例**：
```go
// ❌ 删除前：高复杂度函数（复杂度 121）
func (m *SecurityAgentModel) Update(newState State) error {
    // 100+ 行代码，包含大量条件分支
    // ...
}

// ✅ 删除后：拆分为多个小函数
func (m *SecurityAgentModel) Update(newState State) error {
    if err := m.updateState(newState); err != nil {
        return err
    }
    if err := m.updateUI(); err != nil {
        return err
    }
    if err := m.syncData(); err != nil {
        return err
    }
    return nil
}

func (m *SecurityAgentModel) updateState(newState State) error {
    // 状态更新逻辑（复杂度 < 15）
}

func (m *SecurityAgentModel) updateUI() error {
    // UI 更新逻辑（复杂度 < 15）
}

func (m *SecurityAgentModel) syncData() error {
    // 数据同步逻辑（复杂度 < 15）
}
```

---

### 方法6：统一接口

**步骤**：
1. 识别功能重复的接口
2. 选择一个作为标准接口（通常是 Domain 层的接口）
3. 删除冗余接口
4. 更新所有调用方

---

### 方法7：合并服务

**步骤**：
1. 识别功能重复的服务
2. 合并到一个服务
3. 更新所有调用方

---

## 优先级排序

### P1-1（最高优先级）：删除未使用代码

**原因**：直接减少代码量，无副作用

**预计效果**：
- 代码量减少：~500-800 行
- 编译时间减少
- 代码可读性提升

**实施步骤**：
1. 运行 `staticcheck -checks=U1000`
2. 确认未使用代码
3. 删除未使用的函数/变量/字段
4. 验证编译和测试

---

### P1-2（高优先级）：提取重复类型

**原因**：减少重复定义，提升一致性

**预计效果**：
- 代码量减少：~20 行
- 类型一致性提升
- 维护成本降低

**实施步骤**：
1. 搜索重复类型定义
2. 创建共享包
3. 移动类型定义
4. 更新导入

---

### P1-3（中优先级）：提取重复日志模式

**原因**：减少重复代码，统一日志格式

**预计效果**：
- 代码量减少：~100-150 行
- 日志格式统一
- 修改更容易

**实施步骤**：
1. 识别重复日志模式
2. 创建日志构建器
3. 替换重复代码
4. 验证日志输出

---

### P1-4（中优先级）：提取重复验证逻辑

**原因**：减少重复代码，统一验证规则

**预计效果**：
- 代码量减少：~50-100 行
- 验证逻辑统一
- 修改更容易

**实施步骤**：
1. 识别重复验证逻辑
2. 创建验证函数
3. 替换重复代码
4. 验证功能不变

---

### P1-5（中优先级）：拆分高复杂度函数

**原因**：降低复杂度，提升可维护性

**预计效果**：
- 复杂度降低：从 121 降低到 < 15
- 可维护性提升
- 可测试性提升

**实施步骤**：
1. 运行 `gocyclo` 识别高复杂度函数
2. 分析函数职责
3. 按职责拆分函数
4. 验证功能不变

---

### P1-6（中优先级）：统一接口/合并服务

**原因**：消除语义冗余，提升架构清晰度

**预计效果**：
- 接口数量减少
- 架构更清晰
- 维护成本降低

**实施步骤**：
1. 识别语义冗余的接口/服务
2. 选择标准接口/服务
3. 统一接口或合并服务
4. 更新所有调用方

---

## 检测流程

### 阶段1：工具检测（语法冗余）

1. **运行 staticcheck**：
   ```bash
   ~/go/bin/staticcheck -checks=U1000 ./internal/... > unused_code.txt
   ```

2. **运行 gocyclo**：
   ```bash
   find internal -name "*.go" -type f | xargs ~/go/bin/gocyclo -over 15 > complexity.txt
   ```

3. **运行 dupl**（可选）：
   ```bash
   dupl -t 50 ./internal/... > duplicates.txt
   ```

### 阶段2：手动分析（语法冗余）

1. **搜索重复类型定义**：
   ```bash
   grep -r "type.*struct" internal/ --include="*.go" | sort | uniq -d
   ```

2. **搜索重复日志模式**：
   ```bash
   grep -r "Str(\"main_logic\"" internal/ --include="*.go" | head -20
   ```

3. **搜索重复验证逻辑**：
   ```bash
   grep -r "if.*== nil.*\{|if.*== \"\"" internal/ --include="*.go" | head -30
   ```

### 阶段3：语义冗余检测

1. **提取接口和函数签名**（见步骤1）
2. **接口对比分析**（见步骤2）
3. **语义验证**（见步骤3）
4. **限界上下文分析**（见步骤4）

### 阶段4：分类整理

1. **按优先级分类**：
   - P1-1：未使用代码（立即删除）
   - P1-2：重复类型定义（提取到共享包）
   - P1-3：重复日志模式（提取日志构建器）
   - P1-4：重复验证逻辑（提取验证函数）
   - P1-5：高复杂度函数（拆分函数）
   - P1-6：语义冗余接口/服务（统一接口/合并服务）

2. **记录到文档**：
   - 创建 `docs/代码冗余检测报告-{日期}.md`
   - 记录所有发现和优化建议

---

## 输出文件命名规范

### 中间文件（语义冗余检测）

- 所有中间文件保存在：`docs/temp/semantic-redundancy/`
- 文件命名：`{步骤编号}-{描述}.txt`
- 例如：`01-interfaces.txt`、`12-semantic-validation.txt`

### 最终文档

- 分析报告：`docs/代码冗余检测报告-{日期}.md`
- 优化建议：`docs/代码冗余优化建议-{日期}.md`
- TODO 文档：`docs/T-<ID>-代码冗余优化-任务清单.md`
- `<ID>`：递增编号或与当前任务编号一致
- `<日期>`：YYYY-MM-DD 格式

### 中间文件清理

- 分析完成后，可以保留中间文件用于后续分析
- 或移动到归档目录：`docs/temp/semantic-redundancy/archive/`

---

## 优化建议

### 语法冗余优化

1. **删除未使用代码**：直接删除，无副作用
2. **提取重复代码**：遵循三次法则
3. **拆分高复杂度函数**：复杂度控制在 15 以内

### 语义冗余优化

1. **合并上下文**：如果两个上下文功能重叠，考虑合并
   - **判断标准**：功能是否服务于同一个业务能力？

2. **重新划分边界**：如果功能跨越边界，重新划分上下文
   - **判断标准**：服务的核心职责是否跨越了多个业务领域？

3. **引入防腐层**：如果必须跨上下文，使用防腐层隔离
   - **判断标准**：是否应该通过上下文映射（Customer-Supplier、Shared Kernel等）来解决？

4. **统一接口**：如果功能相同，统一到一个上下文的接口
   - **判断标准**：功能应该属于哪个上下文的职责？

5. **消除循环依赖**：如果存在循环依赖，重新划分上下文边界
   - **判断标准**：上下文之间的依赖关系是否形成循环？

---

## 检查清单

### 语法冗余检查

#### 未使用代码检查
- [ ] 已运行 `staticcheck -checks=U1000`
- [ ] 已确认所有未使用代码
- [ ] 已删除未使用的函数/变量/字段
- [ ] 已验证编译通过
- [ ] 已验证测试通过

#### 重复类型检查
- [ ] 已搜索重复类型定义
- [ ] 已创建共享包
- [ ] 已移动类型定义
- [ ] 已更新所有导入
- [ ] 已验证编译通过

#### 重复日志模式检查
- [ ] 已识别重复日志模式
- [ ] 已创建日志构建器
- [ ] 已替换所有重复代码
- [ ] 已验证日志输出一致

#### 重复验证逻辑检查
- [ ] 已识别重复验证逻辑
- [ ] 已创建验证函数
- [ ] 已替换所有重复代码
- [ ] 已验证功能不变

#### 圈复杂度检查
- [ ] 已运行 `gocyclo -over 15`
- [ ] 已识别所有高复杂度函数
- [ ] 已拆分复杂度 > 30 的函数
- [ ] 已验证所有函数复杂度 < 15
- [ ] 已验证功能不变

### 语义冗余检查

#### 步骤1：提取接口和函数签名
- [ ] 已创建中间文件目录：`docs/temp/semantic-redundancy/`
- [ ] 已提取所有接口定义（`01-interfaces.txt`）
- [ ] 已提取所有结构体定义（`02-structs.txt`）
- [ ] 已提取所有方法定义（`03-methods.txt`）
- [ ] 已提取所有函数定义（`04-functions.txt`）
- [ ] 已生成统计信息（`00-summary.txt`）

#### 步骤2：接口对比分析
- [ ] 已提取接口名称列表（`05-interface-names.txt`）
- [ ] 已查找重复接口名称（`06-duplicate-interface-names.txt`）
- [ ] 已提取方法名称列表（`07-method-names.txt`）
- [ ] 已查找重复方法名称（`08-duplicate-method-names.txt`）
- [ ] 已提取函数名称列表（`09-function-names.txt`）
- [ ] 已查找重复函数名称（`10-duplicate-function-names.txt`）
- [ ] 已分析相似名称（`11-similar-names-analysis.txt`）

#### 步骤3：语义验证
- [ ] 已阅读代码实现并对比实现逻辑
- [ ] 已分析使用场景（使用 `codebase_search`）
- [ ] 已验证功能一致性
- [ ] 已评估合并可行性
- [ ] 已生成语义验证清单（`12-semantic-validation.txt`）

#### 步骤4：限界上下文分析
- [ ] 已识别所有限界上下文（`13-bounded-contexts.txt`）
- [ ] 已提取所有服务/接口的包路径（`14-interface-packages.txt`）
- [ ] 已分析函数调用关系（跨上下文调用）
- [ ] 已分析功能重复的服务所属上下文
- [ ] 已检查功能是否应该属于同一上下文（业务能力一致性）
- [ ] 已检查功能是否跨越了上下文边界（职责单一性）
- [ ] 已检查是否存在上下文映射问题（防腐层、映射关系）
- [ ] 已检查函数调用链是否合理（遵循上下文映射）
- [ ] 已分析上下文职责是否单一（服务/接口数量统计）
- [ ] 已分析上下文依赖关系是否合理（导入关系分析）
- [ ] 已检测循环依赖
- [ ] 已生成限界上下文分析报告（`15-context-analysis.txt`）

#### 步骤5：生成 TODO 文档
- [ ] 已按文件拆分任务
- [ ] 已创建 TODO 文档（文件列表与任务分解）
- [ ] 已创建任务清单（总表）
- [ ] 已添加进度统计
- [ ] 已添加更新日志

#### 步骤6：生成优化方案
- [ ] 已基于语义验证和限界上下文分析制定优化方案
- [ ] 已选择标准接口
- [ ] 已制定统一接口方案
- [ ] 已制定合并服务方案
- [ ] 已生成优化方案文档（`16-optimization-plan.txt`）

#### 步骤7：生成分析文档
- [ ] 已汇总所有中间文件的分析结果
- [ ] 已创建代码冗余分析报告（`docs/代码冗余检测报告-{日期}.md`）
- [ ] 已创建优化建议文档（`docs/代码冗余优化建议-{日期}.md`）

---

## 工具安装

### 必需工具

```bash
# staticcheck - 未使用代码检测
go install honnef.co/go/tools/cmd/staticcheck@latest

# gocyclo - 圈复杂度检测
go install github.com/fzipp/gocyclo/cmd/gocyclo@latest
```

### 可选工具

```bash
# dupl - 重复代码检测
go install github.com/mibk/dupl@latest

# golangci-lint - 综合代码质量检查
go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
```

### 标准工具（Go 内置）

#### `go mod graph`

- **用途**：依赖关系图
- **功能**：显示模块依赖关系
- **使用**：`go mod graph`
- **状态**：✅ 推荐使用（标准工具）

**使用示例**：
```bash
# 显示模块依赖关系图
go mod graph

# 分析特定包的依赖
go mod graph | grep <package-name>
```

---

## 相关规则

- `@.cursor/rules/ddd-7-callflow.mdc` - 调用流分析规则
- `@.cursor/rules/ddd-9-1-taskgen.mdc` - 任务生成规则
- `@.cursor/rules/ddd-9-2-todo_rules.mdc` - TODO 文档生成与更新规则

---

**最后更新**: 2026-02-11
