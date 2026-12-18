# Skills & Rules

个人 Agent 偏好**本源仓库**：**一处管理，Cursor / Codex 共用**。改这里即可；两边落盘见文末安装。

## Skills

| 目录 | 简介 |
|------|------|
| [launch-kit](launch-kit/SKILL.md) | 说「来套宣发」准备中英产品宣发包。支持「盘点宣发」「更新宣发」。见[交付清单](launch-kit/rules.md) |
| [BYOK](BYOK/) | 密钥只放 `localStorage`：扁平键名、Settings（popup Tab / Octocat）、启动自动读 |

入口：`SKILL.md` — 特定场景才启用的做法（碰到才跟）。

## Rules

| 目录 | 简介 |
|------|------|
| [UIUX](UIUX/) | 贴近习惯、字少、排版、Hover 次要操作、icon+title、颜色映射、异步 Toast、GitHub 数据仓外链；对外站顶部分享 Modal + SEO/社交 meta 等 |

入口：`rules.md` — 做界面时一直要守的偏好（Cursor 落盘可用 `.mdc` 链同一文件）。

---

## 落盘对照

| 类型 | 本源 | Cursor | Codex |
|------|------|--------|--------|
| **Skill** | `launch-kit/SKILL.md` | `~/.cursor/skills/launch-kit` → 本源 | `~/.agents/skills/launch-kit` → 本源 |
| **Skill** | `BYOK/SKILL.md` | `~/.cursor/skills/byok` → 链到本源 | `~/.agents/skills/byok` → 链到本源 |
| **Rule** | `UIUX/rules.md` | `~/.cursor/rules/uiux.mdc` → 链到本源 | `~/.codex/AGENTS.md` 引用本源 |

> Codex Skill 优先 `~/.agents/skills`（`~/.codex/skills` 仍可读但偏旧）。  
> Codex 的 `rules/*.rules` 是**命令执行策略**，不是界面偏好；UI 约束用 **AGENTS.md**。

## 安装

在本仓库根目录执行：

```powershell
.\install.ps1
```

只安装或核对双语宣发包可执行 `.\install.ps1 -LaunchKitOnly`，不会改动其它技能与规则。

完整安装会将 `launch-kit` 与 `byok` 联到 Cursor + Codex skills、`uiux.mdc` 链/拷到 Cursor rules、并在 `~/.codex/AGENTS.md` 挂上 UIUX 路径。

- **BYOK**：目录联接，改本源即时两边生效  
- **UIUX**：有符号链接权限则即时；否则脚本会复制，改完需再跑一次安装（或开 Windows「开发人员模式」后再装成真链接）

换机器或拆过链接时再跑一次即可。

手动等价：

```powershell
cmd /c mklink /J "%USERPROFILE%\.cursor\skills\byok" "D:\cursor\skills\BYOK"
cmd /c mklink /J "%USERPROFILE%\.agents\skills\byok" "D:\cursor\skills\BYOK"
cmd /c mklink "%USERPROFILE%\.cursor\rules\uiux.mdc" "D:\cursor\skills\UIUX\rules.md"
```
