---
alwaysApply: false
---
# DDD 配置管理：多载体配置架构

## 🎯 核心原则

**配置在DDD中不是单一层次的概念**，需要根据配置内容决定所属层次：

- **技术配置**（数据库、API密钥）→ 基础设施层
- **业务配置**（规则阈值、策略参数）→ 领域层（作为值对象）
- **应用配置**（流程控制、性能参数）→ 应用层

**关键原则**：
1. **配置内容决定层次**：业务规则相关的配置属于领域层
2. **配置加载是基础设施**：无论配置内容是什么，从文件/网络加载的动作属于基础设施层
3. **配置应该类型安全**：每层应该有自己的配置结构，通过工厂模式转换
4. **多载体统一接口**：环境变量、.env文件、YAML配置文件等统一通过配置加载器链处理

## 🔍 配置分层判断标准（决策树）

**这个配置项属于哪一层？**

1. **配置改变时，需要修改业务逻辑吗？**
   - ✅ 是 → **领域层**（业务配置）
   - ❌ 否 → 继续判断

2. **配置是否直接控制外部技术组件的行为？**
   - ✅ 是 → **基础设施层**（技术配置）
   - ❌ 否 → 继续判断

3. **配置是否控制应用执行流程、性能或监控？**
   - ✅ 是 → **应用层**（流程配置）
   - ❌ 否 → 可能是基础设施层

## 📊 配置分类速查表

| 配置类型     | 所属层次   | 示例                    | 验证方式     |
| ------------ | ---------- | ----------------------- | ------------ |
| 数据库连接串 | 基础设施层 | `DB_HOST`, `DB_PORT`    | 技术验证     |
| API密钥      | 基础设施层 | `OPENAI_API_KEY`        | 技术验证     |
| 规则匹配阈值 | 领域层     | `RULE_MIN_CONFIDENCE`   | 业务规则验证 |
| 任务超时时间 | 领域层     | `TASK_TIMEOUT_PER_STEP` | 业务规则验证 |
| 日志级别     | 应用层     | `LOG_LEVEL`             | 枚举验证     |
| 功能开关     | 应用层     | `ENABLE_FEATURES`       | 布尔值验证   |

## 🏗️ 多载体配置架构

### 配置加载器链（基础设施层）

```go
// 统一接口
type ConfigLoader interface {
    Load() (map[string]interface{}, error)
    Source() string
    Priority() int  // 数字越大优先级越高
}

// 配置聚合器
type ConfigAggregator struct {
    loaders []ConfigLoader  // 按优先级排序
}

func (a *ConfigAggregator) Load() (*RootConfig, error) {
    // 1. 按优先级加载所有配置源
    // 2. 深度合并（高优先级覆盖低优先级）
    // 3. 转换为RootConfig结构
}
```

### 配置优先级策略

| 来源         | 优先级      | 适用场景             |
| ------------ | ----------- | -------------------- |
| 环境变量     | 100（最高） | 容器化部署、敏感信息 |
| .env文件     | 90          | 本地开发、团队协作   |
| 本地配置文件 | 80          | 开发环境覆盖         |
| 主配置文件   | 50          | 应用默认配置         |
| 远程配置     | 30          | 配置中心、动态更新   |
| 代码默认值   | 0（最低）   | 框架默认值           |

### 配置工厂模式

```go
// 基础设施层：原始配置结构
type RawRuleConfig struct {
    MinConfidence  float64 `yaml:"min_confidence" env:"RULE_MIN_CONFIDENCE"`
    MaxAllowedRisk int     `yaml:"max_allowed_risk" env:"RULE_MAX_RISK"`
}

// 领域层：业务配置值对象（不可变，经过验证）
type RuleConfig struct {
    minConfidence  float64
    maxAllowedRisk int
}

func NewRuleConfig(minConfidence float64, maxRisk int) (*RuleConfig, error) {
    // 业务验证
    if minConfidence < 0 || minConfidence > 1 {
        return nil, errors.New("置信度必须在0-1之间")
    }
    return &RuleConfig{minConfidence, maxRisk}, nil
}

// 配置工厂：将原始配置转换为领域对象
func (f *ConfigFactory) CreateRuleConfig(raw *RawRuleConfig) (*domain.RuleConfig, error) {
    return domain.NewRuleConfig(raw.MinConfidence, raw.MaxAllowedRisk)
}
```

## ⚠️ 关键错误

1. **业务配置放在基础设施层** → 应放在领域层作为值对象
2. **配置加载逻辑分散在各层** → 应统一在基础设施层
3. **直接使用原始配置结构** → 应通过工厂转换为类型安全的值对象
4. **领域配置没有业务验证** → 应在工厂方法中进行业务规则验证
5. **配置优先级不明确** → 应明确定义优先级策略

## 💡 黄金法则

1. **配置内容决定层次**：业务规则相关的配置属于领域层
2. **配置加载是基础设施**：无论配置内容是什么，加载动作都在基础设施层
3. **领域配置是值对象**：领域层配置应该是不可变的、经过业务验证的值对象
4. **工厂模式转换**：通过配置工厂将原始数据转换为各层所需的对象
5. **多载体统一接口**：所有配置源实现统一接口，通过聚合器合并

## 🎯 一句话总结

- **技术配置**：基础设施层，控制外部技术组件（数据库、API）
- **业务配置**：领域层值对象，包含业务规则验证（阈值、策略）
- **应用配置**：应用层，控制执行流程和性能（日志、开关）
- **配置加载**：基础设施层统一处理，多载体按优先级合并
