# 能力差距与验收建议

[对比目录](README.md) · [用户操作](../../README.md#在主界面使用环境) · [总目标](https://github.com/ceenfay/product-faywork/issues/3)

## 日常操作和实测范围

| 需要判断的事 | 现有证据 | 仍需单独验证 |
| --- | --- | --- |
| [切换环境](05-architecture.md)会不会停止其他工作 | [双用户复测](05-architecture.md#故障边界)检查清单和操作记录归属。[联合验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50725020832)用两个工作台和两个命令行目标核对选择、并发启动、停机与重开。[双机补测](https://github.com/ceenfay/product-faywork-app/actions/runs/50281064639/job/155087247285)覆盖同名项目、同端口服务、并行审批和过期的文件选择。[中断 A 启动](https://github.com/ceenfay/product-faywork-app/actions/runs/50455208323/job/155682112225)时，B 的原进程持续响应。 | [切换报错或中断](04-agents-and-workbench.md#选择中断后先核对目标)可能只更新一个目标。待验证恢复与后续独立选择、[正常关机超时](01-vm-lifecycle.md#怎样创建和切换)后保持运行，以及真实 WSL、日常桌面和模型任务。 |
| [网络限制](03-network.md)能否独立生效 | [Linux 路由实测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50599871322/job/156132124858)、[三平台网关复测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50450434757)和隔离的双机工作台使用受控节点、域名和地区结果。[旧版公网模式与双机续期](https://github.com/ceenfay/product-faywork-app/actions/runs/50455191183/job/155682057902)核对导入、重启、暂停迁盘和两个客户端退出后的连接。[开机期验证](https://github.com/ceenfay/product-faywork-avm/actions/runs/50467443844/job/155720672809)覆盖未绑定节点的三次启动和依赖准备。[手动测速与暂停更新](https://github.com/ceenfay/product-faywork-app/actions/runs/50471875586/job/155734604828)核对了两台 VM 的已有连接。 | 公开节点的实际运营路径、网络漫游、长时间休眠和地区数据变化。用两份配置给同一节点域名指定不同入口，对照解析结果。更新组件前或更新中暂停，检查完成后是否保持离线。 |
| [私网授权](03-network.md#私网授权)能否随盘恢复 | 重启、迁盘成功或复制阶段取消保留登录。克隆、恢复、回退及撤销回滚均须重新授权。实测定时写回、单端口撤销和旧确认失效。 | 真实私网登录、两台设备的服务端权限及重启后自动恢复。未使用用户私网 |
| [磁盘和项目](01-vm-lifecycle.md)是否保留 | 在[双 VM](https://github.com/ceenfay/product-faywork-app/actions/runs/50241021435/job/154953387212)核对终端、工具和宿主对同一测试项目的写入、Git 状态、停机撤权及迁盘后的浏览器登录。[恢复测试](https://github.com/ceenfay/product-faywork-app/actions/runs/50274644707/job/155065363475)在原路径不可用时恢复并重新授权。另验[登记前替换磁盘](01-vm-lifecycle.md#恢复时怎样识别换盘)、[卸载原卷后恢复](01-vm-lifecycle.md#原盘不可用时从备份恢复)、[Linux 虚拟 SCSI 设备热拔插](https://github.com/ceenfay/product-faywork-avm/actions/runs/50738804007/job/156569025443)和[同路径换卷](01-vm-lifecycle.md#存储故障复验)，并用[受限文件系统](https://github.com/ceenfay/product-faywork-avm/actions/runs/50221226866/job/154889020926)复现空间不足并在容量足够的目标上重试。[测试步骤](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-ENVIRONMENTS.md#编译后-cli-与-desktop-的联合验收) | 已做 Intel Mac 两个文件系统之间的[实机迁盘和回退](01-vm-lifecycle.md#存储故障复验)。AVM 0.3.2.93 实测接受了迁盘预检后在同一路径重建的目录，应在写入前拒绝。仍需测试物理外接盘突然掉线、不同格式的磁盘及跨设备恢复。 |
| [清理中断](01-vm-lifecycle.md#已确认清理后中断)能否恢复 | [旧版命令行与新版并用](05-architecture.md#不同版本共用同一组虚拟机)时，从复制阶段保护迁盘、快照试用和删除记录。检查陌生文件与中断后重新确认。[克隆中断](01-vm-lifecycle.md#克隆中断时如何处理)可单独重试或放弃，保有私网登录时不会丢失现有授权。 | [快照和备份创建中断](01-vm-lifecycle.md#快照和备份创建中断)仍有残留。只允许经用户确认清理能证明归属的临时文件。另验拔盘及重启后接回原盘。 |
| [浏览器](07-browser-collaboration.md)由谁操作 | [多空间实现](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-BROWSER.md)和[后台操作复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50256333748/job/155003715048)分别核对同一环境内的共享、跨环境分离、旁观、接管与拒绝旧输入。另以 Chromium 验证历史查询与删除、清除范围提示、延迟响应、本地图标、断线提示、返回草稿和动画中切换环境。历史服务另验旧记录过滤、接管归属、清除和重开。[Linux 桌面复验](https://github.com/ceenfay/product-faywork-app/actions/runs/50464394122/job/155711019168)使用独立 Xvfb 的系统剪贴板，检查旁观、接管、粘贴与密码框。 [手机与 Core 的回归测试](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/core/src/phone-browser.test.ts)检查连续相同画面后的刷新。组件测试覆盖旧授权的迟到输入。[Linux 真实拼音输入法](https://github.com/ceenfay/product-faywork-app/actions/runs/50660335842/job/156321459611)在两台 VM 验证预编辑、取消与一次提交。[实包升级](https://github.com/ceenfay/product-faywork-app/actions/runs/50770600187/job/156672059863)验证了从聊天、文件、端口打开 Agent 占用的标签只能旁观，测试插件另开个人页面。 | [两种旧布局升至 0.23.2.6](07-browser-collaboration.md#浏览器在哪里)保留记录，冷启动未自动展开文件面板。用实体键盘和 macOS、Windows 的输入法复验组合输入、快捷键及跨设备剪贴板。另验实际网站、系统读屏和手机真机。对照 Cage 的多窗口切换与隐藏画面回收，测量两个后台空间连续运行时的输入延迟和内存。 |
| [工作台扩展](04-agents-and-workbench.md)在哪里执行 | [受控测试](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/scripts/faywork-avm-extensions.mjs)使用测试插件、技能和 MCP。[真实 CLI](https://github.com/ceenfay/product-faywork-app/actions/runs/50455176595/job/155682012198)在 VM 内访问模拟服务。 | 各云端模型自行选择、调用工具及处理审批的全过程。 |
| [安装和分发](05-architecture.md#安装和启动) | [桌面与 Android 预发布](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.6)和 [AVM 六个平台包](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.93)分别校验。[源码直接打包](https://github.com/ceenfay/product-faywork-app/actions/runs/50277287740)的历史实测覆盖 0.23.2.4 的四段版本号。[0.23.2.6 实包](05-architecture.md#安装和启动)逐一核对七份安装文件，另验 AppImage 挂载、Intel Mac 随包命令和 Android 模拟器 SSH 覆盖升级。 | [双版本启动](01-vm-lifecycle.md#旧版虚拟机接管)会沿用旧窗口而不提示。Android 模拟器仍需复验后台推送唤回和浏览器组合输入。仍需验证 Windows 交互安装、macOS 系统信任、手机真机、npm 公开安装和[新版独立图标](https://github.com/ceenfay/product-faywork-app/issues/57)。 |

## 后续复核顺序

1. **先查数据与连接归属。** [Windows 项目共享](02-isolation.md#windows-移动共享目录)实测会阻止移动根目录。后续如允许移动，须验证旧连接及时失效、同名目录不会继承授权、其他项目继续工作。新版和旧版混装时，让相同用户分别登录，写入不同测试标记，核对升级、断开和回退后仍能找到各自数据。
2. **再测故障。** 换用同名 VPN 隧道或保持本机地址不变改网关时，分开验证[接口选择与出口复核](03-network.md#选择网卡和查询地区)。两台 VM 使用不同代理和项目。让 A 的检测过期、代理断开或磁盘失联。同时检查 B 仍能工作，A 也不会自动改走直连。
3. **最后测真实工作。** 使用获授权的独立测试账号，在一个空间登录并处理验证，另两个空间分别让 Agent 工作。逐一接管、交还和停止，在所属 VM 核对文件与浏览器网络。再让 A 发起登录，完成前切到 B 或重开 A 的终端。核对旧回调不会把输入送到 B 或新终端。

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
- **移开遮住内容的控制条。** 旁观时无需接管即可拖动。验证在操作按钮上方松手不误触，移到边缘再缩小窗口仍能接管、停止和复位。
- **切换只改变查看对象。** 回总览或工作台时保留各空间的标签和当前页。用户在 B 操作时 A 仍运行，A 的预览、标签、登录和下载不能出现在 B。停止环境和断线分别验收。

## 保留的产品选择

打开即进入工作台，本机默认可用，按需创建 VM。切换只改变当前查看环境。保留 Antumi 的多 Agent、插件、技能和 MCP。Cage 自有工作台、插件市场、Claude 专用账号体系和 Claude Desktop 不列入本轮接入范围。

真实模型自主调用、第三方授权、手机真机配对等属于[待验收项](04-agents-and-workbench.md)，不能仅因尚未实测就判定功能缺失。

</details>
