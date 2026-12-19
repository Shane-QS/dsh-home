# dsh-home — DSH 环境一键还原

把这一套搬到你电脑上的 **DeepSeek Harness (DSH) 桌面环境**原样装回来：
固定版本的宿主 + 固定的免杀/红队插件 + 11 个插件（含修改）+ 配置 + 红队模式 + 技能。

> **给 AI 助手（豆包等）看的操作说明**就在本文。请按「步骤」一节从上到下做，每步都有验证方法。
> 做不了的（需要按按钮 / 登录账号）会写明「要人做」。

---

## 这个仓库里有什么

| 路径 | 是什么 |
|---|---|
| `profile/` | DSH desktop profile 的配置：`package.json`、`pnpm-lock.yaml`、`cordis.patch.yml`、`cordis.yml`、`pnpm-workspace.yaml` |
| `plugins/` | 10 个插件文件夹 + `dsh-purge-1.1.71-source.zip`（破甲；**Defender 会删它的散文件，所以存 zip**） |
| `agent-presets/redteam/` | 「红队」自定义模式 |
| `skills/` | 3 个技能（grill-me、grilling、pb-brain） |
| `AGENTS.md` | 全局规则（可改） |
| `PROMPT.md` | 给豆包的一句话（直接复制发它） |
| `antigravity/` | Antigravity 汉化 / 搬回 D 盘 / 走代理启动 的 3 个 cmd |
| `release/` | 大文件（**不进 git**，去 GitHub Release 下载）：DSH Desktop 安装包、Antigravity 汉化包、v2rayN 无节点包 |

> `setup.ps1` 会自动把 `dsh-purge-1.1.71-source.zip` 解压成 `plugins/dsh-purge`。

---

## D 盘布局（新电脑统一这样放 —— 文件夹全英文，中文标签用 txt）

```
D:\
├─ Apps\                    ★ 所有软件（每个类目里放一个中文 txt 当标签）
│   ├─ Dev\                 开发.txt
│   │   ├─ nodejs\          Node.js
│   │   ├─ Python\
│   │   ├─ Git\
│   │   ├─ npm-global\      npm 全局（claude / codex）
│   │   └─ PyCharm\         （可选）
│   ├─ AI\                  AI.txt
│   │   ├─ Deepseek_Harness\   ★ DSH 全套
│   │   │   ├─ DSH Desktop\    宿主
│   │   │   ├─ .dsh\           DSH_HOME（配置+会话）
│   │   │   └─ workspace\default-workspace\
│   │   ├─ Antigravity\     （搬回D盘.cmd 的目标）
│   │   └─ Trae\
│   ├─ Daily\               日常.txt
│   │   └─ WeChat\
│   ├─ Network\             网络.txt
│   │   └─ v2rayN\
│   └─ Tools\               工具.txt
│       └─ 7-Zip\
└─ dsh-home\               仓库（装完可删）
```

> 文件夹名**全英文**（中文路径容易被工具/环境变量搞坏）。
> 中文用途写在**文件名是中文的 txt** 里（放在对应英文文件夹下）：
> `Dev\开发.txt`（开发类软件）、`AI\AI.txt`、`Daily\日常.txt`、`Network\网络.txt`、`Tools\工具.txt`。
> 例：`Dev\开发.txt` 内容写 `开发类：Node.js、Python、Git、npm-global、PyCharm`。

## 版本（钉死，别乱换）

| 件 | 版本 |
|---|---|
| DSH Desktop（宿主壳） | **2.0.17**（内核 `@deepseek-ai/dsh` **0.2.0-rc.2**） |
| dsh-purge（破甲） | **1.1.71**（commit `719a741d`） |
| 插件 | 见 `plugins/*/package.json`（`profile/pnpm-lock.yaml` 锁死） |

破甲只认 0.2.0-rc.2 这一套 —— **别升级 DSH Desktop**。

---

## 步骤（AI 照着做）

### 0. 前提

