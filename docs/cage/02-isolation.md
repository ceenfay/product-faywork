# 环境隔离、项目共享与浏览器

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 哪些东西会跨过虚拟机边界

| 资源 | FayWork 的授权范围 | 与 Cage 对照 |
| --- | --- | --- |
| 项目目录 | 初始没有共享。停机后指定目录，Desktop 默认只读，主项目可改为读写。`avm mount` 默认读写，参考目录加 `--readonly`。 | Cage 在工作台选择项目。两边都要区分绑定宿主目录和把项目单独放在客体内，见[打开项目](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/workbench.md)。 |
| 文件与 Git | 读写授权直接改变宿主原件。检查父子目录、链接、其他 VM 的写权限和环境私有目录。链接到目录外的 Git 工作树元数据不自动放行。 | Cage 的[共享客户端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/desktopclient/cloud_client_share.go)另有远程主机的选择及传输边界。 |
| 工作账号 | 新 VM 使用普通工作账号。管理身份、节点凭据和授权操作留在宿主侧。授权项目中已有的配置文件也能被获授权进程读取。 | 同步账号、复制剪贴板和访问本机文件是独立能力。核对 Cage 的[云端授权](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/cloud.md)。 |
| 网页资料 | 每台受管 VM 使用自己的 Chromium、下载目录与登录资料。选择宿主文件时再次核对 VM 和请求网站。 | Cage 在本地 VM 按账号和[浏览器种类](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/browser.md)分开登录、扩展和书签。同一份 Cage 配置下的账号和项目共用 Cage 收藏夹。清除网站数据前要核对账号和浏览器。 |

Cage 的[账号换绑](04-agents-and-workbench.md)可以让新账号继续原有对话。若要隔离不同人员的账号和历史，应另建账号卡片。在 FayWork 里，切换同一 VM 内的浏览器空间也不会隔离普通网页的登录资料。

**换账号之前。** Cage 的[清理并登录](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/accounts.md)会清除对应浏览器中所有网站的登录和站点数据，以及该账号的 Code 和 Desktop 凭据。书签、历史和设置保留。清理后取消不会恢复原登录。此操作和已完成新授权后的绑定确认分开。FayWork 同一环境的多个空间可以共享网站登录，清理前要说明哪些空间会受影响。

在 Intel Mac 上使用 AVM 0.3.2.55 启动 Debian 13。实机分别授权一个读写项目和一个只读目录，验证客体可以修改读写项目、不能写只读目录。宿主目录缺失或在同一路径换成另一目录都会阻止启动。运行中拒绝撤销，停机撤销后再次开机，两处挂载都消失，五份宿主文件仍在。

### 宿主工具能看到什么

