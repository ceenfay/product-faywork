# FayWork 与 Claude-Cage 能力对比

FayWork 在 Antumi 工作台中选择运行环境。Desktop 和 Code 共用 AVM 管理的持久虚拟机。Cage 同时提供完整工作台和远程轻量客户端。比较时先确认程序在哪台系统上运行、数据落在哪里、谁控制出站连接。

## 当前基准

**2026-12-21** 复核。下列源码链接固定到具体提交。FayWork 版本的前三段跟随上游，第四段为本项目的修订号。App 通过锁文件使用已发布的 AVM。总库的 `res` 只供阅读，检出位置可以早于对比版本。

| 产品 | 分支 | 版本与证据 | 已核对提交 |
| --- | --- | --- | --- |
| FayWork App | `src/app` · `ceen` | [0.23.2.6](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6) · [联合验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50725020832) | [f3a34847](https://github.com/ceenfay/product-faywork-app/commit/f3a34847bc2dddc91992b479d07cbdecb6b19623) |
| FayWork AVM | `src/avm` · `ceen` | [0.3.2.93](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.93) · [版本锁](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/avm.lock.json) | [37961756](https://github.com/ceenfay/product-faywork-avm/commit/37961756f9eac2b59e8a0c88e16deddcddc6d7da) |
| Claude-Cage | `res/cage` · `main` | [源码 0.2.8-rc](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/VERSION) · [网络指南](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/network.md) | [9d3c52fd](https://github.com/Lee-xeo/Claude-Cage/commit/9d3c52fd95e89740824fb30435f11e6b209f8859) |

## 按场景比较

| 场景 | 变化和还要核实的部分 |
| --- | --- |
| [01　虚拟机与生命周期](01-vm-lifecycle.md) | 两端共用引擎，可选盘、迁盘和恢复。区分复制磁盘、升级旧 VM 和恢复授权。 |
| [02　环境隔离与共享](02-isolation.md) | 可授权宿主项目读写。共享原件、复制文件、控制浏览器分别授权。补充 Windows 移动共享目录的差异。 |
| [03　网络与代理](03-network.md) | 每台 VM 绑定固定节点，透明转发和出口地区复检由宿主执行。核对节点格式、VPN 接口选择、出口查询与私网授权的差异。 |
| [04　Agent 与工作台](04-agents-and-workbench.md) | 保留 Antumi 原有任务、插件、技能和 MCP。命令行可以独立进入普通账号终端。 |
| [05　技术来源与接入边界](05-architecture.md) | App 管当前查看环境，AVM 管虚拟机。跟踪三个上游时按职责核对接口、依赖与交付。区分 Android 升级、SSH、本地通知、推送和浏览器输入的实测结果。 |
| [06　验收进度](06-priorities.md) | 分开记录源码、实机、安装、第三方登录和 npm 分发的证据。 |
| [07　浏览器空间与接管](07-browser-collaboration.md) | 本机与各台 VM 独立登录，同一空间只有一个操作者。普通 SSH 和 WSL 沿用原浏览器连接方式。 |

[Cage 累计变化](https://github.com/Lee-xeo/Claude-Cage/compare/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024...9d3c52fd95e89740824fb30435f11e6b209f8859)涵盖轻量客户端、文件传输、环境出口和浏览器。[本次增量](https://github.com/Lee-xeo/Claude-Cage/compare/4326cb832203402851b2bc578fe367421a5caee9...9d3c52fd95e89740824fb30435f11e6b209f8859)重点核对按来源映射节点地址、关闭业务外网时更新组件，Firefox 153 ESR 的账号历史与输入法，以及 [Claude 账号换绑与历史交接](04-agents-and-workbench.md)。[后续 38 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/402344a66fd5ddad14dec8efb5f6fe334b0eb950...55bde8c9657abc778e9946efbc5e3c2c15b43a2d)又改动了浏览器入口、窗口和后台画面、项目与文件请求、终端断线续接。[0.2.7 的 14 个后续提交](https://github.com/Lee-xeo/Claude-Cage/compare/55bde8c9657abc778e9946efbc5e3c2c15b43a2d...ec73a55750ccb5d194fabb3e1ea0e0475291984f)涉及节点导入、WSL 项目路径、Windows 键盘和 Mac 防休眠。[首次绑定浏览器的调整](https://github.com/Lee-xeo/Claude-Cage/pull/1845)覆盖主动添加和自动发现账号。Cage 一侧采用源码和官方说明，未单独运行 Cage。FayWork 的实现和验证链接需要相应私库访问权限。

FayWork 补充了[无法读取宿主地址时的断网保护](03-network.md#如何处理出口变化)，包括 [46 项 Linux 隔离测试](https://github.com/ceenfay/product-faywork-avm/actions/runs/50610499343/job/156165566762)。

[随后 9 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/fd9e47c0f43c9d582d4cef1d80ec8522f3418b96...a1fc5a0240b22e2ae890c81640a9a8f5d465d110)涉及 Windows 项目目录句柄、终端和项目菜单、粘贴内容后的会话标题。版本文件仍为 0.2.7。

[后续两次提交](https://github.com/Lee-xeo/Claude-Cage/compare/a1fc5a0240b22e2ae890c81640a9a8f5d465d110...9426f2d219b364cd169c83b48a1e610a80e47721)调整客体会话测试。等脚本真正开始运行后再断开连接，避免把握手时的中断误判为运行中断。程序行为与能力对比不变。

[后续 4 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/9426f2d219b364cd169c83b48a1e610a80e47721...ee36e7970b3a567e94e89f2b094440a6f2e4ab25)统一了工作台与命令行的默认 Claude 账号，调整公共链接的浏览器选择和授权后返回终端的条件。见[账号选择](04-agents-and-workbench.md#终端与工作台如何选择账号)和[授权与输入焦点](07-browser-collaboration.md#窗口切换时的授权与粘贴)。Cage 仍为 0.2.7。

从 `ee36e797` 到 `368121e6` 的 14 个提交覆盖 Cage #1878 至 #1881。[上游对比](https://github.com/Lee-xeo/Claude-Cage/compare/ee36e7970b3a567e94e89f2b094440a6f2e4ab25...368121e6b49127c3c0f171f75217df87687f9c5a)可查 Firefox 滚轮和崩溃恢复、浏览器应用下载源、软件包安装环境以及版本更新。新增应用源的审核范围见[环境隔离](02-isolation.md#浏览器安装和授权分开核对)。浏览器启动行为见[空间与接管](07-browser-collaboration.md#浏览器启动和恢复)。FayWork 同期复核节点授权、迁盘、项目共享、同用户隔离以及安装包。

从 `368121e6` 到 `42d0afb0` 的 [16 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/368121e6b49127c3c0f171f75217df87687f9c5a...42d0afb0a8814f1a976e8ada5280c4c27b219313)补充了[出口地区冲突诊断](03-network.md#选择网卡和查询地区)、[工作台会话和快捷键](04-agents-and-workbench.md#远程输入与会话恢复)以及[多窗口更新检查](05-architecture.md#版本与升级)。Cage 版本文件仍为 0.2.8-rc。本轮未发现 VM 创建、项目挂载、备份格式或浏览器空间权限发生变化。

从 `42d0afb0` 到 `9d3c52fd` 的 [8 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/42d0afb0a8814f1a976e8ada5280c4c27b219313...9d3c52fd95e89740824fb30435f11e6b209f8859)增加了 [Android 任务通知](04-agents-and-workbench.md#手机提醒与审批)，修正了 [Mac 上手选 VPN 的识别](03-network.md#选择网卡和查询地区)，并调整出口探测测试的计时起点。版本仍为 0.2.8-rc。复核了网络、手机与工作台代码，未见磁盘、项目权限或浏览器空间控制变化。

本次重点核对[恢复前后换盘](01-vm-lifecycle.md#恢复时怎样识别换盘)、[克隆中断和重试](01-vm-lifecycle.md#克隆中断时如何处理)、[私网身份的保留和清理](03-network.md#私网授权)、[新旧引擎共用清单](05-architecture.md#不同版本共用同一组虚拟机)及 [Windows 自选安装目录](05-architecture.md#安装和启动)。另查 Linux 双机拼音输入、便携版挂载和各平台的验证范围，见[分项验收](06-priorities.md)。

**已发布与开发中。** 0.23.2.6 的[七个安装包](05-architecture.md#安装和启动)已发布，锁定 AVM 0.3.2.93。[选择中断](04-agents-and-workbench.md#选择中断后先核对目标)、[迁盘确认前换目录](01-vm-lifecycle.md#存储故障复验)、[停机超时](01-vm-lifecycle.md#怎样创建和切换)和[中断临时文件](01-vm-lifecycle.md#快照和备份创建中断)仍有已知风险。[图标 B 方案](05-architecture.md#同步上游时的许可和品牌)属于 0.23.2.7 的本地开发，未包含在这次预发布中。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

FayWork 在 Antumi 工作台里管理多台持久虚拟机，Cage 把 Claude 工具、浏览器和受管代理放在同一套环境管理流程中。两边都能运行多个本地环境，区别在于如何管理它们、数据落在哪里，以及如何约束联网路径。

## 按问题查对比

| 想了解什么 | 当前主要差异 | 双方更新时重点看 |
| --- | --- | --- |
| [01　虚拟机与生命周期](01-vm-lifecycle.md) | FayWork 可设容量。Cage 完整版还可指定位置、停机迁盘与恢复 | 宿主要求、安装签名、引擎、资源、磁盘、升级和故障恢复 |
| [02　环境隔离与共享](02-isolation.md) | FayWork 默认无项目挂载，浏览器在宿主。Cage 支持项目读写挂载，浏览器在 VM 内 | 工作账号、共享目录、浏览器会话、凭据和下载文件 |
| [03　网络与代理](03-network.md) | FayWork 现有端点限制待升级，目标为仅代理联网、锁定节点 IP 并核验两家共同支持的出口地区 | 首次联网、透明转发、DNS、节点切换和断线阻断 |
| [04　Agent 与工作台](04-agents-and-workbench.md) | FayWork 沿用 Antumi 的任务与扩展体系。Cage 围绕 Claude 账号、终端与插件组织工作 | 后端、技能、插件、MCP、审批和手机端 |
| [05　技术来源与接入边界](05-architecture.md) | FayWork 复用 Antumi 的 SSH 部署。Cage 完整版支持本地 VM，另有轻量 SSH 客户端 | 上游合入、依赖替换、连接生命周期和窗口归属 |
| [06　能力差距与验收建议](06-priorities.md) | 已明确选盘、迁盘、主项目读写挂载、代理节点锁定和浏览器协作目标 | 维护已交付项、实际证据、未覆盖场景与优先级建议 |
| [07　浏览器与人机协作](07-browser-collaboration.md) | 当前浏览器在宿主。目标为每台 VM 独立运行浏览器，多空间可并行，同一空间只有一个操作者。本机在评估真实 Ego Lite 和内置 Chromium | 总览与工作台切换、登录归属、空间授权、旁观动效、接管及后台运行 |

## 对比基准

上次核对日期为 **2026-12-17**。此表记录已逐项审阅的代码。Cage 的 `VERSION` 在多次提交之间可能保持不变，按提交判断是否需要复核。

| 产品 | 跟踪分支 | 版本与范围 | 已核对提交 |
| --- | --- | --- | --- |
| FayWork App | `src/app` · `ceen` | [v0.23.2.3 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.3) | [cd184566](https://github.com/ceenfay/product-faywork-app/commit/cd1845665ef6f02138afb13f640808ebaca60243) |
| Claude-Cage | `res/cage` · `main` | [源码版本 0.2.6](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/VERSION) | [4dcedab2](https://github.com/Lee-xeo/Claude-Cage/commit/4dcedab296423102b83c7cd9737497b8739bf45d) |

- 范围以本地 VM 为主。普通 SSH、WSL、云端容器和手机端只在相关场景中比较。Cage 一侧依据对应提交的官方文档和实现，未在本轮独立运行 Cage。
- FayWork 一侧区分源码实现、[历次桌面双 VM 验收](../../README.md#验收进度)和[本版安装包抽测](https://github.com/ceenfay/product-faywork-app/actions/runs/49755618511)。此前测试的通过范围不会自动扩大到新版本。部分证据需要 App 仓库访问权限。
- 表中的“未提供”仅指该版本和所述入口。“待验证”表示缺少对应实测。第 06、07 篇中的目标和建议不代表已实现或已承诺发布。
- 总库固定的子模块、本地检出和上游分支可能各不相同。这里按已核对提交引用证据，更新文档不要求切换或提交用户本地的参考库。

</details>

## 每次更新怎么核对

从总库根目录运行下面的只读检查。需要 Git、网络和三个仓库的读取权限。

```sh
sh tools/check.sh
```

[检查脚本](../../tools/check.sh)只读取当前基准中的三条提交链接，查询三个远端分支。有变化时输出从基准到新提交的 GitHub 对比链接。退出码 `0` 表示三条分支均与基准一致，`1` 表示有新差异待审阅，`2` 表示有基准或远端无法核实。它不切换分支、不改子模块、不自动改写结论。

1. **确定范围。** 每次 App 或 AVM 更新、合入上游、发布或同步 Cage 时检查三条分支。对尚未推送的本地改动，另查相应仓库的 `git status` 和相对基准的差异。发布文件或实测结果有变化时，即使提交相同也要复核。
2. **读实际变化。** 用对比链接检查提交和文件，按目录表定位受影响的主题。部署、权限、浏览器和代理的改动常跨多个主题。遇到历史重写或大范围变更时，直接对照两份源码核实。
3. **写回原文。** 更新对应表格、限制、验证范围和固定提交的证据链接。若差距已缩小，同步修改第 06 篇和本页摘要。不要只替换版本号，也不要把尚未测试的能力标为通过。
4. **记录本轮结论。** 全部核对后更新上表日期、版本和提交，在下表顶部追加一行。结论不变也记下核对过的范围。无法读取某一侧时保留该侧原基准并注明待核实。提交前检查链接，再运行一次只读检查。

## 更新记录

| 日期 | FayWork | Cage | 复核结论 |
| --- | --- | --- | --- |
| 2026-12-21 | App `f3a34847` · AVM `37961756` | `9d3c52fd` | 复核四段版本、引擎拆分、[迁盘与克隆](01-vm-lifecycle.md)、[代理和私网](03-network.md)、[安装及升级](05-architecture.md)、[浏览器空间](07-browser-collaboration.md)。对照 Cage 的节点解析、登录、共享与安装恢复。见[分项验收](06-priorities.md)。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 按 [App #37](https://github.com/ceenfay/product-faywork-app/issues/37) 和 [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1) 更新[网络目标](03-network.md)与[验收](06-priorities.md)。核对 Cage 的代理链、受管 DNS、联网许可和故障恢复，以及 Claude 与 ChatGPT 官方地区范围。代码基准未变，未新增真实 VM 测试。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 在[浏览器篇](07-browser-collaboration.md#一个固定入口三个全页视图)与[验收建议](06-priorities.md)记录三种视图及[动画](07-browser-collaboration.md#动画怎么验收)。原型验证了卡片缩放、返回工作台和后台任务不抢输入。补测[旁观时锁定浏览器窗口](07-browser-collaboration.md#旁观和操作分开)、新增控件默认受保护以及控制条拖动与复位。双方代码基准未变，正式 App 和真实 VM 尚未验收这项交互。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 复核 [Cage #1805 至 #1809](https://github.com/Lee-xeo/Claude-Cage/compare/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024...4dcedab296423102b83c7cd9737497b8739bf45d)。更新首次安装重试、迁盘与共享、代理校验、托管 CLI 更新及轻量 SSH 客户端差异。App 提交未变。补充[需求与验收](06-priorities.md)和[浏览器调研](07-browser-collaboration.md)，在 macOS 核对 Ego Lite 和 Antumi 的多空间登录、授权及模拟隧道。未新增真实 VM 验收。 |
| 2026-12-16 | `cd184566` | `cbdfc3c3` | [Cage #1804](https://github.com/Lee-xeo/Claude-Cage/pull/1804) 将相同原因的出口检测错误合并显示，保留服务名。更新[网络篇](03-network.md)，其余对比及优先级不变。 |
| 2026-12-16 | `cd184566` | `24095d6c` | 建立六篇对比。核对了 Cage 的多配置并行、Intel Mac 驱动与代理检查。[Cage #1803](https://github.com/Lee-xeo/Claude-Cage/pull/1803) 涉及云端共享挂载与组件中断恢复，不改变本地多环境管理方式。 |
