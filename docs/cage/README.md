# FayWork 与 Claude-Cage 能力对比

FayWork 在 Antumi 工作台中选择运行环境。Desktop 和 Code 共用 AVM 管理的持久虚拟机。Cage 同时提供完整工作台和远程轻量客户端。比较时先确认程序在哪台系统上运行、数据落在哪里、谁控制出站连接。

## 当前基准

**2026-12-30** 复核。下列源码链接固定到具体提交。FayWork 版本的前三段跟随上游，第四段为本项目的修订号。App 通过锁文件使用已发布的 AVM。总库的 `res` 只供阅读，检出位置可以早于对比版本。部分实现和验证链接需要相应的私库访问权限。

| 产品 | 分支 | 版本与证据 | 已核对提交 |
| --- | --- | --- | --- |
| FayWork App | `src/app` · ceen | [2026.12.1.1](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1) · [版本锁](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/avm.lock.json) · [Linux 双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163101852749) | [9cb33eaf](https://github.com/ceenfay/product-faywork-app/commit/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0) |
| FayWork AVM | `src/avm` · ceen | [0.3.2.113](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.113) | [062f56d4](https://github.com/ceenfay/product-faywork-avm/commit/062f56d4767d7771185f2f2c8cfaf952ac5e1b66) |
| Claude-Cage | `res/cage` · main | [0.2.9 正式版](https://github.com/Lee-xeo/Claude-Cage/releases/tag/v0.2.9) · [发布后的主线](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/VERSION) · [网络指南](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/docs/guide/network.md) | [662e4bbc](https://github.com/Lee-xeo/Claude-Cage/commit/662e4bbcba150de19569c1fbe5405ee43d410adb) |

各平台的实测范围见[验收记录](06-priorities.md#本轮实测范围)。

Intel Mac 上的 [Gatekeeper](01-vm-lifecycle.md#macos-的签名与首次打开) 拒绝了两种架构的应用。另请将[宿主配置](02-isolation.md#mac-配置盘失去所有权保护)放在启用所有者跟踪的卷上。Windows 的命令检查使用模拟发行版，[真实 WSL](06-priorities.md#本轮待复验的差异) 仍需实测。

## 按场景比较

| 场景 | 变化和还要核实的部分 |
| --- | --- |
| [01　虚拟机与生命周期](01-vm-lifecycle.md) | 两端共用引擎，可选盘、迁盘和恢复。区分复制磁盘、升级旧 VM 和恢复授权。 |
| [02　环境隔离与共享](02-isolation.md) | 可授权宿主项目读写。共享原件、复制文件、控制浏览器分别授权。补充 Windows 移动共享目录的差异。 |
| [03　网络与代理](03-network.md) | 每台 VM 绑定固定节点，透明转发和出口地区复检由宿主执行。核对节点导入、VPN 接口、代理限流、出口复查与私网授权。 |
| [04　Agent 与工作台](04-agents-and-workbench.md) | 保留 Antumi 原有任务、插件、技能和 MCP。命令行可以独立进入普通账号终端。 |
| [05　技术来源与接入边界](05-architecture.md) | App 管当前查看环境，AVM 管虚拟机。跟踪三个上游时按职责核对接口、依赖与交付。区分 Android 升级、SSH、本地通知、推送和浏览器输入的实测结果。 |
| [06　验收进度](06-priorities.md) | 分开记录源码、实机、安装、第三方登录和 npm 分发的证据。 |
| [07　浏览器空间与接管](07-browser-collaboration.md) | 本机与各台 VM 独立登录，同一空间只有一个操作者。普通 SSH 和 WSL 要分别核对浏览器进程、会话和出口。Cage 的账号浏览器与本机 Camoucat 分开保存登录。 |

## 本轮变化

[App #70](https://github.com/ceenfay/product-faywork-app/pull/70)　FayWork 2026.12.1.1 合入 [Antumi 2026.12.1](https://github.com/flyhero/antumi/commit/c32d03b199205f43647173e5fd0620e44cab3dc3)。本机、普通 SSH、WSL 和受管 VM 仍可同时工作。切走再回来，未生效的停机确认需要重做，上一幅浏览器画面的操作也会失效。新增 macOS SSH 后端。本轮按 1,386 个上游提交核对，`main` 另外跟踪上游，产品版本以 `ceen` 的发布标签为准。参见[运行位置和登录归属](07-browser-collaboration.md#浏览器在哪里)、[许可证与源码](05-architecture.md#同步上游时的许可和品牌)与[验收记录](06-priorities.md#本轮实测范围)。

[Cage 主线](https://github.com/Lee-xeo/Claude-Cage/commit/662e4bbcba150de19569c1fbe5405ee43d410adb)与上次复核一致。Cage 的 Camoucat 在宿主运行，FayWork 受管 VM 的 Chromium 在客体内运行。两者在浏览器位置、登录与下载边界上仍有差别。引擎沿用 AVM 0.3.2.113。

[App 0.23.2.13](https://github.com/ceenfay/product-faywork-app/compare/606eb6a8c5166f38944ac7f2ae8e4a6cdb8bd626...beb45a7d33dd990df57bb8ffb14f07a2c958e2ba)　Linux 桌面启动器和窗口使用统一标识。Wayland 下主窗口若一直等不到首次绘制信号，8 秒后会尝试显示一次。手动隐藏、最小化或关闭窗口后不会重新弹出。虚拟机中正在操作的个人页或已接管页会在显示期间保持输入焦点，旁观权限不变。大倍率下，接管状态和移交手机按钮可以随字体宽度换行。双虚拟机复验见 [#66](https://github.com/ceenfay/product-faywork-app/issues/66)。

[App 0.23.2.12](https://github.com/ceenfay/product-faywork-app/compare/3081b7bf2a4e89c514e55174b98134d59fbbf24e...606eb6a8c5166f38944ac7f2ae8e4a6cdb8bd626)　桌面窗口高倍缩放时，浏览器浮窗分行显示状态与操作，保证交还和停止按钮可用。在总览和浏览器空间中，隐藏工作台暂停响应快捷键，返回后仍能编辑任务和评论草稿。浏览时点击用量提醒会等到返回工作台再显示。

[App 0.23.2.11](https://github.com/ceenfay/product-faywork-app/compare/b4d6a0af4f268539ed134e147ad5a412e904601c...3081b7bf2a4e89c514e55174b98134d59fbbf24e)　Android 按电脑区分同号会话的提醒。连续打开多个会话链接时保留最后一个有效选择。等待查询时手动换页，迟到的响应不会再把页面切回去。

[App 0.23.2.10](https://github.com/ceenfay/product-faywork-app/compare/ede20f6169f86bb388d9bfb96abd9dff03526a56...b4d6a0af4f268539ed134e147ad5a412e904601c)　Mac 和 Linux 上运行 `faywork` 时，如果旧路径中的目录变成了文件，命令行会继续查找已安装的桌面应用。有效的登记副本优先，Mac 应用和 Linux AppImage 文件名都可带单引号。

[App 0.23.2.9](https://github.com/ceenfay/product-faywork-app/compare/3e649149ec4742c2851e30d788e99eadd77c9bd0...ede20f6169f86bb388d9bfb96abd9dff03526a56)　Android 调整了单条会话通知的处理时机。[签名包升至此版后](https://github.com/ceenfay/product-faywork-app/actions/runs/52065183821/job/160987259650)，前台点击仍有连接恢复却未订阅目标会话的情况，见 [#50](https://github.com/ceenfay/product-faywork-app/issues/50)。页面重建期间隐藏工作区，等待设置与应用锁就绪。切换电脑时旧页面只能取消自己的订阅。连续点击时最后一次有效选择优先，修复与实测由 [App #59](https://github.com/ceenfay/product-faywork-app/issues/59) 跟踪。

[Cage 主线又合入 8 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/16d6f710e3f22d650c7717ae0aa7380f273b4d97...9e6cb8c64b380ae10479b9f672264c1f0e11ca75)，共改动 15 个文件。正式版仍为 0.2.9。新版会让[空闲音频输出休眠](01-vm-lifecycle.md#空闲时的音频输出)，隐藏窗口时[释放其他分屏的画面连接](07-browser-collaboration.md#手机回到前台时可以恢复什么)。[Windows 私网测试](03-network.md#私网授权)增加了临时主目录检查。

[Cage 主线的 32 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/57a06371030c5f44888fd1afe57af4ba20bf7a00...16d6f710e3f22d650c7717ae0aa7380f273b4d97)涉及 108 个文件。正式版仍为 0.2.9。重点核对[静态地址恢复](03-network.md#如何处理出口变化)、[Windows 共享性能](02-isolation.md#windows-移动共享目录)、[远程工作台](05-architecture.md#cage-的轻量-ssh-客户端)、[手机设置](04-agents-and-workbench.md#手机提醒与审批)和[后台画面](07-browser-collaboration.md#手机回到前台时可以恢复什么)。以下差异来自源码核对。

[App 0.23.2.8](https://github.com/ceenfay/product-faywork-app/compare/c0e6f255baef212198451737f7e0fd414ea2a8da...3e649149ec4742c2851e30d788e99eadd77c9bd0)　Desktop 和 Code 升级至 AVM 0.3.2.113。Mac 配置盘无法保护所有权时，两端都提示保留原文件并恢复权限。工作台清除过期节点列表，无法读取网络状态时显示未知。

Cage 的最新正式版为 [0.2.9](https://github.com/Lee-xeo/Claude-Cage/releases/tag/v0.2.9)。发布后第一轮复核覆盖 [11 个提交，涉及 14 个文件](https://github.com/Lee-xeo/Claude-Cage/compare/e39f2266d0bea55ace3db52ce59c878055c561f2...51ff5816c729d7085dfd7864fa215efef6744616)，版本文件仍为 0.2.9。下文分别核对了[资源采样](01-vm-lifecycle.md#怎样创建和切换)、[宿主地址检查](03-network.md#如何处理出口变化)、[手机重连与终端输入](04-agents-and-workbench.md#远程输入与会话恢复)、[SSH 连接](05-architecture.md#安装和启动)和[浏览器画面](07-browser-collaboration.md#浏览器在哪里)。项目授权和读写挂载的对比结论不变。以上为主线源码核对，未运行 Cage 安装包。

随后又合入 [6 个提交，涉及 26 个文件](https://github.com/Lee-xeo/Claude-Cage/compare/51ff5816c729d7085dfd7864fa215efef6744616...57a06371030c5f44888fd1afe57af4ba20bf7a00)。主线调整了[内存回补](01-vm-lifecycle.md#怎样创建和切换)、[状态栏读取实时速率](03-network.md#如何处理出口变化)和[手机自动接续终端](04-agents-and-workbench.md#手机提醒与审批)。本次变化未涉及 VM 目录挂载、浏览器控制或插件加载。正式版仍为 0.2.9。

[AVM 0.3.2.113](https://github.com/ceenfay/product-faywork-avm/compare/da5d1e369a4868bd175513d9507506b7446d62da...062f56d4767d7771185f2f2c8cfaf952ac5e1b66) 增加了 [Mac 配置盘的权限检查](02-isolation.md#mac-配置盘失去所有权保护)。配置盘忽略文件所有权时，AVM 会拒绝导入节点和启动 VM，仍能查看原有环境、核实本次启动并正常关机。升级前已启动的后台进程沿用旧规则，正常关机再启动后才会用新检查。

### 前次发布与上游对照

[App 0.23.2.7](https://github.com/ceenfay/product-faywork-app/compare/f3a34847bc2dddc91992b479d07cbdecb6b19623...c0e6f255baef212198451737f7e0fd414ea2a8da) 与 [AVM 0.3.2.111](https://github.com/ceenfay/product-faywork-avm/compare/37961756f9eac2b59e8a0c88e16deddcddc6d7da...da5d1e369a4868bd175513d9507506b7446d62da)补上了[中断后恢复环境选择](04-agents-and-workbench.md#选择中断后先核对目标)、[迁盘前复查目录和磁盘能力](01-vm-lifecycle.md#存储故障复验)、[停机超时保留现场](01-vm-lifecycle.md#怎样创建和切换)与[未完成快照和备份的确认清理](01-vm-lifecycle.md#快照和备份创建中断)。桌面、托盘和 Android 改用[叠窗图标](05-architecture.md#同步上游时的许可和品牌)，升级保留应用身份。另查手机切换连接、旧版共存、浏览器接管、项目授权和断网保护。各平台的实测与待验项见[验收记录](06-priorities.md)。

从 `f0f94ac8` 到 `e39f2266` 的 [138 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/f0f94ac8d3449430d345106cac16801f51f99bec...e39f2266d0bea55ace3db52ce59c878055c561f2)涉及 395 个文件。Cage 在 2026-12-25 发布[0.2.9 正式版](https://github.com/Lee-xeo/Claude-Cage/releases/tag/v0.2.9)，标签指向 [`f39d63bc`](https://github.com/Lee-xeo/Claude-Cage/commit/f39d63bc704663969970783bc28947da7357ab8a)。当时的主线合并提交是 `e39f2266`，两者的源码树相同。已核对发布记录和标签，未下载或运行 Cage 的安装包及插件。相对上次对照基线 [`49c675c8`](https://github.com/Lee-xeo/Claude-Cage/compare/49c675c8a010e0b689059ef1fa23bfef14b06098...e39f2266d0bea55ace3db52ce59c878055c561f2) 累计 164 个提交、450 个文件。

本轮重点是[本机 Camoucat 与 VM 内 Chromium](07-browser-collaboration.md#浏览器在哪里)、[应用分身和 SSH 账号迁移](01-vm-lifecycle.md#设备资料与整盘恢复)、[按来源设置节点 DNS](03-network.md#选择网卡和查询地区)以及[手机独立配对](04-agents-and-workbench.md#选择工作台或原生终端)。

AVM 从 `0644738e` 到 `da5d1e36` 的 [13 个提交](https://github.com/ceenfay/product-faywork-avm/compare/0644738e64ff4dc0a36c0171f24bb8da86ebe7d5...da5d1e369a4868bd175513d9507506b7446d62da)涉及 25 个文件，集中在停机确认、存储目标、节点限流与定时复查。两边的[备份格式](05-architecture.md#版本与升级)不能互用。

FayWork 本轮核对[停机确认的有效期](01-vm-lifecycle.md#怎样创建和切换)和[代理、加密 DNS 与地区网站的三种限流](03-network.md#代理拒绝和检测网站限流)。升级时先查[引擎能力](05-architecture.md#不同版本共用同一组虚拟机)，脚本调用见[终端说明](04-agents-and-workbench.md#选择工作台或原生终端)。

[AVM 0.3.2.111 平台复测](https://github.com/ceenfay/product-faywork-avm/actions/runs/51386512690)覆盖 Linux、Windows 和两种架构的 macOS。四个平台用受控服务验证限流和停机确认。Linux KVM、Windows WHP 和 Apple Silicon VZ 还在临时 VM 中验证重启后拒绝旧确认、重新确认后正常关机。Intel Mac 本地另测了同版引擎。Debian 13 完成三次启动和三次正常关机，覆盖旧停机确认、[挂载目录变更](02-isolation.md#同时打开多个项目)和[卸载原卷后的恢复](01-vm-lifecycle.md#原盘不可用时从备份恢复)。

[创建和迁盘](01-vm-lifecycle.md#存储故障复验)还会核对用户选择的磁盘。收到明确的存储拒绝时，桌面允许重新选择目录，保留其他表单中的新草稿。

### AVM 版本与本轮改动

App 0.23.2.7 锁定 0.3.2.111。从 0.23.2.8 起，[App #60](https://github.com/ceenfay/product-faywork-app/pull/60) 将引擎升级至 0.3.2.113。表中保留每次修正首次发布的版本与合入 `ceen` 后的构建记录。

| GitHub 版本 | 变化 | 合入提交 | 自托管构建 |
| --- | --- | --- | --- |
| [0.3.2.103](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.103) | [#21](https://github.com/ceenfay/product-faywork-avm/pull/21) 重启后拒绝旧停机确认，区分代理与网站限流 | [d660e62b](https://github.com/ceenfay/product-faywork-avm/commit/d660e62bc000df1c2717a5aadb0f6e075e4cdfc6) | [四平台](https://github.com/ceenfay/product-faywork-avm/actions/runs/51352216101) |
| [0.3.2.105](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.105) | [#22](https://github.com/ceenfay/product-faywork-avm/pull/22) 地区网站限流后再超时即撤销旧许可 | [d1b299de](https://github.com/ceenfay/product-faywork-avm/commit/d1b299de7e4cd591f0f7b75d94b8f377fda2c162) | [四平台](https://github.com/ceenfay/product-faywork-avm/actions/runs/51360418363) |
| [0.3.2.109](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.109) | [#24](https://github.com/ceenfay/product-faywork-avm/pull/24) 核对新建与迁盘所选的目录及宗卷 | [915f8b23](https://github.com/ceenfay/product-faywork-avm/commit/915f8b23d34e56e92a72cbc0aea40e9e298f552f) | [四平台](https://github.com/ceenfay/product-faywork-avm/actions/runs/51380724619) |
| [0.3.2.111](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.111) | [#26](https://github.com/ceenfay/product-faywork-avm/pull/26) 加密 DNS 明确失败再超时时撤销旧许可 | [da5d1e36](https://github.com/ceenfay/product-faywork-avm/commit/da5d1e369a4868bd175513d9507506b7446d62da) | [四平台](https://github.com/ceenfay/product-faywork-avm/actions/runs/51386512690) |
| [0.3.2.113](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.113) | [#27](https://github.com/ceenfay/product-faywork-avm/pull/27) 验证宿主配置卷和子目录的所有权，保留普通关机和原位置恢复 | [062f56d4](https://github.com/ceenfay/product-faywork-avm/commit/062f56d4767d7771185f2f2c8cfaf952ac5e1b66) | [四平台](https://github.com/ceenfay/product-faywork-avm/actions/runs/51943453886) |

每次发布均核对了六个引擎包的摘要。Linux ARM64 和 Windows ARM64 来自交叉编译，未在对应架构设备上运行。

## 上游历次变化

以下按提交顺序记录当时的版本和验证范围。当前对比基准见[页首](#当前基准)。

[Cage 累计变化](https://github.com/Lee-xeo/Claude-Cage/compare/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024...e39f2266d0bea55ace3db52ce59c878055c561f2)涵盖轻量客户端、文件传输、环境出口和浏览器。[早期增量](https://github.com/Lee-xeo/Claude-Cage/compare/4326cb832203402851b2bc578fe367421a5caee9...9d3c52fd95e89740824fb30435f11e6b209f8859)重点核对按来源映射节点地址、关闭业务外网时更新组件，Firefox 153 ESR 的账号历史与输入法，以及 [Claude 账号换绑与历史交接](04-agents-and-workbench.md)。[后续 38 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/402344a66fd5ddad14dec8efb5f6fe334b0eb950...55bde8c9657abc778e9946efbc5e3c2c15b43a2d)又改动了浏览器入口、窗口和后台画面、项目与文件请求、终端断线续接。[0.2.7 的 14 个后续提交](https://github.com/Lee-xeo/Claude-Cage/compare/55bde8c9657abc778e9946efbc5e3c2c15b43a2d...ec73a55750ccb5d194fabb3e1ea0e0475291984f)涉及节点导入、WSL 项目路径、Windows 键盘和 Mac 防休眠。[首次绑定浏览器的调整](https://github.com/Lee-xeo/Claude-Cage/pull/1845)覆盖主动添加和自动发现账号。

FayWork 补充了[无法读取宿主地址时的断网保护](03-network.md#如何处理出口变化)，包括 [46 项 Linux 隔离测试](https://github.com/ceenfay/product-faywork-avm/actions/runs/50610499343/job/156165566762)。

[随后 9 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/fd9e47c0f43c9d582d4cef1d80ec8522f3418b96...a1fc5a0240b22e2ae890c81640a9a8f5d465d110)涉及 Windows 项目目录句柄、终端和项目菜单、粘贴内容后的会话标题。当时的版本文件为 0.2.7。

[后续两次提交](https://github.com/Lee-xeo/Claude-Cage/compare/a1fc5a0240b22e2ae890c81640a9a8f5d465d110...9426f2d219b364cd169c83b48a1e610a80e47721)调整客体会话测试。等脚本真正开始运行后再断开连接，避免把握手时的中断误判为运行中断。程序行为与能力对比不变。

[后续 4 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/9426f2d219b364cd169c83b48a1e610a80e47721...ee36e7970b3a567e94e89f2b094440a6f2e4ab25)统一了工作台与命令行的默认 Claude 账号，调整公共链接的浏览器选择和授权后返回终端的条件。见[账号选择](04-agents-and-workbench.md#终端与工作台如何选择账号)和[授权与输入焦点](07-browser-collaboration.md#窗口切换时的授权与粘贴)。当时 Cage 的版本是 0.2.7。

从 `ee36e797` 到 `368121e6` 的 14 个提交覆盖 Cage #1878 至 #1881。[上游对比](https://github.com/Lee-xeo/Claude-Cage/compare/ee36e7970b3a567e94e89f2b094440a6f2e4ab25...368121e6b49127c3c0f171f75217df87687f9c5a)可查 Firefox 滚轮和崩溃恢复、浏览器应用下载源、软件包安装环境以及版本更新。新增应用源的审核范围见[环境隔离](02-isolation.md#浏览器安装和授权分开核对)。浏览器启动行为见[空间与接管](07-browser-collaboration.md#浏览器启动和恢复)。FayWork 同期复核节点授权、迁盘、项目共享、同用户隔离以及安装包。

从 `368121e6` 到 `42d0afb0` 的 [16 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/368121e6b49127c3c0f171f75217df87687f9c5a...42d0afb0a8814f1a976e8ada5280c4c27b219313)补充了[出口地区冲突诊断](03-network.md#选择网卡和查询地区)、[工作台会话和快捷键](04-agents-and-workbench.md#远程输入与会话恢复)以及[多窗口更新检查](05-architecture.md#版本与升级)。Cage 当时的版本文件为 0.2.8-rc。这 16 个提交未改变 VM 创建、项目挂载、备份格式或浏览器空间权限。

从 `42d0afb0` 到 `9d3c52fd` 的 [8 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/42d0afb0a8814f1a976e8ada5280c4c27b219313...9d3c52fd95e89740824fb30435f11e6b209f8859)增加了 [Android 任务通知](04-agents-and-workbench.md#手机提醒与审批)，修正了 [Mac 上手选 VPN 的识别](03-network.md#选择网卡和查询地区)，并调整出口探测测试的计时起点。当时的版本是 0.2.8-rc。复核了网络、手机与工作台代码，未见磁盘、项目权限或浏览器空间控制变化。

从 `9d3c52fd` 到 `7874043c` 的 [5 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/9d3c52fd95e89740824fb30435f11e6b209f8859...7874043c2d9e6986c0340c751f3b799c6729d563)调整了[中文输入和断线重连](07-browser-collaboration.md#历史记录和文字输入)，修正 WebKit 性能测试的端口、初始账号与终端连接设置。当时的版本是 0.2.8-rc。此次没有改动虚拟机存储、项目挂载或网络出口。

从 `7874043c` 到 `1e11b3a8` 的 [2 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/7874043c2d9e6986c0340c751f3b799c6729d563...1e11b3a8aceb1ffab53eb9a66696ee1fe70bb63a)限制了[手机回到前台时能恢复的窗口](07-browser-collaboration.md#手机回到前台时可以恢复什么)。当时的版本是 0.2.8-rc。对照了手机端断线、旧输入和授权失效处理。两次更新均未修改 VM 生命周期、目录授权和出站策略。

从 `1e11b3a8` 到 `49c675c8` 的 [30 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/1e11b3a8aceb1ffab53eb9a66696ee1fe70bb63a...49c675c8a010e0b689059ef1fa23bfef14b06098)中，Cage [将版本号改为 0.2.8](https://github.com/Lee-xeo/Claude-Cage/pull/1908)。这次复核[原生浏览器与输入](07-browser-collaboration.md#浏览器在哪里)、[导入时的线路选择](03-network.md#导入时先检查哪条线路)、[代理拒绝和连接回收](03-network.md#代理拒绝和检测网站限流)、[登录超时](04-agents-and-workbench.md#选择工作台或原生终端)、[跨版本启动](05-architecture.md#两个版本同时打开工作台)及[云端镜像](05-architecture.md#云端镜像和显示尺寸)。未发现本地 VM 存储、项目挂载或快照格式变化。

0.23.2.6 重点核对[恢复前后换盘](01-vm-lifecycle.md#恢复时怎样识别换盘)、[克隆中断和重试](01-vm-lifecycle.md#克隆中断时如何处理)、[私网身份的保留和清理](03-network.md#私网授权)、[新旧引擎共用清单](05-architecture.md#不同版本共用同一组虚拟机)及 [Windows 自选安装目录](05-architecture.md#安装和启动)。另查 Linux 双机拼音输入、便携版挂载和各平台的验证范围，见[分项验收](06-priorities.md)。

从 `49c675c8` 到 `133f1f98` 的 [11 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/49c675c8a010e0b689059ef1fa23bfef14b06098...133f1f98df2c811612ec6fc764877f479f46f18d)涉及 23 个文件。当时 Cage 的版本是 0.2.8，重点是[账号窗口切换、焦点和画面更新](07-browser-collaboration.md#浏览器在哪里)及[主机命令调度](04-agents-and-workbench.md#选择工作台或原生终端)。这 11 个提交没有改变 VM 磁盘、项目挂载或出口策略。

从 `133f1f98` 到 `96b3b99b` 的 [4 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/133f1f98df2c811612ec6fc764877f479f46f18d...96b3b99b7bde329655a7a83b10265cfcfad61973)涉及 27 个文件。Cage 将[用户操作插件页面和 Claude 调用工具](04-agents-and-workbench.md#插件页面与工具授权)分开，内置[私网管理](03-network.md#私网授权)仍要授权。

从 `96b3b99b` 到 `5b97e975` 的 [4 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/96b3b99b7bde329655a7a83b10265cfcfad61973...5b97e975d0f0b232d45ba45d2ccb8f421e325576)涉及 28 个文件。Cage [#1947](https://github.com/Lee-xeo/Claude-Cage/pull/1947) 新增[设备资料迁移与停机整盘备份](01-vm-lifecycle.md#设备资料与整盘恢复)。三次更新[合计 19 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/49c675c8a010e0b689059ef1fa23bfef14b06098...5b97e975d0f0b232d45ba45d2ccb8f421e325576)，共改动 76 个文件，当时的版本是 0.2.8。

从 `5b97e975` 到 `f0f94ac8` 的 [7 个提交](https://github.com/Lee-xeo/Claude-Cage/compare/5b97e975d0f0b232d45ba45d2ccb8f421e325576...f0f94ac8d3449430d345106cac16801f51f99bec)涉及 25 个文件。[#1949](https://github.com/Lee-xeo/Claude-Cage/pull/1949) 调整了[迁移后的浏览器恢复](07-browser-collaboration.md#浏览器启动和恢复)和[授权返回原终端](04-agents-and-workbench.md#选择工作台或原生终端)。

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
| 2026-12-30 | App `9cb33eaf` · AVM `062f56d4` | `662e4bbc` | [2026.12.1.1 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1) 复核多主机切换、虚拟机授权重置、SSH 后端、浏览器交接、日期版本、许可证及分平台验收。Cage 和 AVM 基准不变。 |
| 2026-12-30 | App `4d7bbe8a` · AVM `062f56d4` | `662e4bbc` | [0.23.2.14 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.14) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-29 | App `4d7bbe8a` · AVM `062f56d4` | `662e4bbc` | 复核八份文档，补录[同号会话](https://github.com/ceenfay/product-faywork-app/issues/61#issuecomment-8186322505)、[授权项目参数](https://github.com/ceenfay/product-faywork-app/issues/47#issuecomment-8185670393)和[浏览器控制权交接](https://github.com/ceenfay/product-faywork-app/issues/69#issuecomment-8187401369)。VM、隔离和网络基准未变。 |
| 2026-12-29 | App `4d7bbe8a` · AVM `062f56d4` | `662e4bbc` | [App #68](https://github.com/ceenfay/product-faywork-app/pull/68) 核对 Android 本地提醒与会话链接交错到达、失效配对和手动换页。引擎未变，Cage 变化见同日单独复核。 |
| 2026-12-29 | App `beb45a7d` · AVM `062f56d4` | `662e4bbc` | 补录 [Linux 首窗与托盘](https://github.com/ceenfay/product-faywork-app/issues/57#issuecomment-8184461538)、[两端浏览器复验](https://github.com/ceenfay/product-faywork-app/issues/35#issuecomment-8184465271)。复核八份文档，VM 管理、隔离、网络和 Agent 执行结论不变。 |
| 2026-12-29 | App `beb45a7d` · AVM `062f56d4` | `662e4bbc` | 对照软件安装、DNS、宿主权限、命令行、图形与桌面日志。项目挂载、迁盘和浏览器空间归属结论不变。 |
| 2026-12-29 | App `beb45a7d` · AVM `062f56d4` | `9e6cb8c6` | [0.23.2.13 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.13) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-29 | App `beb45a7d` · AVM `062f56d4` | `9e6cb8c6` | [App #67](https://github.com/ceenfay/product-faywork-app/pull/67) 核对 Linux 启动器、Wayland 首次显示和 VM 的浏览器输入。引擎和 Cage 源码基准未变。 |
| 2026-12-29 | App `606eb6a8` · AVM `062f56d4` | `9e6cb8c6` | [0.23.2.12 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.12) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-28 | App `3081b7bf` · AVM `062f56d4` | `9e6cb8c6` | [Android 单条提醒](https://github.com/ceenfay/product-faywork-app/issues/50#issuecomment-8154435243)。两种旧版升级后，共六次通知栏点击均进入目标会话。Cage 的后台提醒结论不变。 |
| 2026-12-28 | App `606eb6a8` · AVM `062f56d4` | `9e6cb8c6` | [App #65](https://github.com/ceenfay/product-faywork-app/pull/65) 核对双语控制条的高倍缩放、快捷键归属、草稿和用量提醒。引擎和 Cage 源码基准未变。 |
| 2026-12-28 | App `3081b7bf` · AVM `062f56d4` | `9e6cb8c6` | [复核两份 APK 的通知判断](04-agents-and-workbench.md)，另记 0.23.2.9 的[状态栏图标复验](05-architecture.md)。Cage 的工作台对比结论不变。 |
| 2026-12-28 | App `3081b7bf` · AVM `062f56d4` | `9e6cb8c6` | [旧版升级后的系统通知](https://github.com/ceenfay/product-faywork-app/actions/runs/52297239244/job/161735356045)。三种状态都能打开指定会话。保留 0.23.2.9 的失败记录，Cage 移动端范围未变。 |
| 2026-12-28 | App `3081b7bf` · AVM `062f56d4` | `9e6cb8c6` | [0.23.2.11 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.11) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-28 | App `3081b7bf` · AVM `062f56d4` | `9e6cb8c6` | [App #64](https://github.com/ceenfay/product-faywork-app/pull/64) 核对同号会话、连续有效链接与等待时的手动选择。引擎和 Cage 源码基准未变。 |
| 2026-12-28 | App `b4d6a0af` · AVM `062f56d4` | `9e6cb8c6` | [Code 切换已打开的 Desktop](https://github.com/ceenfay/product-faywork-app/actions/runs/52307184184/job/161768419899)。本机与 VM 的选择双向同步，原来宾持续运行。Cage 命令行与切换结论未变。 |
| 2026-12-28 | App `b4d6a0af` · AVM `062f56d4` | `9e6cb8c6` | [补测 Code 与后装的 Desktop](05-architecture.md#023210-安装和升级复验)。切到本机及退出桌面不影响原 VM。Cage 的命令行和切换结论未变。 |
| 2026-12-28 | App `b4d6a0af` · AVM `062f56d4` | `9e6cb8c6` | [补测桌面安装和升级](05-architecture.md#023210-安装和升级复验)。核对 Linux 命令入口、AppImage 真实挂载与 Windows 受限测试。Cage 的安装方式和终端边界结论不变。 |
| 2026-12-28 | App `b4d6a0af` · AVM `062f56d4` | `9e6cb8c6` | 复核静音时的资源使用、隐藏分屏和私网测试。项目共享、代理出口与授权范围沿用原结论。 |
| 2026-12-28 | App `b4d6a0af` · AVM `062f56d4` | `16d6f710` | [0.23.2.10 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.10) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-27 | App `b4d6a0af` · AVM `062f56d4` | `16d6f710` | [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1) 保留系统账号内共用 VM。[App #59](https://github.com/ceenfay/product-faywork-app/issues/59) 确认连续点击时以最后一次有效选择为准，签名包仍需复验。 |
| 2026-12-27 | App `b4d6a0af` · AVM `062f56d4` | `16d6f710` | [App #63](https://github.com/ceenfay/product-faywork-app/pull/63) 核对 Mac 与 Linux 桌面入口、已移动的副本和路径引号。引擎和 Cage 源码基准未变。 |
| 2026-12-27 | App `ede20f61` · AVM `062f56d4` | `16d6f710` | [0.23.2.9 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.9) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-27 | App `ede20f61` · AVM `062f56d4` | `16d6f710` | [App #62](https://github.com/ceenfay/product-faywork-app/pull/62) 核对 Android 单条会话通知、页面交接、锁屏和配对撤销。引擎和 Cage 源码基准未变。 |
| 2026-12-27 | App `3e649149` · AVM `062f56d4` | `16d6f710` | [0.23.2.8 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.8) 的 7 份安装文件、内置引擎、Code 和签名状态已复核。分平台结果见[本轮实测](06-priorities.md#本轮实测范围)。 |
| 2026-12-27 | App `3e649149` · AVM `062f56d4` | `16d6f710` | [环境选择](https://github.com/ceenfay/product-faywork-app/issues/36#issuecomment-8109918560)核对中断、并发和跨卷恢复。[网络控制](https://github.com/ceenfay/product-faywork-app/issues/37#issuecomment-8109917172)核对手动暂停、到期及迟到的复查结果。Cage 基准未变。 |
| 2026-12-27 | App `3e649149` · AVM `062f56d4` | `16d6f710` | 补查 [Code 命令转发](04-agents-and-workbench.md#选择中断后先核对目标)、[Linux ARM64 容器](05-architecture.md#02327-安装包实测)和[隐藏看板的快捷键](07-browser-collaboration.md#谁能操作)。Cage 基准未变。 |
| 2026-12-27 | App `3e649149` · AVM `062f56d4` | `16d6f710` | [上游对比](#本轮变化)区分节点绑定与静态地址恢复，补查共享、SSH、手机和浏览器。 |
| 2026-12-26 | App `3e649149` · AVM `062f56d4` | `57a06371` | [App #60](https://github.com/ceenfay/product-faywork-app/pull/60) 核对 Mac 配置所有权、导入提示和网络状态。引擎和 Cage 源码基准未变。 |
| 2026-12-26 | App `c0e6f255` · AVM `062f56d4` | `57a06371` | [Cage 主线](#本轮变化)补查来宾内存、速率采样和手机自动恢复的边界。修正普通关机回执与双机终端的验证范围。 |
| 2026-12-26 | App `c0e6f255` · AVM `062f56d4` | `51ff5816` | Cage 发布后的[主线变化](https://github.com/Lee-xeo/Claude-Cage/compare/e39f2266d0bea55ace3db52ce59c878055c561f2...51ff5816c729d7085dfd7864fa215efef6744616)。核对手机重连、SSH 等待、终端输入、资源及画面采样和宿主地址识别。复核 AVM 地区表与挂载边界。 |
| 2026-12-26 | App `c0e6f255` · AVM `062f56d4` | `e39f2266` | [配置盘权限](02-isolation.md#mac-配置盘失去所有权保护)、旧 VM 的查看与停机、子目录单独挂载及恢复。另查 [Windows 的 WSL 环境](06-priorities.md#本轮待复验的差异)和[浏览器输入与交还](07-browser-collaboration.md#谁能操作)。 |
| 2026-12-23 | App `cd5a31f0` · AVM `0644738e` | `49c675c8` | 复核 [Cage 0.2.8 的源码变化](https://github.com/Lee-xeo/Claude-Cage/compare/1e11b3a8aceb1ffab53eb9a66696ee1fe70bb63a...49c675c8a010e0b689059ef1fa23bfef14b06098)。更新原生浏览器、网络拒绝与重试、授权和多版本启动的差异。未单独运行 Cage。见[待复验项](06-priorities.md#本轮待复验的差异)。 |
| 2026-12-21 | App `f3a34847` · AVM `37961756` | `9d3c52fd` | 复核四段版本、引擎拆分、[迁盘与克隆](01-vm-lifecycle.md)、[代理和私网](03-network.md)、[安装及升级](05-architecture.md)、[浏览器空间](07-browser-collaboration.md)。对照 Cage 的节点解析、登录、共享与安装恢复。见[分项验收](06-priorities.md)。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 按 [App #37](https://github.com/ceenfay/product-faywork-app/issues/37) 和 [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1) 更新[网络目标](03-network.md)与[验收](06-priorities.md)。核对 Cage 的代理链、受管 DNS、联网许可和故障恢复，以及 Claude 与 ChatGPT 官方地区范围。代码基准未变，未新增真实 VM 测试。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 在[浏览器篇](07-browser-collaboration.md#一个固定入口三个全页视图)与[验收建议](06-priorities.md)记录三种视图及[动画](07-browser-collaboration.md#动画怎么验收)。原型验证了卡片缩放、返回工作台和后台任务不抢输入。补测[旁观时锁定浏览器窗口](07-browser-collaboration.md#旁观和操作分开)、新增控件默认受保护以及控制条拖动与复位。双方代码基准未变，正式 App 和真实 VM 尚未验收这项交互。 |
| 2026-12-17 | `cd184566` | `4dcedab2` | 复核 [Cage #1805 至 #1809](https://github.com/Lee-xeo/Claude-Cage/compare/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024...4dcedab296423102b83c7cd9737497b8739bf45d)。更新首次安装重试、迁盘与共享、代理校验、托管 CLI 更新及轻量 SSH 客户端差异。App 提交未变。补充[需求与验收](06-priorities.md)和[浏览器调研](07-browser-collaboration.md)，在 macOS 核对 Ego Lite 和 Antumi 的多空间登录、授权及模拟隧道。未新增真实 VM 验收。 |
| 2026-12-16 | `cd184566` | `cbdfc3c3` | [Cage #1804](https://github.com/Lee-xeo/Claude-Cage/pull/1804) 将相同原因的出口检测错误合并显示，保留服务名。更新[网络篇](03-network.md)，其余对比及优先级不变。 |
| 2026-12-16 | `cd184566` | `24095d6c` | 建立六篇对比。核对了 Cage 的多配置并行、Intel Mac 驱动与代理检查。[Cage #1803](https://github.com/Lee-xeo/Claude-Cage/pull/1803) 涉及云端共享挂载与组件中断恢复，不改变本地多环境管理方式。 |
