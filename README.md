# SpecialKiboMarkers · 特殊奇波扫描

《蓝色星原：旅谣》的 Cabbird 插件：按 **F9** 或点击 **扫描一次**，扫描当前地图，用游戏原生引导图标显示已识别的特殊奇波。

[下载安装包](https://github.com/wuyaomin248-stack/SpecialKiboMarkers/releases/latest) · [来源与许可](NOTICE.md) · [免责声明](DISCLAIMER.md)

**版本区别：** `main` 源码已更新至 `1.0.4+local.cleanup.1`，包含清理失败恢复修复；正式安装包仍为 [v1.0.3-reference.1](https://github.com/wuyaomin248-stack/SpecialKiboMarkers/releases/tag/v1.0.3-reference.1)。需要 1.0.4 时，按下方步骤从源码构建，本次源码更新未发布新安装包。

## 安装

1. 准备 Windows x64、能识别当前游戏客户端的 [Cabbird](https://github.com/CabbirdAP/Cabbird/releases/latest) 和 [Microsoft Visual C++ x64 运行库](https://aka.ms/vs/17/release/vc_redist.x64.exe)。
2. 下载上方正式安装包，或使用下方构建得到的 `out/SpecialKiboMarkers/`。正常退出游戏后，将整个 `SpecialKiboMarkers` 文件夹放入 `Cabbird/plugins/`，替换同名插件，保留两个子目录：

```text
Cabbird/plugins/SpecialKiboMarkers/
  plugin.dll
  manifest.json
  locales/zh-CN.json
  profile/compatibility.profile.json
```

3. 启动并进入地图，按 **Insert** 打开 Cabbird，在 **插件 → 已安装** 中启用 **特殊奇波标记**。

## 使用

| 操作或状态 | 怎么做 |
|---|---|
| 扫描当前地图 | 等角色加载完成，按 **F9** 或点 **扫描一次** |
| 停止本轮 | 点 **停止**，等待清理完成 |
| 再次扫描 | 完成、停止或失败后，再按 F9；切图后按需重扫 |
| F9 被占用 | 直接点 **扫描一次**；关闭插件窗口后 F9 仍可用 |
| **重试清理**（1.0.4） | 点该按钮，清理成功后再扫描；尚未完成时保留资源并阻止新扫描 |
| 部分完成／缺少坐标 | 查看缺失点数，等地图加载后重扫；全部坐标不可用时显示失败原因 |

启用、进图、切图或失败后均不会自动扫描，扫描中重复按键不会追加任务。1.0.4 修复了清理临时失败后扫描被永久禁用的问题；停止和切图在清理完成后才显示结束，并保留本轮进度。

**区域进度不是奇波数量。** “当前原生特殊目标”表示游戏 HUD 已记录的目标条目；读取失败时不显示数量。扫描完成不代表全图没有遗漏、服务端已接受全部请求或必定出现特殊／闪光奇波。

## 客户端兼容

- 宿主需先通过当前客户端的 Unity Profile 校验，再运行插件；`ap-*` 清单匹配不等于各区服均已实测。
- **Nexon 韩服仍待适配**，跟进 [Issue #1](https://github.com/wuyaomin248-stack/SpecialKiboMarkers/issues/1)。宿主报 `prologue mismatch` 时，按该 Issue 提供日志和 `GameAssembly.dll` 指纹；1.0.4 的清理修复不包含韩服宿主 Profile。

## 从源码构建

需要 Windows x64、Visual Studio 2022 C++ 工具链和 Windows SDK。仓库已附公开 SDK 头文件，不需要游戏文件或宿主完整源码。

下载或克隆本仓库的 `main`，在 PowerShell 中进入仓库目录运行；脚本会优先使用当前 `cl.exe`，否则通过 Visual Studio Installer 自动定位 x64 工具链：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Test
```

也可指定现有工具链：

```powershell
.\build.ps1 -VCToolsInstallDir 'C:\path\to\VC\Tools\MSVC\14.xx.xxxxx' -WindowsSdkDir 'C:\Program Files (x86)\Windows Kits\10' -WindowsSdkVersion '10.0.xxxxx.0' -Test
```

构建结果位于 `out/SpecialKiboMarkers/`，按上方安装步骤复制整个文件夹。`-Test` 额外运行清理恢复回归；省略它则只构建插件。编译使用 `/W4 /WX`，编译或测试失败时以非零状态退出。

## 验证范围

1.0.4 的 23 条清理恢复检查、原有 53 条扫描／报文回归和 6 组 33 条原生目标合同检查通过；构建包及实际安装包各 272 项校验通过，包含 28 键本地化、Profile schema、x64／空 TLS／真实 DLL ABI。完整源码包独立重建 DLL 与本机安装逐字节一致。

基于 Cabbird v1.5.1 公开 SDK；本机 Cabbird 1.3.0 已确认包识别，原关闭状态保留。真实 F9 输入、特殊目标图标、服务端接受情况及各区服兼容性仍需分别实测，不以离线检查或包识别代替游戏内结果。

## 来源与声明

基于 [CabbirdAP/Cabbird v1.5.1](https://github.com/CabbirdAP/Cabbird/tree/v1.5.1) 的独立非官方修改版，与游戏开发商、发行商及 Cabbird 上游维护者无官方合作或背书关系。插件会读取和修改游戏进程；扫描时临时替换当前玩家状态上报中的位置，可能受服务端校验、更新及反作弊影响。完整说明见 [免责声明](DISCLAIMER.md)。

源码沿用 **AGPL-3.0-only**，保留上游署名与许可，见 [NOTICE.md](NOTICE.md) 和 [LICENSE](LICENSE)。
