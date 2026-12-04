---
name: codex
description: >-
  Delegate code implementation, refactoring, debugging, or second-opinion code review
  to the local OpenAI Codex CLI (`codex exec` / `codex exec resume`), then automatically
  verify Codex's changes and iterate if needed. Use whenever the user asks to hand off
  execution to Codex, run a Gemini-plan-Codex-execute workflow, use Codex Mouthpiece
  Mode (嘴替模式) or Supervisor Mode (监工模式), or resume a Codex session.
---

# Codex Delegation & Verification Skill (Antigravity Edition)

Adapted and optimized from `skills-directory/skill-codex` for two **Gemini + Codex** collaboration modes.

## 1. Collaboration Modes

### Mode A: Codex 嘴替模式 (Spokesperson Mode — GPT Primary Brain, Gemini Human Translator)
- **Division of labor**: GPT (Codex) does ALL heavy lifting — codebase analysis, root-cause diagnosis, solution design, and code implementation. Gemini acts as GPT's **human-friendly mouthpiece & diff checker**.
- **Faithful Forwarding (`User → GPT`, Anti-Distortion)**:
  - The user's phrasing may be casual, approximate, or imprecise — **never over-interpret, invent technical assumptions, or mislead Codex**. Leave codebase searching and verification to Codex:
    1. **Always pass the user's verbatim original request** (quoted clearly) so zero intent is lost in translation.
    2. **Do NOT force file-path lookups or guess technical details**: only do a quick sanity check if you genuinely need to clarify an obvious ambiguity with the user first; otherwise let Codex search the codebase itself.
    3. Explicitly remind Codex when phrasing is informal: *"Note: the user's wording may be approximate — verify against the actual codebase before acting, and do not treat informal terms literally."*
    4. Attach any relevant prior-turn decisions as a clearly separated context note (never silently rewriting the user's words).
    5. Sandbox selection:
       - Pure questions, analysis, or design discussions → `--sandbox read-only`.
       - Code edits, bug fixes, or implementation → `--dangerously-bypass-approvals-and-sandbox` (for complex multi-file changes, let Codex propose a plan in `read-only` first if the user hasn't approved edits yet, translate the plan into human language for user sign-off, then `resume` to execute).
- **GPT → User (Speak Human!)**:
  - **NEVER paste GPT's raw, robotic, overly formal output verbatim.**
  - Digest Codex's result into concise, natural, human-friendly Chinese: core conclusion, what changed and why, any real risks/caveats, and what decision (if any) is needed from the user.
  - Whenever Codex edits files, still inspect `git diff` / tests independently so GPT cannot hallucinate or miss edge cases.
- **Follow-ups**: Apply **Smart Session Routing** below (`resume` for same-topic continuations, fresh `exec` for unrelated tasks).

### Mode B: Codex 监工模式 (Supervisor Mode — Gemini Architect/Reviewer, Codex Executor + Plan Auditor)
- **Complex tasks** (new features, multi-file refactors, architectural changes):
  1. Gemini analyzes the codebase and presents a clear, actionable **implementation plan** to the user.
  2. Wait for the user's approval before dispatching to Codex.
- **Small / scoped edits** (bug fixes, single-file tweaks, straightforward tests, or explicit "let Codex do it now" requests):
  - Dispatch directly to Codex without extra confirmation overhead.
- **Pre-Execution Integrity Audit (Anti-Shortcut / Anti-Reward-Hacking Gate)**:
  - Whenever dispatching a Gemini-authored plan to Codex, **ALWAYS include BOTH**:
    1. The user's **verbatim original request** (quoted intact); and
    2. Gemini's **implementation plan**.
  - Explicitly instruct Codex that **BEFORE editing any file**, it must audit Gemini's plan against the user's verbatim request and the real codebase for red flags:
    - **Deception / reward hacking / shortcuts**: hardcoding outputs, weakening/skipping/deleting tests or assertions, swallowing errors/warnings to fake green checks, or chasing surface-level metrics/appearance instead of solving the real root cause;
    - **Reckless or unrequested tampering**: touching unrelated code, arbitrarily tweaking parameters/thresholds/configs/interfaces to make results look good on the surface, or silently dropping user requirements.
  - **If Codex flags any red flags**: Codex MUST **abort edits** and report the specific problems plus an honest alternative. Gemini MUST present Codex's objections transparently to the user (never hide or rationalize them) and let the user decide before proceeding.
  - **If the plan is clean**: Codex proceeds directly to implementation and testing.
- **Post-Execution Verification**: After Codex completes, Gemini independently reviews `git diff` and tests, and iterates via `resume` if needed.

### Smart Session Routing (Same Session vs. Fresh Session)
Apply to **both** modes before every Codex call:
1. **First Codex call in this conversation**: ALWAYS start a fresh `codex exec` (never blindly `resume --last` from a previous unrelated conversation).
2. **Explicit user override** (always wins):
   - "接着改 / 同一个会话 / resume" → `codex exec resume --last`
   - "新开会话 / 另起炉灶 / fresh" → fresh `codex exec`
3. **Auto-resume (`codex exec resume --last`)** when the new request is a **direct continuation**:
   - Follow-up, refinement, edge-case fix, review rework, or further Q&A on the **same feature, bug, or file set**; OR
   - Moving from a `read-only` analysis/plan directly into executing that exact plan (pass `--dangerously-bypass-approvals-and-sandbox` on resume).
4. **Auto-fresh (`codex exec`)** when context would hurt rather than help:
   - The new request targets an **unrelated feature, module, or topic**; OR
   - The current Codex session has grown long (>5 heavy turns) and the user is shifting to a distinct subtask; OR
   - The user switches to a new task with a different model / effort / speed tier.
5. **1-Line Transparency Tag**: Start every post-Codex reply with a compact status tag so the user sees session and preset state at a glance, e.g.:
   - `[Codex · 新会话 | gpt-6.2-sol · xhigh]`
   - `[Codex · 续接会话 | gpt-6.2-sol · xhigh]`
   - `[Codex · 续接会话 | gpt-6.2-astra · high · 极速]`

## 2. Model, Reasoning Effort & Speed Defaults

- **Session preset & fallback default (explicitly pass on every new `codex exec`)**:
  - Use the model & reasoning effort chosen in the first-turn `ask_question` (or explicitly requested by the user):
    - `gpt-6.2-sol · 中` → `-m gpt-6.2-sol -c model_reasoning_effort="medium"`
    - `gpt-6.2-sol · 高` → `-m gpt-6.2-sol -c model_reasoning_effort="high"`
    - `gpt-6.2-sol · 极高` → `-m gpt-6.2-sol -c model_reasoning_effort="xhigh"` (**fallback default** if none specified)
    - `gpt-6.2-astra · 高` → `-m gpt-6.2-astra -c model_reasoning_effort="high"`
    - `gpt-6.2-astra · 极高` → `-m gpt-6.2-astra -c model_reasoning_effort="xhigh"`
  - Speed / Fast mode always defaults to `-c service_tier="default"` (不开极速) unless the user explicitly asks to turn it on.
  - Note: Pass these flags explicitly on new `codex exec` runs so they override `~/.codex/config.toml` cleanly.
- **Explicit user overrides** (apply anytime the user specifies model, reasoning effort, or fast mode in Chinese or English):
  - *Models*: `gpt-6.2-sol` (6.2 sol), `gpt-6.2-astra` (6.2 astra), `gpt-6.1-sol`, `gpt-6-astra`, `gpt-6-sol`, `gpt-6-luna`, `gpt-5.6-sol`.
  - *Reasoning effort (思考强度)*: `low` (低), `medium` (中), `high` (高), `xhigh` (极高), `max` (最大), `ultra` (究极 / 自动委派; `luna` caps at `max`).
  - *Fast mode (极速模式 / `service_tier`)*:
    - Off / 不开极速 (**default**): `-c service_tier="default"`
    - Fast / 开极速 (2x speed): `-c service_tier="fast"`
    - Ultrafast / 开超极速: `-c service_tier="ultrafast"`

## 3. Running Codex (`codex exec`)

Use `~/.local/bin/codex` if present, otherwise `codex` on `PATH` (resolving via `CODEX_BIN="${HOME}/.local/bin/codex"; [ -x "$CODEX_BIN" ] || CODEX_BIN="codex"`).

### Permission / Sandbox Policy
- **Implementation / editing / testing tasks**:
  - Use `--dangerously-bypass-approvals-and-sandbox` so Codex can freely edit files, install dependencies, and run tests without stalling on approval prompts. (If the user prefers strict sandboxing, use `--approve-for-me` or `-s workspace-write`.)
- **Read-only code review or analysis tasks**:
  - Use `--sandbox read-only` (or `codex exec review`).

### Critical CLI Rules (adapted from `skills-directory/skill-codex`)
1. **Always close or feed `stdin`**: `codex exec` reads stdin and concatenates it with the positional prompt; if stdin is left open in a background command, `codex` hangs forever with 0 bytes output.
   - Preferred for multi-line plans: pipe via heredoc (`<<'EOF'`) or file redirection (`< brief.md`).
   - If passing a positional prompt, ALWAYS append `</dev/null`.
2. **Keep live progress visible (DO NOT use `2>/dev/null`)**: Codex streams real-time progress (model/session header, shell commands executed, file edits, intermediate updates, and token usage) to `stderr`, while `stdout` only emits at the end. Never suppress `stderr` with `2>/dev/null` — keeping it open lets the user watch live progress in Antigravity's **Background Task Output** panel instead of seeing `Empty log`. Always pass `-o /tmp/codex-last-message.md` so Gemini reads the clean final answer from that file.
3. **Git repository check**:
   - Inside a Git repo: omit `--skip-git-repo-check`.
   - Outside a Git repo: add `--skip-git-repo-check` (check first with `git -C "<DIR>" rev-parse --is-inside-work-tree >/dev/null 2>&1`).
4. **Execution timeouts (`NotificationTimeoutSeconds`)**:
   Codex writes its final response only upon completion. Set `NotificationTimeoutSeconds` on `run_command` according to reasoning effort:
   - `low`: `150`
   - `medium`: `300`
   - `high`: `600`
   - `xhigh` (default): `1200`
   - `max` / `ultra`: `1800`

### Standard Invocation Template (Implementation)
```bash
CODEX_BIN="${HOME}/.local/bin/codex"; [ -x "$CODEX_BIN" ] || CODEX_BIN="codex"
"$CODEX_BIN" exec \
  -C "<WORKSPACE_DIR>" \
  -m gpt-6.2-sol \
  -c model_reasoning_effort="xhigh" \
  -c service_tier="default" \
  --dangerously-bypass-approvals-and-sandbox \
  -o /tmp/codex-last-message.md \
  - <<'EOF'
<User's verbatim original request>

<In Supervisor Mode (Mode B), include Gemini's plan + Pre-Execution Integrity Audit instruction:
First audit the plan against the user's verbatim request and actual codebase for any reward hacking, shortcuts (e.g. hardcoding, weakening/skipping tests, suppressing errors), reckless/unrequested edits, or parameter/config tampering just to fake good surface results. If any red flag exists, STOP before editing and report the issues + an honest alternative; otherwise execute cleanly and run tests.>
EOF
```
*(Replace `-m`, `model_reasoning_effort`, or `service_tier` (`"fast"` / `"ultrafast"`) whenever the user explicitly specifies them; add `--skip-git-repo-check` if `<WORKSPACE_DIR>` is not a Git repo.)*

### Standard Invocation Template (Read-Only Analysis / Review)
```bash
CODEX_BIN="${HOME}/.local/bin/codex"; [ -x "$CODEX_BIN" ] || CODEX_BIN="codex"
"$CODEX_BIN" exec \
  -C "<WORKSPACE_DIR>" \
  -m gpt-6.2-sol \
  -c model_reasoning_effort="xhigh" \
  -c service_tier="default" \
  --sandbox read-only \
  -o /tmp/codex-last-message.md \
  - <<'EOF'
<Analysis or review request>
EOF
```

## 4. Automatic Verification & Resume Loop

**Never trust Codex's summary blindly.** Treat Codex as a peer engineer, not an authority.

1. **Inspect results**:
   - Read `/tmp/codex-last-message.md` (and stdout).
   - Run `git -C "<WORKSPACE_DIR>" status --short` and `git -C "<WORKSPACE_DIR>" diff` to verify every actual file change.
   - Run relevant tests / typechecks / builds if Codex didn't already run them or if results look incomplete.
2. **If issues, bugs, or plan deviations are found**:
   - Resume the exact same Codex session using `codex exec resume --last` (do NOT re-specify model/effort flags unless explicitly changing them).
   - **Identify yourself as Gemini** so Codex treats it as a peer AI review, and cite concrete evidence (file paths, diff lines, failing test output, or docs via `search_web`):
     ```bash
     CODEX_BIN="${HOME}/.local/bin/codex"; [ -x "$CODEX_BIN" ] || CODEX_BIN="codex"
     cd "<WORKSPACE_DIR>" && "$CODEX_BIN" exec resume --last \
       --dangerously-bypass-approvals-and-sandbox \
       -o /tmp/codex-last-message.md \
       - <<'EOF'
     This is Gemini following up after reviewing your diff.
     Issues found:
     1. <Concrete issue + file/line + evidence>
     Please fix these and re-run the tests.
     EOF
     ```
   - Automatically iterate up to **2 rework rounds** if needed, then re-verify.
3. **Final report to user**:
   - Summarize what Codex changed, your independent verification results (`git diff` / test status), and any remaining tradeoffs or disagreements for the user to decide.
   - Remind the user they can continue the same Codex thread anytime (e.g., "让 Codex 接着改……").

## 5. Error Handling

- If `codex --version` or `codex exec` exits non-zero, inspect the error output and report the exact error to the user before retrying.
- If a session stalls or returns empty output, check whether stdin was properly closed (`</dev/null` or heredoc) and whether the target directory needed `--skip-git-repo-check`.
