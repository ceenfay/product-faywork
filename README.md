# FayWork

FayWork 总库负责组织业务规划、网站、App 和虚拟机引擎 AVM，以及开发时使用的上游参考代码。

| 路径 | 仓库 | 用途 |
| --- | --- | --- |
| `business` | `ceenfay/product-faywork-business` | 业务规划，跟踪 `ceen` |
| `src/website` | `ceenfay/product-faywork-website` | 服务端与官网，跟踪 `ceen` |
| `src/app` | `ceenfay/product-faywork-app` | App 产品代码，跟踪默认分支 `ceen` |
| `src/avm` | `ceenfay/product-faywork-avm` | 虚拟机引擎，跟踪默认分支 `ceen` |
| `res/antumi` | `flyhero/antumi` | Antumi 原版源码参考，跟踪 `main` |
| `res/cage` | `Lee-xeo/Claude-Cage` | Cage 原版源码参考，跟踪 `main` |
| `res/agent-vm` | `sylvinus/agent-vm` | Cage 所基于的原始 VM 项目，跟踪 `main` |

`res` 仅用于阅读、对照和跟踪上游代码，不参与构建。App 和 AVM 各自维护源码与依赖，可独立检出。Desktop 与 Code 通过 [AVM 版本锁](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/avm.lock.json)使用同一套引擎。仓库分工见 [ADR 0001](docs/adr/0001-app-baseline-and-references.md)。

