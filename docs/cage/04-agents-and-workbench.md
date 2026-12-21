# Agent、插件与工作台

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 选择工作台或原生终端

在 FayWork 中，Desktop 用 Antumi 的任务、审批、插件、技能和 MCP。首次查看受管 VM 时，工作台后端通过私有 SSH 部署到该 VM 的普通工作账号。只需要终端时，Code 可单独创建和使用 VM。Cage 提供[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/workbench.md)、[Agent](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/agent.md)、[插件](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/plugins.md)和[账号](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/accounts.md)等入口。Cage 从账号卡片关联 Firefox、Claude Desktop 和 Claude Code。FayWork 的切换单位是工作台环境。

| 操作 | 在 FayWork 要确认的对象 |
| --- | --- |
| 启动命令 | `faywork run -- whoami` 使用 `env current` 保存的目标。临时查看通知或选择已停机的 VM 时，这个目标可能与屏幕所示的工作台不同。`faywork avm run -- whoami` 使用当前 VM。查看 SSH 或 WSL 时，上一次选中的 VM 仍可独立使用。 |
| 使用扩展 | 插件后端、技能脚本和 MCP 子进程按工作台归属执行。文件路径、环境变量、授权和可访问网络都要在相应系统核对。UI 可呈现在宿主。 |
| 登录与授权 | 选择或切换工作台不会复制模型令牌或宿主网页登录。共享项目内的文件另计。登录网站、批准站点和接管空间是不同操作。 |
| 恢复工作 | 重开同一环境可继续已有工作。新身份恢复、克隆或回滚要先复核自动任务、浏览器权限和手机配对。磁盘上的外部工具配置仍需自行核查。 |

