# 技术来源与接入边界

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 运行时分工

| 源码 | 对外职责 | 升级时先核对 |
| --- | --- | --- |
| [App 的环境管理](https://github.com/ceenfay/product-faywork-app/tree/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/environments) | 当前查看环境、各工作台连接、页面与通知归属 | 从 Antumi 合入时，保留默认本机、WSL 与 SSH 的启动和命令语义 |
| [App 的 VM 接入](https://github.com/ceenfay/product-faywork-app/tree/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/vm) | 使用 AVM 的结构化响应，部署工作台后端，处理旧版清单及导入 | 旧盘的归属、代次、工作账号、配置路径和旧授权如何处理 |
| [FayWork Code](https://github.com/ceenfay/product-faywork-app/tree/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli) | 运行本机或远程命令，按用户选择透传 AVM 的参数、终端和退出码 | 全局安装和桌面安装使用同一入口，普通 Node 环境可运行 |
| [AVM](https://github.com/ceenfay/product-faywork-avm/tree/da5d1e369a4868bd175513d9507506b7446d62da/cmd/avm) | 虚拟机清单、磁盘、权限、网络和当前 VM。各客户端按 ID 与代次请求操作 | [版本锁](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/avm.lock.json)中的协议、产物摘要、系统依赖和[命令兼容表](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm-compatibility.md) |
| [Cage 客户端](https://github.com/Lee-xeo/Claude-Cage/tree/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/desktopclient) | 按本地或云端环境接入管理服务。轻量客户端可连接远程工作台 | 更新客户端和服务端时核对绑定、文件传输授权、断开与停止的区别 |

FayWork 的两套产品分支各自从上游同步。App 的 `main` 对应 Antumi，AVM 的 `main` 对应 agent-vm。产品代码只在各自的 `ceen` 集成。App 构建消费校验过的 AVM 发布文件。总库的三个 `res` 目录没有运行时职责。见 [ADR 0001](../adr/0001-app-baseline-and-references.md) 和 [ADR 0002](../adr/0002-antumi-first-environment-lifecycle.md)。

## 版本与升级

**从 0.23.2.14 升级。** [版本规则](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/scripts/faywork-release/plan.mjs)跟随上游的年、月和月内发布序号，第四段记录 FayWork 修订。2026.12.1.1 对应 Android `versionCode` 83001001，高于原来的 23002014。Android 包名仍为 `com.ceen.faywork`。保留相同签名是覆盖安装的前提，实际升级效果要另验。

**如何判断浏览器迁移能力。** Cage 0.2.9 的[工作台状态](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/server.go)新增 `portable_browser_state`，值为 `1`。这是上游工作台向调用方声明的能力。已发布工作台版本不能证明用户安装了对应插件。FayWork 通过 AVM 的 `capabilities` 查询本机引擎支持的操作。

**旧引擎还能看原来的 VM 吗？** 在禁网的 Intel Mac 上先用独立 `avm` 创建停机 A，再让 App 候选 `f94896e0` 的 Desktop 控制器与 Code 分别读取。AVM 0.3.2.93 和 0.3.2.111 都能列出相同的 ID。Desktop 还核对了代次、磁盘身份、位置和工作账号。开发配置只看到单独的测试环境，没有待恢复的切换时，缺少引擎仍保留本机工作台选择。

旧版缺少安全停机和启动身份能力。[共用客户端](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/src/avm.ts)对六种启停与工作请求在预检时给出升级提示。非工作台和非主框架请求均被拒绝。这里使用模拟的 Electron 发送方和发行目录，未安装完整应用或实际启动虚拟机。

上次切换 VM 时如果突然退出，[选择恢复流程](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/src/environment-store.ts)需先与 AVM 核对。未能确认时，依赖当前环境的隐式命令会收到 `environment-selection-pending`。恢复连接后，若上次切换没有确认完成，且没有更新的选择，就恢复原来的选择。

**备份格式不兼容。** Cage 的[迁移能力查询](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/main.go)为 `info --migration-capabilities`。Cage 使用 [age v1.2.1](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/go.mod) 加密 `.tar.gz.age` 文件。AVM 使用 [age v1.4.0](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/go.mod)，把元数据和稀疏磁盘块写入备份目录的 [`disk.age`](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/encrypted.go)。[恢复前](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/archive.go)还会核对格式版本、宿主系统和处理器架构。请使用创建备份的产品恢复。

FayWork 采用四段数字。例如，上游 0.23.2 的第三次修订写作 `0.23.2.3`，升到 0.23.3 后从 `0.23.3.1` 开始。App 和 AVM 各自计数。工作台、命令输出、安装文件和系统属性按各自产品的版本核对。协议编号、第三方工具版本和历史记录保留真实来源。

[发行准备](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-release/prepare.mjs)使用预留的修订号，[直接打包](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/scripts/source-version.mjs)读取工作台所在源码的修订号。npm 清单受 SemVer 限制，内部写法由[版本比较器](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/protocol/src/version-order.ts)映射为对应的四段数字。

Cage 的[更新检查](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/appupdate/about.go)在窗口间共用同一次请求和限流等待时间，源码与发行版分别保留上次成功时间。它还兼容了 [Antigravity 2.42 Linux 启动程序更名](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/desktop_app_sources.go)。这两项只描述 Cage，FayWork 的发行和扩展入口另行维护。

预发布版默认从 GitHub Releases 手动更新。Desktop 只有在显式设置 [`FAYWORK_UPDATE_API`](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/index.ts#L1384-L1386) 后才启用更新检查。Android 预发布包[关闭内置更新](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-release/prepare.mjs#L102)。

Desktop 启用[检查更新](https://github.com/ceenfay/product-faywork-app/actions/runs/50283175179/job/155094342310)时只提示带修订号的 FayWork 版本。主服务限流时，备用源也遵守预发布偏好。旧主进程送来的更新版本也会按四段数字显示。更新器只接受名称对应当前系统、架构和目标修订的唯一安装包。跳过某个修订后，重开也不会自动安装它。桌面版使用 `com.ceen.faywork.desktop`，Code 使用 `com.ceen.faywork.code`，Android 预发布版保持 `com.ceen.faywork` 以兼容原有安装。

用候选提交 `204aa918` 启动真实源码后端。手机 SSH 助手的状态和启动结果都显示 0.23.2.5。Desktop 0.23.2.4 会提示后端较新，同版与更高版本不会。测试使用独立目录和模拟 SSH 传输。进程复用仍按原始包版本判断，同版本重复准备时 PID 不变。旧源码服务若没有报告修订号，保留其原有版本。

[Android 开发版](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/FAYWORK.md#在本地开发-android)使用 `com.ceen.faywork.dev`，与正式签名的预发布版分开安装。两者的配对链接和通知分别使用 `faywork-dev` 和 `faywork`。在应用内主动扫码或粘贴时，可读取另一版的配对码。旧预发布手机端需先升级才能识别新的开发链接。iOS 源码版仍使用上游标识，尚未发布。

在 Linux DEB 的打包测试里额外设置了构建机任务编号。打包工具原先会把任务编号追加到版本末尾，修复后只保留四段产品版本。Windows 的数字修订号仍来自发布标签。

Cage 将 Debian 的 [Firefox ESR 主版本](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/tool-versions.env)限定在 153 系列。[安装脚本](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/guest-tools.sh)允许同系列补丁，若已安装更高主版本则拒绝自动降级。[升级账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-browser.py)时保留原 Firefox 资料，清理旧工具栏样式和配套扩展的通信配置。[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/account-desktops.jsx)显示原生窗口并转发输入。[FayWork 客体 Chromium](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/browser/guest-chromium.ts)与[宿主控制](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/browser/browser-surface.ts)继续按环境和空间管理。

**手机升级后如何识别会话。** [同号会话复测](https://github.com/ceenfay/product-faywork-app/issues/61#issuecomment-8186322505)分别使用 0.23.2.11 全新安装和从 0.23.2.9 覆盖升级的签名包。两组均按电脑和会话共同区分正在查看的页面，核对了推送登记与实际订阅。连点不同入口的顺序另见[手机提醒与审批](04-agents-and-workbench.md#手机提醒与审批)。

### 同步上游时的许可和品牌

从 2026.12.1.1 起，[App 产品分支](https://github.com/ceenfay/product-faywork-app/pull/70)使用 [Antumi 2026.12.1](https://github.com/flyhero/antumi/commit/c32d03b199205f43647173e5fd0620e44cab3dc3) 的基线。[应用主体](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/LICENSE)使用 AGPL-3.0-only，[插件 SDK](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/plugin-sdk/LICENSE)使用 MIT，[独立 Code](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/cli/LICENSE)使用 Apache-2.0。旧版本的授权依据各自标签保留。

交付安装包或向网络用户开放工作台时，要让接收者能取得对应版本的完整源码。[本版源代码](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/FAYWORK.md)所在的仓库需要读取权限。给没有仓库访问权限的人分发前，须提供他们能访问的对应源码。

0.23.2.6 的五个桌面安装包和两个 Android APK 都仍使用 Antumi 0.23.2 基线的图标。核对上游共同祖先 `1b75b5cb`、0.23.2.5 与 0.23.2.6 的八个源文件和实包资源，桌面入口、手机应用与两种通知图标仍沿用原图。上游后续版本已替换部分素材，分发前应核对[上游商标政策](https://github.com/flyhero/antumi/blob/7c679a886c0301c9bad021a555dd4916ee51eec9/TRADEMARK.md)。

[App #57](https://github.com/ceenfay/product-faywork-app/issues/57) 选定 B「叠窗」。0.23.2.7 采用靛紫色背景、白色 F 和叠放的窗口。维护[四份 SVG 原稿](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/branding/faywork/README.md)，由[导出脚本](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-icons.mjs)生成桌面、托盘、Android 启动和通知资源。Windows 使用七个尺寸，Android 使用自适应前景和单色通知轮廓。原有应用标识、存储路径和兼容识别名称保留。常规构建不读取 `res`。

**叠窗图标复验。** 静态核对 7 份安装包中的图标资源。Intel Mac 本地生成的 ICNS 有 5 帧与正式文件不同。[发布所用的 Apple Silicon 主机](https://github.com/ceenfay/product-faywork-app/actions/runs/51911782802/job/160498514579)从相同的 1024 像素原图按锁定版本生成两次，文件和 8 帧图片逐一匹配两种 DMG 内的图标。生成环境会影响产物，不能只按 Intel 上的结果判断。这里没有启动桌面，系统实际显示和公证情况另查。

**Linux 窗口与托盘。** [隔离桌面](https://github.com/ceenfay/product-faywork-app/actions/runs/51924875520/job/160540453653)分别运行解包的 DEB 和 AppImage，核对 X11 窗口传出的 1024 像素图标和 SNI 托盘传出的 32 像素图标。两种包的图标一致，托盘菜单都能重新显示窗口并退出程序。未安装到宿主，也未检查用户桌面的实际显示、Wayland 或其他托盘尺寸。

**状态栏和通知面板分开验收。** 用 [0.23.2.9 在 Android 模拟器复查](https://github.com/ceenfay/product-faywork-app/actions/runs/52289990561/job/161710920966)，能确认通知使用了指定的小图标资源。系统状态栏的画面未通过形状比对前的筛选，未得到匹配分数。这轮无法确认状态栏的最终显示效果。

**手机系统图标。** [Android 16 模拟器](https://github.com/ceenfay/product-faywork-app/actions/runs/51913965322/job/160505454526)新装和升级后，应用抽屉里的图标都与叠窗设计匹配。本地通知面板中的小图标也匹配，点击后能回到目标会话。首轮未能确认启动页。[再次实测](https://github.com/ceenfay/product-faywork-app/actions/runs/51919834492/job/160524239074)时，新装与升级的启动页图标均匹配，分别记录 4 帧和 3 帧。[第三轮](https://github.com/ceenfay/product-faywork-app/actions/runs/51922346718/job/160532365118)和[第四轮](https://github.com/ceenfay/product-faywork-app/actions/runs/51925836733/job/160543502374)再次确认了启动页和本地通知面板图标。两次各取 4 帧检查状态栏，均未识别到可供比对的图标，实际显示仍未确认。

### 两个版本同时打开工作台

Cage 的[完整桌面入口与轻量客户端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/desktopclient/desktop.go)会核对当前连接服务的能力。仍有有效的[窗口进程](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/desktopclient/window_owners.go)时，自动交接请求会被拒绝。若旧桌面入口未声明支持这项保护，[启动方](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/desktopclient/desktop_entry.go)也不自动请求它退出。用户主动更新走单独的流程。最后一个窗口进程退出时，完整桌面入口会退出，轻量客户端的连接服务可以保留。

FayWork 安装版由 [Electron 单实例锁](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/index.ts)保留运行中的主进程。0.23.2.7 在[交互启动时](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/desktop-launch.ts)核对两个版本。若已有实例未在 15 秒内确认此次请求，启动方也会提示先完全退出。[Linux DEB 实测](https://github.com/ceenfay/product-faywork-app/actions/runs/51920676481/job/160526924964)覆盖两种先后顺序与重复打开同版。三个场景都保留原进程，后开的进程正常退出。尚需单独检查仅托盘驻留时的唤回和完全退出后的后台会话。

**Linux 双版本首轮。** [DEB 检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51916180535/job/160512505322)中，同版重复打开没有误报。新旧版本按两种顺序打开都看到了提示。关闭提示后，窗口检查工具 `wmctrl` 两次报错，首轮未能确认原窗口与数据是否保留。

### 不同版本共用同一组虚拟机

**Intel Mac 上的启动身份复验。** 用 AVM 0.3.2.111 在 Debian 13 上执行普通关机，再启动原 VM。沿用第一次的 `bootId` 请求停机时收到 `stale_boot`。新实例仍在运行，客体项目可用，原有 SSH 授权不变。核对这次的启动身份后正常关机。此项验证了[一次停机确认的有效期](https://github.com/ceenfay/product-faywork-avm/issues/17)，未触发超时或强制停机。

协议号相同也要核对[能力声明](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm-compatibility.md)。`safeShutdown` 表示只请求正常关机，`bootIdentity` 表示能核对特定一次启动。磁盘的 `generation` 跨重启可保持不变，每次启动的 `bootId` 会变化。旧引擎启动的 VM 可能没有这个字段。先升级引擎、保存工作，用 `faywork avm --json list` 核实目标，将目标虚拟机的 ID 赋给变量 `id`。如需立即正常关机，执行 `faywork avm --vm "$id" stop`。会先询问用户的脚本还需[核对本次启动身份](04-agents-and-workbench.md#选择工作台或原生终端)。下次启动会有新的身份。已失效的确认不能沿用。

[AVM 清单格式](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/catalog.go)取决于所有虚拟机仍需保留的记录，命令协议仍是 1。

| 清单中保留的记录 | 需要的格式 |
| --- | --- |
| 普通虚拟机 | 1 |
| 迁盘、快照试用或清理中的磁盘身份与删除记录 | 2 |
| 私网登录记录，包括手动断开后保留的登录 | 3 |
| 仍在复制或尚未处理完的克隆 | 4 |
| 仍有待核对的快照或备份记录 | 5 |

同一清单取最高值。即使只想选择另一台虚拟机，不能读取该格式的旧引擎也会拒绝改写。升级后仍可用新版管理其他虚拟机。完成或放弃最后一项克隆不会清掉任何私网登录。只要还有一台 VM 留有私网登录，清单就至少需要格式 3。处理后按现存记录自动调整，无需手改文件。清理未完成的副本或确认已经写入的正式副本后，格式 5 才能按剩余记录降级。

用 AVM 0.3.2.80 和 0.3.2.89 的正式程序复验，两个版本都拒绝改写含未完成克隆的清单。使用新版按副本 ID 放弃，清单回到格式 1 后，两种旧版均能继续读写。保留私网登录期间，0.3.2.80 发起的 16 次访问均被拒绝。最后一台退出私网且无其他待办后，清单回到格式 1，旧版恢复访问。另查[保有私网登录的场景](01-vm-lifecycle.md#克隆中断时如何处理)。

[混合版本复验](https://github.com/ceenfay/product-faywork-avm/pull/9)使用 AVM 0.3.2.55 的已发布程序。在 A 的清理中断后，旧版选择 B 曾导致 A 的清理记录丢失。加入版本检查后，旧版在两个中断位置都拒绝写入。新版可继续切换与清理，完成后旧版恢复访问。另验两台 VM 同时有待清理记录时，完成第一台仍不会提前解除限制。

## 安装和启动

**远端后端覆盖范围。** FayWork 随桌面包提供 Linux 与 macOS 两套系统各自的 x64、arm64 后端。[普通 SSH](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/docs/REMOTE.md)按远端系统和架构部署。WSL 和受管 VM 仍使用 Linux 后端。四种后端的打包校验与在对应系统上真实登录、重连和升级要分开记录。

Cage 主线连接远端时，只对 [SSH Agent 列出密钥](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/remotehost/connector.go#L105-L129)设置 15 秒时限。取得密钥列表后清除这段时限，以便后续签名。[拨号和握手](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/remotehost/connector.go#L193-L217)仍有各自的限制。测试时分别模拟代理无响应、网络慢和用户等待确认，记录实际中断的步骤。

**通过 SSH 部署到远程 Mac。** Cage 支持[连接现有工作台或安装并启动](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/cloud.md)。自动部署要求 macOS 14 或更新版本及硬件虚拟化。首次部署要确认目标主机、用户、架构和路径。[远端安装脚本](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/remotehost/mac_install.sh)复核文件摘要、开发者签名、系统信任、版本与架构，不覆盖旧应用。断开 SSH 后保留后台。FayWork 的 SSH 后端部署与受管 VM 的升级各有独立流程。

**原生桌面。** Cage 的 [Windows 终端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/windows.md)优先使用随包的 OpenConsole ConPTY。macOS 可开启默认关闭的[菜单栏入口](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/settings.md)，在进程仍运行时重新打开窗口。测试同机安装和升级时，应分别检查窗口关闭、后台驻留、进程退出和登录保留。

**Linux 窗口和图标。** 从 [0.23.2.13](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.13) 起，[打包配置](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/electron-builder.yml)让 Wayland 应用标识、X11 窗口类和桌面启动器对应到 `faywork-desktop`。旧桌面环境可能需要刷新启动器缓存。

**Wayland 第一次打开窗口。** [主窗口](https://github.com/ceenfay/product-faywork-app/blob/beb45a7d33dd990df57bb8ffb14f07a2c958e2ba/packages/desktop/src/main/first-show.ts)通常在首次绘制时显示。如果一直收不到信号，8 秒后会尝试显示一次。已显示、隐藏、最小化或关闭窗口时，自动显示会取消。其他平台沿用首次绘制事件。[源码检查](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247/job/162336936550)覆盖首次显示的 18 项和桌面标识的 1 项。它们验证窗口逻辑和配置，用户桌面的实际图标归属需要另行观察。

**首窗和托盘复验。** 用 [0.23.2.13 的 DEB 和 AppImage](https://github.com/ceenfay/product-faywork-app/actions/runs/52509347824/job/162450876087) 分别在隔离的 Wayland 和 X11 会话启动。四组都找到与启动器对应的窗口，核对了托盘传出的 32 像素图像。关闭窗口后可以从托盘恢复并退出，进程退出后窗口和托盘注册均消失。[四组记录](https://github.com/ceenfay/product-faywork-app/issues/57#issuecomment-8184461538)保留了首次复核的时间差。实际用户桌面已有的启动器缓存、主题和图标排列仍需另查。

**Linux 上的便携桌面应用。** 从 [0.23.2.10](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.10) 起，命令行能识别文件名含直单引号或弯单引号的 FayWork AppImage。有效的登记副本优先于 DEB。若旧目录已变成文件，则继续查找 DEB。没有找到会显示帮助。显式路径无效或缺少权限时仍会提示原因。

**Mac 上已移动的桌面应用。** 从 [0.23.2.10](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.10) 起，若已记录的路径中某一层目录变成了文件，运行 `faywork` 会继续查找安装位置。有效的已登记副本优先。命令行会先核对解析后的实际目录和应用标识，并保留路径中的空格、中文和引号。

**安装来源。** [FayWork 2026.12.1.1 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1)提供五份桌面安装文件和两份 Android APK。Desktop 与 Code 通过[版本锁](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/avm.lock.json)使用同一版 [AVM 0.3.2.113](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.113)。

### 2026.12.1.1 安装包

平台 | 已复核 | 仍需验证
--- | --- | ---
macOS | Intel Mac 在隔离目录运行随包命令，15 项通过。随包后端完成终端读写、调整窗口、两次会话和 6 次远程调用。断开一条测试隧道后自动恢复，原核心进程保留。 | 连接使用本机 Shell，未登录远端 Mac。两份 DMG 内的应用均使用临时签名，Gatekeeper 都拒绝了启动评估。尚未完成 Apple 公证。
Windows | [打包作业](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163129175381)核对随包入口。另从发布页取回的安装器已核对文件摘要和版本。 | 安装器未签名。[Windows 复验](https://github.com/ceenfay/product-faywork-app/actions/runs/52729351123/job/163194644466)在解包时退出，尚未验证交互安装与真实 WSL。
Linux | [发布构建](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163129175323)核对 DEB 和 AppImage 内的命令入口。 | [Linux 桌面复验](https://github.com/ceenfay/product-faywork-app/actions/runs/52728078066/job/163190343865)的全新安装环节未通过。X11、Wayland 升级和发布包双 VM 浏览器交接另验。
Android | [两份 APK](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163127041326)均使用原证书和包名，v2、v3 签名通过，图标资源和通知入口已复核。 | [Android 16 覆盖升级](https://github.com/ceenfay/product-faywork-app/actions/runs/52730415184/job/163198527082)后，新版通过系统包检查。测试在点击旧通知前中止，系统栏图形和旧卡片跳转仍待验证。

五份桌面安装文件均带有 Linux 和 macOS 的 x64、arm64 后端，共核对 20 份。随包的 Code 和 AVM 也逐项核对了平台和版本。

**FayWork Code 的公开安装。** [打包作业](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163176630436)核对主包和六个 AVM 平台包，因缺少发布令牌跳过提交。2026-12-30 18:08（北京时间）匿名查询公共 npm，七个包均返回 404。可先用桌面版附带的命令行。发布进度见 [App #51](https://github.com/ceenfay/product-faywork-app/issues/51)。

**独立命令行。** 在 Intel Mac、Apple Silicon、Linux x64、Windows x64 和 Apple Silicon 上的 Linux ARM64 容器中，均从隔离的本地注册表安装 Code 并离线重装。另在 Intel Mac 测试中断和卸载。Windows ARM64 仅检查平台包。

### 以往版本的装机记录

**早期版本的 Code 隔离安装。** 0.23.2.14 在[Intel Mac](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571466244)、[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571463733)、[Linux x64](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571465966)、[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571466517)和 Apple Silicon 上的[ Linux ARM64 容器](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571466182)中通过。各平台用回环注册表安装，在无窗口模式下核对版本、帮助和停机 VM，随后离线重装，检查运行时损坏或缺失时的提示并卸载。[容器检查](https://github.com/ceenfay/product-faywork-app/blob/4d7bbe8ace2fb082d49f71b9dc896cbc98c17534/scripts/faywork-release/arm-probe.mjs)在普通用户下运行，未启动 Linux ARM64 来宾。Windows ARM64 仅核对平台包及程序架构。

**早期版本的桌面包入口。** 0.23.2.14 完成打包后，[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571463733) 和 [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571466517) 分别用随包入口核对无窗口帮助和已停机 VM 的选择。[Linux x64](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571465966) 在隔离显示环境中核对了 DEB 的普通用户入口、窗口复用、解包运行的 AppImage、版本共存和卸载。运行后 VM 仍处于停机状态。这组检查没有在 macOS 和 Windows 上操作真实桌面或修改系统 PATH。

### 当前系列的安装包复验

下表保留 0.23.2 系列的安装与复验记录。两种 DMG、Windows 安装器、AppImage、DEB 和两种 APK 均从发布页下载。按构建时的分片逐一复算 SHA-256，再核对完整摘要、内置组件和图标资源。Android 沿用原包名和签名。Windows 安装器未签名，macOS 临时签名完整，未获公证。下表中的调用次数来自 Intel Mac 临时目录，未启动图形界面或 VM。

| 版本 | 下载文件和清单 | 独立引擎与 Code | DMG 内的引擎与命令行 | 旧配置复验 |
| --- | --- | --- | --- | --- |
| [0.23.2.14](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.14) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129)，1,334,672,180 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.13](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.13) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247)，1,334,671,649 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.12](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.12) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52307253368)，1,334,684,295 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.11](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.11) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52264292024)，1,334,675,639 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.10](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.10) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52073534039)，1,334,649,486 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.9](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.9) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/52050754808)，1,334,756,708 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |
| [0.23.2.8](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.8) | [8 项](https://github.com/ceenfay/product-faywork-app/actions/runs/51970126905)，1,334,685,834 字节，安装包 272 片 | 32 次 | 38 次 | 32 次 |

### 0.23.2.10 安装和升级复验

[先用 Code 创建 VM，再安装 DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/52291260198/job/161715140907)。在断网的 Linux KVM 环境中，普通用户先用离线包全局安装 Code。在创建 VM、安装桌面、首次打开、切到本机、切回 VM 和退出桌面六个时点，九项记录一致，包含 VM 身份、磁盘、启动标识与来宾文件标记。切到本机和退出桌面后，独立安装的 Code 仍可在来宾内执行命令。全程未绑定代理，私网关闭。前两轮测试观察程序退出超时，分别确认清理后，第三轮才完整通过并正常关机。公共 npm 安装及模型调用待验。

[改由独立的 Code 发起切换](https://github.com/ceenfay/product-faywork-app/actions/runs/52307184184/job/161768419899)时，原桌面进程和窗口保持不变。切到本机、回到 VM 和退出后，六个时点的九项身份记录与本次创建时一致。已确认正常关机和回收。

[DEB 首轮](https://github.com/ceenfay/product-faywork-app/actions/runs/52264216859/job/161625218139)的 7 个场景有 5 个通过。两种安装次序和两个版本的升级次序都能唤回原窗口与进程。已登记的 AppImage 路径失效时，直接执行 `faywork` 会打开 DEB，显式指定错误路径则保留错误和窗口状态。

另两组从 0.23.2.3 的停靠浏览器和独立窗口升级，首轮 38 秒内没有看到更新说明。[同包复测](https://github.com/ceenfay/product-faywork-app/actions/runs/52270031403/job/161644460334)加上 0.23.2.7 对照，三组都保留了旧版本记录，并且能自动展示更新说明，从设置重开，确认后再次启动不再弹出。首轮没有记录窗口焦点等状态，超时原因仍待确认。

[解压运行](https://github.com/ceenfay/product-faywork-app/actions/runs/52264216859/job/161625218862)验证了便携版原地升级与换目录后的重新登记。在[独立的 Debian 来宾](https://github.com/ceenfay/product-faywork-app/actions/runs/52262271912/job/161618839931)中，普通用户通过 FUSE 实际挂载了路径带引号的 AppImage。Desktop 安装的命令和从隔离注册表安装的 Code 都唤回了同一窗口、同一进程。退出后挂载被释放。

[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/52257531067/job/161603169053)在受限配置下复核了命令行、7 个消息窗口的 56 次原生图标绘制和 15 项模拟 WSL 路由。安装向导、真实桌面托盘和 WSL 发行版另验。进度见 [App #49](https://github.com/ceenfay/product-faywork-app/issues/49)。

### 0.23.2.7 安装包实测

**0.23.2.7 的 npm 状态。** [0.23.2.7 打包作业](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158966934048)已核对六个平台的 AVM。提交步骤未收到 npm 发布令牌，按[发布脚本](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-release/code.mjs)跳过提交。2026-12-24 05:21 和 2026-12-26 14:09（北京时间）分别在 GitHub 发布前后匿名查询公共 npm 注册表，入口和六个平台包全部返回 404。当时无法从公共注册表安装。此记录仅说明本轮未提交，无法判断其他提交或私有包状态。进度见 [App #51](https://github.com/ceenfay/product-faywork-app/issues/51)。

**下载文件。** 按序号对七个安装包逐段计算 SHA-256，与四项构建作业上传时记录的 272 个分片一一相符。完整文件和 `SHA256SUMS` 也与[发布作业](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158956753661)和 GitHub 记录一致。[Android 两个 APK](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158933712624)使用包名 `com.ceen.faywork`、版本码 `23002007` 及同一张签名证书。

**Linux ARM64 的命令行。** [0.23.2.7 的构建日志](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158933712655)确认，Apple Silicon 上的 Linux ARM64 容器已用普通用户完成回环安装、创建停机记录、离线重装和卸载。尚未在 Linux ARM64 宿主验证虚拟机启动。

**Linux 升级。** [DEB 构建机](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158935583453)在临时容器里从 0.23.2.3 升级。普通用户即使在 PATH 中找不到 Node，也能运行桌面自带命令。重复打开时恢复同一窗口，测试 VM 保持停机。解包后的 AppImage 读到同一条记录。另验重装、同名命令冲突和卸载。

**Linux 的更新说明。** [首轮补测](https://github.com/ceenfay/product-faywork-app/actions/runs/51908947325)中，DEB 的 3 组检查把全部 11 条说明当成首屏预期，实际显示 5 条。AppImage 的 2 组也在检查更新说明时失败。[工作台](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/components/ReleaseNotesDialog.tsx)默认只显示摘要，展开后才显示全文。

**整轮复验。** 修正检查脚本后，重新执行全部 9 个场景。[DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/51912137395/job/160499647154)覆盖两种安装顺序、旧版的两种浏览器布局、现有环境和两种升级顺序。[AppImage 解压运行](https://github.com/ceenfay/product-faywork-app/actions/runs/51912137395/job/160499647356)覆盖原地升级和移动后重新登记。共 11 次展开和收起，均按原文顺序从 5 条变为 11 条，再恢复 5 条。该轮未测 FUSE 挂载，使用的是停机环境。

**macOS 系统信任。** 两个架构的应用均使用临时签名，未附公证票据。[Intel Mac 上的 Gatekeeper](01-vm-lifecycle.md#macos-的签名与首次打开)对两者均拒绝放行。此项只检查系统分发策略。

**随包命令。** 两种 DMG 分别检查应用结构、Code、AVM、Node 和两种客体后端。在 Intel Mac 上对 x64 包执行 27 次隔离命令，涉及版本、帮助、两条停机记录切换、网络和未完成归档查询。ARM64 包只做静态核对，未在这台 Mac 上运行。

**Intel Mac 命令行。** 用两版 DMG 中的应用副本和本地打包的 Code，在临时目录里从 0.23.2.6 换到 0.23.2.7。先装 Code 时检查 25 次，先放入桌面应用时检查 23 次。换版后尚未重新登记入口时已能找到新版本和 AVM 0.3.2.111。移走桌面应用后能找到独立安装的 Code，跳过无关的同名文件。两者都移除后，原启动脚本按预期返回 127。没有改动用户的应用程序目录或 PATH，未从公共 npm 安装，未启动桌面窗口。

**Windows x64。** [在 Windows 上解包检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51908320955/job/160487525599)确认版本、Code、AVM、两种客体后端及 7 种尺寸的程序图标。安装器、主程序、命令行助手和 AVM 均未带 Authenticode 签名。对安装登记、双版本提示、命令转交及 15 项 WSL 调度使用模拟环境。未安装到宿主，未启动图形桌面、WSL 或 VM。

**Android 静态检查。** ARM64 和 ARMv7 均通过 APK 签名方案 v2、v3 检查，沿用 0.23.2.6 的同一证书。每包有 29 个对应架构的原生库、20 张按屏幕密度提供的图标与启动图、2 份通知图标。两份 APK 的 DEX 文件摘要一致，每包 14,588 个类，3 个原生模块各登记一次。文件检查只能确认资源与注册信息。

**Android 16 模拟器。** [签名 ARM64 包四组检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51910496403/job/160494837702)中，升级、SSH 和浏览器的受控检查通过，推送未通过。从 0.23.2.3 升级到 0.23.2.7 后，应用 UID、SSH 身份、配对、权限和通知偏好保留，本地通知可回到指定会话。从 0.23.2.6 升级后，原只读配对仍可使用，手机可重新启动已停止的后端。另用不同测试身份核对只读和可操作权限。

[浏览器触摸与输入法](07-browser-collaboration.md#谁能操作)使用专用测试输入法。预编辑两次后只写入一次中文，未覆盖日常输入法。离线推送四次暖启动点击均超时。[第四次复验](https://github.com/ceenfay/product-faywork-app/actions/runs/51927545610/job/160549152857)中，当前会话已可见或电脑不匹配时均保持静默，冷启动点击打开会话 B。整轮未通过，见[单条通知与多条链接的区别](04-agents-and-workbench.md#手机提醒与审批)。以上均未使用手机真机或个人账号。

**Code 独立安装。** [Intel Mac](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158933712603)、[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158935583432)、[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158935583397) 和 [Linux x64](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158935583453) 分别在临时目录用本地包检查无图形界面的入口、VM 身份、离线重装、缺少运行时和卸载。这些检查不代表公共 npm 已公开发布。

**Linux 命令行启动双机。** [Linux x64 实测](https://github.com/ceenfay/product-faywork-app/actions/runs/51907636370/job/160485335393)在没有桌面应用的环境中，从本地回环注册表安装 Code 和对应平台包。关闭注册表后，`faywork shell` 与 `faywork avm shell` 分别启动两台 Debian KVM 客体。选择变化和一次性命令均未改变启动身份。停止 A 后 B 保持运行，私网始终关闭。离线重装、卸载与临时资源清理通过。未从公共 npm 安装，未使用模型凭据。

### 0.23.2.6 安装包实测

五个桌面包、两个 Android APK 和 `SHA256SUMS` 已发布。七个安装包逐个核对长度和摘要。发布页摘要能验证下载内容，操作系统还会单独判断签名与信任。

- macOS 两种架构的 DMG 均核对了应用标识、组件、AVM 虚拟化权限及签名。使用临时签名（ad hoc），没有 Developer ID 公证，macOS 仍可能阻止打开。Intel Mac 在隔离目录实际运行随包命令，创建两条停机记录并切换 A → B → A，检查网络状态，没有启动 VM。Apple Silicon 此项只核对包内文件。
- [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50751739920/job/156610045028) 安装器的 104 段内容与独立下载结果一致。核对内置程序、助手和私网命令，受限运行 Code，并模拟首次启动和系统调用。安装器与主程序没有 Authenticode 签名。未实际安装、修改注册表或 PATH，也未启动图形桌面或 VM。
- Linux 的 AppImage 和 DEB 未带内嵌签名。[0.23.2.6 AppImage 挂载](https://github.com/ceenfay/product-faywork-app/actions/runs/50754386247/job/156618426132)在无网卡的 Debian 13 KVM 内以普通用户通过 17 项检查。重复启动保留运行文件，直接运行 `faywork` 唤回原窗口与进程。关窗后后台服务仍能使用挂载文件，空闲退出后自动卸载，没有遗留挂载。
- Android 两个 APK 的包名均为 `com.ceen.faywork`，版本码为 `23002006`。证书与原预发布版一致，v2 和 v3 签名均通过。实际运行的范围见下方 SSH 升级记录。

[Android SSH 升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50752240901/job/156612555529)在同一模拟器内从 0.23.2.5 覆盖安装 0.23.2.6，保留应用 UID、SSH 身份、配对时间和只读权限，并能重新启动已停止的后端。另用独立身份核对只读、可操作配对。该轮第 43 步成功，整项作业未通过，这里只计 SSH 子项。

[Android 16 模拟器复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50772052409/job/156678275247)的升级和 SSH 两组通过。0.23.2.3 覆盖升级后保留 SSH 密钥、配对和通知偏好，本地通知能唤回原会话。0.23.2.5 升级后可用原身份重新启动后端。整轮仍未通过。离线推送保留订阅并定位到系统通知，点开后助手检查失败。浏览器接管和触摸成功，输入法显示后未确认下一帧。两项都已清理测试设备。

Linux 1 用 0.23.2.6 发布包在隔离桌面完成同轮九个场景。[DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/50772151198/job/156677258817)覆盖两种安装顺序、旧停靠布局、旧独立窗口、同版重开和两种升级顺序，共 257 条检查记录。[AppImage 解压运行](https://github.com/ceenfay/product-faywork-app/actions/runs/50772151198/job/156677258520)覆盖原位升级、移动到新路径和重新登记，共 62 条检查记录。两项都核对了已停机 VM 和私网默认关闭，并清理了各自的容器、镜像和临时目录。FUSE 挂载见上面的独立测试。

Linux DEB 另查了[旧浏览器布局升级](07-browser-collaboration.md#浏览器在哪里)和[双版本并行打开](01-vm-lifecycle.md#旧版虚拟机接管)。升级前先完全退出旧版，避免打开新版时仍在使用旧进程。

### 命令行与各平台启动

**FayWork Code 0.23.2.6 的隔离安装。** [macOS Intel](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156567992169)、[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907867)、[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907683)、[Linux x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907743)、[Linux ARM64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156567992172) 用临时 npm 仓库分别执行安装、查看帮助、运行 AVM、创建和选择已停止的 VM、离线重装、拒绝损坏或缺失的引擎以及卸载。Linux ARM64 使用 Apple Silicon 上的无外网 Linux 容器，普通用户仅有回环接口，未验证虚拟机开机。Windows ARM64 完成交叉编译和文件校验，未实际运行。

在 Intel Mac 的临时目录里，用合入提交 `f3a34847` 重建 FayWork Code 0.23.2.6 入口包，125,316 字节，SHA-512 与本次打包记录一致。离线安装后通过 15 项启动模拟，另测旧应用标识、重新登记和卸载。覆盖窗口唤回、无图形会话和拒绝打开 Antumi。使用真实 npm、CLI 和同一代码树中五段启动处理逻辑，模拟系统启动器和窗口。未在用户桌面安装。

Windows 自选安装目录后，即使还没打开过桌面，单独安装的 Code 也可通过安装记录查找 FayWork。按固定的安装标识核对当前用户和系统范围的目录、显示名与图标路径。记录不符时跳过，不执行卸载字符串。用 0.23.2.5 和 0.23.2.6 的 Desktop 与 Code 做了 32 次跨版启动模拟，没有修改真实用户注册表。见[入口判断](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/src/desktop-launch.ts)。

Windows x64 安装版连接 WSL 2 时，先找发行版与 FayWork 已有的 Node。缺少可用版本时，优先校验并传入随包的 Linux x64 归档。源码版或归档缺失、损坏才沿用下载流程。详见[安装顺序](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/WSL.md#安装和启动)。

使用 0.23.2.4 预发布 Windows 安装包内的 Node 归档和候选代码，离线执行实际安装脚本，模拟 Windows 进程入口。冷启动传入 58,330,843 字节，热启动复用原件。另测已有 Node、损坏回退和写入失败等 21 项。没有启动真实 WSL 发行版。

[Linux 端实测](https://github.com/ceenfay/product-faywork-app/actions/runs/50625987089/job/156213915294)用提交 `502c9033` 的安装与重连代码，通过真实 SSH 连接隔离的 Linux 用户。FayWork 找不到系统 Node 时只传输一次已核对摘要的归档，冷启动、断线重连和升级都运行随包提供的 Linux Node。Antumi 仍用原系统 Node，原终端可继续工作。Windows 启动器、发行版注册信息和 UNC 路径映射使用测试替身。

同一轮以相同的显示名运行多个命令行进程。切换环境后，已开始的命令仍连接原目标，新命令使用新选择。发行版改名后按原标识继续，重建同名发行版后拒绝沿用旧授权。AVM 选择独立保留。此轮用真实 Linux 进程与临时终端，Windows 发行版入口使用测试替身。

[Linux 便携版复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50498543369/job/155816489497)从 0.23.2.4 原位置换入候选包 `27adcb6b`。重复打开窗口和运行命令不再提前删除解压目录。关窗 6 秒后后台仍可用，空闲服务退出后才清理。在相邻配置文件和继承环境中启用 `DEBUG`，两条路径均未在启动日志中输出测试标记或命令参数。使用隔离 Linux 桌面和解压模式，该轮未测 FUSE 挂载。

FayWork 0.23.2.5 预发布包通过 [DEB 升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50663375082/job/156330945616)的 77 项检查和[便携版](https://github.com/ceenfay/product-faywork-app/actions/runs/50661149754/job/156324001584)的 44 项检查。另在独立 Linux KVM 内通过 [AppImage 实际挂载](https://github.com/ceenfay/product-faywork-app/actions/runs/50663320602/job/156330779356)的 16 项检查，覆盖关闭窗口后继续运行、恢复原窗口和退出后卸载。[清理复核](https://github.com/ceenfay/product-faywork-app/actions/runs/50665990760/job/156339153957)确认上一轮遗留的 10 个空目录已移除，无文件被删除。

在 Intel Mac 的独立目录使用本地 npm 包，从 FayWork 0.23.2.4 和 AVM 0.3.2.55 覆盖升级到候选提交 `204aa918` 的 0.23.2.5 和 AVM 0.3.2.70。两轮共 113 次命令调用，核对 48 个引擎命令、文本与 JSON 版本。当前环境仍为本机，已选 VM 仍停机且未联网，身份、代次和存储指纹一致。测试后已卸载。公开 npm 分发另验。

## 故障边界

**管理权限。** [配置目录](https://github.com/ceenfay/product-faywork-avm/issues/23#issuecomment-8110765107)按系统账号检查权限，桌面端另核对请求窗口。按 [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1)，同一系统账号下的 Desktop、Code、独立 AVM 和用户脚本共用同一配置目录中的 VM，无需逐个批准程序。换用开发配置仍会看到独立清单。同一账号运行的其他程序也可能管理这些 VM，不能靠撤销某个安装实例来隔离它们。

**本机、SSH 和 WSL。** 合入后的 [Linux 隔离检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538733)通过 31 项。同一用户的开发版、FayWork 和 Antumi 使用独立后端和数据。SSH 目标改变或下线时，命令会拒绝执行。6 项手机配对与重连使用测试客户端，4 项由 Linux 侧 WSL 适配器执行。真实 WSL 发行版和 Android 真机需另验。

[恢复登记](01-vm-lifecycle.md#恢复时怎样识别换盘)与克隆共用目标身份检查。恢复时遇到替换盘会保留原记录。命令协议、清单格式与登录保留规则不变。登记时的身份检查不阻止事后修改同一个文件。

`faywork --json avm list` 在引擎启动前也会返回结构化错误。配置路径无效时退出码为 2，引擎缺失或无法启动时为 1。引擎一旦启动，Code 直接转发输出与退出码。[命令行约定](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/README.md)

在 macOS 上，只有本机 Aqua 图形会话才会请求打开 Desktop。终端来自 SSH、后台会话或无法确认图形会话时，直接运行 `faywork` 会显示帮助。确认图形会话后，若系统阻止启动，则保留对应错误。使用真实 CLI、临时启动脚本和模拟系统调用验证了 20 组不同的会话与启动结果。

Windows 客户端查询状态时允许另一进程完成目录文件的原子替换。旧版在取消启动时[偶发共享冲突](https://github.com/ceenfay/product-faywork-avm/actions/runs/50445676315/job/155652053719)。[固定句柄复现](https://github.com/ceenfay/product-faywork-avm/actions/runs/50448856213/job/155662154466)连续三次失败。新增[并发读取和拒读测试](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/catalog_windows_test.go)，覆盖允许和禁止读取两种系统设置。[修复后在 Windows 上重复十轮](https://github.com/ceenfay/product-faywork-avm/actions/runs/50449082318/job/155662885549)，取消期间可读取完整状态，拒读错误仍然可见。

Cage 0.2.7 的 [gomobile 绑定](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/mobile/bindings/go.mod)改为从同一仓库解析共享模块。FayWork Android 的 [Expo 本地模块](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/package.json)随 App 一起构建，独立 AVM 在桌面和命令行一侧运行。

选择某台 VM 时，其他环境可以继续工作。查询不启动机器，执行工作命令时才请求启动已选的停止环境。[停止操作](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/vm/avm-manager.ts)在工作台仍打开时会复核连接。VM 重启后，即使磁盘代次不变，命令行也会拒绝沿用上一次启动时的停机确认。无法获取连接时仍允许手动停机。一个前台终端退出时，另一个会话和其他 VM 应继续运行。长任务如果依附于终端，应先在客体内安排可脱离终端的运行方式。

### 取消启动与正常关机

**本地停机测试。** Intel Mac 使用 AVM 0.3.2.111 和本地打包的 Code 0.23.2.7，共 25 次调用，其中 11 次由 Code 转发。普通关机遇到不能确认身份的运行记录后，查询仍显示 `unknown`，提示 `shutdown_unconfirmed` 和复查命令。两个隔离回显进程仍能应答，关闭标准输入后退出。使用停机盘和进程替身，未启动 VM。

**停机和重启未得到确认时，工作台如何处理？** [三平台检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51392522881)使用 App 候选提交 `32b37fdb` 的 Desktop 命令处理程序和重新构建的 Code。Linux x64、Windows x64 和 Apple Silicon 每个平台执行 14 组。受控协议进程模拟旧引擎、拒绝强停、启动身份变化和四次关机未确认。桌面保留 A 的工作台和复查提示，收到新确认并停机成功后只释放 A。命令行重放同一请求时没有再次停机或重启。B 的同一测试进程连续响应。

本项使用替身处理 Electron 事件、确认框和引擎响应，未启动图形桌面或真实 VM。实际客体的关机、启动中按 Ctrl+C 和安装包分别核对。

**旧版强停记录。** [Linux 启动取消测试](https://github.com/ceenfay/product-faywork-app/actions/runs/50455208323/job/155682112225)使用 App `a3a126c3` 和 AVM 0.3.2.55。启动 A 时按 Ctrl+C，另一客户端在 509 毫秒后已能在状态和列表中看到取消请求。客体在收到关机请求后 3 分钟仍未退出，宿主强停了 QEMU。日志先记录 `forcibly killing QEMU` 和 `signal: killed`，随后 A 才显示 `stopped` 和 `cancelled`。该作业通过了取消状态和请求重放检查，不能证明 A 正常关机。

重放原请求返回同一错误，没有再次开机。新请求可启动 A，重试命令只写入一次。B 的同一进程连续回答 7 次，两台临时 VM 均已清理。

**修订后的正常停机。** [AVM 0.3.2.105 的 Linux KVM 复验](https://github.com/ceenfay/product-faywork-avm/actions/runs/51360418363/job/158679553760)在 QEMU 启动后中断了 A 的[启动客户端](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/cmd/avm/guest_test.go)。新客户端识别出中断，拒绝连接、执行命令和重启。随后显式请求正常关机，确认 A 已停止。重放原启动请求没有再次开机，B 未重启且后台任务继续推进。

**Windows 客体无响应。** AVM 0.3.2.107 候选有一次启动失败。对[已核对身份的测试 VM](https://github.com/ceenfay/product-faywork-avm/actions/runs/51374747627/job/158728646031)，使用原来的 `generation` 和 `bootId` [再次请求正常关机](https://github.com/ceenfay/product-faywork-avm/actions/runs/51375277193/job/158730514355)。191 秒后返回 `shutdown_unconfirmed`，状态查询和列表都显示 `unknown`。本次未能正常关机，没有强停，保留了原测试目录。[随后检查](https://github.com/ceenfay/product-faywork-avm/actions/runs/51375809953/job/158732489881)时，启动代理和 QEMU 两个进程仍在。

当前[关机流程](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmlima/powerdown.go)核对启动盘和运行身份后，向 QEMU 发送相当于按下电源按钮的正常关机请求。[模拟 QEMU 拒绝请求](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmlima/powerdown_test.go)时检查发出的每条指令。普通关机超时应保留现场。

**前一次复验中断。** [App 候选 `32b37fdb`](https://github.com/ceenfay/product-faywork-app/actions/runs/51392770571/job/158791480801) 在 190154 毫秒时报告 `shutdown_unconfirmed`。启动客户端退出后，系统接管 AVM 代理，父进程编号改变，测试断言失败。该轮未完成重放和正常停机验证。修订后的检查仍核对代理和 QEMU 的进程身份及两者的父子关系。本次也观察到启动客户端退出后，原代理进程由系统接管。

**重测同一 Ctrl+C 路径。** [Linux 双 VM 测试](https://github.com/ceenfay/product-faywork-app/actions/runs/51404338822/job/158831672879)以 App 候选源码 `2ba767a1` 和 AVM 0.3.2.111 为基础。启动 A 时只向本次 Code 子进程发送 Ctrl+C。528 毫秒后，另一客户端在状态和列表中看到取消请求。等待超过 3 分钟，在 190702 毫秒时收到 `shutdown_unconfirmed`，原来的两个进程都还在。原请求重放仍提示先查看状态。再次显式请求正常关机后，确认两个进程都已退出。新请求可再次启动 A，重复命令只写入一次。B 的同一进程回答了 18 次，两个客体和隔离目录都已清理。

在 Intel Mac 的临时目录用 AVM 0.3.2.42 和 0.3.2.55 的命令控制器交叉操作。两版使用相同请求编号并发创建，四轮均只生成一条记录。协议不兼容或清单版本过高时提示升级，原件摘要未变。另用真实文件锁和模拟驱动验证五轮停机竞争。停机前排队的旧启动和工作请求均被拒绝，重放不会唤醒 VM，新的三个客户端共用一次工作启动。首次安装挂载依赖时，客体可能另有准备阶段的启动。

[双机停机复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50291395747/job/155122180074)中，命令行在原盘上重启 A，旧工作台拒绝了发给旧实例的停机请求。新 A 仍可输入、调整终端大小和中断命令，B 的原会话继续工作。

[AVM 故障复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50316561793/job/155208069127)还覆盖了引擎文件缺失、清单协议不匹配、能力信息不兼容、响应协议不匹配。四种情况下，桌面环境控制器和已编译的 CLI 都能保留本机与 SSH 选择。隔离容器里的实际 SSH 命令仍可运行，原有连接配置未变。Electron 外壳和故障引擎使用测试替身。

[Linux 双用户复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50320883552/job/155223146358)使用两个不同的非 root 账号。两人用相同请求编号分别创建并选中自己的虚拟机。互相读取清单、切换、查询、创建及重放共 14 次，都被拒绝。不兼容的客户端收到升级提示，原目录权限和两套清单、操作记录未变。

排查时先对照[调用说明](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm.md)和[联合验收脚本](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/probe-faywork-avm.mjs)。分别检查客户端退出、工作台连接中断、客体停止和物理磁盘不可用四种情况。[同用户的隔离复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50286606804/job/155106035726)覆盖有序退出、真实 SSH、手机协议和 WSL 的 Linux 端。

### 云端镜像和显示尺寸

Cage 的[云端镜像构建](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/deploy/cloud/build-guest.sh)统一用 Bash 安装客体工具和服务。[受限容器中的窗口调整](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_desktops.go)先核对目标进程和显示服务的可达性。FayWork 的普通 SSH、WSL 后端部署和受管 VM 浏览器走不同路径，需分别验证安装及窗口缩放。此次 Cage 调整不涉及本地 VM 迁盘、快照或项目授权。

### 软件维护与日常连接

Cage 的[维护控制接口](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/gate_control.go#L127-L168)允许宿主临时授权安装任务，并在结束时撤销。日常业务的联网许可和维护权限各有期限，详见[安装时联网](03-network.md#软件安装时怎样联网)。FayWork 通过锁文件固定 AVM，比较 Cage 的变化不会自动改变现有 VM 的权限。

### 浏览器软件包的安装边界

Cage 的[客体软件包安装脚本](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/guest-apt.sh)仅把维护配置作为 `apt-get -c` 的输入，并清除继承的 `APT_CONFIG`。这避免 Chrome 安装脚本把配置文件名当作可执行程序。FayWork 核对客体工具时，应分开检查下载来源、摘要、安装权限和安装进程继承的环境。宿主侧的代理凭据、登录链接和工具配置不应交给客体安装脚本。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [术语表](../../GLOSSARY.md) · [后续验收建议](06-priorities.md)

**FayWork 复用了 Antumi 的远程后端部署方式，自行管理 VM。** 从后端看，每台 VM 是一台可通过私有 SSH 连接的 Linux 机器。从用户看，FayWork 还负责创建系统、保存磁盘、控制网络和同时保留多个工作台。

## 从窗口到进程

```text
FayWork 桌面窗口
├── 默认工作台 → AppBackend → 本机、WSL、普通 SSH 三选一
├── VM A 工作台 → VmBackend → SshSession → A 的 core、daemon、Agent
└── VM B 工作台 → VmBackend → SshSession → B 的 core、daemon、Agent

环境管理器 → Lima → 创建、启动、停止和删除各台 Debian VM
           → 私有管理连接 → 安装系统工具、设置每台 VM 的网络策略
```

| 职责 | FayWork | Claude-Cage |
| --- | --- | --- |
| 工作台与后端 | Electron 保留每个已查看环境的页面和连接。Antumi 的 core 管任务、Git 和数据，daemon 持有 Agent 进程及终端 | Cage 工作台和控制服务管理 Claude、环境及受管代理。本地配置分别启动，另有 CLI |
| 虚拟机引擎 | App 校验并准备上游 Lima 发行包，按宿主选择 VZ 或 QEMU。同一应用配置使用私有 Lima 根目录，每台 VM 有各自的实例目录 | 基于 agent-vm 演进。Go 模块指向仓库内维护的 Lima、sshocker 和 gvisor-tap-vsock 等依赖版本 |
| 连接与重连 | `VmBackend` 复用 `SshSession` 部署 Linux 后端。连接绑定到指定 VM，失效后不会悄悄改到本机或启动已停止的 VM | 本地控制服务管理 VM 与工具连接。另有 SSH 云端模式，服务器容器可独立于本机 VM 工作 |
| 桌面资源归属 | 窗口、请求、浏览器会话和插件页面跟随所属工作台。切换只更新显示与焦点 | 每份本机配置有独立工作台和浏览器画面。浏览器进程随 Linux 环境运行 |
| 网络控制 | 通过私有管理连接设置 VM 内的 nftables 规则。桌面浏览器走到 VM 的通道 | 受控虚拟网络、内置代理、出口检查和限时联网许可配合运行 |
| 扩展 | 保留 Antumi 的 Agent 适配器、插件 SDK、技能库和 MCP 接口 | 使用 Cage 的插件与权限体系，允许显式授权的宿主能力 |

## Cage 的轻量 SSH 客户端

Cage 主线的 [SSH 连接检查](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/internal/remotehost/connector.go#L77-L99)也接受 Windows 上已运行的工作台。导入 [SSH 主机](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/docs/guide/cloud.md#L78-L82)时，macOS 和 Linux 会展开 IdentityAgent 路径起始的 `~/`，Windows 仅接受本机命名管道。FayWork 的 SSH 后端和本地 Windows 上的 WSL 属于不同环境，两者要分别验收。

[上游 #1809](https://github.com/Lee-xeo/Claude-Cage/pull/1809) 将轻量 SSH 客户端和 Linux 容器服务单独构建。轻量端启动后选择 SSH 主机，可部署远端容器服务，不在本机建 VM。完整版仍保留本机 VM。[断开远端连接](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/agent.md#L277-L291)后服务器上的任务继续运行。

可借鉴的是[文件操作与连接的绑定](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/desktopclient/remote_files.go#L52-L94)。在 A 打开文件选择框，等选好文件时用户已切到 B，应重新核对目标及原连接是否有效，不能把文件发给 B。FayWork 还要保留 A 已获授权的后台任务。仅切换视图不会撤销 A 的任务权限。

## 两种切换的区别

- 在**默认工作台**修改本机、WSL 或普通 SSH 位置，现有逻辑会保存设置并重启应用。
- 在**底栏环境菜单**选择 VM，首次查看时建立该环境的连接和工作台。再次切回已连接的环境时，直接切换显示。原环境不会因为看不见而停止。

因此，“所有本机、WSL、SSH 和 VM 均能在同一窗口并行切换”仍是候选方向。当前也没有让切换动作自动转移任务或跨环境调度工作的约定。

## 哪些代码跟随谁更新

| 位置 | 更新时要检查的内容 |
| --- | --- |
| `src/app` 的 `main` 与 `ceen` | `main` 同步 Antumi，`ceen` 承载 FayWork。上游更改 Linux 后端部署、SSH、浏览器、插件或窗口逻辑时，复核 VM 的连接、执行位置与工作台归属 |
| `src/app/packages/desktop/src/main/faywork/` | FayWork 的环境状态、资源准备、网络、连接、工作台归属。结合 `main/index.ts` 和渲染端入口检查完整行为 |
| `res/cage`、`res/agent-vm`、`res/antumi` | 开发参考。跟踪变化时比较用户能做什么、数据在哪里以及失败时如何恢复。三个参考目录都不参与 App 构建 |

可直接使用共同的底层开源项目。对照到同一种技术，不代表两边使用相同补丁、相同权限或通过了相同的安全验证。

## 核对依据

- 总库的[仓库与参考代码约定](../adr/0001-app-baseline-and-references.md)和[环境生命周期决策](../adr/0002-antumi-first-environment-lifecycle.md)。
- FayWork 的[原有运行位置切换](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/index.ts#L475-L487)、[注册 VM 工作台](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/index.ts#L1518-L1532)、[复用 SSH](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/vm-backend.ts)、[工作台切换](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/desktop-environments.ts#L117-L133)和[资源归属](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-owners.ts)。
- Cage 的[来源声明](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/README.md)、[依赖替换](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/go.mod#L7-L18)、[虚拟网络约束](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/vm/networkconfined.go)、[Mihomo 管理](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/managedproxy/core.go)和[云端容器](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/cloud.md)。

</details>
