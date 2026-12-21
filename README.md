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

`res` 仅用于阅读、对照和跟踪上游代码，不参与构建。App 和 AVM 各自维护源码与依赖，可独立检出。Desktop 与 Code 通过 [AVM 版本锁](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/avm.lock.json)使用同一套引擎。仓库分工见 [ADR 0001](docs/adr/0001-app-baseline-and-references.md)。

FayWork 沿用 Antumi 的工作台布局，默认在本机运行，也支持多个持久虚拟机环境。切换只改变当前查看对象，其他环境继续工作。定义见 [术语表](GLOSSARY.md) 和 [ADR 0002](docs/adr/0002-antumi-first-environment-lifecycle.md)。[研究结论与实施方案](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md) 比较 Antumi、Cage 与 agent-vm，列出接入位置、选型条件及验证步骤。

[FayWork 与 Claude-Cage 能力对比](docs/cage/README.md) 按虚拟机、环境隔离、网络、Agent 工作台和技术架构分篇记录差异，另列待验收的建议。更新 App、AVM 或跟踪 Cage 时，运行 `sh tools/check.sh` 核对三条分支的提交变化。

## 下载预发布版

登录有 App 仓库权限的 GitHub 账号，下载 [FayWork 0.23.2.6](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6)。后续版本可在 [Releases](https://github.com/ceenfay/product-faywork-app/releases) 手动下载更新。每个版本附带 `SHA256SUMS`。

旧版 0.23.2.3 的 macOS 应用包在部分系统界面会把修订号显示成预发布后缀。请退出旧版，从上面的发布页下载对应架构的新版并替换应用，无需删除用户数据。打开「关于 FayWork」核对版本。新版本采用四段数字，前三段跟随 Antumi，第四段是 FayWork 的修订号。

| 设备 | 安装包文件名结尾 |
| --- | --- |
| Mac | Apple Silicon 选 `macos-arm64.dmg`，Intel 选 `macos-x64.dmg` |
| Windows x64 | `windows-x64.exe` |
| Linux x64 | `linux-x86_64.AppImage` 或 `linux-amd64.deb` |
| Android | 通常选 `arm64-v8a.apk`，32 位 ARM 设备选 `armeabi-v7a.apk` |

Android 客户端（`com.ceen.faywork`）用于连接桌面工作台。macOS 包使用临时签名，未经 Apple 公证。Windows 安装程序未签名。

从 v0.23.2.2 起，DEB 已修复普通账号无法启动的问题。安装过首版的用户可以直接升级。如需使用任务工作树，请先安装 Git。

向 App 的 `ceen` 分支推送或合入代码后，组织的自托管 runner 会执行源码检查、打包和校验，全部通过后在 GitHub Releases 发布预览版。PR 只执行检查。版本规则、签名和故障恢复见 [App 发布说明](https://github.com/ceenfay/product-faywork-app/blob/ceen/FAYWORK.md#自动预发布)。

## 在主界面使用环境

打开 FayWork 就能在本机工作。用工作台底栏选择本机、SSH、WSL 2 或虚拟机。按 `Cmd/Ctrl+Shift+E` 管理环境。切换只改变当前查看目标，其他任务和终端继续工作。

1. 在「创建虚拟机环境…」里选择名称、磁盘位置、容量、处理器、内存和工作账号。可同时设置主机名、时区和语言。Desktop 创建后请求启动。首次查看才准备工作台。
2. 需要用自己的项目时，先停机，再从「共享宿主目录」授权。桌面版默认只读。允许读写后，VM 内的进程可以直接修改或删除宿主原件。把备份保存在共享目录之外。
3. 新 VM 默认离线。宿主可以单独下载并校验系统镜像和工具。在「代理节点库」添加节点，给每台 VM 绑定最终节点 IP。只有实际出口通过 Claude 和 ChatGPT 共同支持地区的检查后，业务流量才能经代理联网。暂停、断开或许可失效时，本机文件和 VM 管理通道仍可用。
4. 停止 VM 前请先保存工作。[AVM 0.3.2.93 的停机风险](docs/cage/01-vm-lifecycle.md#怎样创建和切换)仍需留意。停止会中断该 VM 中的进程，保留磁盘。删除会清除环境及其私有数据。迁盘、快照与旧版本接管都要先核对试运行结果，再决定是否清理原件。详见[操作说明](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-ENVIRONMENTS.md)。

### 在命令行中选择目标

Desktop 附带 FayWork Code。[各平台命令入口](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/FAYWORK.md#使用桌面版附带的命令行)按安装方式区分。直接运行 `faywork` 打开已安装的 Desktop，找不到时显示帮助。在命令行可单独管理虚拟机。

```sh
faywork env list --json
faywork avm create dev
faywork env current vm:dev
faywork avm current
faywork shell
```

`env current` 读取 Desktop 和 Code 共同保存的目标。临时查看通知不会改写它。选择已停机的 VM 后，直到你启动并查看该 VM，窗口可能仍显示原工作台。选择受 AVM 管理的 VM 后再切到本机、WSL 或 SSH，`avm current` 会记住上一次选中的 VM。查询不会开机。工作命令会启动已停止的目标，无法确认身份时会报错。原生工具需在各自的环境安装并登录。[命令说明](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/cli/README.md)

若切换报错或被中断，请先分别运行 `faywork env current` 和 `faywork avm current`。[本版可能只更新其中一个目标](docs/cage/04-agents-and-workbench.md#选择中断后先核对目标)。核对各自的目标后再执行工作命令。

### 浏览器与登录

从右上角进入当前环境的空间总览，选择卡片打开完整浏览器。在总览再点同一按钮可回到工作台。Agent 使用的空间默认只能旁观，需要操作时可以移动控制条并接管，处理完再交还。

本机用 Electron 内置 Chromium。受管 VM 在自己的系统内运行 Chromium，普通空间共享该环境内的登录。首次使用若缺组件，需要先验证节点再安装。下载文件保存在该 VM 的 `~/.faywork/downloads`。本机原有下载仍保留在原目录。普通 SSH 和 WSL 沿用桌面侧的浏览器连接方式。[浏览器与文件传入](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-BROWSER.md)

### 版本和安装

在工作台和 `faywork --version` 中检查四段数字。前三段来自上游，最后一段是 FayWork 的修订号。安装时核对同一版本的文件名与 `SHA256SUMS`。先完全退出旧版，再打开新版。Linux 实测两个版本先后启动会沿用原窗口，界面没有版本冲突提示。上游与虚拟机引擎各自更新，详见[版本与升级](docs/cage/05-architecture.md#版本与升级)。

### 运行条件

各平台需要 OpenSSH。Windows x64 需要启用「Windows 虚拟机监控程序平台」，首次启动会准备独立的 QEMU。Linux 需要 KVM、QEMU 和 UEFI 固件。Intel Mac 和 Apple Silicon 使用系统虚拟化框架。开发版使用独立配置，单独检出 App 即可按[开发说明](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/FAYWORK.md)构建。本机与普通远程连接可独立于 AVM 使用。

Android 预发布版可覆盖安装。模拟器验证了旧密钥和配对保留，本地通知可回到原会话。[后台推送和浏览器输入法](docs/cage/05-architecture.md#安装和启动)仍在复验，使用前请打开应用确认任务状态。

**从文件夹导入技能**

切到目标 VM，打开「设置 → 技能 → 从文件夹导入」。这里选择的是该 VM 里的文件夹，目录下要有 `SKILL.md`。导入后勾选要启用的技能和适用的智能体，保存后在下次启动智能体时生效。其他环境可以独立使用同名技能。

**在环境之间迁移配置**

在来源工作台打开「设置 → 配置迁移」，勾选要迁移的类别并导出。切到目标工作台，在同一页面选择配置文件，核对预览里的新增、更新和冲突项，再点「确认导入」。预览后取消不会写入配置。如果首次使用引导挡住了按钮，点「退出引导」即可继续。

智能体引用的技能需要在目标环境重新安装和选择。新增或改动的 MCP 服务默认停用，检查命令、目录和权限后再启用。

导出文件会保留聊天命令和智能体指令。模型服务商的 API Key、MCP 环境变量和请求头的值不会导出，但写在 MCP 参数或地址里的令牌会保留。请妥善保管文件。

## 验收进度

总库固定 [App f3a34847](https://github.com/ceenfay/product-faywork-app/commit/f3a34847bc2dddc91992b479d07cbdecb6b19623) 和 [AVM 37961756](https://github.com/ceenfay/product-faywork-avm/commit/37961756f9eac2b59e8a0c88e16deddcddc6d7da)。使用 [App 0.23.2.6](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6) 与 [AVM 0.3.2.93](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.93)。App 的[锁文件](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/avm.lock.json)记录引擎版本、提交、协议和产物摘要。

| 验收范围 | 可核实的结果 |
| --- | --- |
| [AVM](https://github.com/ceenfay/product-faywork-avm/actions/runs/50721742880) | Linux KVM、Windows x64 WHPX 和 Apple Silicon VZ 启动了测试客体。Intel Mac 另用 0.23.2.4 和 AVM 0.3.2.55 启动 Debian 13，验证跨文件系统迁移、回退及撤销挂载。另从 AVM 0.3.2.55 迁盘后换用 0.3.2.70，完成三次开机和清理重试。Linux ARM64 和 Windows ARM64 为交叉构建。Linux ARM64 的 Code 和 AVM 另在断网容器内实际运行，未在这两种架构验证虚拟机开机。 |
| [App 源码和联合验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50725020832) | PR #56 和合入后的 ceen 均通过类型检查与桌面构建。Linux 每轮有 11,009 项测试通过，40 项跳过。另通过 122 项发布检查、31 项连接隔离检查、双 VM 49 项、旧盘交接 7 项和离源恢复 17 项。Android 原生模块在相同代码树的 PR 上通过。 |
| [安装和发布](https://github.com/ceenfay/product-faywork-app/actions/runs/50734375593) | 已发布五个桌面包、两个 Android APK 和 `SHA256SUMS`，七个安装包的长度与摘要均相符。另验 Linux AppImage 挂载、DEB 旧布局升级、Intel Mac 随包命令和 Android 模拟器 SSH 覆盖升级。Android 后台推送和浏览器输入法仍需复验。Windows 已核对包内程序和启动模拟。[各平台实测范围](docs/cage/05-architecture.md#安装和启动)分开记录。Code 完成打包检查，尚未提交公共 npm。 |

[本轮范围和后续验收](docs/cage/06-priorities.md)按操作分类。真实模型、外部账号、Windows 交互式安装、手机真机配对与跨设备恢复仍需单独验收。[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3)继续跟踪这些结果。

<details>
<summary>旧版工作台及 Lima 引擎的验证记录</summary>

App 的 `main` 和 `res/antumi` 已同步到 Antumi [`1b75b5cb`](https://github.com/flyhero/antumi/commit/1b75b5cb8e5332f00b49e68d7fa8f73dca30c901)。自初始基线以来，`ceen` 已合入 329 个上游提交。[上游合入 #25](https://github.com/ceenfay/product-faywork-app/pull/25) 新增外部智能体默认模型设置，修正账号切换后的模型目录，并支持在对话中处理 Pi 扩展的确认与选择。

此前总库固定在 App 的 [`cd184566`](https://github.com/ceenfay/product-faywork-app/commit/cd1845665ef6f02138afb13f640808ebaca60243)，对应 [FayWork v0.23.2.3](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.3)。[App #31](https://github.com/ceenfay/product-faywork-app/pull/31) 将桌面工作台和手机端的产品名统一为 FayWork。[自动构建](https://github.com/ceenfay/product-faywork-app/actions/runs/49718312417) 通过类型检查、10,577 项源码测试、17 项发布回归和桌面构建，另有 38 项源码测试按条件跳过。已下载七个安装包并逐项核对 `SHA256SUMS`。0.23.2.3 的桌面设置页曾显示内部包版本。自 0.23.2.4 起，工作台和发布页统一显示四段数字。

从 v0.23.2.2 升级后，Intel Mac 可以打开原有离线虚拟机，环境名称和工作台数据保留。Linux 实测旧下载文件未被覆盖。Android 16 ARM64 模拟器上覆盖安装保留了应用 UID。[安装和升级记录](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md#v02323-产品名称与升级验证)列出了各平台的验证范围。

此前用 v0.23.2.2 的 Intel Mac 发行版实测，切到虚拟机 B 后 A 仍继续工作，停止 A 也不会中断 B。

在 Intel Mac 的两台测试虚拟机中，同一个智能体可以使用不同的默认模型。离线任务启动时各自收到本环境指定的模型，清除一台的设置不影响另一台或本机。[工作台连接清理](https://github.com/ceenfay/product-faywork-app/pull/23)也已复验，后连接的工作台立即退出时，原工作台的连接仍可用。

Linux x64、Apple Silicon、Intel Mac 和 Windows x64 已实测双 VM 的创建与恢复、网络切换、插件、技能、MCP 和受控离线任务审批。Windows 使用组织 runner 的 Session 0。慢速线路的复验会预取部分官方原件并重新核验。各平台的轮次与范围见[验收表](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md#逐次合入与跨平台验收)。

仍待验证的项目包括真实模型和外部账号、Windows 交互式安装、Linux ARM64 桌面端、手机真机配对、完整的升级与回滚、故障恢复和无障碍体验。图标沿用上游设计。Antumi 的项目署名、中转服务、社区和赞助信息保留原名。[总目标 #3](https://github.com/ceenfay/product-faywork/issues/3) 保持开放。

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

App 的 `main` 保留 Antumi 原始历史并同步上游，`ceen` 承载 FayWork 改动。远程与同步方式、独立构建和 CI 说明见 [App 开发说明](https://github.com/ceenfay/product-faywork-app/blob/ceen/FAYWORK.md)。

需要开发 App 时，在总库执行 `git -C src/app switch ceen`。本地分支可能与总库固定版本不同，仅复现验收版本时保留子模块检出的提交。

`src/app` 已接替 `src/cage`。历史仓库 `ceenfay/product-faywork-cage` 保留已有代码和发布记录。

## AVM 开发

AVM 的 `main` 同步 [agent-vm](https://github.com/sylvinus/agent-vm) 的原始历史，默认分支 `ceen` 承载 FayWork 的引擎改动。两条分支都推送到 `ceenfay/product-faywork-avm`。同步 `main` 后需另行合入 `ceen`。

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
