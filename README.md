# Skills & Rules

个人 Agent 偏好**本源仓库**：**一处管理，Cursor / Codex 共用**。

改这里 → 跑一次安装（或靠软链即时生效）→ 两边都跟同一份内容。

| 类型 | 是什么 | 本源 | Cursor 落盘 | Codex 落盘 |
|------|--------|------|-------------|------------|
| **Skill** | 特定场景才启用的做法（碰到才跟） | `BYOK/SKILL.md` | `~/.cursor/skills/byok` → 链到本源 | `~/.agents/skills/byok` → 链到本源 |
| **Rule / 长期约束** | 做某类事一直要守 | `UIUX/rules.md` | `~/.cursor/rules/uiux.mdc` → 链到本源 | `~/.codex/AGENTS.md` 引用本源（Codex 的 `rules/` 是命令策略，**不是**界面偏好） |

> Codex 官方 Skill 目录优先 `~/.agents/skills`（`~/.codex/skills` 仍可读但偏旧）。  
> Codex「Rules」管 shell 能不能跑；UI 偏好请用 **AGENTS.md**，不要塞进 Codex `rules/*.rules`。

---

## 安装（推荐：目录联接 / 符号链接）

在本仓库根目录执行（PowerShell）：

```powershell
.\install.ps1
```

会做：

1. `~/.cursor/skills/byok` → `BYOK/`
2. `~/.agents/skills/byok` → `BYOK/`
3. `~/.cursor/rules/uiux.mdc` → `UIUX/rules.md`
4. 确保 `~/.codex/AGENTS.md` 里有指向 `UIUX/rules.md` 的说明

装好后以本仓库为准：

- **BYOK**：目录联接，改本源即时两边生效  
- **UIUX**：若系统允许符号链接则即时生效；Windows 未开「开发人员模式」时脚本会**复制**到 `uiux.mdc`，改 UIUX 后需再跑一次 `install.ps1`（或开启开发人员模式后再装一次做成真链接）

换机器或拆过链接时，再跑一次 `install.ps1`。

手动等价（管理员/开发者模式可能需要）：

```powershell
# Skill
cmd /c mklink /J "%USERPROFILE%\.cursor\skills\byok" "D:\cursor\skills\BYOK"
cmd /c mklink /J "%USERPROFILE%\.agents\skills\byok" "D:\cursor\skills\BYOK"
# UIUX → Cursor rules
cmd /c mklink "%USERPROFILE%\.cursor\rules\uiux.mdc" "D:\cursor\skills\UIUX\rules.md"
```

---

## Skills

| 目录 | 简介 |
|------|------|
| [BYOK](BYOK/) | 密钥只放 `localStorage`：扁平键名、Settings（popup Tab / Octocat）、启动自动读 |

入口：`SKILL.md`

## Rules（界面长期偏好）

| 目录 | 简介 |
|------|------|
| [UIUX](UIUX/) | 贴近习惯、字少、排版、Hover 次要操作、icon+title、颜色映射、异步 Toast 队列、GitHub 数据仓右上角外链等 |

入口：`rules.md`（Cursor 落盘用 `.mdc` 链接同一文件即可）
