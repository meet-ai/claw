# 直接打开并切换到 Neovide

**不经过 iTerm**，直接启动 Neovide 并把它切到前台。

请用 shell 执行：

1. **确定路径**：若用户给了路径则用其绝对路径；若为 `.` 或未给路径则用**当前项目根目录**的绝对路径；若在讨论某文件则用该文件所在目录的绝对路径。确认路径在项目内。
2. **用 `open` 打开 Neovide 并传入路径**：
   ```bash
   open -a Neovide "PROJECT_PATH"
   ```
   将 `PROJECT_PATH` 替换为上一步得到的绝对路径（路径含空格也没问题，已用引号包住）。
3. **用 AppleScript 把 Neovide 切到前台**：
   ```bash
   osascript -e 'tell application "Neovide" to activate'
   ```
4. 执行后告知用户「已打开并切换到 Neovide」。

若希望一条命令完成，可合并为（把 `PROJECT_PATH` 换成实际路径）：
```bash
open -a Neovide "PROJECT_PATH" && osascript -e 'tell application "Neovide" to activate'
```
