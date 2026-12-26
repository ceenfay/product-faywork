# Agent、插件与工作台

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 选择工作台或原生终端

**关闭标签与归档。** Cage 的[终端标签](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/workbench.md)按打开顺序跨项目排列。拖动顺序只影响当前窗口和数字快捷键。关闭标签会结束当前交互并保留历史，归档另行操作。FayWork 切换查看的环境时，要保留另一台 VM 的运行任务。

**手机配对归哪台主机？** Cage 允许本机与各台 SSH 主机[分别配对](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/mobile.md)。桌面断开 SSH 后，只要远端在线、已解锁且能连接中继，手机仍能访问远程项目。临时共享的本机目录和插件依赖原连接。在手机上忘记主机只清除本地记录，撤权要到对应工作台执行。

**Android 后台提醒。** Cage 在同一次连接内补发延迟提醒，每个会话只保留最新一条，[电脑端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/mobile_notifications.go)最多保留 128 个事件。手机重启应用后不回放。点击通知需核对主机与会话，审批仍在会话内进行。FayWork 的单条通知唤回和冷启动时多个入口竞争要分别验收。

**登录完成后回哪个终端？** Cage 给发起登录的[原终端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_login_return.go)保留一次回调。打开同一次授权的备用验证码链接时，自动回调仍然有效。发起新的授权或关闭终端后，旧回调失效。[上游用例](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_login_link_test.go)还覆盖重复打开和备用页面打开失败。这项机制针对 Claude Code。FayWork 的多环境验收要分别核对发起命令的 VM 和终端，切换工作台后也不能把结果送到当前窗口。

