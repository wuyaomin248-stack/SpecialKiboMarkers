# SpecialKiboMarkers · 特殊奇波扫描

《蓝色星原：旅谣》的 Cabbird 插件：按 **F9** 或点击 **扫描一次**，扫描当前地图，并沿用游戏原生引导图标显示游戏已识别的特殊奇波。

[下载安装包](https://github.com/wuyaomin248-stack/SpecialKiboMarkers/releases/latest) · [免责声明](DISCLAIMER.md) · [来源与许可](NOTICE.md)

## 功能

- 手动触发一轮扫描；启用插件、进入或切换地图时不会自动扫描，失败后也不会自动重试。
- 窗口显示准备、区域进度、暂停、完整或部分完成，以及失败原因，扫描过程中可点击 **停止**。
- 显示当前原生引导已记录的特殊目标数量；取数失败时不显示数量，不把未知写成零。
- 坐标缺失的敌人点单独计数；所有坐标均不可用时明确报错，部分缺失时显示“部分完成”。
- 同一地图完成、停止或失败后，可再次手动扫描；扫描中重复按键不追加任务。
- F9 被占用时仍可点击按钮；关闭插件窗口后 F9 仍可用。
- 扩大原生特殊奇波提示范围，停用时尝试恢复原值并释放本轮 Hook 与对象句柄。

**进度里的区域数不是奇波数量。** 扫描完成表示计划区域处理结束，是否出现目标仍取决于游戏实际下发的数据；不承诺必出特殊奇波或必定闪光。

## 安装与使用

1. 安装 [Cabbird v1.2.1](https://github.com/CabbirdAP/Cabbird/releases/tag/v1.2.1)，准备 Windows x64 和 [Microsoft Visual C++ x64 运行库](https://aka.ms/vs/17/release/vc_redist.x64.exe)。
2. 下载 [SpecialKiboMarkers-1.0.3-reference.1-windows-x64.zip](https://github.com/wuyaomin248-stack/SpecialKiboMarkers/releases/download/v1.0.3-reference.1/SpecialKiboMarkers-1.0.3-reference.1-windows-x64.zip)。正常退出游戏后，将压缩包中的 `SpecialKiboMarkers` 文件夹复制到 `Cabbird/plugins/`，替换已有同名插件。
3. 确认目录结构如下，保留本地化和兼容资料两个子目录，不要只复制 DLL：

```text
Cabbird/plugins/SpecialKiboMarkers/
  plugin.dll
  manifest.json
  locales/zh-CN.json
  profile/compatibility.profile.json
```

4. 正常启动并进入地图，按 `Insert` 打开 Cabbird，在 **插件 → 已安装** 中启用 **特殊奇波标记**。
5. 等角色加载完成，按 **F9** 或点击 **扫描一次**。切换地图后，需要时重新扫描；失败原因显示在窗口中。

## 版本与验证范围

- 插件版本为 `1.0.3+local.reference.1`，GitHub 标签和附件名使用 `v1.0.3-reference.1` / `1.0.3-reference.1`。
- 本版增加原生目标计数、坐标缺失反馈，并修复清理前提前完成、空标记管理器误报成功和切图错误优先级。
- 基于 Cabbird `v1.2.1` 的公开 SDK 与内置 SpecialKiboMarkers，包含本地手动扫描改动，具体来源见 [NOTICE.md](NOTICE.md)。
- Windows x64，C++20，Cabbird 纯 C ABI v1。游戏更新后，元数据或兼容资料失配会导致功能不可用；`ap-*` 清单匹配不等于每个客户端均已实测。
- 严格编译、原有 53 项回归、新增 6 组检查（33 条断言）及 255 项包校验通过，涵盖本地化、Profile schema、PE 和实际 DLL ABI；原 PowerShell 7 门禁因环境缺失，采用 Python 等价校验。
- 本次发布未操作游戏；真实 F9 输入、特殊目标图标正例、服务端接受情况及各区服兼容性未在本次发布中重新实测。

## 从源码构建

需要 **Windows x64、Visual Studio 2022 C++ 工具链和 Windows SDK**。源码仓库已附带上游公开 SDK 头文件，不需要游戏文件或整个宿主源码。

在 **Developer PowerShell for VS 2022（x64）** 中运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

也可指定已有工具链目录：

```powershell
.\build.ps1 -VCToolsInstallDir 'C:\path\to\VC\Tools\MSVC\14.xx.xxxxx' -WindowsSdkDir 'C:\Program Files (x86)\Windows Kits\10' -WindowsSdkVersion '10.0.xxxxx.0'
```

结果位于 `out/SpecialKiboMarkers/`。构建使用 `/W4 /WX`，遇到编译或打包错误立即失败；生成物不进入 Git。

## 免责声明

这是独立整理的非官方修改版，与游戏开发商、发行商及 Cabbird 上游维护者不存在官方合作或背书关系。

插件会读取和修改游戏进程中的数据；扫描会临时替换当前玩家状态上报中的位置，并请求游戏更新。它不只是离线地图查看器，可能受到服务端校验、游戏更新和反作弊措施影响，存在崩溃、断线、回档、账号限制或封禁等风险，不保证使用安全、效果或持续兼容。

使用者应自行确认适用法律、游戏协议和使用环境，并承担使用、修改及再分发造成的后果。源码和二进制按现状提供，在适用法律允许范围内不作担保；法律规定不得排除的责任不受本声明影响。完整说明见 [DISCLAIMER.md](DISCLAIMER.md)。

源码按 **AGPL-3.0-only** 分发，保留上游署名与许可。免责声明不替代或削减 [LICENSE](LICENSE) 赋予的权利及对应义务。
