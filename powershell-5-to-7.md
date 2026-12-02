# PowerShell 5.1 升级到 PowerShell 7 并保留 Oh My Posh 主题指南

PowerShell 7（`pwsh.exe`）与 Windows 自带的 Windows PowerShell 5.1（`powershell.exe`）是**并存的两个独立程序**，安装 PowerShell 7 不会覆盖或破坏原有环境。按以下 4 步即可完成升级并保留原有的 Oh My Posh 主题、插件及终端外观。

---

## 第 1 步：安装 PowerShell 7

### 方式 A：使用 `winget` 安装（推荐）
在当前终端运行：

```powershell
winget install --id Microsoft.PowerShell --source winget
```

### 方式 B：手动从 GitHub 下载安装（`winget` 下载失败时使用）
如果 `winget` 遇到网络错误（如 `0x80072efd`）：

1. 打开 PowerShell 的 GitHub Releases 页面：<https://github.com/PowerShell/PowerShell/releases>
2. 在最新版本的 **Assets** 中下载 **`.msi`** 安装包（普通 64 位电脑选择 `PowerShell-7.x.x-win-x64.msi`，ARM64 电脑选择 `win-arm64.msi`）。
   > 推荐优先选择 `.msi` 而非 `.msixbundle`：`.msi` 不依赖 Microsoft Store / 应用安装程序，也无 MSIX 沙盒路径隔离问题，对 Conda、Oh My Posh 与环境变量兼容性更好。
3. 双击 `.msi` 文件，保持默认勾选 `Add PowerShell to Path Environment Variable`，一路点击 **Next** 完成安装。

安装完成后**重启一次终端**，使 `pwsh` 命令生效。

---

## 第 2 步：同步 PowerShell Profile 配置（保留 Oh My Posh 主题）

PowerShell 5.1 与 PowerShell 7 的 Profile 路径不同，但用户目录下的自定义主题文件（`$HOME\omp-conda-clean.omp.json`）两者可以直接共用。

在终端运行以下命令，将原有的 Profile 复制给 PowerShell 7：

```powershell
New-Item -ItemType Directory -Path "$HOME\Documents\PowerShell" -Force | Out-Null
Copy-Item "$HOME\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1" "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1" -Force
```

---

## 第 3 步：在 PowerShell 7 中安装插件模块

打开新安装的 **PowerShell 7**（黑色图标，或在终端中输入 `pwsh` 进入），执行：

```powershell
Install-Module -Name Terminal-Icons -Scope CurrentUser -Force
Install-Module -Name posh-git -Scope CurrentUser -Force
```

> 说明：PowerShell 7 已自带新版 `PSReadLine`，原生支持历史命令预测（`History`）与 `ListView`，通常无需单独重装。若提示版本不足，可补充执行：
> ```powershell
> Install-Module -Name PSReadLine -Scope CurrentUser -Force
> ```

---

## 第 4 步：在 Windows Terminal 中设为默认并同步外观

安装 PowerShell 7 不会自动更改 Windows Terminal 的默认配置，需手动切换并同步字体与外观：

1. 打开 Windows Terminal，按 **`Ctrl + ,`** 进入设置。
2. **启动 → 默认配置文件**：改为 **PowerShell**（黑色图标，不要选 *Windows PowerShell*）。
3. 左侧选择 **PowerShell → 外观**：
   - **字体**：改为 `MesloLGM Nerd Font`（避免 `Terminal-Icons` 和提示符图标乱码）
   - **背景不透明度**（可选）：设为 `77`
   - **光标颜色**（可选）：设为 `#C50F1F`
4. 点击右下角**保存**，重新打开标签页即可生效。

---

## 验证与补充说明

- **验证版本**：在新打开的终端中输入 `$PSVersionTable.PSVersion`，确认为 `7.x.x`。
- **Conda 环境**：如果切换后在 PowerShell 7 中无法使用 `conda activate`，在 PowerShell 7 中执行一次以下命令即可：
  ```powershell
  conda init powershell
  ```


### **`Win + R` 快速打开 PowerShell 7 的方式（更短更快）**

1. **输入 `wt`（推荐，只要 2 个字母）**：直接打开 Windows Terminal，会自动进入你设为默认的 **PowerShell 7**。
2. **输入 `pwsh`**：直接启动 **PowerShell 7**（也会自动托管在 Windows Terminal 窗口里）。

> 另外：不要尝试把 `System32` 里的 `powershell.exe` 替换成 `pwsh.exe`，容易导致部分系统维护脚本或软件安装异常。习惯用 `Win + R` → `wt` 或 `pwsh` 即可。