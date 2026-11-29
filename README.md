# 无线麦 SayAll

[English](README.en.md)

## 关于本仓库（衍生版声明）


<img width="117" height="465" alt="ok" src="https://github.com/user-attachments/assets/9705b7a4-d867-49e8-9f43-e8a45a6c3a5f" />




本仓库是基于 [HD838A/remote-mic-app（无线麦 SayAll）](https://github.com/HD838A/remote-mic-app) 的**个人衍生分支**，专门用于支持**初代小米蓝牙语音遥控器（Dialog DA14580 平台，HID 厂商 0x2717 / 产品 0x32B2）**。

感谢原作者 HD838A 提供的全部开源代码、构建/打包/测试体系与文档，本分支才得以在较短时间内完成机型适配。主要改动包括：

- 仅保留初代遥控器（DA14580）的支持，移除二代（RC001 / RC003）型号识别、ATVV 蓝牙语音通道及对应测试；
- 初代遥控器没有 BLE 语音通道，语音收音改走 Mac 内置麦克风；
- 按键布局、真机图与映射画布锚点按初代实机照片重新标定（无 Menu / TV 键）；
- App 图标更换为本分支自有的图标，不再使用原项目 Logo（原 Logo 为专有品牌资产，见 [LOGO-LICENSE.md](LOGO-LICENSE.md)）。

本分支的软件代码与原仓库一致，按 `GPL-3.0-only` 许可发布；第三方组件归属见 [COPYRIGHT.md](COPYRIGHT.md) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

## 原项目资源

本衍生版不再复制原项目的营销文案、教程、视频与下载页面。如需完整说明与资源，请直接访问原项目：

- 原项目仓库（含完整 README、教程与发布）：[HD838A/remote-mic-app](https://github.com/HD838A/remote-mic-app)
- 官网：[sayall.app](https://sayall.app/)（[配置教程](https://sayall.app/tutorial/)）
