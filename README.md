# FinderUtil

![FinderUtil toolbar menu](docs/finderutil-preview.png)

## English

FinderUtil is a lightweight native macOS Finder toolbar extension for working
with the path of the folder currently displayed by Finder.

### Features

- **Go Parent Folder** navigates the current Finder window to its parent folder.
- **Open in Terminal** opens macOS Terminal in the current Finder folder.
- **Copy Path** copies the full path of the selected file or folder. With multiple
  items selected, each path is copied on a separate line. With nothing selected,
  it copies the current Finder folder's path.
- The toolbar uses a native macOS template icon that automatically adapts to
  Light and Dark appearances.

### Install the prebuilt app

A compiled, ready-to-use copy is included at `dist/FinderUtil.app`. You do not
need Xcode to use it. The prebuilt app is a Universal Binary that supports both
Intel and Apple Silicon Macs.

You can also download [FinderUtil 1.4 build 9](dist/FinderUtil-1.4-build9.zip),
extract it, and install the included app.

1. Copy `dist/FinderUtil.app` to the Applications folder and open it once.
2. Click **Manage Finder Extensions** and enable **FinderUtil**.
3. In Finder, choose **View → Customize Toolbar…**.
4. Drag **Open Terminal Here** beside the current folder name.
5. Click the toolbar icon, then choose **Go Parent Folder**, **Open in Terminal**,
   or **Copy Path**.

On first use of **Go Parent Folder**, allow FinderUtil to control Finder when
macOS asks. If access was denied, enable Finder under **System Settings → Privacy
& Security → Automation → FinderUtil**.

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

- **Go Parent Folder**：让当前 Finder 窗口返回上一级目录。
- **Open in Terminal**：打开系统 Terminal，并自动进入当前 Finder 目录。
- **Copy Path**：选中文件或文件夹时复制所选项目的完整路径；多选时每行一个
  路径；未选中项目时复制当前 Finder 目录的路径。
- 工具栏采用 macOS 原生模板图标，自动适配浅色和深色外观。

### 直接安装已编译版本

`dist/FinderUtil.app` 是已经编译好的通用版本（Universal Binary），同时支持
Intel 和 Apple 芯片 Mac，直接安装即可，不需要 Xcode。

也可以下载 [FinderUtil 1.4 build 9](dist/FinderUtil-1.4-build9.zip)，解压后安装
其中的应用。

1. 将 `dist/FinderUtil.app` 复制到“应用程序”文件夹，然后打开一次。
2. 点击 **Manage Finder Extensions**，在系统设置中启用 **FinderUtil**。
3. 打开 Finder，选择菜单栏的“显示 → 自定工具栏…”。
4. 将 **Open Terminal Here** 图标拖到 Finder 顶部工具栏，建议放在当前目录
   名称旁边。
5. 点击工具栏图标，然后选择 **Go Parent Folder**、**Open in Terminal** 或
   **Copy Path**。

首次使用 **Go Parent Folder** 时，请在 macOS 提示中允许 FinderUtil 控制 Finder。
如果之前拒绝了权限，可前往“系统设置 → 隐私与安全性 → 自动化 → FinderUtil”
开启 Finder 权限。

如果更新版本后扩展没有立即生效，请先关闭旧扩展、替换应用，然后重新启用扩展
并重启 Finder。

### 从源码构建

运行 `./build.sh`；也可以使用 Xcode 打开 `FinderUtil.xcodeproj`，选择 Release
配置进行构建。构建完成的应用位于 `dist/FinderUtil.app`。

### 系统要求

- macOS 13.0 或更高版本
- 只有从源码构建时才需要 Xcode 15 或更高版本