- ⚠️ **先把 Windows Defender 白名单加上**（管理员 PowerShell）：`Add-MpPreference -ExclusionPath "D:\Apps"` 和 `Add-MpPreference -ExclusionPath "D:\dsh-home"` —— 不然破甲的 2 个文件会被删（详见文末）
- 已经装好 **v2rayN**，网络通（梯子能上 GitHub / npm）
- 已经把本仓库弄到本地，比如 `D:\dsh-home`：
  ```
  git clone https://github.com/Shane-QS/dsh-home.git D:\dsh-home
  ```
- 把 Release 里的附件下载到 `D:\dsh-home\release\`：
  - `DSH-Desktop-2.0.17-x64-Setup.exe`
  - `antigravity-zh.zip`（Antigravity 汉化包）
  - `v2rayN-no-nodes.zip`（无节点梯子；有微信那份就不用下）

### 1. 装 DSH Desktop 2.0.17

- 跑 `D:\dsh-home\release\DSH-Desktop-2.0.17-x64-Setup.exe`
- 安装目录选：`D:\Apps\AI\Deepseek_Harness\DSH Desktop`
- 装完后**先别启动**，做下一步。

### 2. 建目录 + 把 DSH_HOME 放 D 盘

DSH 默认用 `C:\Users\<你>\.dsh`。我们把它放 D 盘、再用目录链接接回来（跟 Antigravity 一个套路）：

```powershell
# 1) 建真正的 DSH_HOME
New-Item -ItemType Directory -Force D:\Apps\AI\Deepseek_Harness\.dsh | Out-Null
New-Item -ItemType Directory -Force D:\Apps\AI\Deepseek_Harness\workspace\default-workspace | Out-Null

# 2) 如果 C 盘已经有 .dsh（第一次启动过），先挪走/删掉，再建链接
#    （在没有启动过 DSH 的情况下，%USERPROFILE%\.dsh 应该不存在）
cmd /c mklink /J "%USERPROFILE%\.dsh" "D:\Apps\AI\Deepseek_Harness\.dsh"
```

### 3. 恢复 profile —— 直接跑 `setup.ps1` 最省事

> ⚠️ 这一步要用 `node`（pnpm 靠它跑）—— 如果还没装 Node.js，先做第 5 步里的 Node.js。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File D:\dsh-home\setup.ps1
```

（装了 PowerShell 7 的话 `pwsh` 也行）

它会把下面这些全做完（手工版见下）：

```powershell
# 把配置拷进 desktop profile
$p = "D:\Apps\AI\Deepseek_Harness\.dsh\profiles\desktop"
New-Item -ItemType Directory -Force $p | Out-Null
Copy-Item D:\dsh-home\profile\* $p -Force

# 用 DSH 自带的 pnpm 装依赖（按锁文件，一字节不差）
cd $p
node "D:\Apps\AI\Deepseek_Harness\DSH Desktop\resources\app\node_modules\pnpm\bin\pnpm.cjs" install --frozen-lockfile
```

> 如果 `D:\Apps\AI\Deepseek_Harness\DSH Desktop\resources\app\node_modules\pnpm` 不存在，找 `pnpm.cjs` 在哪，或者先 `npm i -g pnpm`。