在 FayWork 中，Desktop 用 Antumi 的任务、审批、插件、技能和 MCP。首次查看受管 VM 时，工作台后端通过私有 SSH 部署到该 VM 的普通工作账号。只需要终端时，Code 可单独创建和使用 VM。Cage 提供[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/workbench.md)、[Agent](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/agent.md)、[插件](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/plugins.md)和[账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/accounts.md)等入口。Cage 从账号卡片关联[原生浏览器](07-browser-collaboration.md#浏览器在哪里)、Claude Desktop 和 Claude Code。FayWork 的切换单位是工作台环境。

| 操作 | 在 FayWork 要确认的对象 |
| --- | --- |
| 启动命令 | `faywork run -- whoami` 使用 `env current` 保存的目标。临时查看通知或选择已停机的 VM 时，这个目标可能与屏幕所示的工作台不同。`faywork avm run -- whoami` 使用当前 VM。查看 SSH 或 WSL 时，上一次选中的 VM 仍可独立使用。 |
| 使用扩展 | 插件后端、技能脚本和 MCP 子进程按工作台归属执行。文件路径、环境变量、授权和可访问网络都要在相应系统核对。UI 可呈现在宿主。 |
| 登录与授权 | 选择或切换工作台不会复制模型令牌或宿主网页登录。共享项目内的文件另计。登录网站、批准站点和接管空间是不同操作。 |
| 恢复工作 | 重开同一环境可继续已有工作。新身份恢复、克隆或回滚要先复核自动任务、浏览器权限和手机配对。磁盘上的外部工具配置仍需自行核查。 |

**先询问，再停机的脚本**应在询问前执行 `faywork avm --json list`，保存目标的 `id`、`generation` 和 `bootId`。确认后执行 `faywork avm --vm "$id" --generation "$generation" --boot-id "$bootId" stop`。重启时把末尾换成 `restart`。收到 `stale_boot` 后需重新查看并确认，不能去掉参数重试。原生命令 `avm` 的参数顺序相同。见 [Code 用法](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/README.md)和 [AVM 用法](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm.md)。

**工作台选 A、AVM 选 B 时，命令发到哪台？** Intel Mac 上用 VZ 启动两台离线 Debian 13。`faywork avm run` 先启动 B，此时 A 仍停机。`faywork run` 再启动 A。A 能读写获准的项目目录，B 读不到 A 的项目标记。指定目录、中文和引号参数均正确传入。管道原样返回 29 字节二进制数据，外层收到退出码 23。

改选本机时 B 仍是当前 VM。重新选 A，再停机、按需重开 A，原盘内容保留。B 的同一持续进程应答 7 次。两台共 3 次启动、3 次正常关机。卸载命令行后两份停机记录仍可读取。此次使用本地构建的 Code 和独立 AVM，另记录 47 次短调用，未启动桌面窗口，未从公共 npm 安装。首轮测试脚本等待输入时报错，以上只计修正后的独立复验。

Cage 在[主机模式](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/plugins.md)下为同步和后台命令降低调度优先级。可用时，[macOS 和 Linux](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/hostbridge/shell_unix.go)分别使用 `taskpolicy` 和 `nice`，[Windows](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/hostbridge/shell_windows.go)设为低于普通优先级。[命令输出](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/hostbridge/command.go)循环保留日志尾部。手动终端的优先级和 VM 可用 CPU 核数都不随此设置改变。FayWork 需分别核对宿主交互延迟和客体任务吞吐。

Cage [在原卡片更换 Claude 账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/accounts.md#在原卡片上更换-claude-账号)前核对新旧身份并检查运行中的终端和任务。[换绑实现](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/claude_rebind.go)保留实例与设置，允许选择带入原 Desktop 的本地 Code 会话。Desktop 需要单独登录。继续旧会话会把对话历史交给新账号。FayWork 沿用 Antumi 的任务和授权，不提供这套 Claude 账号卡片换绑。切换工作环境不改变原会话的账号。

Cage 新增三条[迁移相关命令](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/workload_vm.go)。`info --migration` 从运行中的 VM 导出设备资料，`info --backup-disk` 在停机后备份，`info --restore-disk` 恢复到新容器。FayWork 用 `faywork avm migrate` 移动现有磁盘，用 `faywork avm backup` 和 `faywork avm restore` 创建和恢复[加密备份](01-vm-lifecycle.md#设备资料与整盘恢复)。

Cage 读取登录状态时若 [SSH 请求超时](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_service.go)，会提示检查连接，[保留待确认的账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/account_probe_test.go)。从插件导入账号时，可[先检查环境网络](03-network.md#导入时先检查哪条线路)。Code 与 Desktop 分别恢复授权。FayWork 仍由目标环境内的工具管理账号。排查时要分清网页加载失败、授权尚未确认与 VM 画面断开。

终端连续输出时，Cage [按订阅者合并尚未送出的短输出](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_session.go)，超过 1 MiB 才断开积压的订阅。另有一层[前端绘制队列](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/terminal-stream.mjs)，积压超过 10 MiB 后断开当前流。若终端还在运行，客户端会安排重连。FayWork [按会话写入输出](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/daemon/src/session-host.ts)，[按字符数限制回看内容](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/daemon/src/output-buffer.ts)，通过偏移量恢复。排查时须分开测量服务端等待发送、客户端等待绘制和已写入历史的容量。后续应在两个环境同时密集输出时测量交互延迟，复核慢速客户端重连后是否漏行。

Cage 的[云端模式](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/cloud.md)包含插件与项目共享、远端锁定和更新。FayWork 将普通 SSH、WSL 与 AVM 分开管理。核对[命令行选择规则](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/README.md)、[恢复时的任务处理](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/core/src/vm-work.ts)和[双机扩展检查](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/faywork-avm-extensions.mjs)。受控程序的实际执行和真实模型自主调用分别验收。

[原生工具双机验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50455176595/job/155682012198)从官方 npm 平台包取得 Codex 0.179.0 和 Claude Code 2.1.352。VM A 从获准的项目目录分别经 `avm`、`faywork avm` 和 `faywork` 启动两款工具。每款都通过客体回环地址和 AVM 网关收到了独立的模拟响应。网关路径另测加密 DNS 和五次阻断。VM B 未获得工具或项目授权。全程未登录模型账号或调用在线模型。

[Linux x64 全局安装与双机检查](https://github.com/ceenfay/product-faywork-app/actions/runs/50737079315/job/156563634673)使用合入提交 `f3a34847` 与 AVM 0.3.2.93。从本机临时 npm 仓库安装后，11 个文件的摘要与独立打包结果相符。`faywork shell` 与 `faywork avm shell` 分别启动两台 Debian VM。一次性指定目标不改变两个选择，停止 A 后 B 仍运行。两台私网默认关闭。离线重装、卸载及临时资源清理均已验证。Intel Mac 另核对七个包的内容，完成隔离安装、缺少运行时拒绝和卸载。以上均未向公共 npm 提交。

[Linux x64 安装与双机验收](https://github.com/ceenfay/product-faywork-app/actions/runs/50465331426/job/155714053337)使用合入提交 `79092218` 和 AVM 0.3.2.55。通过临时本地 npm 服务执行全局安装，11 个安装文件的摘要与独立打包结果逐一相符。服务关闭后，`faywork shell` 和 `faywork avm shell` 分别启动两台 VM。单次指定目标不改变已有选择。停止 A 后 B 的启动身份保持不变。离线重装、缺失或损坏组件时拒绝运行、卸载和清理均通过。未向公共 npm 提交包。公共 npm 的分发进度见 [App #51](https://github.com/ceenfay/product-faywork-app/issues/51)。

**命令转发。** 在 Intel Mac 的临时空目录里，直接调用 AVM 0.3.2.111，再用本地打包的 FayWork Code 0.23.2.7 执行 `faywork avm`。两种方式的标准输出、错误输出和退出码完全一致。共 188 组，含 186 种参数和两次复查，覆盖 49 个命令的帮助，包括新增的 `storage-target`。Code 自身的帮助和版本另验 6 种写法。

**旧引擎兼容。** 同一提交的开发入口依次连接 AVM 0.3.2.55、0.3.2.93、0.3.2.100 和 0.3.2.111。旧引擎不支持安全停机、未完成归档处理、私网或启动身份校验的对应操作时，共 42 次明确拒绝。另有 16 次查询和帮助正常返回。这两组测试均未启动 VM，也未从公共 npm 安装。

**本机命令。** Intel Mac 上另验 36 次。用命令替身测试 Claude Code、Codex、Shell 和自定义命令共 10 次。长输入每次原样传递 262,408 字节，保留中文、空参数、标准错误和退出码 23。18 次预期拒绝中，有 4 次指定不存在的 VM，均不回退到本机。无效的当前环境设置仅在隔离目录下留下权限为 `0700` 的空目录，当前选择不变。另有 4 次读取和 4 次版本或帮助检查。未运行真实模型。

在 Intel Mac 上用合入版 FayWork Code 0.23.2.6 与 AVM 0.3.2.93 比对 164 组命令。直接运行 AVM 与经 `faywork avm` 转发的退出码、标准输出和错误输出逐项相同。143 组覆盖版本、别名、帮助、缺目标和错误参数，另 21 组覆盖私网、诊断等入口。Code 自身 6 种帮助与版本写法也都可用。使用独立空目录，未连接外部服务或启动 VM。

Cage 0.2.7 在[查找命令行会话](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/cli_workspace.go)时兼容 WSL 挂载路径开头的单斜杠与双斜杠，以便重开已停止的终端。Mac 的[防休眠判断](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/agent_activity.py)还区分正在执行的 Claude Desktop Code 任务和单纯打开应用。FayWork 的 WSL 连接和虚拟机运行状态各自独立。后台任务能否跨系统休眠持续运行仍需实测。

Cage 的[首次登录识别](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/claude_account_identity.go)也会影响[第一个账号的浏览器归属](07-browser-collaboration.md#第一个账号如何使用原来的浏览器)。FayWork 保留 Antumi 的多 Agent 任务模型。添加 Agent 或识别命令行登录都不应改变当前查看环境，也不授权读取另一环境的浏览器数据。

Cage 还调整了[终端登录链接](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/terminal_login_link.go)和工作台空闲时的状态刷新。对 FayWork，切换工作台后要继续核对后台任务是否运行。任何登录回调都应回到原来的工作环境。

Cage 的[侧栏](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/workspace-sidebar.jsx)将终端操作收进菜单，并调整弹出位置。[会话自动命名](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/cli_channel.py)会优先提取粘贴内容之后的请求，只有粘贴内容时才取其开头。手工标题和原消息保留。这些变化属于 Cage 的工作台交互，FayWork 继续沿用 Antumi 的工作台与任务。

### 插件页面与工具授权

Cage [#1944](https://github.com/Lee-xeo/Claude-Cage/pull/1944) 将两类使用方式分开。关闭「允许 Claude 使用这台电脑」后，仍能打开已启用的插件页面，查看状态浮窗。[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/host_tools.go)会保留页面绑定的服务。[调用前](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/host_tools_views.go)要核对当前页面和运行中的服务是否匹配。对宿主插件的操作还要求受信任的桌面窗口。

页面使用本插件明确提供给页面的操作，不会为 Claude 授权。只供页面使用的操作也不会出现在模型工具列表里。插件重启后，Cage 会按[当前服务的工具清单](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/hostbridge/external.go)重新检查调用者是否有权使用该工具。[内置私网管理](03-network.md#私网授权)保留单独的授权检查。

FayWork 沿用 Antumi 的扩展体系。复核时，分别检查用户打开面板、Agent 调用 MCP 和用户批准一次操作。三者都要核对执行环境，切换工作台后还要检查授权是否仍属于原任务。

### 远程输入与会话恢复

Cage 的[项目会话排序](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/session-order.mjs)保留跨目录的顺序。[分屏恢复](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/workspace-layout.js)等待新的终端清单，避免提前清掉另一窗口保存的布局。归档列表变化时，[已失效的删除确认](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/cli-sessions.jsx)会撤销。FayWork 复验跨环境切换时也要检查终端和选择归属，尤其是旧窗口尚未关闭、任务仍在运行的情况。

Cage 还修改了[非拉丁键盘的远程快捷键](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/ui/src/guest-keys.mjs)，并在[工作台指南](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/workbench.md)说明从外部终端给 Claude Code 传图的方式。FayWork 浏览器的旁观限制与终端输入分别验收，不能用远程桌面的快捷键结果推断浏览器已通过。

### 手机提醒与审批

Cage 新增可选的 [Android 任务通知](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/mobile.md#android-任务通知)。后台保持加密连接，可以分别开启完成和审批提醒。通知只显示状态，点开后重新核对电脑与会话权限，审批要回到会话内完成。[事件游标](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/mobilelink/notifications.go)按连接保存，重新获权时从当前进度开始，避免重发旧事件。

FayWork 在 Android 上支持 [UnifiedPush](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/push.ts)，由手机上的分发器接收推送。每台配对电脑单独注册。[通知跳转](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/conversation-notifications.ts)核对电脑标识、配对时间和暂停状态，在异步查询前后各检查一次。FayWork [系统通知](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/modules/push/android/src/main/java/app/antumi/push/PushNotifications.kt)可显示标题，锁屏内容受系统隐私设置影响。两者对后台连接、通知内容和手机耗电的取舍不同。验收时要检查断线、重新配对和同名任务，避免从旧通知进入错误的环境。

**Android 冷启动遇到两条会话链接。** 手机先通过 A 的链接启动，随后收到 B 的链接。配对列表尚未读完时，B 可能被丢弃。若 B 已打开，迟到的 A 仍可能把手机切回旧会话。[App #59](https://github.com/ceenfay/product-faywork-app/issues/59)记录了[手机入口](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/App.tsx)在七种事件顺序中的四种失败。[扩大复验](https://github.com/ceenfay/product-faywork-app/issues/59#issuecomment-8009253649)后，0.23.2.6 和 0.23.2.7 候选的 19 组结果逐项一致。候选的手机代码与合入版相同。假设最后一个有效目标优先，每版有 8 组符合、11 组不符。

切到另一台电脑时，旧链接可能引发第三次连接。同一台电脑也可能保持原连接却退回旧会话。组件卸载后仍有迟到的链接触发跳转，读取启动链接失败时未继续读取通知。这里模拟了系统事件与传输层，无法判断真机上的发生率，也不能解释 [App #50](https://github.com/ceenfay/product-faywork-app/issues/50) 的单条通知唤回失败。

**单条推送能否回到目标会话？** 在 [Android 16 模拟器](https://github.com/ceenfay/product-faywork-app/actions/runs/51910496403/job/160494837702)上测试 0.23.2.7。应用在前台运行时，从系统通知栏点击一条 UnifiedPush 通知。暖启动时 SSH 和工作台连接短暂断开后恢复，指定会话仍未在期限内收到观察请求，检查超时。普通本地完成通知可唤回对应会话。此处使用回环分发器，没有连接外部推送服务。[一次复验](https://github.com/ceenfay/product-faywork-app/actions/runs/51916974413/job/160515222784)在准备源码时中断，跳过模拟器步骤，未点击通知。

**四次暖启动点击均超时。** [第二次](https://github.com/ceenfay/product-faywork-app/actions/runs/51918632614/job/160520699168)、[第三次](https://github.com/ceenfay/product-faywork-app/actions/runs/51923951124/job/160537730133)和[第四次](https://github.com/ceenfay/product-faywork-app/actions/runs/51927545610/job/160549152857)均命中通知。应用回到前台，通知消失。Android 记录的会话链接与通知标识对应，目标会话 A 仍未收到观察请求。第三、四次看到配对电脑列表，跳转中断的原因待查。

第四次超时后按 Home 退到后台，确认原进程已退出后重新打开，沿用原配对自动恢复 A，只观察到 A。随后三项检查通过。A 已可见时收到该会话消息，以及收到其他电脑的消息，都没有通知或跳转。冷启动按发送前应用进程已退出判定。系统收到推送后、点击通知前已有进程，点击后准确打开会话 B。暖启动仍失败，整轮未通过。

0.23.2.7 在[准备启动 SSH 后端](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/session.ts)之前和收到状态回复之后都会核对连接是否已取消。若手机在握手或查询期间通过通知切到另一台电脑，原连接迟到的回复不能再触发启动。见[切换和重连测试](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/mobile/src/session-link.test.ts)。Cage 对[手机恢复原窗口](07-browser-collaboration.md#手机回到前台时可以恢复什么)还有单独的目标校验。

### 选择中断后先核对目标

**Windows 命令发往哪里？** [随包 Code 的 15 次调用](https://github.com/ceenfay/product-faywork-app/issues/48#issuecomment-8087026868)使用模拟的发行版清单和启动器。发行版改名后仍按原 ID 执行，同名重建后拒绝沿用旧目标。清单不可用时，`faywork avm claude` 和 `faywork avm codex` 仍只交给 AVM。未启动真实 WSL，也没有调用模型。

在 Desktop 或 `faywork env current` 中选择受管 VM，会同时更新工作台默认目标和 AVM 当前虚拟机。切换未确认就退出时，重新打开或查询会尽量恢复此前的目标。如果另一个终端随后单独选了 C，恢复不会改回 A。原 VM 已删除时，也不会自动选中另一台同名 VM。切到本机、WSL 或 SSH 后，AVM 继续记住之前的虚拟机。

如有疑问，先运行 `faywork env current` 和 `faywork avm current`。两条查询都不会开机。一次性 `--vm` 不改变两处默认选择。指定旧引擎且缺少 `jointCurrent` 时，需要先升级才能从工作台联合切换。见 [App #36](https://github.com/ceenfay/product-faywork-app/issues/36)、[工作台选择](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/environments/workbench-selection.ts)和 [AVM 选择确认](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/current.go)。

**旧版复现。** Intel Mac 用 FayWork Code 0.23.2.6 和 AVM 0.3.2.93 在隔离目录执行了 77 次公开命令。按「工作台目标 / 当前虚拟机」记录结果。从本机 / A 切到 B 时，测试程序禁止替换工作台清单，命令报错后读到本机 / B。另从 A / A 选择 B，写完 AVM 清单就中断命令，重查得到 A / B。后来单独选 C 得到 A / C，再明确选工作台 B 才回到 B / B。

四轮双进程并发也完成了核对。20 组双查询前后清单内容未变。全程断网，只用停机记录，没有发出工作命令，无法据此判断真实任务是否误投。恢复时必须保留用户后来单独设置的虚拟机目标。

**新版切换复验。** 在 Intel Mac 上使用合入提交 `c0e6f255` 构建的 Code 0.23.2.7 和 AVM 0.3.2.111，用停机记录执行 61 次命令，核对 16 组行为。5 次中断发生在切换命令里。工作台与 AVM 都选 A，改选 B 时中断，先查任一端都能恢复 A。若随后仅在 AVM 选了 B，或先选 C 再选 B，工作台恢复 A，AVM 保留 B。

恢复未完成时，依赖当前选择的工作请求被拒绝。明确指定 C 可以查询 C，过期的实例代次被拒绝。一次性目标和切回本机都不会改写另一份选择。本次测试未联网、未启动 VM，也没有在 WSL 或 SSH 中执行工作命令。

**另外两组检查。** 一组用 Code 调用 47 次，通过 17 组，覆盖切换记录截断、目录不匹配、硬链接和符号链接等异常。另一组使用真实工作台选择模块和 Code 的 39 次调用，通过 8 组。工作台从 A 切换 B 但尚未确认时，另一个终端选择 AVM C。原切换中断后，重开工作台仍为 A，AVM 保留 C。SSH 选择生效后再单独切换 VM，已显示的工作台保持 SSH。后台响应由脚本模拟，未打开桌面窗口。

### 终端与工作台如何选择账号

Cage 在同一环境的工作台、本机命令和[客体普通终端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/guest_cli.go)之间共用[默认 Claude 账号](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/host_cli_accounts.go)。首次确认的登录成为默认账号，后续可固定其他账号、恢复自动分配或只为这次启动选择账号。选择变更只影响新会话。登录完成后还会核对[发起授权的终端](07-browser-collaboration.md#窗口切换时的授权与粘贴)。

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
