<p align="left"><img src="docs/readme-icon.png" width="108" alt="Editroom 图标"></p>

# Editroom 中文版

一款免费的开源 Mac 剪辑工具。你可以自己在时间线上剪，也可以让 AI 根据指令修改已有素材，然后预览和撤销。

**[下载 v0.2.0（Apple 芯片 Mac）](https://github.com/988hj7tczd-oss/Editroom-zh/releases/tag/v0.2.0)** · [构建与验收说明](README.zh-CN.md) · [上游英文项目](https://github.com/robbietilton/Editroom)

![既有中文版界面示意](docs/editroom-zh-ui.png)

*旧版界面示意；本次更新保留相同剪辑工作流。*

这是基于上游 **Editroom 1.7.2** 的非官方简体中文分叉。v0.2.0 是中文版的发布编号。此版包含 811 条中文资源，覆盖菜单、素材库、预览、时间线、检查器、导出、AI 设置及常见错误提示。

## 本次更新

- 跟进上游 1.7.2：窄窗口播放控制、播放速度、合并片段、录音轨选择、破损首帧导出及循环预览边缘闪烁修复。
- 保留中文版独立应用标识与设置目录，不连上游自动更新源。
- 隔离候选完成 147 项合成素材自检与实际编辑工作流；不包含第三方 AI 登录验收。

## 能做什么

| 功能 | 实际用途 |
| --- | --- |
| 时间线剪辑 | 分割片段、移除空隙、分离音频、定格或倒放。视频、音频和文字可以分轨处理。 |
| 调色和转场 | 用 LUT（调色预设）调整画面，微调曝光、白平衡和对比度；也支持淡入淡出、变速和擦除转场。 |
| 音频处理 | 按音乐节拍剪辑，调整各轨电平，使用均衡器和人声隔离。 |
| 查找素材 | 按转写内容找口播，也能用素材画面内容搜索片段。 |
| 导出 | 同一个工程可以导出横屏、竖屏或方形；可设置成片响度。 |

## 怎么用 AI 剪辑

导入一段视频并拖到时间线，点 **「AI 剪辑」**，选择已经登录的 ChatGPT／Codex 或其他受支持的服务。先试一句：「删掉开头 3 秒，其他不动。」看时间线是否按预期变化，再选择保留或撤销。

内置 AI 不提供自定义 API Key 输入框。想让外部 Agent 操作时间线，可在 **设置 → AI 剪辑**中查看 MCP（模型上下文协议）连接入口。苹果本地模式需要支持 Apple Intelligence 的系统与设备。中文菜单、中文语音转写和 AI 返回文字是不同功能；此版没有承诺第三方 AI 输出全部中文。

## 下载和安装

1. 打开 [v0.2.0 发布页](https://github.com/988hj7tczd-oss/Editroom-zh/releases/tag/v0.2.0)，下载 `Editroom-ZH-v0.2.0-macOS-arm64.dmg`。
2. 打开 DMG，把 **「Editroom 中文版」** 拖进「应用程序」。安装时**不需要 Xcode**，也不会覆盖官方英文版。
3. 可以用发布页的 `SHA256SUMS.txt` 检查下载文件。安装包未经过 Apple 公证，macOS 首次打开时可能给出提示。不要关闭系统安全保护。

安装包面向 **Apple 芯片 Mac**，不支持 Intel Mac。本次在 macOS 27.2.1 上验证了导入、预览、保存工程和 MP4 导出。其他系统版本及第三方 AI 联机剪辑未逐一验收。中文版与官方版使用同一默认本地 MCP 端口；如需 MCP 连接，请不要同时运行两个版本。

## 源码与许可

- 从源码构建、验证简体中文资源：[构建与验收说明](README.zh-CN.md)。
- 上游由 [Robbie Tilton / Wonder Assembly](https://github.com/robbietilton/Editroom) 开发，源码保留 [MIT 许可证](LICENSE)。
- 安装包内附 FFmpeg 9.1 对应源码和 LGPL 2.1 许可；构建选项见 [FFmpeg 说明](Vendor/ffmpeg/README.md)。
