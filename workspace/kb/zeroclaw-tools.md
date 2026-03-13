# ZeroClaw 工具

ZeroClaw 支持多种工具：memory_search、file_read、shell、web_fetch 等。kb_search 可作为内置工具或通过 shell 调用脚本接入。

## 配置

在 config.toml 的 allowed_tools 中加入 kb_search 即可被 agent 使用。路径仅允许读 workspace 下配置的 kb 路径。