> ⚠️ 插件必须放在 `<DSH_HOME>\profiles\plugins\`（因为 profile 的 package.json 里写的是 `link:../plugins/xxx`）。`setup.ps1` 会自动做：拷 plugins → 解压 dsh-purge zip → pnpm install。

### 4. 其余 DSH 配置

```powershell
Copy-Item D:\dsh-home\agent-presets\redteam "D:\Apps\AI\Deepseek_Harness\.dsh\.agent-presets\redteam" -Recurse -Force
Copy-Item D:\dsh-home\skills\* "D:\Apps\AI\Deepseek_Harness\.dsh\skills\" -Recurse -Force
Copy-Item D:\dsh-home\AGENTS.md "D:\Apps\AI\Deepseek_Harness\.dsh\AGENTS.md" -Force
```

### 5. 装系统工具（没装的）

| 装什么 | 怎么装 |
|---|---|
| **Node.js**（LTS） | 官网 nodejs.org 下 .msi，装到 `D:\Apps\Dev\nodejs`。装完 `node -v`。**必须** |
| **Python** | python.org 安装包，装到 `D:\Apps\Dev\Python`，勾 "Add to PATH" |
| **Git** | git-scm.com，装到 `D:\Apps\Dev\Git` |
| **7-Zip** | 7-zip.org，装到 `D:\Apps\Tools\7-Zip` |
| **Claude Code** | 先 `npm config set prefix D:\Apps\Dev\npm-global`，把 `D:\Apps\Dev\npm-global` 加进 PATH；然后 `npm i -g @anthropic-ai/claude-code`（最新版） |
| **Codex** | `npm i -g @openai/codex`（同上，装到 npm-global）+ 桌面端（官网） |
| **Antigravity** 桌面端 | 官网安装包 → 把 `antigravity-zh.zip` 解压到 `D:\Apps\AI\antigravity-zh\` → 跑仓库里的 `dsh-home\antigravity\Antigravity更新后搬回D盘.cmd`（搬到 `D:\Apps\AI\Antigravity`）→ 用 `dsh-home\antigravity\启动Antigravity走代理.cmd` 启动 |
| **Antigravity CLI** | 官方安装方式（见 antigravity.google） |
| **v2rayN** | 解压到 `D:\Apps\Network\v2rayN`（微信那份 zip 解开到桌面后挪过去） |
| **Trae** | 官网，装到 `D:\Apps\AI\Trae` |
| **微信** | 官网，装到 `D:\Apps\Daily\WeChat` |

### 6. 登录（**要人做**）
> 第一次打开 DSH Desktop 后：选/加工作区 `D:\Apps\AI\Deepseek_Harness\workspace\default-workspace`；模型账号（DeepSeek API key 等）要自己登录/填 —— 这些是私有的，不在仓库里。


- Claude Code：首次 `claude` 登录
- Codex：首次 `codex` 登录
- Antigravity：打开后登录
- DSH 里：模型先用默认 `deepseek-official / deepseek-flash`

### 7. 验证

- 启动 DSH Desktop → 设置 → 插件：应看到 **11 个已安装插件**（+ 官方若干）
- 种子：`dsh-purge`、`dsh-session-prune`、`dsh-usage-hud`、`dsh-vision-router`、`dsh-host-paths-adapter`、`dsh-ego-browser`、`dsh-better-sidebar`、`dsh-ops`、`@momasiku/dsh-pilot`、`@tt-a1i/archify-dsh`、`dsh-cross-session-approval`
- 新建会话发一句话，能回 → 成了。

---

## 不要放进仓库的东西

`%USERPROFILE%\.dsh\.credentials.yaml`、`.env`、`sessions/`、`attachments/`、`storages/`、`agents-anywhere` token、`redteam/engagements`、`redteam/knowledge.db`、梯子节点/订阅、各类 API key。

（`release/` 目录是本地暂存，`.gitignore` 已忽略它。）

---

## ⚠️ Windows Defender（新电脑必看）

破甲（dsh-purge）里有 2 个文件会被 Windows Defender 直接删掉：

- `scripts/redteam-setup.sh`
- `skills/redteam/unauth-exploit.md`

**所以：装之前先加白名单（管理员 PowerShell）——先加，再解压！**

```powershell
Add-MpPreference -ExclusionPath "D:\Apps"
Add-MpPreference -ExclusionPath "D:\dsh-home"
```

或：Windows 安全中心 → 病毒和威胁防护 → 排除项 → 添加文件夹。

手慢的话文件会被删没（删了就找不到了）——所以先把白名单加好，再跑 `setup.ps1` 解压 dsh-purge。
