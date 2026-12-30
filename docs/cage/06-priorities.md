# 能力差距与验收建议

[对比目录](README.md) · [用户操作](../../README.md#在主界面使用环境) · [总目标](https://github.com/ceenfay/product-faywork/issues/3)

## 日常操作和实测范围

[2026.12.1.1](https://github.com/ceenfay/product-faywork-app/releases/tag/v2026.12.1.1) 合入 [上游更新](https://github.com/ceenfay/product-faywork-app/pull/70)。已从 GitHub 下载 7 个安装包和 `SHA256SUMS`，逐包核对摘要。[13 个发布流程作业](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755)均在组织的自托管机器上通过。表内旧版实测保留原版本和设备范围。

| 使用场景 | 已核实 | 仍待验证 |
| --- | --- | --- |
| [切换环境](05-architecture.md) | A 切到 B 后，A 的会话、终端和任务继续运行。仅查看通知不会改写命令行的默认目标。 | 已注册的 Windows WSL 发行版、真实模型任务。 |
| [网络限制](03-network.md) | 两台 VM 共用节点库，各自选出口。受控测试中暂停 A 会切断 A 的业务连接，B 的原连接继续。 | 真实节点、长时间休眠、宿主换网和节点地址变化。 |
| [私网登录](03-network.md#私网授权) | 原 VM 重启和迁盘成功后保留登录。克隆、恢复和回滚均需重新授权。已用合成身份核对。 | 真实私网重连、跨设备权限和服务端撤权。 |
| [磁盘与项目](01-vm-lifecycle.md#设备资料与整盘恢复) | 创建时可选盘，停机后可迁移。挂载项目按目录授权读写。Linux 已实际启动旧盘副本并回退。 | 物理外接盘掉线、更多文件系统和跨设备恢复。 |
| [中断后清理](01-vm-lifecycle.md#已确认清理后中断) | 列出未完成的副本。用户再次确认后，只清理能证明归属的文件。 | 重启和重接原盘后的恢复。 |
| [浏览器协作](07-browser-collaboration.md) | VM 内运行 Chromium。同一空间只允许一个操作者，旁观时整窗锁定，接管后拒绝旧输入。 | 实体键盘、跨设备剪贴板、真实登录和多台手机。 |
| [插件、技能和 MCP](04-agents-and-workbench.md) | 在相应 VM 内使用测试扩展和模拟服务验证了工具调用。 | 真实模型选用工具、执行和审批的完整流程。 |
| [安装与升级](05-architecture.md#安装和启动) | 2026.12.1.1 的 7 个安装包均已复核，详见[本版安装包](05-architecture.md#20261211-安装包)。Android 从 [0.23.2.3](https://github.com/ceenfay/product-faywork-app/actions/runs/52297239244/job/161735356045) 或 [0.23.2.7](https://github.com/ceenfay/product-faywork-app/actions/runs/52307621161/job/161770295829) 升至 0.23.2.11 保留配对。前台、后台和冷启动共六次点击均打开目标会话并恢复订阅。 | [Linux 旧版升级的偶发超时](05-architecture.md#023210-安装和升级复验)、手机实机、系统图标、Windows 交互安装、Mac 公证和 npm 公开安装。 |

<details>
<summary>0.23.2.7 及更早版本的分项证据和当时的待验项</summary>

**[切换环境](05-architecture.md)会不会停止其他工作**

[双用户复测](05-architecture.md#故障边界)检查清单和操作记录归属。[联合验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50725020832)用两个工作台和两个命令行目标核对选择、并发启动、停机与重开。[双机补测](https://github.com/ceenfay/product-faywork-app/actions/runs/50281064639/job/155087247285)覆盖同名项目、同端口服务、并行审批和过期的文件选择。[中断 A 启动](https://github.com/ceenfay/product-faywork-app/actions/runs/50455208323/job/155682112225)时，B 的原进程持续响应。A 在该次测试中被强制停止，见[旧版强停记录及复验](05-architecture.md#取消启动与正常关机)。

[切换意外中断](04-agents-and-workbench.md#选择中断后先核对目标)后要保留后来独立选定的 VM。[关机超时](01-vm-lifecycle.md#怎样创建和切换)后要复查状态。继续验证真实 WSL 与 VM 混用及模型任务。

**[网络限制](03-network.md)能否独立生效**

[Linux 路由实测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50599871322/job/156132124858)、[三平台网关复测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50450434757)和隔离的双机工作台使用受控节点、域名和地区结果。[旧版公网模式与双机续期](https://github.com/ceenfay/product-faywork-app/actions/runs/50455191183/job/155682057902)核对导入、重启、暂停迁盘和两个客户端退出后的连接。[开机期验证](https://github.com/ceenfay/product-faywork-avm/actions/runs/50467443844/job/155720672809)覆盖未绑定节点的三次启动和依赖准备。[手动测速与暂停更新](https://github.com/ceenfay/product-faywork-app/actions/runs/50471875586/job/155734604828)核对了两台 VM 的已有连接。

公开节点的实际运营路径、网络漫游、长时间休眠和地区数据变化。用两份配置给同一节点域名指定不同入口，对照解析结果。更新组件前或更新中暂停，检查完成后是否保持离线。

**[私网授权](03-network.md#私网授权)能否随盘恢复**

重启、迁盘成功或复制阶段取消保留登录。克隆、恢复、回退及撤销回滚均须重新授权。实测定时写回、单端口撤销和旧确认失效。

真实私网登录、两台设备的服务端权限及重启后自动恢复。未使用用户私网

**[磁盘和项目](01-vm-lifecycle.md#设备资料与整盘恢复)是否保留**

[选盘与取消](https://github.com/ceenfay/product-faywork-app/issues/38#issuecomment-8008190508)、[停机迁盘](https://github.com/ceenfay/product-faywork-app/issues/39#issuecomment-8008202739)、[快照和备份](https://github.com/ceenfay/product-faywork-app/issues/42#issuecomment-8008217236)三项议题共 17 条验收条件，已逐项核对并关闭。[旧盘接管](https://github.com/ceenfay/product-faywork-app/issues/45#issuecomment-8088908294)另有五项通过。Linux 在 0.23.2.7 上完成 7 项，含实际启动副本和回退。同期 Apple Silicon 和 Windows 各核对 6 项停机盘转换。这两端的旧盘启动记录使用 AVM 0.3.2.55。此前在[双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/50241021435/job/154953387212)核对终端、工具和宿主对同一测试项目的写入、Git 状态、停机撤权及迁盘后的浏览器登录。[恢复测试](https://github.com/ceenfay/product-faywork-app/actions/runs/50274644707/job/155065363475)在原路径不可用时恢复并重新授权。另验[登记前替换磁盘](01-vm-lifecycle.md#恢复时怎样识别换盘)、[卸载原卷后恢复](01-vm-lifecycle.md#原盘不可用时从备份恢复)、[Linux 虚拟 SCSI 设备热拔插](https://github.com/ceenfay/product-faywork-avm/actions/runs/50738804007/job/156569025443)和[同路径换卷](01-vm-lifecycle.md#存储故障复验)，并用[受限文件系统](https://github.com/ceenfay/product-faywork-avm/actions/runs/50221226866/job/154889020926)复现空间不足并在容量足够的目标上重试。[测试步骤](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-ENVIRONMENTS.md#编译后-cli-与-desktop-的联合验收)

[新建和迁盘](01-vm-lifecycle.md#存储故障复验)复核目录身份、私有权限和稀疏文件能力。物理外接盘突然掉线、更多磁盘格式及跨设备恢复仍需单独实测。

**[清理中断](01-vm-lifecycle.md#已确认清理后中断)能否恢复**

[旧版命令行与新版并用](05-architecture.md#不同版本共用同一组虚拟机)时，从复制阶段保护迁盘、快照试用和删除记录。检查陌生文件与中断后重新确认。[克隆中断](01-vm-lifecycle.md#克隆中断时如何处理)可单独重试或放弃，保有私网登录时不会丢失现有授权。

[创建中断](01-vm-lifecycle.md#快照和备份创建中断)后只允许逐项确认清理可证明归属的未完成副本。仍要验证真实外接盘断开、重启后原盘重接。

**[浏览器](07-browser-collaboration.md)由谁操作**

[多空间实现](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-BROWSER.md)和[后台操作复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50256333748/job/155003715048)分别核对同一环境内的共享、跨环境分离、旁观、接管与拒绝旧输入。另以 Chromium 验证历史查询与删除、清除范围提示、延迟响应、本地图标、断线提示、返回草稿和动画中切换环境。历史服务另验旧记录过滤、接管归属、清除和重开。[Linux 桌面复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50464394122/job/155711019168)使用独立 Xvfb 的系统剪贴板，检查旁观、接管、粘贴与密码框。[手机与 Core 的回归测试](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/core/src/phone-browser.test.ts)检查连续相同画面后的刷新。组件测试覆盖旧授权的迟到输入。[Linux 真实拼音输入法](https://github.com/ceenfay/product-faywork-app/actions/runs/50660335842/job/156321459611)在两台 VM 验证预编辑、取消与一次提交，按键由程序驱动。[实包升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50770600187/job/156672059863)验证了从聊天、文件、端口打开 Agent 占用的标签只能旁观，测试插件另开个人页面。合入后用 Chromium 151 复验[整窗旁观、接管和交还](07-browser-collaboration.md#谁能操作)。中文组合输入由脚本模拟。[两种旧布局升至 0.23.2.6](07-browser-collaboration.md#浏览器在哪里)保留记录，冷启动未自动展开文件面板。

用实体键盘和 macOS、Windows 的输入法复验组合输入、快捷键及跨设备剪贴板。另验实际网站、系统读屏和手机真机。对照 Cage 的多窗口切换与隐藏画面回收，测量两个后台空间连续运行时的输入延迟和内存。

**[工作台扩展](04-agents-and-workbench.md)在哪里执行**

[受控测试](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-avm-extensions.mjs)使用测试插件、技能和 MCP。[真实 CLI](https://github.com/ceenfay/product-faywork-app/actions/runs/50455176595/job/155682012198)在 VM 内访问模拟服务。

各云端模型自行选择、调用工具及处理审批的全过程。

**[安装和分发](05-architecture.md#安装和启动)**

[FayWork 0.23.2.7](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.7) 锁定 [AVM 0.3.2.111](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.111)。0.23.2.7 的 7 份安装包已逐个核对摘要与图标资源，Mac 两种架构另验 [ICNS](https://github.com/ceenfay/product-faywork-app/actions/runs/51911782802/job/160498514579)。[Intel Mac 上的 Gatekeeper](01-vm-lifecycle.md#macos-的签名与首次打开)对两种 DMG 内的应用均拒绝放行。[上版桌面与 Android 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6)和 [AVM 六个平台包](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.93)分别校验。[源码直接打包](https://github.com/ceenfay/product-faywork-app/actions/runs/50277287740)的历史实测覆盖 0.23.2.4 的四段版本号。[0.23.2.6 实包](05-architecture.md#安装和启动)另验 AppImage 挂载、Intel Mac 随包命令和 Android 模拟器 SSH 覆盖升级。[旧版双版本启动](01-vm-lifecycle.md#旧版虚拟机接管)曾沿用原窗口而不提示。0.23.2.7 增加[版本提示](05-architecture.md#两个版本同时打开工作台)。[Linux DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/51920676481/job/160526924964)新旧版本同开有提示，重复启动同版无误报。[Android 应用抽屉和本地通知](https://github.com/ceenfay/product-faywork-app/actions/runs/51913965322/job/160505454526)中的图标已匹配。[新装与升级后的启动页](https://github.com/ceenfay/product-faywork-app/actions/runs/51919834492/job/160524239074)复验通过。[Linux 隔离检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51924875520/job/160540453653)核对 1024 像素窗口图标、32 像素 SNI 托盘图标及显示和退出操作。[Android 模拟器](https://github.com/ceenfay/product-faywork-app/actions/runs/51910496403/job/160494837702)升级、SSH 和专用测试输入法的浏览器组合输入检查通过。推送四次暖启动点击均超时。[第四次复验](https://github.com/ceenfay/product-faywork-app/actions/runs/51927545610/job/160549152857)中，会话已可见或电脑不匹配时保持静默，冷启动点击打开 B。整轮未通过。

[0.23.2.9 的前台推送](https://github.com/ceenfay/product-faywork-app/actions/runs/52065183821/job/160987259650)曾在连接恢复后漏订阅。升级到 0.23.2.11 后，两条路径均已[复验通过](https://github.com/ceenfay/product-faywork-app/issues/50#issuecomment-8154435243)。[状态栏图标](https://github.com/ceenfay/product-faywork-app/actions/runs/51922346718/job/160532365118)经[第四轮](https://github.com/ceenfay/product-faywork-app/actions/runs/51925836733/job/160543502374)复查仍未确认。另验 Windows 交互安装、macOS 签名公证及浏览器下载后的首次打开、手机真机、npm 公开安装和桌面系统实际显示的[新版独立图标](https://github.com/ceenfay/product-faywork-app/issues/57)。

</details>

### 本轮实测范围

#### 同一版本在不同平台上的表现

下表按合入后的实际代码核对。每次发布的 13 个作业全部在组织自托管机器上完成。Linux 双机用两个独立的 KVM 来宾，覆盖浏览器、插件、技能、MCP 和受控代理。升级与恢复另测旧盘接管和回滚、断开原盘后恢复、克隆和快照回退。手机列为源码测试，系统通知点击另列。

| 预发布 | 源码通过 / 跳过 | 手机端通过 | 打包测试 | SSH 隔离 | Linux 双机 / 旧盘 / 恢复 |
| --- | --- | --- | --- | --- | --- |
| [2026.12.1.1](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755) | [17,454 / 51](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163101851762) | 815 | 136 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163101852222) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52701529755/job/163101852749) |
| [0.23.2.14](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129) | [11,321 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571464170) | 638 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571534720) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52523843129/job/162571540921) |
| [0.23.2.13](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247) | [11,273 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247/job/162336936550) | 590 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247/job/162336936908) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52475443247/job/162336937113) |
| [0.23.2.12](https://github.com/ceenfay/product-faywork-app/actions/runs/52307253368) | [11,247 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52307253368/job/161768645936) | 590 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52307253368/job/161768646608) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52307253368/job/161768646385) |
| [0.23.2.11](https://github.com/ceenfay/product-faywork-app/actions/runs/52264292024) | [11,247 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52264292024/job/161682437994) | 590 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52264292024/job/161682438907) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52264292024/job/161682489370) |
| [0.23.2.10](https://github.com/ceenfay/product-faywork-app/actions/runs/52073534039) | [11,172 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52073534039/job/161013564070) | 515 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52073534039/job/161013564519) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52073534039/job/161013564439) |
| [0.23.2.9](https://github.com/ceenfay/product-faywork-app/actions/runs/52050754808) | [11,162 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/52050754808/job/160941001131) | 515 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/52050754808/job/160941001552) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/52050754808/job/160941001547) |
| [0.23.2.8](https://github.com/ceenfay/product-faywork-app/actions/runs/51970126905) | [11,110 / 40](https://github.com/ceenfay/product-faywork-app/actions/runs/51970126905/job/160907357546) | 463 | 125 | [31](https://github.com/ceenfay/product-faywork-app/actions/runs/51970126905/job/160907385056) | [53 / 7 / 17](https://github.com/ceenfay/product-faywork-app/actions/runs/51970126905/job/160907401981) |

[0.23.2.8 的候选提交 `c0fd28db`](https://github.com/ceenfay/product-faywork-app/commit/c0fd28dbf03c430001f4b09875bf23b078180f73)搭配 AVM 0.3.2.113，在 [Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/51951027226/job/160634676302) 和 [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/51951131886/job/160632866490) 各通过 21 项双 VM 检查与 6 项旧盘检查。两台 VM 的账号、工作目录和项目授权彼此独立。桌面重开和 A 迁盘时，B 的原终端继续响应。随后重启 B，A 的终端未中断。Code 会拒绝用上次开机的确认停掉 B。清理 A 时，B 继续运行。两端共四轮临时环境均已清理。

这里的旧盘检查包含转换和回滚，原盘保持不变。未启动旧盘副本。两端还验证了 VM 缺少 Chromium 时不会把网址交给宿主打开。来宾内实际渲染、跨文件系统迁盘和独立命令行交互终端另看 Linux 记录。

#### 桌面窗口和浏览器

0.23.2.13 在 Linux 的 [四种窗口组合](https://github.com/ceenfay/product-faywork-app/issues/57#issuecomment-8184461538)都能显示首窗、恢复和退出。浏览器部分分别记录[双 VM 与两种宿主的组件复验](07-browser-collaboration.md)。合成输入、隔离页面和模拟 Agent 不能证明个人账号、实体手机或真实模型联动已经通过。

[浏览器控制权交接](https://github.com/ceenfay/product-faywork-app/issues/69#issuecomment-8187401369)要分别核对旧端迟到的指令和页面实际按键状态。交接时鼠标按下的问题已在修复候选上复测，仍需检查新版安装包。

#### 手机通知

按[通知和会话归属](04-agents-and-workbench.md)分别验收当前会话的静音、另一台电脑同号会话的提醒，以及冷启动、前台和后台点击后实际订阅的会话。另查系统状态栏小图标，避免将通知面板的图形结果计入状态栏。

[第一次资源核对](https://github.com/ceenfay/product-faywork-app/actions/runs/52346682150/job/161903497509)与[重复测量](https://github.com/ceenfay/product-faywork-app/actions/runs/52470736752/job/162321531258)都用 0.23.2.9 的签名 APK。在 Android 16 模拟器上，系统收到的通知引用了预期的 FayWork 小图标，撤销后通知消失。系统报告的状态栏区域超出采样范围，无法据此确认实际显示的轮廓。12 月 30 日的 [0.23.2.14 复测](https://github.com/ceenfay/product-faywork-app/actions/runs/52575015664/job/162677657274)通过正式签名、系统通知授权、两台电脑配对和当前会话静音检查，随后在确认另一台电脑的图标前中止。临时模拟器和测试授权已清理。实际外观仍由 [App #57](https://github.com/ceenfay/product-faywork-app/issues/57) 跟踪。

#### 两端共享 VM

[Linux 先装 Code 再装 Desktop](05-architecture.md#023210-安装和升级复验)已验证桌面选择能同步给命令行。[命令行反向切换](https://github.com/ceenfay/product-faywork-app/issues/36#issuecomment-8152326656)也能改变原窗口显示的环境，退出桌面后 VM 仍可操作。下一步用 WSL 与 VM 的不同标记核对命令实际执行位置。

#### 停机与取消

- [跨端停机](01-vm-lifecycle.md#怎样创建和切换)。[停机检查](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/probe-faywork-avm.mjs)要求 Desktop 重启 B 后，Code 用旧启动身份停止 B 时收到 `stale_boot`，A 和 B 都继续运行。已在[Linux 双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538620)通过。
- [Desktop 与 Code 处理停机请求](https://github.com/ceenfay/product-faywork-app/actions/runs/51392522881)。独立的候选检查在三个自托管平台各运行 14 组，受控响应覆盖拒绝和超时。各平台分别检查 B 的连续应答及本次清理。范围见[停机与重试](05-architecture.md#取消启动与正常关机)，真实 VM 的开关机另列。
- [Intel VZ 本地实测](01-vm-lifecycle.md#原盘不可用时从备份恢复)。AVM 0.3.2.111 启动 Debian 13，重启后拒绝旧停机确认，新实例继续运行。另验[共享目录移动和替换](02-isolation.md#同时打开多个项目)，以及卸载原卷后从加密备份恢复。共三次正常关机，临时环境已清理。未配置代理，未接入模型。
- [Windows 客体启动超时](https://github.com/ceenfay/product-faywork-avm/actions/runs/51368441501/job/158706694273)。两个请求同时启动同一台 VM，12 分钟后仍未成功。清理时未能确认关机，测试保留了当时的目录。[修订后的 Windows 验证](https://github.com/ceenfay/product-faywork-avm/actions/runs/51377459240/job/158738112992)在各自的测试目录中使用可执行文件的独立副本，启动命令的外层等待上限改为 22 分钟。新测试已确认本次客体关机和清理。首次测试目录的后续状态需单独核对。

#### 网络与定时复查

- [网络拒绝与超时](03-network.md#代理拒绝和检测网站限流)。[限流检查](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-avm-routes.mjs)要求普通 CONNECT 限流时仅本次请求失败，DNS 隧道在出口复查时被限流则 A 断网、B 仍可访问。网站自身返回 429 时，A 经原节点用另外两份地区证据恢复。已在[Linux 双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538620)通过。受控代理的结果不能代替真实节点、长期复查和握手超时的独立验证。
- [周期复查](https://github.com/ceenfay/product-faywork-avm/actions/runs/51360418363)。四个平台用受控服务复现纯超时、网站限流后超时和响应正文不完整，检查原许可的到期时间以及 B 的已有连接。手动 `network check` 会先撤销旧许可，无法据此验证定时复查对旧许可的处理。
- [加密 DNS 限流后备用超时](https://github.com/ceenfay/product-faywork-avm/actions/runs/51386512690)。四个平台的 AVM 控制器均用受控服务验证了 A 撤销旧许可并关闭旧流，B 的连接仍可用。App 的标准双 VM 脚本未覆盖这种定时复查，三项限流检查的范围见上方「网络拒绝与超时」。
- [Linux 双 VM 定时复查](https://github.com/ceenfay/product-faywork-app/actions/runs/51392602389/job/158790880355)。基于 [App 候选提交 32b37fdb](https://github.com/ceenfay/product-faywork-app/commit/32b37fdb151c2f833acc87bec7a2ccecec20b6ab) 独立运行，共 58 项，包含标准双 VM 脚本的 53 项。普通 DNS 请求受限时旧连接保留。随后代理拒绝建立隧道时，A 在许可还剩 43.6 秒时断网。另一轮主解析器限流、两个备用解析器都超时，A 在许可还剩 33.4 秒时断网。两轮 A 都只收到前 128 KiB，B 均用原连接收完 256 KiB。A 通过原节点自动复查后可重新联网，旧连接保持关闭。使用受控服务，测试客体已清理。
- [迁盘与私网身份](03-network.md#私网授权)。Intel Mac 上两台 Debian 13 VM 共 6 次启动和正常关机。A 迁盘、复制和回滚期间，B 的原终端应答 66 次。用合成身份核对状态与授权清理，未连接 Tailscale。另从 A 内确认[撤销快照回滚后的项目权限](02-isolation.md#未完成的归档与目录授权)。
- [加密 DNS 的定时复查](https://github.com/ceenfay/product-faywork-avm/issues/25)。Intel Mac 上使用旧版受控代理和测试服务，只替换两份引擎源码，8 项复验通过。主解析器明确失败后，备用都超时或整轮达到 20 秒上限时，A 关闭旧流，B 保持可写。另测三个解析器都超时、备用成功及两份有效地区证据。未启用真实 VM、外部 DNS 或用户账号。

#### 存储与创建进度

- [创建表单与进度行](01-vm-lifecycle.md#存储故障复验)。中英文 Chromium 各测 7 项，共 14 项。使用模拟的桌面消息，核对取消只发给目标 VM、另一份草稿保留，以及重试与迁盘恢复。[Linux 双 VM 实测](https://github.com/ceenfay/product-faywork-app/actions/runs/51398565743/job/158811565608)基于 App 候选 `32b37fdb`，共 56 项，含原 53 项和新增 3 项。实际 Electron 表单提交后收起，目录被替换时拒绝登记。重选后 B 只启动一次，新草稿和 A 的原会话保留。B 行有唯一可用的取消入口。此处模拟了目录选择和取消确认框，核对目标为 B 后未确认取消，B 继续启动。临时环境已清理。
- [确认取消首次启动](https://github.com/ceenfay/product-faywork-app/actions/runs/51415861064/job/158871600598)。App 候选 `f94896e0` 的另一轮 Linux 双 VM 实测共 58 项，含相同的 53 项和新增 5 项。模拟选盘和确认框，等待 B 的 QEMU 启动后，核对唯一取消操作的目标并确认一次。约 191 秒后返回 `shutdown_unconfirmed`。核对原启动身份后再次请求普通关机，确认退出。从 B 的原行重新启动，复用原磁盘并取得新启动身份。A 原终端连续应答 21 次，任务、会话及新草稿均保留。清理后，原目录和同名替换目录中的文件均未改变。
- [选盘与恢复](https://github.com/ceenfay/product-faywork-avm/actions/runs/51380724619)。四个平台核对创建和迁盘的旧确认、替换目录和复制中断后的恢复。Intel Mac 用 AVM 0.3.2.111 另测换卷及双 VM 迁盘。A 试用、回退和确认清理期间，B 的原终端持续应答。exFAT 目标也已验证会被拒绝。物理外接盘在写入中断开仍需另测，见[存储故障复验](01-vm-lifecycle.md#存储故障复验)。
- [Linux 小容量卷首轮失败](https://github.com/ceenfay/product-faywork-avm/actions/runs/51362196323/job/158685118990)。8 MiB 临时卷被拒绝，测试要求提示空间不足。[同一台机器上的复现](https://github.com/ceenfay/product-faywork-avm/actions/runs/51365936756)发现 Linux 5.4 的该临时卷没有可用的文件系统标识。选盘和新建都返回 `filesystem`，目录保持为空。 [后续 Linux KVM 复验](https://github.com/ceenfay/product-faywork-avm/actions/runs/51380724619)已验证五项操作。新建、迁盘预检、克隆、备份和没有原 VM 时的恢复都因空间不足被拒绝，测试改用较大的磁盘重试恢复。

#### 0.23.2.7 安装与分发复验

- [FayWork 0.23.2.7 安装文件](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.7)。已将七个安装文件的实际字节逐一计算 SHA-256，与 [SHA256SUMS](https://github.com/ceenfay/product-faywork-app/releases/download/v0.23.2.7/SHA256SUMS) 和 GitHub 上的文件摘要核对。另按序号重算了[构建时上传的 272 个分片](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158956753661)。签名和安装效果、覆盖升级及实际启动分别验收，详见[分平台记录](../../README.md#验收进度)。
- [FayWork Code 公开安装](https://github.com/ceenfay/product-faywork-app/issues/51)。[0.23.2.7 的打包作业](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158966934048)未收到发布令牌，未提交 npm。2026-12-26 14:09（北京时间）发版后匿名查询，七个包均返回 404。最新安装与发布状态见[交付记录](05-architecture.md#安装和启动)。
- [本地命令行复验](04-agents-and-workbench.md#选择中断后先核对目标)。Intel Mac 用合入提交 `c0e6f255` 构建的 Code 执行 61 次切换和查询相关命令，含 5 次中断。另查选盘、归档与停机记录。未启动 VM，未从 npm 公开安装。
- [0.23.2.7 合入后检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538021)。Linux 自托管机完成 125 项打包检查和桌面编译。主测试 11,098 项通过、40 项跳过。[Linux 客体联调](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538620)另有双机 53 项、旧版接管 7 项和离源恢复 17 项。与前一轮候选的相同场景分开记录。
- [独立平台用例](https://github.com/ceenfay/product-faywork-app/actions/runs/51408441325/job/158845911383)。App 候选 `f94896e0` 的 Linux 主测试有 11,098 项通过，40 项跳过。另在 [Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/51422420626/job/158894144015) 核对原生进程参数及隔离环境中生成临时 SSH 密钥。Intel Mac 用正式 AVM 0.3.2.111 和合成停机盘验证旧盘导入与退出、独立副本、过期身份拒绝及无源盘恢复，未启动 VM。这四项单列，保留主测试的原始统计。

### 本轮待复验的差异

- [Cage 主线更新](README.md#本轮变化)。在隔离环境分别核实手机断线重连后原配对和授权、终端连续选词后的回车与退格、浏览器交还后的迟到输入。网卡切换时需同时覆盖混合地址类型、宿主新地址与地址读取失败。另测持续内存压力下的突发任务、状态栏隐藏后停采速率与网络复检的独立性，以及手机自动重连时保留桌面 Shell 的行为。
- [工作台与网络恢复](03-network.md#如何处理出口变化)。已用虚拟时钟复查超时、暂停和换绑。继续验证真实休眠和切网时的连接、检测和恢复次序，另测 Windows 共享吞吐、手机设置返回路径、窗口短暂隐藏后的首帧与控制权。

- [隐藏工作台的快捷键](07-browser-collaboration.md#谁能操作)。先在看板使用快速新建，再切到总览或旁观空间。相同按键不应打开隐藏的编辑器或查询项目。另核对聊天搜索、差异文件切换和快捷键录制，确认返回后原设置仍可用。

- [浏览器与输入](07-browser-collaboration.md#历史记录和文字输入)。在 Windows 上用实体键盘切换输入法、输入 AltGr 字符，同时切换环境或交还空间。核对旧输入、修饰键、焦点与登录资料的归属。
- [工作台启动](05-architecture.md#两个版本同时打开工作台)。Linux x64 上，0.23.2.3 先开时约 15.8 秒看到提示，0.23.2.7 先开时约 0.8 秒。仍需复验只留托盘、完全退出及其他平台，核对连接与后台会话。
- [宿主配置](02-isolation.md#mac-配置盘失去所有权保护)。[AVM #23](https://github.com/ceenfay/product-faywork-avm/issues/23) 已在 Intel Mac 上用两台 Debian 来宾核对受限配置上的查询、普通关机、另一台 VM 持续响应和原盘恢复。按 [AVM #1](https://github.com/ceenfay/product-faywork-avm/issues/1)，同一系统账号下的桌面端、命令行和脚本直接共用 VM。验收应核对同一配置下的清单和操作一致，其他普通系统账号不能直接读写私有配置。[Linux 双账号复测](05-architecture.md#故障边界)中，两个普通账号交叉访问对方配置的 14 次请求均被拒绝。macOS 和 Windows 上的跨账号隔离、其他文件系统的权限行为仍需分别验证。
- [真实 WSL](https://github.com/ceenfay/product-faywork-app/issues/33)。[Linux 侧适配器](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538733) 4 项和 [Windows 模拟调度](https://github.com/ceenfay/product-faywork-app/actions/runs/51908320955/job/160487525599) 15 项均未进入真实发行版。[两台 Windows 自托管执行器](https://github.com/ceenfay/product-faywork-app/actions/runs/51947604256)的系统功能均已启用，但在非交互服务会话运行，当前用户没有登记发行版。仅检查了系统条件，未启动、安装或更改 WSL。仍需以同一用户验证两款产品的目录、后端、重连与升级，再核对 WSL 与 VM 混用时的目标和终端。
- [Android 冷启动](04-agents-and-workbench.md#手机提醒与审批)。[19 组模拟顺序](https://github.com/ceenfay/product-faywork-app/issues/59#issuecomment-8009253649)覆盖重复、未配对和失效目标，另查迟到回调与组件卸载。以最后一次有效点击为准。先点 A 再点有效的 B，应停在 B。若第二条无效或电脑未配对，应留在 A。仍需在冷启动期间连续点击系统通知，用签名 APK 复核最终电脑、会话和连接数。

### 更新软件和工具时要复查什么

- [安装与断网](03-network.md#软件安装时怎样联网)分别测试未绑节点、主动暂停、验证到期和已正常联网的 VM。即使宿主能下载镜像，前三种状态的工作账号也不能借安装任务直连公网。另一台 VM 的现有连接应保持原状态。
- [域名记录](03-network.md#域名记录和遥测)和[宿主工具输出](02-isolation.md#宿主工具能看到什么)可能包含用户访问的服务名或目录。复验只使用隔离样例，区分访问授权、显示内容与日志保留。
- 比较图形性能时，分开记录宿主能力、客体驱动和最终页面。上游源码中的探测逻辑不能作为 FayWork 安装包的硬件加速测试结果。

## 后续复核顺序

1. **先查数据与连接归属。** 在同一系统用户下核对各产品和版本的数据，升级与回退后保留原有记录。确认宿主 `AVM_HOME` 的权限和手机 [SSH 会话的目标主机](04-agents-and-workbench.md#选择工作台或原生终端)。用模拟服务复验[邮件登录返回](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_desktops_test.go)与[终端回调](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_login_link_test.go)，换环境或撤权后旧回调不能接管新终端。检查浏览器进程实际位置，Cage 的[本机 Camoucat](07-browser-collaboration.md#浏览器在哪里)在宿主运行。
2. **再测故障。** 为 A、B 配置不同的代理和项目。[刷新来源](03-network.md#选择网卡和查询地区)后，核对节点绑定是否仍与原授权一致。更换同名 VPN 隧道、网关或断开代理时，确认 A 不会回退直连，B 仍可工作。[Windows 项目共享](02-isolation.md#windows-移动共享目录)已验证会阻止移动根目录。另测[目录消失和共享恢复](02-isolation.md#同时打开多个项目)，同名替换目录不能继承原授权。
3. **最后测真实工作。** 使用获授权的独立测试账号，验证在 A 的一个空间手动登录后，Agent 能否在另外两个获准空间工作。逐一接管、交还和停止，在所属 VM 核对文件及浏览器出口。授权中切到 B 或重开终端，确认结果不会交给其他环境或新终端。真实邮箱和模型任务仍待验证。

最终交付范围以[分平台验收记录](../../README.md#验收进度)为准。保留 Antumi 工作台和扩展体系。Cage 的 Claude 账号调度、插件市场与 Desktop 集成不在这一轮接入范围内。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [虚拟机与存储](01-vm-lifecycle.md) · [项目与浏览器](02-isolation.md) · [网络策略](03-network.md)

截至 2026-12-17，已明确的产品目标包括选盘、迁盘、按需读写主项目、锁定代理节点 IP 并核验公网出口地区，以及按环境独立登录、人与 Agent 分空间协作的浏览器。以下记录需求和验收建议。已交付能力见各篇的实现与实测记录。

## 存储与主项目读写

| 用户要做的事 | 当前差距 | 建议验收场景 |
| --- | --- | --- |
| 创建 VM 时自定义存储位置 | 只能选磁盘容量，安装版按应用配置确定目录 | 不选位置时保留原流程。A、B 分别建在不同磁盘，重开后能定位。断开 A 的盘时提示接回，不能在默认位置创建同名空环境，B 继续工作 |
| 把已有 VM 迁到另一块盘 | 缺少单台迁移和中断恢复入口 | 只停止 A。检查目标容量、权限和文件系统，复制并校验后再切换。模拟中断、接错同名盘和校验失败，原件可用。核对环境 ID、任务、项目、登录和网络配置，确认后才清理旧副本。B 不中断 |
| 让 VM 内的 Agent 直接操作本机主项目 | 默认无挂载，尚无授权入口 | 选定 A 和具体项目，明确授权读写。在 A 的原目录新建、修改、重命名、删除测试文件，宿主立即可见，反向也成立。验证 Git、工具和重启后的绑定。解绑或删除 VM 后本机原件保留 |

### 迁盘与挂载一起验收

- **哪些文件跟着走。** 迁移只涉及所选环境拥有的数据。宿主项目仍留在原处，其他 VM、共享的引擎缓存和安装目录不随迁。选盘与共享都要拒绝项目和私有存储、临时副本、恢复备份互相包含，解析符号链接和 Windows 目录联接后再判定。
- **授权给谁。** 读写目录内的修改和删除会直接影响本机。按 VM 授权意味着同一工作账号下的其他进程也可能访问，不能承诺只对某一个 Agent 开放。默认不共享，主项目需要读写，参考目录可另设只读。撤销时须说明仍在使用的任务如何处理，核实旧进程无法继续写入后再显示已解绑。
- **Git 实际写到哪里。** 直接编辑主项目和使用独立任务工作树分别验收。前者检查本机原文件，后者检查任务分支及合并结果。如果子模块的 `.git` 指向授权目录外，列明缺失的元数据和受限操作，不能自行扩大共享范围。另测两台 VM 同时申请写入同一工作区时的冲突提示。

## P0 统一环境管理与独立代理

[统一环境管理](05-architecture.md)沿用底栏菜单。现有多台 VM 已能共存，本机、WSL 和普通 SSH 仍共用默认工作台。目标是在支持相应后端的宿主上无需重启就能切换。连接、断开和停止分别操作。用同名项目、相同端口和并发任务核对审批、通知与文件归属。选择文件期间切换环境，原请求不能转投新环境。

### 每台 VM 只走指定的代理节点

现有 App 仍支持公网直连，指定代理时只允许连接配置的 IPv4 地址和 TCP 端口。新目标见[网络验收表](03-network.md#faywork-如何验证节点锁定)和 [App #37](https://github.com/ceenfay/product-faywork-app/issues/37)。

1. **没有代理就保持离线。** 覆盖新建、从旧公网配置升级和自动开机。验证 VM 内安装系统依赖也无法直连，用户仍可进入离线终端，使用本地文件与服务。
2. **共用节点库，逐台绑定。** 验证订阅、配置文件、分享链接和手填节点。测量延迟、刷新订阅、变更中转、切换查看和迁盘不得悄悄替换最终节点。A 与 B 的授权、连接和故障互不影响。
3. **锁定节点，核验出口地区。** 同一节点的公网 IP 和国家都可以变。只放行 Claude 和 ChatGPT 均支持的地区。明确违规立即断网，单纯探测超时按现有许可剩余时间复检。手动暂停后不自动恢复。
4. **透明转发，隔离宿主。** 在未单独设置代理的终端、Agent、插件、MCP、浏览器和登录页测试公网访问及加密 DNS。默认隔离宿主、内网和其他 VM，不设网站名单。对照代理端记录、真实出站连接和地区采样。
5. **两个入口共用执行逻辑。** Desktop 和 CLI 都只向 [AVM](https://github.com/ceenfay/product-faywork-avm/issues/1) 提交 VM 网络设置。退出客户端不解除管控。本机、WSL 和普通 SSH 保持原有网络。

## P1 环境配置与恢复

- 创建时独立设置主机名、工作用户名、时区和语言。重启后核对终端、工作台和工具路径。修改显示名称应保留原工作账号和项目路径。
- 迁移保留原环境身份。克隆要分配新身份并明确凭据处理方式。快照用于回退，备份要能在原盘不可用时独立恢复。三者分别验收，均不得意外覆盖宿主共享项目。

## P2 独立浏览器与协作

能力优先级沿用原建议。建议提前验证[VM 真实页面与本机 Ego Lite 接入](07-browser-collaboration.md)，因为授权、网络、存储与迁盘都要考虑浏览器归属。

- **同一环境内共享登录。** 本机原方案用真实 Ego Lite，内置 Chromium 也在评估。每台 VM 单独运行浏览器，首次独立登录。人和获授权的 Agent 在各自空间开新页即可复用该环境的有效登录。不同环境之间不复制浏览器资料。
- **从总览进入浏览器。** 工作台点右上角后缩小淡出，露出当前环境的所有空间。选卡片时它从原位展开为全页浏览器。点同一按钮，浏览器缩回对应卡片。在总览不选卡片再点右上角，两条路径都要回到原任务。按[视图切换表](07-browser-collaboration.md#一个固定入口三个全页视图)和[动画验收步骤](07-browser-collaboration.md#动画怎么验收)核对滚动、连续点击与环境切换。
- **宿主完整操作 VM 浏览器。** 能新建、切换、关闭真实标签，操作网页、输入中文、处理登录弹窗、上传下载。人与 Agent 可明确接管和交还同一页面。
- **[同一空间只有一个操作者](07-browser-collaboration.md#旁观和操作分开)。** 人在空间 1 输入，两名 Agent 在空间 2 和 3 独立工作。旁观时整个浏览器窗口统一锁定，临时新增的控件也不能接收悬停、点击、触摸或键盘输入。切换环境须先回总览或接管。接管后须明确交还。验证跨标签和多客户端争用、后台开关空间、停止后保留页面，检查前台输入与焦点未被抢走。
- **[组合输入与交还](07-browser-collaboration.md#谁能操作)。** 受控测试中，旧手机连接、旧画面和已交还的输入均不能再改写当前网页。交还按钮被按下时，Chromium 可能先将未选词的拼音写入当前页面。验收时区分交还前的失焦提交与交还后的迟到输入。
- **移开遮住内容的控制条。** 旁观时无需接管即可拖动。验证在操作按钮上方松手不误触，移到边缘再缩小窗口仍能接管、停止和复位。
- **隐藏整个窗口。** 在 A 工作时放大 B，再隐藏工作台。恢复窗口后核对 A 的任务输出、B 的操作权和各自的标签。另记录隐藏期间的画面流量与音频唤醒次数，供评估后台资源使用。

- **切换只改变查看对象。** 回总览或工作台时保留各空间的标签和当前页。用户在 B 操作时 A 仍运行，A 的预览、标签、登录和下载不能出现在 B。停止环境和断线分别验收。

## 保留的产品选择

打开即进入工作台，本机默认可用，按需创建 VM。切换只改变当前查看环境。保留 Antumi 的多 Agent、插件、技能和 MCP。Cage 自有工作台、插件市场、Claude 专用账号体系和 Claude Desktop 不列入本轮接入范围。

真实模型自主调用、第三方授权、手机真机配对等属于[待验收项](04-agents-and-workbench.md)，不能仅因尚未实测就判定功能缺失。

</details>
