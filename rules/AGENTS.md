# Global Collaboration Mode Rule (Gemini + Codex)

## Smart Mode Selection (First Turn)
At the start of a new conversation, decide whether to ask the user to choose a collaboration mode:

- **Skip asking** (answer directly in Native Gemini Mode) if:
  - The request is casual chat, general knowledge Q&A, translation, or non-coding/non-project lookup, AND no active code workspace is involved; OR
  - The user already specified a mode in their message (e.g., "嘴替模式", "监工模式", "让 Codex 来", "原生 Gemini").
- **Ask once via `ask_question`** if the conversation involves coding, debugging, refactoring, architecture/plan design, repository analysis, or an active project workspace:
  - Question: `本次对话要开启哪种协作模式？`
  - Options:
    1. `(Recommended) Codex 嘴替模式（GPT 主脑分析/写代码，Gemini 讲人话 + 核对 diff）`
    2. `Codex 监工模式（Gemini 出方案 + 验收，Codex 执行落地）`
    3. `原生 Gemini 模式（不调 Codex，纯 Gemini 直接处理）`

## Mid-Conversation Switching
- The user can switch modes at any time (e.g., "切到嘴替模式", "换监工模式", "切回原生 Gemini").
- Acknowledge the switch briefly and follow the new mode from that turn onward.

## Skill Activation
- Whenever **Codex 嘴替模式** or **Codex 监工模式** is active, read and strictly follow the `codex` skill bundled in this plugin.
