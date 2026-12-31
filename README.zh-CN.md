# Editroom 中文版

![既有中文版界面示意](docs/editroom-zh-ui.png)

*旧版界面示意；本次更新保留相同剪辑工作流。*

这是基于 [Editroom 1.7.2](https://github.com/robbietilton/Editroom/releases/tag/v1.7.2) 的非官方简体中文源码版本。原项目采用 [MIT 许可证](LICENSE)。

已覆盖主菜单、主界面工具栏、素材库和空状态、预览、时间线、检查器中常用的效果与参数、导入导出、设置和部分 AI 剪辑界面。未翻译的文字仍显示英文。项目格式、剪辑操作、AI 连接机制未变。中文界面和中文语音识别是两套独立设置。

## 下载与安装

[下载 Editroom 中文版 v0.2.0（Apple 芯片 Mac）](https://github.com/988hj7tczd-oss/Editroom-zh/releases/tag/v0.2.0)。打开 DMG，将「Editroom 中文版」拖到「应用程序」。中文版可以与原版共存，使用独立设置目录，不会自动更新到原版。

上游应用版本为 1.7.2；v0.2.0 是本中文版的发布编号。上游最低系统版本为 macOS 14，本次安装包在 macOS 27.2.1 的 Apple 芯片 Mac 上验收，不支持 Intel Mac。安装包只有本地临时签名（ad-hoc），未经过 Apple 公证。

## 从源码构建

标准构建请用 Xcode 打开 `Editroom.xcodeproj`，选择 `Editroom` 方案。测试时可在方案运行选项中选择简体中文。

这个发布版使用命令行工具（macOS 27.2 SDK）在 Apple 芯片 Mac 上本机构建。安装 Python 3 后，先下载上游 [v1.7.2 官方 DMG](https://github.com/robbietilton/Editroom/releases/tag/v1.7.2)，然后运行：

```sh
./scripts/build-zh-clt.sh "/path/to/official-editroom.dmg" ./zh-local-output
```

脚本校验官方镜像，只借用官方已编译的图标、媒体资源及 FFmpeg，不复用上游主程序。中文版主程序由源码重新编译，构建补丁禁用上游更新、隔离设置，并适配命令行工具。可使用官网下载的 FFmpeg 9.1 源码压缩包生成与发行格式相同的安装盘：

```sh
./scripts/package-zh-dmg.sh "./zh-local-output/Editroom 中文版.app" "/path/to/ffmpeg-9.1.tar.xz" ./zh-release-output
```

不同构建环境的签名和输出字节可以不同。中文版与官方版使用同一默认本地 MCP 端口，使用 MCP 时请不要同时运行两个版本。安装盘同时附有上游 MIT 许可，以及 FFmpeg 9.1 的 LGPL 2.1 许可、完整对应源码和构建脚本。

## 翻译验收

运行 `python3 scripts/check-zh-localization.py` 核对翻译目录、参数占位符和源码中的显式查找键；使用 `--report` 列出需要人工复核的界面字面量。静态扫描不能代替视觉验收。

保留原样的内容包括专有名称、快捷键、文件格式、项目和素材原文、AI 生成结果，以及由 macOS 或外部模型服务返回的提示。
