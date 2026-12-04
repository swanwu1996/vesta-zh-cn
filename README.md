# VESTA 汉化补丁（3.5.8 · Windows x64）

This Simplified Chinese localization patch translates 608 interface strings in VESTA 3.5.8, a crystal structure visualization program for crystallography and materials science.

适用于晶体结构可视化软件 VESTA 的 **Windows x64 官方稳定版 3.5.8**。补丁包含 608 条界面译文，覆盖六个主菜单、模型显示侧栏，以及晶胞、原子、化学键、多面体、等值面和截面等常用界面。部分专业输出、错误提示和帮助文档仍为英文。

已在简体中文 Windows 上打开 NaCl 测试 CIF，并核对属性窗口的中文标签。部分菜单按系统代码页 936（简体中文 GBK）读取。使用其他系统代码页或启用系统级 UTF-8 的电脑可能出现乱码。

## 安装

1. 准备官方 Windows x64 3.5.8。可以下载 ZIP 解压，也可以运行下面的 WinGet 命令。[VESTA 官方下载页](https://www.jp-minerals.org/vesta/en/download.html)

   ```powershell
   winget install --id KoichiMomma.VESTA --exact --version 3.5.8 --scope user
   ```

2. 在本仓库选择 **Code → Download ZIP**，解压后进入含有 `install-zh-CN.ps1` 和 `translations.json` 的文件夹，在此打开 PowerShell。

3. 如果 VESTA 由上面的 WinGet 命令安装，运行第一条命令。如果是手动解压的，请使用第二条，并将路径换成自己电脑上包含 `VESTA.exe` 的目录。

   ```powershell
   .\install-zh-CN.ps1
   ```

   ```powershell
   .\install-zh-CN.ps1 -ProgramDirectory 'D:\Apps\VESTA-win64'
   ```

   若 Windows 因下载来源阻止运行该脚本，可在核对脚本内容后，右击脚本，打开“属性”，勾选“解除锁定”。

4. 关闭正在运行的 VESTA，然后启动中文副本。也可以为该文件创建桌面快捷方式。

   ```powershell
   & "$env:LOCALAPPDATA\Programs\VESTA-3.5.8-zh-CN\VESTA.exe"
   ```

要选择其他位置，可在安装命令末尾加上 `-Destination 'D:\Apps\VESTA-zh-CN'`，并从该目录启动。原版和中文版各有独立目录。要切回英文版，先关闭中文版，再运行原版。如需卸载补丁，删除中文副本目录即可。

## 实现与校验

`translations.json` 中每条记录给出原文、译文、字节偏移和编码。`install-zh-CN.ps1` 在本机复制 VESTA，逐条核对原文和可用空间，写入译文，并校验最终文件。安装需要目标目录的写入权限，默认位置使用当前用户权限即可。

| VESTA.exe | SHA-256 |
| --- | --- |
| 官方 Windows x64 3.5.8 | `F6A56CE799F46E6CA3B9864753C87BD7371B2726723CF45023C1AC83A0A200E7` |
| 应用本补丁后 | `02A247421EB20DE32C0C35B92F3FB4B8ED992C67045BF7C1E485F2D4939C793F` |

这是独立制作的非官方补丁。VESTA 主程序和随附组件由原作者提供，使用条款见官方页面。[VESTA 许可条款](https://www.jp-minerals.org/vesta/en/download.html)
