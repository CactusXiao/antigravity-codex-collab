# Antigravity Codex Collab (`codex-collab`)

一个为 **Google Antigravity（Gemini）+ OpenAI Codex CLI** 打造的双模型协作插件，彻底告别来回切窗口复制粘贴。

基于高星项目 [skills-directory/skill-codex](https://github.com/skills-directory/skill-codex) 适配并深度优化。

## 核心亮点

### 1. 智能防打扰的 5 种协作模式
- **闲聊 / 翻译 / 查资料**：不弹窗，原生 Gemini 直接秒答。
- **代码 / 调试 / 重构 / 实验 / 方案设计 / 打开工作区**：新对话第一轮自动弹出选择卡片，1 秒点选（对话中途随时一句话切换）：
  1. **Codex 嘴替模式（推荐）**：GPT（Codex）全权负责检索代码、分析、设计与写代码；Gemini 转发时**原样附上你的原始表述、不擅自脑补或改写偏题**（并提醒 Codex 结合真实代码核实口语表述），拿到 GPT 结果后再嚼碎了用人话讲给你听并独立核对 `git diff`。
  2. **Codex 监工模式（双向互审防作弊）**：Gemini 分析出方案（复杂任务先等你点头，小改动直接派单）→ 派单时**强制附上你的原文**，让 Codex 动手前先**审查方案是否存在为了讨好用户/刷表面结果而暗改不该改的东西**（如改评测口径/基线、挑数据/泄漏、针对特定样本写死特判、暗调阈值超参、吞报错兜底等；发现问题直接叫停并如实向你汇报）→ 审查通过再执行落地 → Gemini 自动 `git diff` + 测试验收，有问题自动 `resume` 返工（最多 2 轮）。
  3. **Codex 监督模式（人机协同防作弊）**：Gemini 主力做分析、改代码、跑实验，但在「给出关键分析/结论、代码修改落地、执行重要实验」3 个节点前，必须把精简审计包（你的原文 + 摘要/真实 `git diff`/实验命令）提交给只读 Codex 审查；**死卡“讨好式暗改 / 造假 / 把猜测冒充实测结论”等实质红线**，但明确**放行合理的 debug 猜测排查方向、清理无意义测试以及代码风格等非红线事项**，杜绝过度防御与扯皮。`PASS` 则继续，`BLOCK` 则立刻停下把双方意见翻成人话交你拍板。
  4. **Codex 监督长程任务模式（无人值守闭环）**：与监督模式相同的防作弊闸门，但你无需中途介入——收到 `BLOCK` 时 Gemini 自主修正并通过 `resume` 提交增量 diff 复审（**最多 3 轮**）；3 轮内 `PASS` 自动推进，超过 3 轮安全熔断停下交你裁决，绝不强行放行红线。
  5. **原生 Gemini 模式**：不调 Codex，纯 Gemini 直接处理。

### 2. 按任务难度智能推荐的模型与思考强度
- 新对话同一张卡片里，会根据当前任务难度自动把最合适的一档标为 `(Recommended)` 置顶供 1 秒点选（默认不开极速）：
  - `gpt-6.2-sol · 中 (medium)` — 简单小改、单文件修 bug、轻量脚本
  - `gpt-6.2-sol · 高 (high)` — 常规功能开发、普通排错、小范围重构
  - `gpt-6.2-sol · 极高 (xhigh)` — 复杂业务逻辑、深度调试、中大型重构（通用兜底默认）
  - `gpt-6.2-astra · 高 (high)` — 高难度算法、跨模块架构设计、棘手疑难问题
  - `gpt-6.2-astra · 极高 (xhigh)` — 极高复杂度系统重构、最难硬骨头、容错率极低的任务
- **中途随时覆盖**：直接用自然语言说即可，例如 *“换 6.2 astra max”*、*“开极速”*（`service_tier="fast"`）、*“开超极速”*（`service_tier="ultrafast"`）。

### 3. 智能会话路由 & 透明状态标签
- **自动判断续接还是新开**：
  - 同功能追问、补边界、返工、或从方案切入落地 → 自动 `codex exec resume --last` 共享上下文；
  - 切换到不相关的新模块/新话题、或单会话已过长（>5 轮重任务）→ 自动新开 `codex exec` 清空脏上下文；
  - 新对话首次调用必开新会话，绝不误接上次对话的历史；
  - 口头指定 *“接着改 / 新开会话”* 永远最高优先。
- **一目了然的 1 行状态标签**：每次调用 Codex 后自动在回复顶部标出状态，例如 `[Codex · 续接会话 | gpt-6.2-sol · xhigh]` 或 `[Codex · 新会话 | gpt-6.2-astra · high · 极速]`。
- **实时过程可见 & 底层避坑全内置**：保留 Codex 实时进度流，直接在 Antigravity 的 `Background Task Output` 面板里看到正在跑的命令、改的文件和 token 消耗（不再黑盒 `Empty log`）；同时自动闭合 `stdin` 防后台挂死、按推理强度自动匹配长任务超时；打包为标准 **Antigravity Plugin**，**不覆盖你原本的 `~/.gemini/config/GEMINI.md`**，随时可在设置页一键开关或卸载。

---

## 前置条件

1. 已安装 **Google Antigravity**；
2. 本机已登录 **OpenAI Codex**（满足以下任意一种即可）：
   - 安装过 VS Code / Cursor 的 OpenAI ChatGPT / Codex 扩展并已登录（插件自带的 `codex` 引导脚本会自动发现它）；或
   - 安装过独立 CLI：`npm i -g @openai/codex` 或 `brew install --cask codex`，并执行过 `codex login`。

---

## 一键安装

```bash
git clone https://github.com/CactusXiao/antigravity-codex-collab.git /tmp/antigravity-codex-collab \
  && bash /tmp/antigravity-codex-collab/install.sh \
  && rm -rf /tmp/antigravity-codex-collab
```

安装完成后，**新开一个 Antigravity 对话** 即可生效！

### 卸载
```bash
rm -rf ~/.gemini/config/plugins/codex-collab
```

---

## 致谢
- 灵感与核心 CLI 避坑实践参考自 [skills-directory/skill-codex](https://github.com/skills-directory/skill-codex)（MIT License）。
