# 技术来源与接入边界

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 运行时分工

| 源码 | 对外职责 | 升级时先核对 |
| --- | --- | --- |
| [App 的环境管理](https://github.com/ceenfay/product-faywork-app/tree/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/src/main/environments) | 当前查看环境、各工作台连接、页面与通知归属 | 从 Antumi 合入时，保留默认本机、WSL 与 SSH 的启动和命令语义 |
| [App 的 VM 接入](https://github.com/ceenfay/product-faywork-app/tree/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/src/main/vm) | 使用 AVM 的结构化响应，部署工作台后端，处理旧版清单及导入 | 旧盘的归属、代次、工作账号、配置路径和旧授权如何处理 |
| [FayWork Code](https://github.com/ceenfay/product-faywork-app/tree/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/cli) | 运行本机或远程命令，按用户选择透传 AVM 的参数、终端和退出码 | 全局安装和桌面安装使用同一入口，普通 Node 环境可运行 |
| [AVM](https://github.com/ceenfay/product-faywork-avm/tree/37961756f9eac2b59e8a0c88e16deddcddc6d7da/cmd/avm) | 虚拟机清单、磁盘、权限、网络和当前 VM。各客户端按 ID 与代次请求操作 | [版本锁](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/avm.lock.json)中的协议、产物摘要、系统依赖和[命令兼容表](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/docs/avm-compatibility.md) |
| [Cage 客户端](https://github.com/Lee-xeo/Claude-Cage/tree/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/desktopclient) | 按本地或云端环境接入管理服务。轻量客户端可连接远程工作台 | 更新客户端和服务端时核对绑定、文件传输授权、断开与停止的区别 |

FayWork 的两套产品分支各自从上游同步。App 的 `main` 对应 Antumi，AVM 的 `main` 对应 agent-vm。产品代码只在各自的 `ceen` 集成。App 构建消费校验过的 AVM 发布文件。总库的三个 `res` 目录没有运行时职责。见 [ADR 0001](../adr/0001-app-baseline-and-references.md) 和 [ADR 0002](../adr/0002-antumi-first-environment-lifecycle.md)。

## 版本与升级

FayWork 采用四段数字。例如，上游 0.23.2 的第三次修订写作 `0.23.2.3`，升到 0.23.3 后从 `0.23.3.1` 开始。App 和 AVM 各自计数。工作台、命令输出、安装文件和系统属性按各自产品的版本核对。协议编号、第三方工具版本和历史记录保留真实来源。

[发行准备](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/scripts/faywork-release/prepare.mjs)使用预留的修订号，[直接打包](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/scripts/source-version.mjs)读取工作台所在源码的修订号。npm 清单受 SemVer 限制，内部写法由[版本比较器](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/protocol/src/version-order.ts)映射为对应的四段数字。

Cage 的[更新检查](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/appupdate/about.go)在窗口间共用同一次请求和限流等待时间，源码与发行版分别保留上次成功时间。它还兼容了 [Antigravity 2.42 Linux 启动程序更名](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/desktop_app_sources.go)。这两项只描述 Cage，FayWork 的发行和扩展入口另行维护。

预发布版默认从 GitHub Releases 手动更新。Desktop 只有在显式设置 [`FAYWORK_UPDATE_API`](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/src/main/index.ts#L1382-L1384) 后才启用更新检查。Android 预发布包[关闭内置更新](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/scripts/faywork-release/prepare.mjs#L102)。

Desktop 启用[检查更新](https://github.com/ceenfay/product-faywork-app/actions/runs/50283175179/job/155094342310)时只提示带修订号的 FayWork 版本。主服务限流时，备用源也遵守预发布偏好。旧主进程送来的更新版本也会按四段数字显示。更新器只接受名称对应当前系统、架构和目标修订的唯一安装包。跳过某个修订后，重开也不会自动安装它。桌面版使用 `com.ceen.faywork.desktop`，Code 使用 `com.ceen.faywork.code`，Android 预发布版保持 `com.ceen.faywork` 以兼容原有安装。

用候选提交 `204aa918` 启动真实源码后端。手机 SSH 助手的状态和启动结果都显示 0.23.2.5。Desktop 0.23.2.4 会提示后端较新，同版与更高版本不会。测试使用独立目录和模拟 SSH 传输。进程复用仍按原始包版本判断，同版本重复准备时 PID 不变。旧源码服务若没有报告修订号，保留其原有版本。

[Android 开发版](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/FAYWORK.md#在本地开发-android)使用 `com.ceen.faywork.dev`，与正式签名的预发布版分开安装。两者的配对链接和通知分别使用 `faywork-dev` 和 `faywork`。在应用内主动扫码或粘贴时，可读取另一版的配对码。旧预发布手机端需先升级才能识别新的开发链接。iOS 源码版仍使用上游标识，尚未发布。

在 Linux DEB 的打包测试里额外设置了构建机任务编号。打包工具原先会把任务编号追加到版本末尾，修复后只保留四段产品版本。Windows 的数字修订号仍来自发布标签。

Cage 将 Debian 的 [Firefox ESR 主版本](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/tool-versions.env)限定在 153 系列。[安装脚本](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/guest-tools.sh)允许同系列补丁，若已安装更高主版本则拒绝自动降级。[旧账号升级](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/desktop-auth-browser.py)按已知旧值清理偏好，保留原资料目录。账号浏览器通过 [Firefox 扩展](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/tab-extension/background.js)和[显示会话的私有套接字](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/tab-host.mjs)管理标签、导航和历史。FayWork 的[客体 Chromium](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/src/main/browser/guest-chromium.ts)独立维护。

### 同步上游时的许可和品牌

本次发布仍采用 Antumi 0.23.2 基线的 [Apache-2.0 许可](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/LICENSE)。App 的 `main` 已同步到 [Antumi `7c679a88`](https://github.com/flyhero/antumi/commit/7c679a886c0301c9bad021a555dd4916ee51eec9)，这次同步未改变 `ceen` 的发布基线。用两个提交做合并预演时有 36 个文件需要处理冲突，涉及浏览器、对话、工作台和协议等模块。

[上游许可变更](https://github.com/flyhero/antumi/commit/77f92acb6ff37e53aaf0a632c81a22d8ad65e71e)已进入 0.23.3 和 0.23.4 测试版。应用主体改用 AGPL-3.0-only，插件 SDK 使用 MIT。[上游说明](https://github.com/flyhero/antumi/blob/7c679a886c0301c9bad021a555dd4916ee51eec9/README.md#许可)明确保留此前发布版本的许可。引入新版本前要核对相应源码的提供方式、分发许可、npm 包声明与安装包材料。

0.23.2.6 的五个桌面安装包和两个 Android APK 都仍使用 Antumi 0.23.2 基线的图标。核对上游共同祖先 `1b75b5cb`、0.23.2.5 与 0.23.2.6 的八个源文件和实包资源，桌面入口、手机应用与两种通知图标仍沿用原图。上游后续版本已替换部分素材，分发前应核对[上游商标政策](https://github.com/flyhero/antumi/blob/7c679a886c0301c9bad021a555dd4916ee51eec9/TRADEMARK.md)。

[App #57](https://github.com/ceenfay/product-faywork-app/issues/57) 已选定 B 方案「叠窗」。0.23.2.7 处于本地开发阶段。新素材已在源码和资源构建中检查，校验工具能拒绝 0.23.2.6 的七份旧图标样本。仍需用新版实包核对安装、覆盖升级、系统图标缓存、两款应用并排辨识以及实际通知显示。

### 不同版本共用同一组虚拟机

[AVM 清单格式](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/catalog.go)取决于所有虚拟机仍需保留的记录，命令协议仍是 1。

| 清单中保留的记录 | 需要的格式 |
| --- | --- |
| 普通虚拟机 | 1 |
| 迁盘、快照试用或清理中的磁盘身份与删除记录 | 2 |
| 私网登录记录，包括手动断开后保留的登录 | 3 |
| 仍在复制或尚未处理完的克隆 | 4 |

同一清单取最高值。即使只想选择另一台虚拟机，不能读取该格式的旧引擎也会拒绝改写。升级后仍可用新版管理其他虚拟机。完成或放弃最后一项克隆不会清掉任何私网登录。只要还有一台 VM 留有私网登录，清单就至少需要格式 3。处理后按现存记录自动调整，无需手改文件。

用 AVM 0.3.2.80 和 0.3.2.89 的正式程序复验，两个版本都拒绝改写含未完成克隆的清单。使用新版按副本 ID 放弃，清单回到格式 1 后，两种旧版均能继续读写。保留私网登录期间，0.3.2.80 发起的 16 次访问均被拒绝。最后一台退出私网且无其他待办后，清单回到格式 1，旧版恢复访问。另查[保有私网登录的场景](01-vm-lifecycle.md#克隆中断时如何处理)。

[混合版本复验](https://github.com/ceenfay/product-faywork-avm/pull/9)使用 AVM 0.3.2.55 的已发布程序。在 A 的清理中断后，旧版选择 B 曾导致 A 的清理记录丢失。加入版本检查后，旧版在两个中断位置都拒绝写入。新版可继续切换与清理，完成后旧版恢复访问。另验两台 VM 同时有待清理记录时，完成第一台仍不会提前解除限制。

## 安装和启动

**安装来源。** [GitHub 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6)提供桌面与 Android 安装包。[Code 发布任务](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156608899816)完成了六个平台包和入口包的打包检查。本轮未向 npm 提交待审包。2026-12-21 匿名查询七个包均返回 404，公共 npm 暂时无法安装。

### 0.23.2.6 安装包实测

五个桌面包、两个 Android APK 和 `SHA256SUMS` 已发布。七个安装包逐个核对长度和摘要。发布页摘要能验证下载内容，操作系统还会单独判断签名与信任。

- macOS 两种架构的 DMG 均核对了应用标识、组件、AVM 虚拟化权限及签名。使用临时签名（ad hoc），没有 Developer ID 公证，macOS 仍可能阻止打开。Intel Mac 在隔离目录实际运行随包命令，创建两条停机记录并切换 A → B → A，检查网络状态，没有启动 VM。Apple Silicon 此项只核对包内文件。
- [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50751739920/job/156610045028) 安装器的 104 段内容与独立下载结果一致。核对内置程序、助手和私网命令，受限运行 Code，并模拟首次启动和系统调用。安装器与主程序没有 Authenticode 签名。未实际安装、修改注册表或 PATH，也未启动图形桌面或 VM。
- Linux 的 AppImage 和 DEB 未带内嵌签名。[0.23.2.6 AppImage 挂载](https://github.com/ceenfay/product-faywork-app/actions/runs/50754386247/job/156618426132)在无网卡的 Debian 13 KVM 内以普通用户通过 17 项检查。重复启动保留运行文件，直接运行 `faywork` 唤回原窗口与进程。关窗后后台服务仍能使用挂载文件，空闲退出后自动卸载，没有遗留挂载。
- Android 两个 APK 的包名均为 `com.ceen.faywork`，版本码为 `23002006`。证书与原预发布版一致，v2 和 v3 签名均通过。实际运行的范围见下方 SSH 升级记录。

[Android SSH 升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50752240901/job/156612555529)在同一模拟器内从 0.23.2.5 覆盖安装 0.23.2.6，保留应用 UID、SSH 身份、配对时间和只读权限，并能重新启动已停止的后端。另用独立身份核对只读、可操作配对。该轮第 43 步成功，整项作业未通过，这里只计 SSH 子项。

[Android 16 模拟器复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50772052409/job/156678275247)的升级和 SSH 两组通过。0.23.2.3 覆盖升级后保留 SSH 密钥、配对和通知偏好，本地通知能唤回原会话。0.23.2.5 升级后可用原身份重新启动后端。整轮仍未通过。离线推送保留订阅并定位到系统通知，点开后助手检查失败。浏览器接管和触摸成功，输入法显示后未确认下一帧。两项都已清理测试设备。

Linux 1 用 0.23.2.6 发布包在隔离桌面完成同轮九个场景。[DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/50772151198/job/156677258817)覆盖两种安装顺序、旧停靠布局、旧独立窗口、当前版本和两种升级顺序，共 257 条检查记录。[AppImage 解压运行](https://github.com/ceenfay/product-faywork-app/actions/runs/50772151198/job/156677258520)覆盖原位升级、移动到新路径和重新登记，共 62 条检查记录。两项都核对了已停机 VM 和私网默认关闭，并清理了各自的容器、镜像和临时目录。FUSE 挂载见上面的独立测试。

Linux DEB 另查了[旧浏览器布局升级](07-browser-collaboration.md#浏览器在哪里)和[双版本并行打开](01-vm-lifecycle.md#旧版虚拟机接管)。升级前先完全退出旧版，避免打开新版时仍在使用旧进程。

### 命令行与各平台启动

**FayWork Code 0.23.2.6 的隔离安装。** [macOS Intel](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156567992169)、[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907867)、[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907683)、[Linux x64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156573907743)、[Linux ARM64](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593/job/156567992172) 用临时 npm 仓库分别执行安装、查看帮助、运行 AVM、创建和选择已停止的 VM、离线重装、拒绝损坏或缺失的引擎以及卸载。Linux ARM64 使用 Apple Silicon 上的无外网 Linux 容器，普通用户仅有回环接口，未验证虚拟机开机。Windows ARM64 完成交叉编译和文件校验，未实际运行。

在 Intel Mac 的临时目录里，用合入提交 `f3a34847` 重建 FayWork Code 0.23.2.6 入口包，125,316 字节，SHA-512 与本次打包记录一致。离线安装后通过 15 项启动模拟，另测旧应用标识、重新登记和卸载。覆盖窗口唤回、无图形会话和拒绝打开 Antumi。使用真实 npm、CLI 和同一代码树中五段启动处理逻辑，模拟系统启动器和窗口。未在用户桌面安装。

Windows 自选安装目录后，即使还没打开过桌面，单独安装的 Code 也可通过安装记录查找 FayWork。按固定的安装标识核对当前用户和系统范围的目录、显示名与图标路径。记录不符时跳过，不执行卸载字符串。用 0.23.2.5 和 0.23.2.6 的 Desktop 与 Code 做了 32 次跨版启动模拟，没有修改真实用户注册表。 见[入口判断](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/cli/src/desktop-launch.ts)。

Windows x64 安装版连接 WSL 2 时，先找发行版与 FayWork 已有的 Node。缺少可用版本时，优先校验并传入随包的 Linux x64 归档。源码版或归档缺失、损坏才沿用下载流程。详见[安装顺序](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/WSL.md#安装和启动)。

使用 0.23.2.4 正式 Windows 安装包内的 Node 归档和候选代码，离线执行实际安装脚本，模拟 Windows 进程入口。冷启动传入 58,330,843 字节，热启动复用原件。另测已有 Node、损坏回退和写入失败等 21 项。没有启动真实 WSL 发行版。

[Linux 端实测](https://github.com/ceenfay/product-faywork-app/actions/runs/50625987089/job/156213915294)用提交 `502c9033` 的安装与重连代码，通过真实 SSH 连接隔离的 Linux 用户。FayWork 找不到系统 Node 时只传输一次已核对摘要的归档，冷启动、断线重连和升级都运行随包提供的 Linux Node。Antumi 仍用原系统 Node，原终端可继续工作。Windows 启动器、发行版注册信息和 UNC 路径映射使用测试替身。

同一轮以相同的显示名运行多个命令行进程。切换环境后，已开始的命令仍连接原目标，新命令使用新选择。发行版改名后按原标识继续，重建同名发行版后拒绝沿用旧授权。AVM 选择独立保留。此轮用真实 Linux 进程与临时终端，Windows 发行版入口使用测试替身。

[Linux 便携版复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50498543369/job/155816489497)从 0.23.2.4 原位置换入候选包 `27adcb6b`。重复打开窗口和运行命令不再提前删除解压目录。关窗 6 秒后后台仍可用，空闲服务退出后才清理。在相邻配置文件和继承环境中启用 `DEBUG`，两条路径均未在启动日志中输出测试标记或命令参数。使用隔离 Linux 桌面和解压模式，该轮未测 FUSE 挂载。

FayWork 0.23.2.5 正式包通过 [DEB 升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50663375082/job/156330945616)的 77 项检查和[便携版](https://github.com/ceenfay/product-faywork-app/actions/runs/50661149754/job/156324001584)的 44 项检查。另在独立 Linux KVM 内通过 [AppImage 实际挂载](https://github.com/ceenfay/product-faywork-app/actions/runs/50663320602/job/156330779356)的 16 项检查，覆盖关闭窗口后继续运行、恢复原窗口和退出后卸载。[清理复核](https://github.com/ceenfay/product-faywork-app/actions/runs/50665990760/job/156339153957)确认上一轮遗留的 10 个空目录已移除，无文件被删除。

在 Intel Mac 的独立目录使用本地 npm 包，从 FayWork 0.23.2.4 和 AVM 0.3.2.55 覆盖升级到候选提交 `204aa918` 的 0.23.2.5 和 AVM 0.3.2.70。两轮共 113 次命令调用，核对 48 个引擎命令、文本与 JSON 版本。当前环境仍为本机，已选 VM 仍停机且未联网，身份、代次和存储指纹一致。测试后已卸载。公开 npm 分发另验。

## 故障边界

[恢复登记](01-vm-lifecycle.md#恢复时怎样识别换盘)与克隆共用目标身份检查。恢复时遇到替换盘会保留原记录。命令协议、清单格式与登录保留规则不变。登记时的身份检查不阻止事后修改同一个文件。

`faywork --json avm list` 在引擎启动前也会返回结构化错误。配置路径无效时退出码为 2，引擎缺失或无法启动时为 1。引擎一旦启动，Code 直接转发输出与退出码。[命令行约定](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/cli/README.md)

在 macOS 上，只有本机 Aqua 图形会话才会请求打开 Desktop。终端来自 SSH、后台会话或无法确认图形会话时，直接运行 `faywork` 会显示帮助。确认图形会话后，若系统阻止启动，则保留对应错误。使用真实 CLI、临时启动脚本和模拟系统调用验证了 20 组不同的会话与启动结果。

Windows 客户端查询状态时允许另一进程完成目录文件的原子替换。旧版在取消启动时[偶发共享冲突](https://github.com/ceenfay/product-faywork-avm/actions/runs/50445676315/job/155652053719)。[固定句柄复现](https://github.com/ceenfay/product-faywork-avm/actions/runs/50448856213/job/155662154466)连续三次失败。新增[并发读取和拒读测试](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/catalog_windows_test.go)，覆盖允许和禁止读取两种系统设置。[修复后在 Windows 上重复十轮](https://github.com/ceenfay/product-faywork-avm/actions/runs/50449082318/job/155662885549)，取消期间可读取完整状态，拒读错误仍然可见。

Cage 0.2.7 的 [gomobile 绑定](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/mobile/bindings/go.mod)改为从同一仓库解析共享模块。FayWork Android 的 [Expo 本地模块](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/mobile/package.json)随 App 一起构建，独立 AVM 在桌面和命令行一侧运行。

选择某台 VM 时，其他环境可以继续工作。查询不启动机器，执行工作命令时才请求启动已选的停止环境。[停止操作](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/desktop/src/main/vm/avm-manager.ts)在工作台仍打开时会复核连接。命令行重启后即使磁盘代次不变，也会拒绝对已确认更换的运行实例发出旧停机请求。无法获取连接时仍允许手动停机。一个前台终端退出时，另一个会话和其他 VM 应继续运行。长任务如果依附于终端，应先在客体内安排可脱离终端的运行方式。

[Linux 启动取消复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50455208323/job/155682112225)使用 App `a3a126c3` 和 AVM 0.3.2.55。启动 A 时按 Ctrl+C，另一客户端在 509 毫秒时从状态和列表都能看到取消请求。约 181 秒后确认 A 已停机。重放原请求返回同一错误，没有再次开机。新请求可启动 A，重试命令只写入一次。B 的同一进程连续回答 7 次，两台临时 VM 均已清理。

在 Intel Mac 的临时目录用 AVM 0.3.2.42 和 0.3.2.55 的命令控制器交叉操作。两版使用相同请求编号并发创建，四轮均只生成一条记录。协议不兼容或清单版本过高时提示升级，原件摘要未变。另用真实文件锁和模拟驱动验证五轮停机竞争。停机前排队的旧启动和工作请求均被拒绝，重放不会唤醒 VM，新的三个客户端共用一次工作启动。首次安装挂载依赖时，客体可能另有准备阶段的启动。

[双机停机复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50291395747/job/155122180074)中，命令行在原盘上重启 A，旧工作台拒绝了发给旧实例的停机请求。新 A 仍可输入、调整终端大小和中断命令，B 的原会话继续工作。

[AVM 故障复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50316561793/job/155208069127)还覆盖了引擎文件缺失、清单协议不匹配、能力信息不兼容、响应协议不匹配。四种情况下，桌面环境控制器和已编译的 CLI 都能保留本机与 SSH 选择。隔离容器里的实际 SSH 命令仍可运行，原有连接配置未变。Electron 外壳和故障引擎使用测试替身。

[Linux 双用户复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50320883552/job/155223146358)使用两个不同的非 root 账号。两人用相同请求编号分别创建并选中自己的虚拟机。互相读取清单、切换、查询、创建及重放共 14 次，都被拒绝。不兼容的客户端收到升级提示，原目录权限和两套清单、操作记录未变。

排查时先对照[调用说明](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/docs/avm.md)和[联合验收脚本](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/scripts/probe-faywork-avm.mjs)。分别检查客户端退出、工作台连接中断、客体停止和物理磁盘不可用四种情况。[同用户的隔离复测](https://github.com/ceenfay/product-faywork-app/actions/runs/50286606804/job/155106035726)覆盖有序退出、真实 SSH、手机协议和 WSL 的 Linux 端。

### 浏览器软件包的安装边界

Cage 的[客体软件包安装脚本](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/guest-apt.sh)仅把维护配置作为 `apt-get -c` 的输入，并清除继承的 `APT_CONFIG`。这避免 Chrome 安装脚本把配置文件名当作可执行程序。FayWork 核对客体工具时，应分开检查下载来源、摘要、安装权限和安装进程继承的环境。宿主侧的代理凭据、登录链接和工具配置不应交给客体安装脚本。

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