FayWork 沿用 Antumi 的工作台布局，默认在本机运行，也支持多个持久虚拟机环境。切换只改变当前查看对象，其他环境继续工作。定义见 [术语表](GLOSSARY.md) 和 [ADR 0002](docs/adr/0002-antumi-first-environment-lifecycle.md)。[研究结论与实施方案](https://github.com/ceenfay/product-faywork-business/blob/d0000fe3368f76d0e0e9d4c88675f363029308a1/docs/antumi-cage-integration-plan.md) 比较 Antumi、Cage 与 agent-vm，列出接入位置、选型条件及验证步骤。

[FayWork 与 Claude-Cage 能力对比](docs/cage/README.md) 按虚拟机、环境隔离、网络、Agent 工作台和技术架构分篇记录差异，另列待验收的建议。更新 App、AVM 或跟踪 Cage 时，运行 `sh tools/check.sh` 核对三条分支的提交变化。

## 下载预发布版

登录有 App 仓库权限的 GitHub 账号，下载 [FayWork 2026.12.1.1](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1)。后续版本可在 [Releases](https://github.com/ceenfay/product-faywork-app/releases) 手动下载更新。每个版本附带 `SHA256SUMS`。

旧版 0.23.2.3 的 macOS 应用包在部分系统界面会把修订号显示成预发布后缀。请退出旧版，从上面的发布页下载对应架构的新版并替换应用，无需删除用户数据。打开「关于 FayWork」核对版本。新版本采用四段数字，前三段跟随 Antumi，第四段是 FayWork 的修订号。

| 设备 | 安装包文件名结尾 |
| --- | --- |
| Mac | Apple Silicon 选 `macos-arm64.dmg`，Intel 选 `macos-x64.dmg` |
| Windows x64 | `windows-x64.exe` |
| Linux x64 | `linux-x86_64.AppImage` 或 `linux-amd64.deb` |
| Android | 通常选 `arm64-v8a.apk`，32 位 ARM 设备选 `armeabi-v7a.apk` |

Android 客户端（`com.ceen.faywork`）用于连接桌面工作台。macOS 包使用临时签名，未经 Apple 公证。Windows 安装程序未签名。

从 v0.23.2.2 起，DEB 已修复普通账号无法启动的问题。安装过首版的用户可以直接升级。如需使用任务工作树，请先安装 Git。

向 App 的 `ceen` 分支推送或合入代码后，组织的自托管 runner 会执行源码检查、打包和校验，全部通过后在 GitHub Releases 发布预览版。PR 只执行检查。版本规则、签名和故障恢复见 [App 发布说明](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/FAYWORK.md#自动预发布)。

## 在主界面使用环境

首次打开 FayWork 就能在本机工作。再次打开时，工作台会尝试恢复上次的选择。已停机的 VM 不会因此启动。用工作台底栏选择本机、SSH、WSL 2 或虚拟机。按 `Cmd/Ctrl+Shift+E` 管理环境。切换只改变当前查看目标，其他任务和终端继续工作。

1. 在「创建虚拟机环境…」里选择名称、磁盘位置、容量、处理器、内存和工作账号。可同时设置主机名、时区和语言。所选磁盘需要支持私有权限和稀疏磁盘文件。如果目标磁盘或目录已更换，请重新选盘。创建失败时可在对应的环境行重选，另一份表单中新填的内容会保留。提交后表单会收起，环境列表会显示准备和启动进度。启动时可在对应 VM 行取消操作。首次查看才准备工作台。
2. 需要用自己的项目时，先停机，再从「共享宿主目录」授权。桌面版默认只读。允许读写后，VM 内的进程可以直接修改或删除宿主原件。把备份保存在共享目录之外。
3. 新 VM 默认离线。宿主可以单独下载并校验系统镜像和工具。在「代理节点库」添加节点，给每台 VM 锁定最终节点的 IPv4 地址。出口地区采样通过 Claude 和 ChatGPT 的共同支持范围检查后，业务流量才能经代理联网。普通连接或 DNS 查询遇到代理限流时，当前请求失败，其他已获许可的连接可继续。地区检测网站限流时，会经同一节点尝试备用检测。出口复查失败时，该 VM 的旧许可失效，已有外网连接也会断开，后续仍沿原节点复查。若手动暂停，请选择「恢复并验证」。以上情况均不会回退直连，VM 管理通道仍可用。
4. 停止前先保存工作。停止、重启和取消启动只请求正常关机。如果确认后 VM 已经重新启动，请核对状态并重新确认。若超时，请在「管理环境」刷新，或用 `faywork avm --vm <ID> status` 复查。确认停机后再迁移。迁盘与恢复后，先试用新副本，再决定是否清理原件。删除环境会移除私有磁盘及数据。详见[环境管理](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/docs/FAYWORK-ENVIRONMENTS.md)。
5. 备份或快照创建中断后，在「管理环境」查看[未完成的副本](docs/cage/01-vm-lifecycle.md#快照和备份创建中断)。命令行可运行 `faywork avm snapshot --pending` 和 `faywork avm backup --pending`。先核对路径与归属，再逐项确认。

### 在命令行中选择目标

Desktop 附带 FayWork Code。2026.12.1.1 尚未在公共 npm 发布，使用命令行时请先选用桌面版附带的入口。[各平台命令入口](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/FAYWORK.md#使用桌面版附带的命令行)按安装方式区分。直接运行 `faywork` 会打开已安装的 Desktop。没有图形会话或找不到 Desktop 时显示帮助。若系统拒绝启动，命令会报告错误。在命令行可单独管理虚拟机。

```sh
faywork env list --json
faywork avm create dev
faywork env current vm:dev
faywork avm current
faywork shell
```

`env current` 读取 Desktop 和 Code 共同保存的目标。临时查看通知不会改写它。选择已停机的 VM 后，直到你启动并查看该 VM，窗口可能仍显示原工作台。选择受 AVM 管理的 VM 后再切到本机、WSL 或 SSH，`avm current` 会记住上一次选中的 VM。查询不会开机。针对受管 VM 的工作命令会启动已停止的目标，无法确认身份时会报错。原生工具需在各自的环境安装并登录。[命令说明](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/cli/README.md)

若切换未确认就中断，下次打开或查询时会[尝试恢复原选择](docs/cage/04-agents-and-workbench.md#选择中断后先核对目标)。另一终端后来单独选定的 VM 会保留。可分别运行 `faywork env current` 和 `faywork avm current` 核对目标，查询不会开机。比如从 VM 切到 WSL 后，`faywork shell` 进入 WSL，`faywork avm shell` 仍进入上一次选定的 VM。

### 浏览器与登录

从右上角进入当前环境的空间总览，选择卡片打开完整浏览器。在总览再点同一按钮可回到工作台。Agent 使用的空间默认只能旁观，需要操作时可以移动控制条并接管，处理完再交还。

本机用 Electron 内置 Chromium。受管 VM 在自己的系统内运行 Chromium，同一环境内获授权的空间可以复用网站允许共享的登录状态。首次使用若缺组件，需要先验证节点再安装。下载文件保存在该 VM 的 `~/.faywork/downloads`。本机原有下载仍保留在原目录。普通 SSH、WSL 的网页都由桌面渲染。SSH 普通标签经远端服务器联网，WSL 标签沿用宿主系统网络。[浏览器与文件传入](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/docs/FAYWORK-BROWSER.md)

### 版本和安装

在工作台或用 `faywork --version` 核对四段版本号。桌面、托盘和 Android 使用白色 F 的紫色叠窗图标，应用标识和数据位置保持不变。若已有旧版在运行，请完全退出后再打开新版。关闭窗口后仍可能有托盘进程。

### 运行条件

各平台需要 OpenSSH。Windows x64 需要启用「Windows 虚拟机监控程序平台」，首次启动会准备独立的 QEMU。Linux 需要 KVM、QEMU 和 UEFI 固件。Intel Mac 和 Apple Silicon 使用系统虚拟化框架。开发版使用独立配置，单独检出 App 即可按[开发说明](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/FAYWORK.md)构建。本机与普通远程连接可独立于 AVM 使用。

Android 预发布版沿用原有签名，可覆盖安装。使用通知切换电脑后，先核对当前连接，再继续操作。参见[手机提醒与审批](docs/cage/04-agents-and-workbench.md#手机提醒与审批)。

**从文件夹导入技能**

切到目标 VM，打开「设置 → 技能 → 从文件夹导入」。这里选择的是该 VM 里的文件夹，目录下要有 `SKILL.md`。导入后勾选要启用的技能和适用的智能体，保存后在下次启动智能体时生效。其他环境可以独立使用同名技能。

**在环境之间迁移配置**

在来源工作台打开「设置 → 配置迁移」，勾选要迁移的类别并导出。切到目标工作台，在同一页面选择配置文件，核对预览里的新增、更新和冲突项，再点「确认导入」。预览后取消不会写入配置。

智能体引用的技能需要在目标环境重新安装和选择。新增或改动的 MCP 服务默认停用，检查命令、目录和权限后再启用。

导出文件会保留聊天命令和智能体指令。模型服务商的 API Key、MCP 环境变量和请求头的值不会导出，但写在 MCP 参数或地址里的令牌会保留。请妥善保管文件。

## 验收进度

总库固定 [App 9cb33eaf](https://github.com/ceenfay/product-faywork-app/commit/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0) 和 [AVM 062f56d4](https://github.com/ceenfay/product-faywork-avm/commit/062f56d4767d7771185f2f2c8cfaf952ac5e1b66)。使用 [App 2026.12.1.1](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1) 与 [AVM 0.3.2.113](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.113)。App 的[锁文件](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/avm.lock.json)记录引擎版本、提交、协议和产物摘要。

本版基于 [Antumi 2026.12.1](https://github.com/flyhero/antumi/commit/c32d03b199205f43647173e5fd0620e44cab3dc3)。已从 GitHub 下载 7 个安装包和 `SHA256SUMS`，逐包核对摘要。[13 个发布流程作业](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755)均在组织的自托管机器上通过。[验收记录](docs/cage/06-priorities.md#本轮实测范围)区分源码、安装包与实际系统操作。macOS 尚未公证，Windows 尚未签名。请先查看[各平台限制](docs/cage/01-vm-lifecycle.md#mac-首次打开与签名)。

| 使用场景 | 验收结果与适用版本 |
| --- | --- |
| 创建、切换与重开 | 早期版本实测，[取消 B 的创建](https://github.com/ceenfay/product-faywork-app/issues/38#issuecomment-8008190508)后，A 的任务和随后新开的创建表单草稿都保留。[切换过程中退出](https://github.com/ceenfay/product-faywork-app/issues/36#issuecomment-8007778107)会尝试恢复原选择，并保留后来主动选定的 VM。 |
| 两台 VM 同时工作 | 2026.12.1.1 的 [Linux KVM](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163101852749)完成 53 项双机、7 项旧版接管和 17 项备份恢复、克隆与快照回退检查。插件、技能、MCP 和 Chromium 在各自来宾运行。用受控代理暂停 A 时，B 继续传输。 |
| 单独使用命令行 | 0.23.2.7　[独立 Code](https://github.com/ceenfay/product-faywork-app/actions/runs/51907636370/job/160485335393)从隔离注册表安装后启动两台来宾，停 A 不影响 B。公共 npm 尚未发布。 |
| Linux 桌面 | 0.23.2.10 的 [AppImage 实际挂载](https://github.com/ceenfay/product-faywork-app/actions/runs/52262271912/job/161618839931)和 DEB 的两种安装顺序均能唤回原窗口。0.23.2.3 升级后两次等待更新说明超时，[同一安装包复测](docs/cage/05-architecture.md#023210-安装和升级复验)通过。 |
| 浏览器协作 | 0.23.2.7　[旁观时整个浏览器区域不接收操作](https://github.com/ceenfay/product-faywork-app/issues/35#issuecomment-8087486235)，包括新加的按钮和输入框。Android 模拟器接管后能输入中文，撤回后会拒绝过期输入。 |
| Android 通知 | 单条通知与连续点击使用不同的验收场景。[0.23.2.14 的实测](https://github.com/ceenfay/product-faywork-app/issues/59#issuecomment-8214691086)确认，前台在电脑 A，点击电脑 B 的系统通知会转到 B 的目标会话。[覆盖升级](https://github.com/ceenfay/product-faywork-app/actions/runs/52730415184/job/163198527082)时，Android 16 模拟器已从 0.23.2.14 成功安装 2026.12.1.1。测试在点击旧通知前中止，冷启动连续点击和升级前通知的去向仍待核实。详见[手机提醒与审批](docs/cage/04-agents-and-workbench.md#手机提醒与审批)。 |

**Mac 配置权限**　从 0.23.2.8 起，AVM 会拒绝在忽略所有权的卷上新建配置或导入节点。若原配置受影响，请保留原件，先核对环境并正常关机，再按[恢复说明](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/docs/FAYWORK-ENVIRONMENTS.md#在-mac-上恢复配置目录权限)处理。只迁移 VM 磁盘无法恢复配置权限。「网络状态未知」时，无法确认该 VM 已断网。升级前运行的后台进程在正常关机、重新启动后采用新版规则。

[本轮范围和后续验收](docs/cage/06-priorities.md)按操作分类。真实模型、外部账号、Windows 交互式安装、手机真机配对与跨设备恢复仍需单独验收。[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3)继续跟踪这些结果。

<details>
<summary>旧版工作台及 Lima 引擎的验证记录</summary>

当时，App 的 `main` 和 `res/antumi` 已同步到 Antumi [`1b75b5cb`](https://github.com/flyhero/antumi/commit/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901)。自初始基线以来，`ceen` 已合入 329 个上游提交。[上游合入 #25](https://github.com/ceenfay/product-faywork-app/pull/25) 新增外部智能体默认模型设置，修正账号切换后的模型目录，并支持在对话中处理 Pi 扩展的确认与选择。

此前总库固定在 App 的 [`cd184566`](https://github.com/ceenfay/product-faywork-app/commit/cd1845665ef6f02138afb13f640808ebaca60243)，对应 [FayWork v0.23.2.3](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.3)。[App #31](https://github.com/ceenfay/product-faywork-app/pull/31) 将桌面工作台和手机端的产品名统一为 FayWork。[自动构建](https://github.com/ceenfay/product-faywork-app/actions/runs/49718312417) 通过类型检查、10,577 项源码测试、17 项发布回归和桌面构建，另有 38 项源码测试按条件跳过。已下载七个安装包并逐项核对 `SHA256SUMS`。0.23.2.3 的桌面设置页曾显示内部包版本。自 0.23.2.4 起，工作台和发布页统一显示四段数字。

从 v0.23.2.2 升级后，Intel Mac 可以打开原有离线虚拟机，环境名称和工作台数据保留。Linux 实测旧下载文件未被覆盖。Android 16 ARM64 模拟器上覆盖安装保留了应用 UID。[安装和升级记录](https://github.com/ceenfay/product-faywork-business/blob/d0000fe3368f76d0e0e9d4c88675f363029308a1/docs/antumi-cage-integration-plan.md#v02323-产品名称与升级验证)列出了各平台的验证范围。

此前用 v0.23.2.2 的 Intel Mac 发行版实测，切到虚拟机 B 后 A 仍继续工作，停止 A 也不会中断 B。

在 Intel Mac 的两台测试虚拟机中，同一个智能体可以使用不同的默认模型。离线任务启动时各自收到本环境指定的模型，清除一台的设置不影响另一台或本机。[工作台连接清理](https://github.com/ceenfay/product-faywork-app/pull/23)也已复验，后连接的工作台立即退出时，原工作台的连接仍可用。

Linux x64、Apple Silicon、Intel Mac 和 Windows x64 已实测双 VM 的创建与恢复、网络切换、插件、技能、MCP 和受控离线任务审批。Windows 使用组织 runner 的 Session 0。慢速线路的复验会预取部分官方原件并重新核验。各平台的轮次与范围见[验收表](https://github.com/ceenfay/product-faywork-business/blob/d0000fe3368f76d0e0e9d4c88675f363029308a1/docs/antumi-cage-integration-plan.md#逐次合入与跨平台验收)。

该版本未验证的项目包括真实模型和外部账号、Windows 交互式安装、Linux ARM64 桌面端、手机真机配对、完整的升级与回滚、故障恢复和无障碍体验。当时沿用的上游图标现已换成 FayWork 的紫色叠窗图标。Antumi 的项目署名、中转服务、社区和赞助信息保留原名。[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3) 保持开放。

</details>

## 检出

以下命令会一并下载三个上游参考仓库。

```sh
git clone --recurse-submodules https://github.com/ceenfay/product-faywork.git
```

已有总库可以单独检出业务、网站、App 和 AVM。

```sh
git submodule update --init business src/website src/app src/avm
```

部分子仓库为私有仓库，需要相应的 GitHub 访问权限。子模块固定到总库提交记录中的版本。`.gitmodules` 的 `branch` 指定主动更新时使用的分支，不会自动更新总库或合并产品代码。

## App 开发

App 的 `main` 保留 Antumi 原始历史并同步上游，`ceen` 承载 FayWork 改动。远程与同步方式、独立构建和 CI 说明见 [App 开发说明](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/FAYWORK.md)。

需要开发 App 时，在总库执行 `git -C src/app switch ceen`。本地分支可能与总库固定版本不同，仅复现验收版本时保留子模块检出的提交。

`src/app` 已接替 `src/cage`。历史仓库 `ceenfay/product-faywork-cage` 保留已有代码和发布记录。

## AVM 开发

AVM 的 `main` 同步 [agent-vm](https://github.com/sylvinus/agent-vm/tree/59f7a38871203a7327c761383453b1443250ff91) 的原始历史，默认分支 `ceen` 承载 FayWork 的引擎改动。两条分支都推送到 `ceenfay/product-faywork-avm`。同步 `main` 后需另行合入 `ceen`。

远程配置只保存在本地。首次检出 `src/avm` 后，如需跟踪上游，在总库执行以下一次性配置。

```sh
git -C src/avm switch ceen
git -C src/avm config remote.pushDefault origin
git -C src/avm config push.default current
git -C src/avm remote add -t main upstream https://github.com/sylvinus/agent-vm.git
git -C src/avm fetch --no-tags upstream
git -C src/avm branch --track main upstream/main
```

## 更新参考代码

要更新开发参考代码，请在总库执行下方命令，先核对差异再提交新的子模块版本。

```sh
git submodule update --remote res/antumi res/cage res/agent-vm
```
