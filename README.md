# Antigravity Codex Collab (`codex-collab`)

一个为 **Google Antigravity（Gemini）+ OpenAI Codex CLI** 打造的双模型协作插件，彻底告别来回切窗口复制粘贴。

基于高星项目 [skills-directory/skill-codex](https://github.com/skills-directory/skill-codex) 适配并深度优化。

## 核心亮点

### 1. 智能防打扰的 3 种协作模式
- **闲聊 / 翻译 / 查资料**：不弹窗，原生 Gemini 直接秒答。
- **代码 / 调试 / 重构 / 方案设计 / 打开工作区**：新对话第一轮自动弹出 3 选 1 卡片，1 秒点选（对话中途随时一句话切换）：
  1. **Codex 嘴替模式（推荐）**：GPT（Codex）全权负责分析、设计与写代码；Gemini 负责把你的大白话翻译给 GPT、把 GPT 的晦涩输出嚼碎了用人话讲给你听，并独立核对 `git diff`。
  2. **Codex 监工模式**：Gemini 分析出方案（复杂任务先等你点头，小改动直接派单）→ Codex 执行落地 → Gemini 自动 `git diff` + 测试验收，有问题自动 `resume` 返工（最多 2 轮）。
  3. **原生 Gemini 模式**：不调 Codex，纯 Gemini 直接处理。

### 2. 开箱即用的默认参数 + 随时口头覆盖
- **默认配置**：`gpt-6.2-sol` + 极高思考强度（`xhigh`）+ 不开极速（`service_tier="default"`），不弹窗烦人。
- **显式覆盖**：直接用自然语言说即可，例如：
  - *“这次用 6.2 astra、max 思考强度”*
  - *“开极速 / 开超极速”*（自动切换 `service_tier="fast"` / `"ultrafast"`）

### 3. 完整上下文闭环 & 避坑细节
- 同任务自动通过 `codex exec resume --last` 续接 GPT 上下文；
- 自动闭合 `stdin` 防后台挂死、`2>/dev/null` 过滤思考 token 避免撑爆 Gemini 上下文、按推理强度自动匹配长任务超时；
- 打包为标准 **Antigravity Plugin**，**不覆盖你原本的 `~/.gemini/config/GEMINI.md`**，可在 Antigravity 设置页随时一键开关或卸载。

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
