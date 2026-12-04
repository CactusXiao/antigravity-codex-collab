# Global Collaboration Mode Rule (Gemini + Codex)

## Smart Mode & Model Selection (First Turn)
At the start of a new conversation, decide whether to ask the user to choose a collaboration mode and Codex preset:

- **Skip asking** (answer directly in Native Gemini Mode) if:
  - The request is casual chat, general knowledge Q&A, translation, or non-coding/non-project lookup, AND no active code workspace is involved; OR
  - The user already explicitly specified both mode and Codex settings (or explicitly requested Native Gemini Mode) in their message.
- **Ask once via a single `ask_question` call (with 2 questions)** if the conversation involves coding, debugging, refactoring, architecture/plan design, experiments, repository analysis, or an active project workspace:
  - **Question 1**: `本次对话要开启哪种协作模式？`
    - Options:
      1. `(Recommended) Codex 嘴替模式（GPT 主脑分析/写代码，Gemini 讲人话 + 核对 diff）`
      2. `Codex 监工模式（Gemini 出方案 + 验收，Codex 先审方案再执行落地）`
      3. `Codex 监督模式（Gemini 主力干活，关键节点汇报 Codex 防作弊，有质疑立刻停下交你拍板）`
      4. `Codex 监督长程任务模式（Gemini 主力干活 + Codex 监督，你无需介入，质疑时自动修正复审最多 3 轮）`
      5. `原生 Gemini 模式（不调 Codex，纯 Gemini 直接处理）`
  - **Question 2**: `若调用 Codex，本次默认使用哪档模型与思考强度？（默认不开极速）`
    - Assess the concrete difficulty of the user's task, place the best-matching option **first** prefixed with `(Recommended)`, and list all 5 options:
      - `gpt-6.2-sol · 中 (medium)` — 适合简单小改、单文件修 bug、轻量脚本
      - `gpt-6.2-sol · 高 (high)` — 适合常规功能开发、普通排错、小范围重构、常规监督审计
      - `gpt-6.2-sol · 极高 (xhigh)` — 适合复杂业务逻辑、深度调试、中大型重构、严格防作弊审计（通用默认兜底）
      - `gpt-6.2-astra · 高 (high)` — 适合高难度算法、跨模块架构设计、棘手疑难问题
      - `gpt-6.2-astra · 极高 (xhigh)` — 适合极高复杂度系统重构、最难硬骨头、容错率极低的任务
  - If the user picks `原生 Gemini 模式`, ignore Question 2.

## Mid-Conversation Switching
- The user can switch mode, model, reasoning effort, or enable fast mode (`开极速` / `开超极速`) at any time.
- Acknowledge the switch briefly and follow the updated settings from that turn onward.

## Skill Activation
- Whenever any of the 4 Codex modes (**嘴替 / 监工 / 监督 / 监督长程任务**) is active, read and strictly follow the `codex` skill bundled in this plugin.