Cage 启动[宿主命令](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/hostbridge/command.go#L259-L295)时过滤继承的代理和部分地区环境变量。它还会处理输出中的受保护路径与本地代理地址，并尝试清理[外部 MCP 返回的图片元数据](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/hostbridge/sanitize.go#L116-L139)。过滤失败、格式不支持时可能保留原图。这些处理不能代替文件权限控制。FayWork 读写共享项目时，仍应检查授权目录中有没有不想交给 Agent 的配置和凭据。

### 同时打开多个项目

**下载共享断开时。** Cage 在本地 VM 确认原共享缺失后，可手动调用 `network.repair-share`。[恢复流程](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/share_recovery.go)只重连原目录，遇到挂载、路径冲突或残留文件时拒绝覆盖。保留其他项目和终端，重新检查网络。FayWork 允许为项目单独授权。目录被替换后，应重新确认授权，不能只按路径重连。

**共享目录被移走后还能写吗？** 在 Intel Mac 上用 AVM 0.3.2.111 为同一台 Debian 13 VM 挂载三个临时读写项目。移走第一个目录时，状态和列表显示 `mount_missing`。移走第二个并在原路径放入同名目录时，显示 `mount_replaced`。两次都尝试通过旧文件句柄写两遍，再新建一个文件，六次操作全部被拒。原件和替换目录里的文件保持不变，第三个项目仍能写入。各自放回原目录后，对应告警消失。详见 [App #40](https://github.com/ceenfay/product-faywork-app/issues/40)。

Cage [挂载项目](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/projects.go)时复用控制连接做准备和可用性检查，文件传输仍为每个项目建立独立连接。它还为 VZ 客体调整了 [VSOCK 启动限制](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/patches/lima/0070-sshd-vsock-limits.patch)，仅处理由系统生成且仍沿用默认值的套接字。FayWork 的[挂载配置](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmlima/template.go)交给 AVM 和 Lima。后续压测要在大量项目同时可用时启动插件和终端，并核对其他 VM 的连接。

### Windows 移动共享目录

**共享性能与目录授权。** Cage 主线在[启动目录共享](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/internal/workbench/projects.go#L181-L187)时，尝试让承载共享的 [SSH 进程](https://github.com/Lee-xeo/Claude-Cage/blob/16d6f710e3f22d650c7717ae0aa7380f273b4d97/third_party/sshocker/pkg/reversesshfs/throttling_windows.go#L24-L49)免受 Windows 后台节能限速。设置失败会告警，共享仍可使用。这个调整只涉及传输速度。FayWork 仍需单独核对目录授权、读写权限和撤销结果。

Cage 的 [Windows 文件共享](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/third_party/sshocker/pkg/reversesshfs/rooted_windows.go)允许宿主移动或删除空闲的项目根目录。原目录不再位于授权路径或正在删除时，组件会终止该项目的连接。[上游测试](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/projects_windows_test.go)分别检查了移动和删除。

FayWork 的[共享实现](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/third_party/sshocker/pkg/reversesshfs/rooted.go)仍持有原始根目录句柄。在 Windows 上，即使没有打开文档，挂载本身也可能阻止移动。建议先停止 VM 并撤销该目录的授权，移动后再授权新位置。这里指整个项目目录，已授权读写的项目内部文件仍可正常编辑。

[Windows x64 实测](https://github.com/ceenfay/product-faywork-avm/actions/runs/50607959068/job/156157531938)使用内置 SFTP 服务和两个临时项目。即使没有打开文件，Windows 也阻止移动项目根目录或删除已清空的根目录。关闭对应共享后，两种操作都能完成。旧连接和使用原目录身份的测试授权均无法读写同名新目录，另一份共享仍可读写。此项在进程内连接文件服务，未启动 Windows 虚拟机。

## 两款产品并存

**正常重启与更换 VM 身份。** 原机重启沿用原工作台。已登记的磁盘经克隆、恢复或回滚后归属变化，启动时先[重置继承的授权](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/core/src/vm-home.ts)。此时要重新批准手机、网页和推送连接，复查 Webhook 和设备设置，按需重新启用插件。原插件包与设置保留。授权清理失败会在下次启动时重试。此处说的是工作台权限，浏览器网站登录和私网登录各有自己的规则。

FayWork 安装版默认使用 `~/.faywork` 和 `~/.avm`，开发版使用 `~/.faywork-dev` 和 `~/.avm-dev`。源码为普通 SSH、WSL 和手机助手指定了 FayWork 自有位置。已在 Linux 复验 SSH，仍需在[真实 WSL](06-priorities.md#本轮待复验的差异) 中核对。历史 `~/.antumi` 可能含混合资料，升级保留原件。只有身份已核实的旧受管 VM 才能走兼容路径。显式选择同一项目或外部账号仍可能产生共享。

**管理目录不能作为项目挂载。** 同一轮停机检查中，A 获得一个测试项目的读写授权。再申请挂载宿主的 AVM 管理目录或其缓存目录时，[目录授权检查](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/access.go)均返回 `private_path`。这项检查没有验证其他宿主账号能否访问配置。

Cage 将[多个桌面的文件请求](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/file_input.go)合并查询，查询失败时保留待传文件。[项目和分组](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/project_groups.go)从同一份记录读取。FayWork 的挂载授权和浏览器文件选择独立处理。核对多个工作台同时选文件时，要在发起请求的环境里确认待传项目，切换后的新环境不能代为提交。

核查[目录授权代码](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/access.go)、[安装与开发说明](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/FAYWORK.md)以及[实际服务测试](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/scripts/probe-faywork-ssh.mjs)。每次升级都应在 A、B 和宿主分别放置不同的测试资料，撤销 A 的授权后检查原件、B 的任务和备份恢复结果。

### Mac 配置盘失去所有权保护

从 [AVM 0.3.2.113](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.113) 起，配置目录和 VM 磁盘都要能区分文件所有者。开启「忽略此宗卷的所有权」的 APFS 即使报告权限为 `0700`，也不满足此条件。[引擎](https://github.com/ceenfay/product-faywork-avm/blob/062f56d4767d7771185f2f2c8cfaf952ac5e1b66/internal/avmfile/ownership_darwin.go)检查最近的已有父目录和实际打开的文件，单独挂载的子目录也要通过检查。

| 操作 | 所有权无法核实时 |
| --- | --- |
| 首次初始化、导入节点、更新订阅或私网登录 | 返回 `profile_permissions`。不会为被拒绝的导入创建配置、凭据或回执。新建配置可改用启用所有权的私有位置。 |
| 查看和停机 | 用 `faywork avm list`、`current` 和 `--vm ID status` 核对环境。`network nodes` 仍可查看节点摘要。普通停机会核实当前启动身份并记录关机状态。提供[请求编号](https://github.com/ceenfay/product-faywork-avm/blob/062f56d4767d7771185f2f2c8cfaf952ac5e1b66/internal/avm/requests.go#L113-L126)时另写回执，供同一请求重试。 |
| 恢复已有环境 | 保留原目录及文件，待相关 VM 正常停止后，在原位置恢复所有权和私有权限。核对原 VM、选择和节点，再开机。不能通过更改 VM 磁盘位置代替这一步。 |

Intel Mac 用旧引擎 0.3.2.111 建立两台 Debian 13 虚拟机，配置盘忽略所有权，客体磁盘放在另一处私有目录。新版拒绝把 B 的启动确认用于 A。正常停 A 和重放请求后，B 在同一终端继续响应。恢复配置盘后，A 启动并读回原文件，SSH 授权文件一致。三个启动实例都已正常关闭，临时盘已回收。没有连接个人代理、使用真实账号或测试跨账号读取。详见 [AVM #23](https://github.com/ceenfay/product-faywork-avm/issues/23)。

**Desktop 和 Code 如何提示。** 从 [App 0.23.2.8](https://github.com/ceenfay/product-faywork-app/releases/tag/v0.23.2.8) 起，节点导入和私网登录遇到配置权限错误时都会提示保留原件并核实位置。Intel Mac 使用已发布的 DMG 和独立打包的 Code 核对未经初始化的目录、已存在的旧节点库及请求重放。受限位置拒绝导入，原库内容保留。受保护的临时副本恢复后，可以查看原节点、重放原请求并导入新节点。[各版调用记录](05-architecture.md#当前系列的安装包复验)不含真实账号。

**旧版边界。** 0.3.2.100 与 0.3.2.103 已拒绝在这种卷上新建 VM 磁盘，但仍可写入宿主配置。

复核 0.3.2.111 时，Intel Mac 在这种卷上指定 `AVM_HOME`，用独立 AVM 和本地构建的 FayWork Code 0.23.2.7 各调用 13 次。两种入口都能新建配置、写入和读回合成节点。即使目录显示为 `0700`，仍应选用启用所有者跟踪的卷。两种入口在同一卷预检 VM 存储时均返回 `filesystem`。参见[复现记录](https://github.com/ceenfay/product-faywork-avm/issues/23#issuecomment-8007448820)。测试禁网，未启动 VM，未使用真实凭据，也没有验证跨用户读取。

### 浏览器安装和授权分开核对

Cage 的[应用来源表](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/desktop_app_sources.go)给 Chrome 和 Firefox 各自登记了允许的清单摘要和 HTTPS 主机。Chrome 对应 `dl.google.com`，Firefox 对应 `packages.mozilla.org`。这些约束用于受审的应用安装流程。验证安装来源时，还要分别核对用户浏览网页的出站策略、浏览器资料和哪些 Agent 有操作权。

FayWork 的 VM 内 Chromium、可写项目和私网设备端口分开授权。授予项目读写不会提供浏览器登录信息，也不会开放整段私网。按端口授权的服务对同一 VM 内可访问回环地址的进程可用，需按 VM 选择最小范围。

## 未完成的归档与目录授权

Cage 恢复迁移的账号时，在浏览器或 Desktop 首次打开加密存储前执行[授权资料导入](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-import.py)。[上游测试代码](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/desktop-auth-import.test.py)要求失败保留重试数据，成功后不再重复导入。轻量包和整盘备份都应按敏感文件保管。

FayWork 仍按环境区分工作台登录和虚拟机内的数据。克隆或恢复出新环境时，磁盘中的登录可能保留，宿主项目以及 Agent 的站点权限需要重新授权。

**用命令行复核。** Intel Mac 上另用本地构建的 Code 调用 92 次，直接调用 AVM 42 次，覆盖选盘、迁盘试用、快照及备份。快照或备份写入期间拒绝清理，确认清理后再发送同一请求不会删除后来添加的文件。已发布的备份不能按临时文件删除。使用合成停机磁盘，未启动 VM。

**从 VM 内检查读写权限。** 在 Intel Mac 的临时 APFS 卷上，A 启动、试用新盘、退回原盘和再次迁盘时，都能向测试项目写入文件。撤销快照回滚后，A 启动时已看不到原项目的两个文件。正常关机后，宿主重新授权挂载成功，私网仍关闭。此轮没有在重新挂载后再次开机。

**迁盘和快照回滚的区别。** 普通迁盘继续使用同一代 VM，原来的宿主项目授权随之保留。迁盘试用后回退也保留项目授权，私网则需重新授权。[快照回滚](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/archive.go)会更换实例代次并清空挂载。[撤销快照回滚](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/migration.go)虽然恢复原来的磁盘和代次，仍会清空项目挂载。重新核对共享目录和读写权限后再授权。

**清理中断的快照和备份。** Intel Mac 上用 App 候选 `f94896e0` 的[未完成列表](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/PendingArchives.tsx)、FayWork Code 与 AVM 0.3.2.111 逐项核对。取消后文件保留，4 次旧确认与 2 次混入外来文件后的清理均被拒绝。重新确认后只清除两份能核实归属的临时副本。旧备份可恢复，B 仍为选中项，目录可重新授权给 B。使用真实 Chromium 和隔离的停机盘，脚本模拟工作台消息来源与系统确认框。

**整盘恢复不授予原宿主的目录权限。** Cage 在[创建恢复目标](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/disk_restore.go)时清空挂载列表。FayWork 的[归档](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/archive.go)也不包含宿主挂载授权。磁盘里的项目会进入备份，挂载的宿主项目请另行备份。

本次检查了[未完成快照和备份](01-vm-lifecycle.md#快照和备份创建中断)与项目目录的关系。写入尚未完成时，不能通过另一台 VM 的目录授权把备份内容交给它。仅清理已确认归属的临时副本。已有备份仍受保护。挂载方式和读写授权边界不变。见 [AVM 归档处理](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/partial_archive.go)。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [虚拟机生命周期](01-vm-lifecycle.md) · [网络策略](03-network.md)

**先看文件在哪里，再看程序在哪里运行。** FayWork 默认不挂载本机项目目录，但浏览器进程留在本机。Cage 可以把授权的项目目录直接共享进 VM，浏览器则运行在 Debian 内。两种做法保护的对象不同。

## 文件、账号与权限

| 对比项 | FayWork | Claude-Cage |
| --- | --- | --- |
| 隔离单位 | 每台 VM 有自己的系统、持久磁盘、工作账号与后端。放在同一台 VM 的多个项目仍共享这个系统 | 同一配置的本机项目共享一个 Debian 环境。需要分开系统时使用独立配置和实例 |
| 宿主凭据 | 不导入宿主的 SSH 公钥列表、不转发 SSH agent，不自动复制模型授权和代理变量。App 使用私有管理连接 | 不自动导入宿主的 Claude 登录、浏览器资料或 SSH 密钥。明确授予的共享和插件权限另计 |
| 工作账号与系统配置 | 管理员负责装系统工具、应用网络策略。后端和日常命令使用普通账号 `faywork`，验收检查它不能免密 sudo。重命名工作台不会改变账号 | 创建时可设置主机名、账户名、主目录和显示选项。主机插件在宿主执行，有单独的授权流程 |
| 本机项目 | 默认挂载列表为空。可从 VM 内克隆仓库，在独立副本上工作。当前管理界面没有把本机目录绑定给 VM 的入口 | 一个项目可绑定多个本机目录，修改、删除和 Git 操作会影响原文件。解绑保留原文件 |
| 本机端口 | 禁用 Lima 自动端口映射。工作台通过所属 VM 的连接访问服务 | 开发服务默认在对应环境内访问，宿主访问可显式设置 SSH 转发 |
| 跨环境配置 | 允许用户选择配置并预览导入。目标 VM 需要另装技能，导入的新增或变更 MCP 默认停用 | 账号和代理等偏好保存在配置目录，工具及登录数据还依赖虚拟磁盘。更换存储位置要走迁移流程 |

## 读写项目时的边界

Cage 会检查[存储与已共享项目是否重叠](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/workbench/storage_paths.go)，共享前还会解析[实际路径和 Windows 目录联接](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/desktopclient/storage_paths.go#L13-L35)。检查范围包括正在使用的环境盘、未完成迁移的目标和保留的旧备份。两种操作顺序都要检查，才能避免先共享后迁盘时把环境盘放进可读写项目。

FayWork 目前还没有这个挂载入口。设计时需区分两个动作。直接在挂载目录中编辑会改动本机原件，删除也会同步生效。Antumi 的[独立任务工作树](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/core/src/workspace.ts#L212-L254)可能在另一个目录工作，主工作区要等到合并后才看到文件变化。使用子模块或已有工作树时，`.git` 文件还可能指向授权目录之外。缺少授权时应当说明哪些操作受限，不自动共享上层仓库。

### 挂载方式还需单独验证

Cage 对本地 VM [检查挂载方式](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/vm/lima.go#L164-L177)，要求 reverse-sshfs 使用它随附的内置 SFTP 服务。[服务端](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/third_party/sshocker/pkg/reversesshfs/rooted.go#L19-L36)把文件操作限制在授权根目录内。[读写共享默认关闭 SSHFS 缓存](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/mounts/build.go#L27-L59)，减少宿主和 VM 同时编辑时看到旧内容的机会。

FayWork 选用[上游 Lima 发行包](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-resources.ts#L13-L34)。[2.1.1 的挂载说明](https://github.com/lima-vm/lima/blob/v2.1.1/website/content/en/docs/config/mount.md#L8-L15)列出了 VZ 与非 Windows QEMU 的不同默认方式。[2.3.1 的说明](https://github.com/lima-vm/lima/blob/v2.3.1/website/content/en/docs/config/mount.md#L64-L76)还提示了反向 SSHFS 连接中断与目录访问范围的风险。启用相同的挂载选项不能证明拥有 Cage 的目录保护。验收要用 VM 内的普通工作账号，分别确认各平台上的读写权限、链接处理、文件变更可见性与撤销结果。

## 浏览器与数据去向

| 场景 | FayWork | Claude-Cage |
| --- | --- | --- |
| 浏览网页 | 宿主 Electron 持有页面。每个 VM 工作台有独立的持久会话分区，浏览器和插件登录页使用该环境的 SOCKS 通道 | Chromium 进程在 VM 内。独立 Claude 账号可分别保留浏览器的 Cookie 和网站存储 |
| 下载文件 | 原件保存在本机下载目录的 `FayWork` 子目录，另传一份给 VM。删除 VM 不删除本机原件。旧版的 `Antumi` 下载目录保留 | 环境内下载使用独立暂存目录。明确导出到主机的文件和共享项目需按主机数据管理 |
| 检查隔离 | 应分别验证页面状态、网络请求和文件副本的归属。会话分区不能证明浏览器进程也在 VM 内 | 浏览器在 VM 内仍可使用已授权的共享和工具。检查时要同时核对授权范围 |

Cage 的[浏览器说明](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/browser.md#L8-L23)区分关闭视图和停止环境。最后一个查看窗口离开后，Linux 环境内的浏览器可以最小化并降低刷新频率。FayWork 当前由宿主 [Electron 创建网页视图](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/browser/browser-host.ts#L103-L118)，并通过[对应 VM 的 SSH 通道](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/vm-backend.ts#L47-L52)连接网络。检查浏览器进程应核对实际运行的系统和资料目录。

**目标与差距**　FayWork 计划在 VM 内运行浏览器，宿主面板保留完整操作能力。本机原方案接入真实 Ego Lite，也在评估内置 Chromium。各台 VM 分别登录，同一环境可授权多个空间复用登录，但每个空间同时只允许人或一个 Agent 操作。详见[浏览器运行位置、交互目标与验证记录](07-browser-collaboration.md)。

**如何复核**　让 A、B 两台 VM 使用同名项目和相同端口，写入不同标记。切换工作台、重开应用、停止 A 后，分别检查 B 的文件、会话和进程。另用同名下载验证主机副本是否保留。宿主下载目录和显式共享目录不能计入 VM 独占磁盘。

## 核对依据

- FayWork 的[虚拟机模板与工作账号](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/lima-vm.ts#L36-L74)、[工作台会话分区](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/desktop-environments.ts)、[浏览器及登录页](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/browser/browser-host.ts)、[配置迁移](../../README.md#在主界面使用环境)和[升级验收](../../README.md#验收进度)。
- Cage 的[项目绑定](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/workbench.md#L8-L20)、[系统与共享边界](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/guest-systems.md)、[账号浏览器](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/accounts.md#L8-L18)和[主机插件授权](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/plugins.md#L65-L81)。

</details>
