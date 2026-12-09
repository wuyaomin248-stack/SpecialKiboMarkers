# 来源、署名与许可

## 上游

- 项目：[CabbirdAP/Cabbird](https://github.com/CabbirdAP/Cabbird)。
- 基线：[v1.2.1](https://github.com/CabbirdAP/Cabbird/tree/v1.2.1)，对应提交 `5c2ba567dcec10229d65e5d1e0348dda387e5c87`。
- 插件原始路径：`plugins/SpecialKiboMarkers/`。
- 公开 SDK 原始路径：`include/cabbird/sdk/`；本仓库以原始文件字节收录至 `sdk/include/cabbird/sdk/`。
- 上游插件清单声明的作者为 **Cabbird**、许可证为 **AGPL-3.0-only**；本仓库保留这两项及插件 ID。

## 本地修改与独立发布

本仓库由 `wuyaomin248-stack` 于 **2026-12-07** 整理发布，不是 Cabbird 上游官方 Release；**2026-12-09** 更新清理恢复源码与使用说明。

当前 `main` 源码为 `1.0.4+local.cleanup.1`，GitHub 正式安装包仍为 `1.0.3-reference.1`。本次源码修复清理失败导致扫描永久禁用，增加手动“重试清理”，在资源释放成功后发布停止或切图结果并保留进度，附可执行恢复回归。保留原有 F9/按钮按需扫描、原生特殊目标计数、坐标缺失反馈及未知不当零的行为，启用、切图和失败均不自动扫描。韩服 Nexon 宿主 Profile 尚待同版样本验证，不属于本次清理修复的已实现范围。

相对上游基线，已有修改涉及 `plugin.cpp`、`map_scan.cpp`、`map_scan.hpp`、`manifest.json` 和 `locales/zh-CN.json`。`map_scan_geometry.hpp`、`map_scan_packet.hpp`、`profile/compatibility.profile.json` 及 28 份公开 SDK 头文件保留上游原始字节。首次整理新增独立构建入口、使用文档和免责声明；本次本地修复继续更新上述扫描与结果呈现文件，未将游戏声明、完整 dump 或私有研究数据并入本仓库。

## 分发范围

本仓库仅收录该插件对应源码、所需公开 SDK 头文件及文档。下载包包含插件 DLL、清单、本地化和兼容资料，不附带游戏客户端、游戏资源、游戏完整 dump、Cabbird 宿主二进制或个人配置。插件通过宿主服务使用 UI、Hook、JSON 等能力，没有将 Cabbird 宿主的第三方实现打包进本仓库。

## 许可

本仓库沿用 **AGPL-3.0-only**；根目录 [LICENSE](LICENSE) 为上游许可证全文的未修改副本。再分发或修改时应保留来源、版权和许可声明，并履行该许可证中适用的对应源码等义务。

Windows、Microsoft Visual C++、Unity、IL2CPP 及《蓝色星原：旅谣》等名称归各自权利人所有。免责声明见 [DISCLAIMER.md](DISCLAIMER.md)，它不替代开源许可。
