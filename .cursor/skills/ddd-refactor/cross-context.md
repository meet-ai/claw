---
alwaysApply: false
---
# 跨限界上下文与复杂度权衡

## 核心判断

**是否跨限界上下文由业务边界决定，不是技术必然。** 同上下文内调用 = 本地、简单；跨上下文 = 防腐层、通信、事务等，复杂度上升。能不跨就不跨，需要独立演进或团队边界时再拆。

## 决策顺序

1. **划业务边界**：这些组件是否属于同一业务能力、同一团队、同一演进节奏？
2. **算复杂度成本**：跨上下文会带来通信、模型翻译、事务、部署运维成本。
3. **做权衡**：业务独立性 vs 复杂度，选「先同上下文」或「拆出独立上下文」。

## 跨上下文带来的复杂度

| 维度 | 内容 |
|------|------|
| 通信 | 本地调用 → 远程/消息，带来延迟、序列化、超时、重试 |
| 模型 | 各上下文自有模型，需防腐层做 DTO/翻译，避免外部概念侵入 |
| 事务 | 无法本地 ACID，多采用 Saga 或最终一致性 |
| 运维 | 独立部署、独立库，分布式运维负担 |

交互频繁、强耦合的组件放在同一上下文中可显著降复杂度。

## 组件归属参考（示例）

| 组件 | 职责 | 可归属上下文 |
|------|------|--------------|
| IntentClassifier | 意图识别 | 意图/对话 |
| RoutingDecisionService | 路由决策 | 意图/对话/决策 |
| MultiTurnToolLoop | 多轮对话 | 对话 |
| PlanGenerator | 计划生成 | 规划 |
| GraphRunner | 图执行 | 执行 |
| RuleInjectionPort | 规则注入 | 规则（或基础设施端口） |

可按「同一业务流程、同一团队」先归入一个上下文（如 conversation），再按需拆出。

## 何时同上下文 / 何时拆分

| 因素 | 倾向同上下文 | 倾向拆分 |
|------|--------------|----------|
| 业务 | 共同完成一条流程，耦合高 | 组件需被其他业务独立复用 |
| 团队 | 小团队负责全流程 | 多团队按能力分工 |
| 演进 | 变化节奏一致 | 某组件需独立演进或单独扩缩容 |
| 性能 | 要低延迟、高频交互 | 可接受异步与最终一致性 |

**建议**：MVP 或初创阶段先同上下文（如 conversation），应用层编排领域服务，全部本地调用；待某组件确需独立复用或独立团队负责时，再拆出为独立上下文，并通过防腐层/远程客户端接入。

## 同上下文时的代码组织

- 同一限界上下文内：共享领域模型与持久化（若需要）。
- RuleInjectionPort 若对接外部规则引擎，在基础设施层做防腐层即可，防腐层面向外部系统，不是内部上下文边界。
- 应用层编排 IntentClassifier、RoutingDecisionService、MultiTurnToolLoop、PlanGenerator、GraphRunner 等领域服务。

### 推荐目录结构（同一限界上下文、按子域分包）

在「先不跨上下文」的前提下，按子域分目录，便于内聚且后续易拆：

```
core/src/
├── api/                          # 入口：HTTP/路由，依赖 application
├── conversation/                 # 对话子域（编排中心）
│   ├── application/              # 用例、编排、actor、needs(DTO/端口)
│   └── domain/                   # 对话领域模型、Manager、Processor、Storage 端口
├── context/                      # 意图与路由子域
│   ├── domain/                   # IntentClassifier、RoutingDecision、ContextMatcher、端口
│   └── infrastructure/          # LLMIntentClassifier、SkillKnowledgeMatcher 等实现
├── graph/                        # 图执行子域
│   ├── application/              # GraphRunnerExecutor、BuildGraphFromPlan 用例
│   ├── domain/                   # ExecutionGraph、Node、NodeExecutor、GraphRunner 端口
│   └── infrastructure/          # LLMNodeExecutor 等
├── planning/                     # 规划子域
│   ├── domain/                   # PlanGenerator 端口、NodeGenerator、PlanNext
│   └── infrastructure/          # LLMPlanGenerator
├── knowledge/                    # 知识子域（若存在）
│   ├── domain/                   # Knowledge、KnowledgeProvider/TaskSynchronizer 端口
│   └── infrastructure/          # 仓储与同步实现
└── shared/                       # 上下文内共享，非独立上下文
    ├── domain/                   # LLM/Config 等端口、通用类型
    └── infrastructure/           # MultiTurnToolLoop、Tools、LLM 客户端、配置加载
```

要点：

- **conversation** 作为编排中心：application 层注入 context/graph/planning 的领域服务或用例，本地调用。
- **子域**（context、graph、planning、knowledge）各管自己的 domain + infrastructure，不互相直接依赖；通过 conversation/application 或共享类型协作。
- **shared** 仅放真正共享的端口与实现（LLM、配置、工具循环），避免变成大杂烩。
- 若某子域日后拆成独立上下文，将其目录整体迁出，在 conversation 侧改为防腐层 + 远程客户端即可。

## 未来拆分的重构要点

1. 为待拆分组件定义清晰接口，原实现改为满足该接口的本地实现。
2. 拆出独立服务后，在原上下文中用远程客户端（REST/gRPC 等）实现同一接口。
3. 一次拆一个，保持系统可运行；未拆部分保持原样。

## 结论

- 跨限界上下文会提高复杂度，**无明确业务/组织需求时优先不跨**。
- 所列组件若同属一条对话/任务流程且团队与演进一致，**先放在同一限界上下文内作为领域服务**，应用层直接注入、本地调用。
- 需要独立复用或独立团队时再拆，并引入防腐层与远程调用。