Cage [在原卡片更换 Claude 账号](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/accounts.md#在原卡片上更换-claude-账号)前核对新旧身份并检查运行中的终端和任务。[换绑实现](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/claude_rebind.go)保留实例与设置，允许选择带入原 Desktop 的本地 Code 会话。Desktop 需要单独登录。继续旧会话会把对话历史交给新账号。FayWork 沿用 Antumi 的任务和授权，不提供这套 Claude 账号卡片换绑。切换工作环境不改变原会话的账号。

Cage 的[账号标签栏](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/account-browser-header.jsx)区分正在连接、连接超时和连接失败。等待慢网页时可切到其他标签，失败后可在原标签重试。FayWork 排查时也要区分网页加载失败和 VM 画面断开，后者需从空间总览重新连接。

终端连续输出时，Cage [按订阅者合并尚未送出的短输出](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/terminal_session.go)，超过 1 MiB 才断开积压的订阅。另有一层[前端绘制队列](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/terminal-stream.mjs)，积压超过 10 MiB 后断开当前流。若终端还在运行，客户端会安排重连。FayWork [按会话写入输出](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/daemon/src/session-host.ts)，[按字符数限制回看内容](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/daemon/src/output-buffer.ts)，通过偏移量恢复。排查时须分开测量服务端等待发送、客户端等待绘制和已写入历史的容量。后续应在两个环境同时密集输出时测量交互延迟，复核慢速客户端重连后是否漏行。

Cage 的[云端模式](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/cloud.md)包含插件与项目共享、远端锁定和更新。FayWork 将普通 SSH、WSL 与 AVM 分开管理。核对[命令行选择规则](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/cli/README.md)、[恢复时的任务处理](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/core/src/vm-work.ts)和[双机扩展检查](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/scripts/faywork-avm-extensions.mjs)。受控程序的实际执行和真实模型自主调用分别验收。

[原生工具双机验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50455176595/job/155682012198)从官方 npm 平台包取得 Codex 0.179.0 和 Claude Code 2.1.352。VM A 从获准的项目目录分别经 `avm`、`faywork avm` 和 `faywork` 启动两款工具。每款都通过客体回环地址和 AVM 网关收到了独立的模拟响应。网关路径另测加密 DNS 和五次阻断。VM B 未获得工具或项目授权。全程未登录模型账号或调用在线模型。

[Linux x64 全局安装与双机检查](https://github.com/ceenfay/product-faywork-app/actions/runs/50737079315/job/156563634673)使用合入提交 `f3a34847` 与 AVM 0.3.2.93。从本机临时 npm 仓库安装后，11 个文件的摘要与独立打包结果相符。`faywork shell` 与 `faywork avm shell` 分别启动两台 Debian VM。一次性指定目标不改变两个选择，停止 A 后 B 仍运行。两台私网默认关闭。离线重装、卸载及临时资源清理均已验证。Intel Mac 另核对七个包的内容，完成隔离安装、缺少运行时拒绝和卸载。以上均未向公共 npm 提交。

[Linux x64 安装与双机验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50465331426/job/155714053337)使用合入提交 `79092218` 和 AVM 0.3.2.55。通过临时本地 npm 服务执行全局安装，11 个安装文件的摘要与独立打包结果逐一相符。服务关闭后，`faywork shell` 和 `faywork avm shell` 分别启动两台 VM。单次指定目标不改变已有选择。停止 A 后 B 的启动身份保持不变。离线重装、缺失或损坏组件时拒绝运行、卸载和清理均通过。未向公共 npm 提交包。公共 npm 的分发进度见 [App #51](https://github.com/ceenfay/product-faywork-app/issues/51)。

在 Intel Mac 上用合入版 FayWork Code 0.23.2.6 与 AVM 0.3.2.93 比对 164 组命令。直接运行 AVM 与经 `faywork avm` 转发的退出码、标准输出和错误输出逐项相同。143 组覆盖版本、别名、帮助、缺目标和错误参数，另 21 组覆盖私网、诊断等入口。Code 自身 6 种帮助与版本写法也都可用。使用独立空目录，未连接外部服务或启动 VM。

Cage 0.2.7 在[查找命令行会话](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/cli_workspace.go)时兼容 WSL 挂载路径开头的单斜杠与双斜杠，以便重开已停止的终端。Mac 的[防休眠判断](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/agent_activity.py)还区分正在执行的 Claude Desktop Code 任务和单纯打开应用。FayWork 的 WSL 连接和虚拟机运行状态各自独立。后台任务能否跨系统休眠持续运行仍需实测。

Cage 的[首次登录识别](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/claude_account_identity.go)也会影响[第一个账号的浏览器归属](07-browser-collaboration.md#第一个账号如何使用原来的浏览器)。FayWork 保留 Antumi 的多 Agent 任务模型。添加 Agent 或识别命令行登录都不应改变当前查看环境，也不授权读取另一环境的浏览器数据。

Cage 还调整了[终端登录链接](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/terminal_login_link.go)和工作台空闲时的状态刷新。对 FayWork，切换工作台后要继续核对后台任务是否运行。任何登录回调都应回到原来的工作环境。

Cage 的[侧栏](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/workspace-sidebar.jsx)将终端操作收进菜单，并调整弹出位置。[会话自动命名](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/cli_channel.py)会优先提取粘贴内容之后的请求，只有粘贴内容时才取其开头。手工标题和原消息保留。这些变化属于 Cage 的工作台交互，FayWork 继续沿用 Antumi 的工作台与任务。

### 远程输入与会话恢复

Cage 的[项目会话排序](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/session-order.mjs)保留跨目录的顺序。[分屏恢复](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/workspace-layout.js)等待新的终端清单，避免提前清掉另一窗口保存的布局。归档列表变化时，[已失效的删除确认](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/cli-sessions.jsx)会撤销。FayWork 复验跨环境切换时也要检查终端和选择归属，尤其是旧窗口尚未关闭、任务仍在运行的情况。

Cage 还修改了[非拉丁键盘的远程快捷键](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/ui/src/guest-keys.mjs)，并在[工作台指南](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/workbench.md)说明从外部终端给 Claude Code 传图的方式。FayWork 浏览器的旁观限制与终端输入分别验收，不能用远程桌面的快捷键结果推断浏览器已通过。

### 手机提醒与审批

Cage 新增可选的 [Android 任务通知](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/mobile.md#android-任务通知)。后台保持加密连接，可以分别开启完成和审批提醒。通知只显示状态，点开后重新核对电脑与会话权限，审批要回到会话内完成。[事件游标](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/mobilelink/notifications.go)按连接保存，重新获权时从当前进度开始，避免重发旧事件。

FayWork 在 Android 上支持 [UnifiedPush](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/mobile/src/push.ts)，由手机上的分发器接收推送。每台配对电脑单独注册。[通知跳转](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/mobile/src/conversation-notifications.ts)核对电脑标识、配对时间和暂停状态，在异步查询前后各检查一次。FayWork [系统通知](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/packages/mobile/modules/push/android/src/main/java/app/antumi/push/PushNotifications.kt)可显示标题，锁屏内容受系统隐私设置影响。两者对后台连接、通知内容和手机耗电的取舍不同。验收时要检查断线、重新配对和同名任务，避免从旧通知进入错误的环境。

### 选择中断后先核对目标

选择受管 VM 时，App 会先写入 AVM 选择，再保存工作台选择。实测写入失败或进程中断都可能只更新一个目标。切换失败或程序刚刚异常退出时，请分别运行 `faywork env current` 和 `faywork avm current` 核对目标，再发出工作命令。这两条查询不会启动 VM。正常情况下，切到本机、SSH 或 WSL 后，AVM 仍会记住上次选中的 VM。恢复处理见 [App #36](https://github.com/ceenfay/product-faywork-app/issues/36)。

Intel Mac 用 FayWork Code 0.23.2.6 和 AVM 0.3.2.93 在隔离目录执行了 77 次公开命令。按「工作台目标 / 当前虚拟机」记录结果。从本机 / A 切到 B 时，测试程序禁止替换工作台清单，命令报错后读到本机 / B。另从 A / A 选择 B，写完 AVM 清单就中断命令，重查得到 A / B。后来单独选 C 得到 A / C，再明确选工作台 B 才回到 B / B。

四轮双进程并发也完成了核对。20 组双查询前后清单内容未变。全程断网，只用停机记录，没有发出工作命令，无法据此判断真实任务是否误投。恢复时必须保留用户后来单独设置的虚拟机目标。

### 终端与工作台如何选择账号

Cage 在同一环境的工作台、本机命令和[客体普通终端](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/guest_cli.go)之间共用[默认 Claude 账号](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/host_cli_accounts.go)。首次确认的登录成为默认账号，后续可固定其他账号、恢复自动分配或只为这次启动选择账号。选择变更只影响新会话。登录完成后还会核对[发起授权的终端](07-browser-collaboration.md#窗口切换时的授权与粘贴)。

FayWork 的 `faywork env current` 和 `faywork avm current` 分别选择工作环境与虚拟机。两条命令都不替用户选择模型账号。启动原生命令时，登录资料由目标环境中的工具管理。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [环境隔离](02-isolation.md) · [架构](05-architecture.md)

**FayWork 把 Antumi 的工作能力带入每台 VM。** 在工作台切到 B，不会把 A 的项目、进程、登录或等待中的审批搬到 B。Cage 以 Claude 的终端、账号和桌面应用为中心，也能通过插件调用授权的本机能力。

## 日常使用

| 能力 | FayWork | Claude-Cage |
| --- | --- | --- |
| 工作入口 | 保留 Antumi 的任务看板、对话、项目、终端和多种 Agent 适配器 | 以 Claude Code、终端、编辑器和浏览器为主，可安装 Claude Desktop，也有本机 Codex 委派预览 |
| 新 VM 的工具 | 自动准备 Git、curl、rsync 等系统工具和工作台后端，按需提供 Node.js、npm、npx。需要的 Agent CLI 和模型授权要另行准备 | 安装环境时准备 Claude Code、浏览器和开发工具，Claude 账号仍需用户授权 |
| 项目与 Git | 后端在所属环境处理项目、Git 和任务工作树。相同路径可以在不同 VM 指向不同内容 | 终端从项目默认目录启动，能操作项目绑定的共享目录及 Git 元数据 |
| 模型与账号 | 各自保存智能体配置、默认模型和授权。可选择导出和导入部分配置 | 支持多个 Claude 订阅、用量查看、会话分配及授权接续。账号可关联浏览器和网络出口 |
| 后台任务与审批 | 切换后任务继续，通知和审批按来源环境处理。允许 A 的请求不代表允许 B | 隐藏工作台可保留后台任务。主机插件按声明权限和用户确认执行，手机可处理支持的会话审批 |
| 手机端 | 当前预发布提供 Android 两种架构，手机作为工作台客户端。已检查配对入口和模拟器升级，未完成真机配对验收 | 文档提供 Android 和 iPhone 配对、会话接续、工具审批及远程画面操作 |

Cage [新安装或升级的托管 Claude Code](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/maintenance.md#L64-L72)关闭后台自动更新，用户可以从环境工具入口手动升级或重装。已有安装要等到实际升级时才采用新设置。用户自行安装的版本和宿主工具保留原设置。FayWork 继续沿用 Antumi 的多 Agent 方式。

## 扩展在哪里执行

| 扩展 | FayWork | Claude-Cage |
| --- | --- | --- |
| 插件 | 沿用 Antumi SDK。页面在桌面工作台，后端代码在所属环境执行 | 插件市场同时提供主机插件和环境内插件。调用本机能力要核对插件声明的执行位置和权限 |
| 技能 | 可从 VM 内目录或仓库安装，按环境激活并分配给智能体。可以在 VM 内执行技能附带的脚本 | 按 Claude 的项目、账号和客户端配置管理技能，另有内置技能辅助查找与创建插件 |
| MCP | stdio 服务由所属环境启动。HTTP 客户端从所属环境发出请求，服务实际运行在哪里由服务提供者决定 | 插件可通过 MCP 向 Claude 提供工具。主机工具可在授权范围内操作主机。轻量 SSH 客户端要求远程插件的本机操作由原生窗口逐次确认 |

FayWork 保留 Antumi 的插件、技能和 MCP 体系。Cage 的插件市场、Claude 专用账号池和 Claude Desktop 未纳入这一接入方案。若后续要求支持某个工具，应先查它需要在宿主还是 VM 执行，再看现有接口能否承载。

## 真实 VM 验收覆盖了什么

1. A、B 使用相同的项目路径、插件 ID、技能地址和端口。分别核对返回的环境标记、进程和文件，确认未读写另一台 VM 或默认工作台的数据。
2. 从两边调用 stdio MCP 和测试 HTTP MCP。只读模式下写入被拒绝。卸载 A 的扩展后，B 的扩展仍能使用。
3. 两个离线测试任务同时申请操作，在 A 允许、B 拒绝，仅 A 产生目标文件。切换时后台计时仍继续。

以上使用受控扩展和离线测试任务。尚未验证真实模型自主选择工具、第三方账号登录或所有 Agent 的兼容性。

## 核对依据

- FayWork 的[工作台与 Agent 架构](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/ARCHITECTURE.md#L16-L59)、[工具准备](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md)、[扩展与审批验收](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-HOST-ACCEPTANCE.md#L68-L85)、[扩展测试](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/scripts/probe-faywork-extensions.ts)和[移动端发布范围](../../README.md#下载预发布版)。
- Cage 的[终端与委派](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/workbench.md)、[账号管理](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/accounts.md)、[插件与 MCP](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/plugins.md)、[轻量端本机审批](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/cloud.md#L16)和[手机接续](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/mobile.md)。

</details>
