#Requires -Version 5.1
$ErrorActionPreference = "Stop"

Write-Host "=== 1. 准备环境与 NuGet / PSGallery ===" -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser | Out-Null
}
Set-PSRepository -Name PSGallery -InstallationPolicy Trusted

Write-Host "=== 2. 安装 Oh My Posh ===" -ForegroundColor Cyan
if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install JanDeDobbeleer.OhMyPosh -s winget --accept-package-agreements --accept-source-agreements
    } else {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://ohmyposh.dev/install.ps1'))
    }
    # 刷新当前会话 PATH
    $env:Path = "$env:LOCALAPPDATA\Programs\oh-my-posh\bin;$env:LOCALAPPDATA\Microsoft\WindowsApps;" + $env:Path
} else {
    Write-Host "Oh My Posh 已安装，跳过。" -ForegroundColor Gray
}

Write-Host "=== 3. 安装 Meslo Nerd Font 字体 ===" -ForegroundColor Cyan
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    try {
        oh-my-posh font install Meslo
    } catch {
        Write-Warning "自动安装字体失败，请稍后手动执行: oh-my-posh font install Meslo"
    }
}

Write-Host "=== 4. 安装 PowerShell 插件模块 ===" -ForegroundColor Cyan
# PS 5.1 自带的 PSReadLine 版本较老，需升级后才支持 History 预测与 ListView
Install-Module -Name PSReadLine -Scope CurrentUser -Force -SkipPublisherCheck -AllowClobber
Install-Module -Name Terminal-Icons -Scope CurrentUser -Force -AllowClobber
Install-Module -Name posh-git -Scope CurrentUser -Force -AllowClobber

Write-Host "=== 5. 写入自定义 Oh My Posh 主题 ===" -ForegroundColor Cyan
$themePath = Join-Path $HOME "omp-conda-clean.omp.json"
$themeJson = @'
{
  "$schema": "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json",
  "version": 3,
  "final_space": true,
  "blocks": [
    {
      "type": "prompt",
      "alignment": "left",
      "segments": [
        {
          "type": "path",
          "style": "plain",
          "foreground": "#6CA6CD",
          "template": "{{ .Path }} "
        },
        {
          "type": "text",
          "style": "plain",
          "foreground": "#98C379",
          "template": "{{ if .Env.CONDA_DEFAULT_ENV }}[conda: {{ .Env.CONDA_DEFAULT_ENV }}] {{ end }}"
        },
        {
          "type": "git",
          "style": "plain",
          "foreground": "#D19A66",
          "template": "{{ if .HEAD }}git:{{ .HEAD }} {{ end }}"
        }
      ]
    },
    {
      "type": "prompt",
      "alignment": "left",
      "newline": true,
      "segments": [
        {
          "type": "text",
          "style": "plain",
          "foreground": "#C678DD",
          "template": "❯"
        }
      ]
    }
  ]
}
'@
[System.IO.File]::WriteAllText($themePath, $themeJson, (New-Object System.Text.UTF8Encoding $false))
Write-Host "主题已写入: $themePath" -ForegroundColor Green

Write-Host "=== 6. 写入 PowerShell Profile ===" -ForegroundColor Cyan
$profileContent = @'
# Oh My Posh 主题
oh-my-posh init pwsh --config "$HOME\omp-conda-clean.omp.json" | Invoke-Expression

# 图标
Import-Module Terminal-Icons

# Git 增强
Import-Module posh-git

# PSReadLine：类似 zsh-autosuggestions + zsh-syntax-highlighting
Import-Module PSReadLine

if ($Host.UI.RawUI -and -not [Console]::IsOutputRedirected) {
    # 开启历史命令预测
    Set-PSReadLineOption -PredictionSource History

    # 建议显示方式：ListView 更像 IDE 下拉提示
    Set-PSReadLineOption -PredictionViewStyle ListView

    # Tab 显示可选菜单
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

    # Ctrl + f 接受一个单词建议
    Set-PSReadLineKeyHandler -Key Ctrl+f -Function ForwardWord

    # 方向键搜索历史命令
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
}
'@

$docsDir = [Environment]::GetFolderPath("MyDocuments")
$profileTargets = @(
    (Join-Path $docsDir "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path $docsDir "PowerShell\Microsoft.PowerShell_profile.ps1")
)

# 使用带 BOM 的 UTF-8，确保 Windows PowerShell 5.1 和 PowerShell 7 都不乱码
$utf8Bom = New-Object System.Text.UTF8Encoding $true
foreach ($target in $profileTargets) {
    $dir = Split-Path $target -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if (Test-Path $target) {
        Copy-Item $target "$target.bak" -Force
        Write-Host "已备份原配置: $target.bak" -ForegroundColor Gray
    }
    [System.IO.File]::WriteAllText($target, $profileContent, $utf8Bom)
    Write-Host "已写入配置: $target" -ForegroundColor Green
}

Write-Host "=== 7. 配置 Windows Terminal 字体与外观（如已安装） ===" -ForegroundColor Cyan
$wtSettings = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $wtSettings) {
    try {
        Copy-Item $wtSettings "$wtSettings.bak" -Force
        $json = Get-Content $wtSettings -Raw -Encoding UTF8 | ConvertFrom-Json

        if (-not $json.profiles.defaults) {
            $json.profiles | Add-Member -NotePropertyName defaults -NotePropertyValue ([PSCustomObject]@{}) -Force
        }
        $json.profiles.defaults | Add-Member -NotePropertyName font -NotePropertyValue ([PSCustomObject]@{ face = "MesloLGM Nerd Font" }) -Force
        $json.profiles.defaults | Add-Member -NotePropertyName opacity -NotePropertyValue 77 -Force
        $json.profiles.defaults | Add-Member -NotePropertyName cursorColor -NotePropertyValue "#C50F1F" -Force

        $json | ConvertTo-Json -Depth 20 | Set-Content -Path $wtSettings -Encoding UTF8
        Write-Host "Windows Terminal 配置已更新（原文件已备份为 settings.json.bak）" -ForegroundColor Green
    } catch {
        Write-Warning "自动修改 Windows Terminal 配置失败（可能包含注释），请手动在设置中将字体改为 MesloLGM Nerd Font。"
    }
}

Write-Host "`n全部完成！请关闭并重新打开 Windows Terminal 查看效果。" -ForegroundColor Yellow