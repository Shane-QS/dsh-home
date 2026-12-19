# dsh-home setup.ps1 — 恢复 DSH desktop profile（第 3–4 步）
# 用法：  pwsh -NoProfile -ExecutionPolicy Bypass -File D:\dsh-home\setup.ps1
# 可选参数： -DshHome "D:\Apps\AI\Deepseek_Harness\.dsh"  -InstallDir "D:\Apps\AI\Deepseek_Harness\DSH Desktop"

param(
    [string]$Repo = $PSScriptRoot,
    [string]$DshHome = "D:\Apps\AI\Deepseek_Harness\.dsh",
    [string]$InstallDir = "D:\Apps\AI\Deepseek_Harness\DSH Desktop",
    [switch]$SkipPnpm
)

$ErrorActionPreference = "Stop"
function Say($m) { Write-Host "[setup] $m" }

Say "repo = $Repo"
Say "DSH_HOME = $DshHome"
Say "DSH Desktop = $InstallDir"

# --- 0. 检查 DSH Desktop 装了没有 ---
$pnpmCjs = Join-Path $InstallDir "resources\app\node_modules\pnpm\bin\pnpm.cjs"
if (-not (Test-Path $InstallDir)) {
    Say "!! 没找到 $InstallDir —— 请先运行 release\DSH-Desktop-2.0.17-x64-Setup.exe 装到这里"
}

# --- 1. 建 ~/.dsh 的目录链接（如果还没建） ---
$link = Join-Path $env:USERPROFILE ".dsh"
if (-not (Test-Path $link)) {
    if (-not (Test-Path $DshHome)) { New-Item -ItemType Directory -Force $DshHome | Out-Null }
    New-Item -ItemType Junction -Path $link -Target $DshHome | Out-Null
    Say "建了目录链接 $link -> $DshHome"
} else {
    Say "$link 已存在（跳过建链接）"
}
New-Item -ItemType Directory -Force (Join-Path $DshHome "workspace\default-workspace") | Out-Null

# --- 2. 拷贝 profile 配置 ---
$prof = Join-Path $DshHome "profiles\desktop"
New-Item -ItemType Directory -Force $prof | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
Get-ChildItem $prof -File -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -in @("package.json","pnpm-lock.yaml","cordis.patch.yml","cordis.yml","pnpm-workspace.yaml")
} | ForEach-Object { Copy-Item $_.FullName "$($_.FullName).bak-$stamp"; Say "备份 $($_.Name) -> .bak-$stamp" }

foreach ($f in @("package.json","pnpm-lock.yaml","cordis.patch.yml","cordis.yml","pnpm-workspace.yaml")) {
    $src = Join-Path $Repo "profile\$f"
    if (Test-Path $src) { Copy-Item $src (Join-Path $prof $f) -Force; Say "拷入 $f" }
    else { Say "!! 缺文件 $src" }
}

# --- 2.5 插件搬到 $DshHome\profiles\plugins（profile 里写的是 link:../plugins/...）---
$pluginsDst = Join-Path $DshHome "profiles\plugins"
New-Item -ItemType Directory -Force $pluginsDst | Out-Null
if (Test-Path (Join-Path $Repo "plugins")) {
    Copy-Item (Join-Path $Repo "plugins\*") $pluginsDst -Recurse -Force
    Say "拷入 plugins -> $pluginsDst"
}
# --- 2.5 dsh-purge 是 zip（Defender 会删散文件）→ 直接解到白名单内的目标目录 ---
$purgeDir = Join-Path $pluginsDst "dsh-purge"
$purgeZip = Join-Path $pluginsDst "dsh-purge-1.1.71-source.zip"
$purgeOk = Test-Path (Join-Path $purgeDir "scripts\redteam-setup.sh")
if (-not $purgeOk -and (Test-Path $purgeZip)) {
    if (Test-Path $purgeDir) { Remove-Item $purgeDir -Recurse -Force }
    Expand-Archive $purgeZip $pluginsDst -Force
    Rename-Item (Join-Path $pluginsDst "dsh-purge-1.1.71") $purgeDir
    if (Test-Path (Join-Path $purgeDir "scripts\redteam-setup.sh")) { Say "解压 dsh-purge OK" }
    else { Say "!! dsh-purge 解压后缺 redteam-setup.sh —— 大概 Defender 又删了：先加白名单（README 里）再重跑" }
}
# --- 3. pnpm install --frozen-lockfile ---
if (-not $SkipPnpm) {
    if (Test-Path $pnpmCjs) {
        Say "pnpm install（按锁文件）…"
        $node = "node"
        Push-Location $prof
        try { & $node $pnpmCjs install --frozen-lockfile } finally { Pop-Location }
        if ($LASTEXITCODE -ne 0) { throw "pnpm install 失败（exit $LASTEXITCODE）" }
    } else {
        Say "!! 找不到 $pnpmCjs —— 自己跑： cd $prof; node <...>/pnpm.cjs install --frozen-lockfile"
    }
}

# --- 3.5 用仓库副本覆盖 node_modules 里的 11 个插件（让我们的改动生效：中文 locale 等）---
$nm = Join-Path $prof "node_modules"
$names = @("@momasiku/dsh-pilot","@tt-a1i/archify-dsh","dsh-better-sidebar","dsh-cross-session-approval","dsh-ego-browser","dsh-host-paths-adapter","dsh-ops","dsh-purge","dsh-session-prune","dsh-usage-hud","dsh-vision-router")
if (Test-Path $nm) {
    foreach ($n in $names) {
        $src2 = Join-Path $pluginsDst ($n -replace "/", "\")
        $dst2 = Join-Path $nm ($n -replace "/", "\")
        if (Test-Path $src2) {
            if (Test-Path $dst2) { Remove-Item $dst2 -Recurse -Force }
            New-Item -ItemType Directory -Force (Split-Path $dst2 -Parent) | Out-Null
            Copy-Item $src2 $dst2 -Recurse -Force
        }
    }
    Say "覆盖 11 个插件（含改动）"
}

# --- 4. presets / skills / AGENTS.md ---
$presets = Join-Path $DshHome ".agent-presets"
New-Item -ItemType Directory -Force $presets | Out-Null
if (Test-Path (Join-Path $Repo "agent-presets\redteam")) {
    Copy-Item (Join-Path $Repo "agent-presets\redteam") (Join-Path $presets "redteam") -Recurse -Force
    Say "拷入红队模式"
}
if (Test-Path (Join-Path $Repo "skills")) {
    New-Item -ItemType Directory -Force (Join-Path $DshHome "skills") | Out-Null
    Copy-Item (Join-Path $Repo "skills\*") (Join-Path $DshHome "skills\") -Recurse -Force
    Say "拷入 skills"
}
if (Test-Path (Join-Path $DshHome "AGENTS.md")) {
    Copy-Item (Join-Path $DshHome "AGENTS.md") (Join-Path $DshHome "AGENTS.md.bak-$stamp") -Force
}
if (Test-Path (Join-Path $Repo "AGENTS.md")) { Copy-Item (Join-Path $Repo "AGENTS.md") (Join-Path $DshHome "AGENTS.md") -Force; Say "拷入 AGENTS.md" }

Say "完成。下一步：启动 DSH Desktop → 设置→插件 应看到 11 个已安装插件。"
