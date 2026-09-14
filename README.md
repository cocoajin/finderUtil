# FinderUtil

![FinderUtil toolbar menu](docs/finderutil-preview.png)

## English

FinderUtil is a lightweight native macOS Finder toolbar extension for working
with the path of the folder currently displayed by Finder.

### Features

- **Open in Terminal** opens macOS Terminal in the current Finder folder.
- **Copy Path** copies the full path of the current Finder folder to the clipboard.
- The toolbar uses a native macOS template icon that automatically adapts to
  Light and Dark appearances.

### Install the prebuilt app

A compiled, ready-to-use copy is included at `dist/FinderUtil.app`. You do not
need Xcode to use it. The prebuilt app is a Universal Binary that supports both
Intel and Apple Silicon Macs.

1. Copy `dist/FinderUtil.app` to the Applications folder and open it once.
2. Click **Manage Finder Extensions** and enable **FinderUtil**.
3. In Finder, choose **View → Customize Toolbar…**.
4. Drag **Open Terminal Here** beside the current folder name.
5. Click the toolbar icon, then choose **Open in Terminal** or **Copy Path**.

If an updated extension does not appear immediately, disable the old extension,
replace the app, enable the extension again, and relaunch Finder.

### Build from source

Run `./build.sh`, or open `FinderUtil.xcodeproj` in Xcode and build the Release
scheme. The finished application is written to `dist/FinderUtil.app`.

### System requirements

- macOS 13.0 or later
- Xcode 15 or later, only when building from source

## 中文说明

FinderUtil 是一个轻量的 macOS Finder 工具栏扩展，用于快速处理 Finder
当前显示目录的路径。

### 功能

- **Open in Terminal**：打开系统 Terminal，并自动进入当前 Finder 目录。
- **Copy Path**：将当前 Finder 目录的完整路径复制到系统剪贴板。
- 工具栏采用 macOS 原生模板图标，自动适配浅色和深色外观。

### 直接安装已编译版本

`dist/FinderUtil.app` 是已经编译好的通用版本（Universal Binary），同时支持
Intel 和 Apple 芯片 Mac，直接安装即可，不需要 Xcode。

1. 将 `dist/FinderUtil.app` 复制到“应用程序”文件夹，然后打开一次。
2. 点击 **Manage Finder Extensions**，在系统设置中启用 **FinderUtil**。
3. 打开 Finder，选择菜单栏的“显示 → 自定工具栏…”。
4. 将 **Open Terminal Here** 图标拖到 Finder 顶部工具栏，建议放在当前目录
   名称旁边。
5. 点击工具栏图标，然后选择 **Open in Terminal** 或 **Copy Path**。

如果更新版本后扩展没有立即生效，请先关闭旧扩展、替换应用，然后重新启用扩展
并重启 Finder。

### 从源码构建

运行 `./build.sh`；也可以使用 Xcode 打开 `FinderUtil.xcodeproj`，选择 Release
配置进行构建。构建完成的应用位于 `dist/FinderUtil.app`。

### 系统要求

- macOS 13.0 或更高版本
- 只有从源码构建时才需要 Xcode 15 或更高版本
