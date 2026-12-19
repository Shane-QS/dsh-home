# 新电脑清单

## 第一步（人做）

1. 装 **豆包**（就它）
2. 拿 **v2rayN 无节点包**（`v2rayN-无节点.zip`，微信里存着的那个）→ 解压到桌面 → 打开 → 订阅分组 → 添加订阅（粘订阅链接）→ 更新订阅 → 节点出来 → 开代理
3. 然后把本仓库 + 这条提示词交给豆包：

> 请读 `D:\dsh-home\README.md`，按里面的步骤把我的 DSH 环境装好。装不了的（登录账号、点安装界面的）告诉我。装完按「验证」一节检查。

---

## 必装

| 软件 | 装法 |
|---|---|
| DSH Desktop **2.0.17**（+ 破甲 1.1.71 + 11 个插件） | `release\DSH-Desktop-2.0.17-x64-Setup.exe` + `setup.ps1` |
| Node.js | 官网 LTS |
| Python | python.org（勾 Add to PATH） |
| Git | git-scm.com |
| 7-Zip | 7-zip.org |
| v2rayN | `v2rayN-无节点.zip`（自己配订阅） |
| Claude Code（只要 CLI） | `npm i -g @anthropic-ai/claude-code` |
| Codex（桌面端 + CLI） | `npm i -g @openai/codex` + 官网桌面端 |
| Antigravity 桌面端 + CLI | 官网 + 本仓库 `antigravity/`（汉化 / 搬回D盘 / 走代理 cmd） |
| Trae | 官网 |
| 微信 | 官网 |

## 可选（想用再装）

- Typora（看 MD 好用——留）
- PyCharm（社区版免费）
- CC-Switch、FinalShell、剪映、EV录屏、同屏助手、腾讯会议……

## 不装（用到再装）

- Ollama（本地模型）
- Chatbox（网页就行）
- Cursor、GrokBuild（有 Trae + Antigravity 够了）
- Apifox（curl / AI 就行）
- GitHub Desktop（git 命令够）
- Docker、VMware、WSL、python-envs、PHPStudy（开发环境，用到再装）
- Agent-Benchmark、黑马软件（学习用的）

## 版本策略

- **钉死**：DSH Desktop 2.0.17（内核 0.2.0-rc.2）、dsh-purge 1.1.71、11 个插件（锁文件）
- **不钉**（装最新）：Claude Code、Codex、Antigravity、Trae、Node、Python、Git
