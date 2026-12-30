# 虚拟机、资源与生命周期

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 怎样创建和切换

**在 A 发起操作后又看了 B。** 回到 A 时，先前尚未提交的关机、私网授权、清理归档或选盘确认已经过期。请在 A 重新核对目标。已经交给引擎的操作继续执行，可在该环境中查看结果。见[操作归属](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/environments/environment-owners.ts)与[停机回归](https://github.com/ceenfay/product-faywork-app/blob/9cb33eaff59bbee6c2273b1ca9ec30dcb2d1c9b0/packages/desktop/src/main/environments/stop-workbench.test.ts)。

首次打开 FayWork 即可使用本机工作台。再次打开时会尝试恢复上次的选择，已停机的 VM 不会自动启动。底栏可以选择本机、WSL 2、SSH 或多台 VM。切换工作台不会中断其他环境。若选择的是已停机的 VM，系统会记住目标，原工作台可以继续显示。桌面端会在创建后请求启动。`faywork avm create dev` 先登记一台已停止的虚拟机，工作命令再启动。首次查看才安装工作台后端。详见[环境操作](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-ENVIRONMENTS.md)和 [AVM 使用条件](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm.md)。

**先在命令行创建，后来才装桌面。** 同一系统用户安装 Desktop 后，首次打开就能看到 Code 先前选中的 VM。切回本机只改变 `faywork env current`。此时 `faywork avm current` 仍指向这台 VM，`faywork avm run` 仍在其中执行。退出桌面也不会关机。见 [Linux 安装实测](05-architecture.md#023210-安装和升级复验)。

**提交后在哪里看进度？** 点「创建环境」后表单收起，新环境行先显示「正在准备」。登记后，在[对应的环境行](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/EnvironmentControl.tsx)查看启动进度。需要中止时点「取消操作…」，核对环境名称和编号，[确认后](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/environments/confirm-environment.ts)只请求取消这次启动。关掉确认框会继续启动。取消不会删除环境或停止其他 VM。如果显示未确认关机，先刷新状态。仍在运行时，核对目标后可再次请求普通关机。确认已停机后，可从原行重新启动，继续使用原磁盘。

**关机前请保存工作。** 停止、重启或取消启动只会请求正常关机。若超时或运行身份无法确认，FayWork 会保留现场，不会强停进程或启动第二份实例。在「管理环境」刷新，或先运行 `faywork avm list`，将目标虚拟机的 ID 赋给变量 `id`，再运行 `faywork avm --vm "$id" status` 复查。确认停机后再迁盘。切换工作台、关闭窗口都不会发出强停请求。

**一次确认只对这次开机有效。** 例如你正准备停止 B，另一端已把 B 重启。即使名称、磁盘和环境都没变，旧对话框也不能停止这次新启动的 B。请刷新，先看 B 正在做什么，再决定是否重新确认。[桌面端](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/vm/avm-manager.ts)和[引擎](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/lifecycle.go)都检查启动身份。普通关机超时仍会保留现场。详见 [AVM #17](https://github.com/ceenfay/product-faywork-avm/issues/17)。

0.23.2.6 配套的 AVM 0.3.2.93 在 Linux 上有超时后自动退出 QEMU 的风险。[安全停机](https://github.com/ceenfay/product-faywork-avm/pull/18)和[启动取消后的状态提示](https://github.com/ceenfay/product-faywork-avm/pull/19)已修正这一流程。源码开发版指定未声明 `safeShutdown` 的旧引擎时，Desktop 在创建磁盘前提示升级，Code 拒绝可能启动或关闭 VM 的命令。查询和本机、SSH、WSL 工作仍可使用。详见 [AVM #17](https://github.com/ceenfay/product-faywork-avm/issues/17)。 Linux 曾出现[旧版强停及后续复验](05-architecture.md#取消启动与正常关机)。仅凭操作显示「已取消」或 VM 显示「已停机」，无法判断关机过程是否正常。

工作账号 `avm-tailnet` 留给私网服务。新建 VM 时，工作台和 AVM 都会拦截该名称。旧 VM 已用该账号的，可以继续工作，但不显示私网入口。

| 操作 | FayWork | Cage |
| --- | --- | --- |
| 选择存储 | 按 VM 选择现有父目录，以独立 ID 建子目录。可查看容量、可用空间、账号、主机名、语言和时区。盘失联时先核实身份。 | 以配置为单位维护环境存储位置，记录迁移状态并检查存储使用锁。见[维护说明](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/maintenance.md)。 |
| 迁盘 | 停机复制并校验。复制中断后先核对已有副本，再重新复制。[预检后若目标目录被替换](#存储故障复验)，须重新选盘。试用期间保留旧盘，确认后清理，或回退到旧副本。回退前先另存试用期间的新改动。 | 关闭环境后迁移，保留位置和故障恢复记录。[存储实现](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/storage.go)仍由主机管理。 |
| 克隆与恢复 | 克隆获得独立身份，快照提供回滚点，加密备份可离开原盘单独保存。恢复后复核账号、授权和自动任务。 | [停机备份整盘](#设备资料与整盘恢复)后，可恢复到架构与驱动匹配的新环境。设备资料也能单独迁移。 |
| 更新系统 | AVM 负责基础镜像和工具依赖，Desktop 提供受校验的离线 Node.js 归档。 | [APT 初始化](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/apt-bootstrap.sh)增强了下载中断后的续传和校验。[客体系统说明](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/docs/guide/guest-systems.md)列出平台和旧环境差异。 |

FayWork [创建 VM](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/docs/FAYWORK-ENVIRONMENTS.md)时可以指定处理器、内存和磁盘容量。Cage 的[自动分配](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/resource_limits.go)保留 8 GiB 内存上限，[手动分配](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/resources.go)在未指定宿主占比时可以提高到约四分之三。提高上限时为宿主预留 4 GiB 和两个逻辑核心，小主机的原有额度与平台限制仍生效。多台 VM 同时运行要按总占用检查。

Cage [更新环境组件](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/environment_versions.go)时先关闭业务外网，重启浏览器和编辑器，保留工作台终端。[同步主页](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/browser-agent.mjs)只保存地址，待网络复检通过再加载启动页。恢复[原代理](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/runtime.go)时仍尊重用户的暂停选择。安装或升级客体工具仍可能需要下载。

Cage 对 [Apple Silicon 上的 VZ](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/cage/resources.go)保留内存上限并观测压力，停止主动收缩。FayWork 按创建配置分配资源。比较双机场景时，应分别测量两台同时运行、只查看其中一台和明确停机后的占用。

Cage 主线把[来宾资源统计](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/cage/resources.go#L63-L78)合到一次 awk 调用，减少每轮采样启动的进程。仍按[每两秒一次](https://github.com/Lee-xeo/Claude-Cage/blob/51ff5816c729d7085dfd7864fa215efef6744616/internal/cage/resources.go#L348-L361)采集。这次改动没有调整内存上限。比较多台 VM 的占用时，要把监控开销与来宾任务自身的负载分开。

**突发负载时能否回补内存？** 在允许主动回收的平台上，Cage 给来宾预留至少 1 GiB。宿主持续缺内存、来宾已完成回收，又连续两次采样发现余量不足时，[内存策略](https://github.com/Lee-xeo/Claude-Cage/blob/57a06371030c5f44888fd1afe57af4ba20bf7a00/internal/cage/resources.go#L266-L342)允许一次回补，最多 256 MiB。成功后要等下一次回收才有新的机会。[Apple Silicon 的 VZ](https://github.com/Lee-xeo/Claude-Cage/blob/57a06371030c5f44888fd1afe57af4ba20bf7a00/internal/cage/resources.go#L266-L272)仍只观察压力。FayWork 创建时设置内存容量，尚未验证同样的运行中调节能力。

### 自动分配与图形能力

Cage 在计算宿主可分配资源后，将自动分配的 [vCPU 数量](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/cage/resources.go#L22-L55)向下调整到常用档位。显式设置宿主资源份额时保留原有上限逻辑。它还会[检查三种宿主的 QEMU 图形支持](https://github.com/Lee-xeo/Claude-Cage/blob/662e4bbcba150de19569c1fbe5405ee43d410adb/internal/vm/graphics.go#L25-L121)。探测通过只能说明有相应能力，实际加速还要看客体设备和会话。FayWork 的 Mac 虚拟机走 VZ，不能直接套用这份 QEMU 结论。

### 空闲时的音频输出

Cage 的[来宾音频服务](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/internal/cage/guest-audio.sh)在空闲两秒后让输出设备休眠。[监听器](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/internal/cage/guest-audio-monitor.py)保持连接，以便来宾重新发声时保留提示音的开头。支持静音压缩的播放器在持续静音时仍能收到[每秒一次的心跳](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/internal/workbench/audio_compact.py)。[旧版来宾组件](https://github.com/Lee-xeo/Claude-Cage/blob/9e6cb8c64b380ae10479b9f672264c1f0e11ca75/internal/workbench/audio.go)仍可沿用原有录音路径。

FayWork 的 VM 由 AVM 管理。本轮未在 AVM 管理入口或 Desktop 的 VM 模块中找到相同的音频传输实现。测试后台任务是否继续时，应直接核对任务输出和终端连接，单凭有无提示音无法判断。

## 旧版虚拟机接管

**旧盘能否实际启动？** [App #45](https://github.com/ceenfay/product-faywork-app/issues/45#issuecomment-8088908294) 的五项验收已完成。0.23.2.7 合入后的 [Linux 旧版 Lima 验证](https://github.com/ceenfay/product-faywork-app/actions/runs/51426921336/job/158909538620)共 7 项。A 运行时拒绝接管，停机后只有一个可写副本。Code 用新密钥离线启动副本，工作台找回原任务和对话。回退后，原 ID、SSH 密钥、网络规则和测试登录恢复，副本新增文件未写回原盘，B 始终停机。接管副本有新 ID，需重新授权项目和代理，不继承宿主浏览器登录。

**Apple Silicon 和 Windows 的停机盘交接。** App 候选 `f94896e0` 配合 AVM 0.3.2.111，在[Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/51408572818/job/158846744367)、[Windows x64](https://github.com/ceenfay/product-faywork-app/actions/runs/51408530159/job/158871137590)分别完成 21 项离线双机检查和 6 项旧盘交接检查。双机确实启动，重开工作台和迁移 A 时 B 的原终端与开机身份保持不变。旧盘在首次启动前中止，核实副本独立、只有一方可写，回退还原原盘和 ID。未在这 6 项里启动旧盘。客体缺少 Chromium，只验证未回退到宿主浏览器。

**Windows 二次执行。** [首轮检查](https://github.com/ceenfay/product-faywork-app/actions/runs/51408530159/job/158846233157)未找到 `avm.lock.json`，还未读取缓存，未启动 VM。第二轮检出源码后核对了版本锁、缓存中的发行引擎和 Linux 终端文件。

**历史行为。** [Linux 双版本启动](https://github.com/ceenfay/product-faywork-app/actions/runs/50754854827/job/156619935439)使用 0.23.2.3 和 0.23.2.6 的 DEB。先开旧版，再开新版，后者退出并沿用旧进程和原窗口，两条旧环境记录及受保护数据未变，界面没有提示版本不同。重复打开同一新版也复用原窗口。升级时请先完全退出旧版，再打开新版核对版本。这项检查没有执行 VM 接管。0.23.2.7 已增加[其他版本正在运行时的提示](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/main/index.ts)。

**0.23.2.7 实测。** [Linux x64 DEB](https://github.com/ceenfay/product-faywork-app/actions/runs/51920676481/job/160526924964)分别先打开 0.23.2.3 和 0.23.2.7，再打开另一版。两种顺序都提示 FayWork 已在运行，需完全退出再试。同版重复打开没有提示。首个进程、原窗口、命令行登记和两条合成停机记录均未改变。此项未启动 VM。

**历史记录，旧盘实际启动。** [Windows x64 WHPX](https://github.com/ceenfay/product-faywork-app/actions/runs/50455381207/job/155685980611) 使用 Lima 2.3.1，[Apple Silicon VZ](https://github.com/ceenfay/product-faywork-app/actions/runs/50456103204/job/155684903611) 使用 Lima 2.1.1。两边均采用 App `a3a126c3` 的接管代码和 AVM 0.3.2.55 的发布包。使用旧版 0.23.2.3 的创建模块和隔离的工作台记录，各完成四次独立启动。运行中拒绝接管，停机后用独立副本启动并更新连接密钥。回退后原盘摘要、工作台记录、离线策略和 VM B 的磁盘保持不变。所有临时环境已清理，未接触用户的磁盘。

此前的 [Windows](https://github.com/ceenfay/product-faywork-app/actions/runs/50337298016/job/155287597072) 和 [Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50352705338/job/155333888350) 记录对应 AVM 0.3.2.42。

用合入提交 `79092218` 的工作台管理器和 AVM 0.3.2.55 在隔离目录里复测。分别在准备记录写入、旧登记移除、提交记录写入、导入结果持久化、原登记恢复后中断。另一次在引擎导入成功后截留回执，重开并重放同一个请求，只有一个目标，文件身份、时间戳和摘要均未变化。回退后保留原有 A 和 B。该组测试使用模拟冷盘。

[首次导入启动中断](https://github.com/ceenfay/product-faywork-app/actions/runs/50474557116/job/155742938724)用 FayWork 0.23.2.4 的合入提交验证了 11 项操作。Lima 和 QEMU 已附盘、连续两次报告启动中后取消。重开工作台并重放请求没有自动开机，显式重试复用原盘，撤销导入可回到原有历史和登录。B 保持关机。

用 0.23.2.3 的任务库和会话库建立两套独立 SQLite 数据，再用 0.23.2.4 的合入代码读取。126 条有序数据库迁移一致。首次接管时中断事务，重试后保留项目、任务和聊天。只在副本上停用原日程与模拟授权，同一 VM 迁盘时保留新授权。旧版重新打开原件，两份摘要均未变。

## 存储故障复验

**先确认出问题的是哪块盘。** VM 磁盘保存客体系统与项目数据。宿主配置目录保存 VM 清单、网络节点、私网登录和操作回执。迁移虚拟磁盘不会移动宿主配置。Mac 上如果配置盘失去所有权保护，请保留原目录，先[确认 VM 身份并正常关机](02-isolation.md#mac-配置盘失去所有权保护)，再恢复原位置的权限。不要新建空配置替代原清单。

**旧磁盘放在不支持私有权限的卷上怎么办？** Intel Mac 用早期引擎准备了测试盘，共 4 次操作。再用合入源码构建的 FayWork Code 0.23.2.7 调用 AVM 0.3.2.111 共 21 次。启用「忽略此宗卷的所有权」的 APFS 卷不能用来新建 VM 或接收迁入的数据。把已有环境从这种卷迁到另一块支持权限的卷上，校验通过并进入试用，原盘与 B 保留。该轮使用停机样本，未开机或确认清理原盘。宿主配置的限制见[两款产品并存](02-isolation.md#两款产品并存)。

**选盘后更换目录会怎样？** 创建或迁盘时，FayWork 记录[所选目录的身份](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/storage_identity.go)。如果原目录被重建、移走，或者同名磁盘占用了相同路径，确认时会拒绝写入。请接回原盘并重新选择目录。迁盘要重新预检，核对源位置、目标位置与可用空间。旧环境和已有迁盘副本另有各自的身份检查。

**删除一台 VM 会动到什么？** Intel Mac 上用 AVM 0.3.2.111 删除刚创建的停机 A，另一台 VM 仍是当前选择。共享项目、已有文件、B 的三份文件、引擎和两份合成缓存共 8 个文件，摘要、修改时间和文件标识均未改变。测试使用临时目录，未启动虚拟机。样本放在 [Lima 缓存目录](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmlima/driver.go)和[按内容摘要命名的 Debian 缓存](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avmlima/resources.go)中，未使用真实下载的系统镜像。

**换盘后请重新选目录。** 两块磁盘可能有相同的名字、设备号和目录编号。新建和迁盘时，AVM 还会在已经打开的目录上读取[macOS 宗卷 UUID](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/storage_target_darwin.go)、[Linux 文件系统标识及可用的挂载信息](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/storage_target_linux.go)或[Windows 卷 GUID 和完整的文件编号](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/storage_target_windows.go)。预检后更换磁盘或目录，收到 `storage_changed` 时需重新预检。更新引擎或重新挂载原盘后也可能需要重选。

[恢复迁盘](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/migration.go)时，AVM 在核对复制状态前后检查目标父目录。若此时目录被替换，保留未完成的副本。先接回原盘，再决定继续或回退。

[无法确认磁盘身份](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/storage_identity.go)时，如果能确定连最低工作空间都不足，AVM 会先报告 `no_space`。空间足够或无法读出容量时，仍报告 `filesystem`。两种情况都拒绝写入，请换盘后重新选择。

[创建表单](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/EnvironmentControl.tsx)收到存储位置被拒绝的提示后，在失败项重新选择目录，点击「重试创建」。原来的名称和设置保留，其他新开的草稿不受影响。仅仅没收到创建结果时，重试仍使用原请求，以免重复创建。

[迁盘预检](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/VmSettings.tsx)收到同类拒绝时，重新选择目标并核对预览。迟到的失败不得清除你后来选择的新目录。若已经复制了一部分，请先接回迁移时的原盘和目标盘。想换用另一块目标盘，应先选「回到原磁盘」，确认回退完成再重新迁移。

**迁盘进度只显示在正在迁移的环境上。** Intel Mac 上用 App 候选 `f94896e0` 与 AVM 0.3.2.111 复验。不能保证私有权限和稀疏文件的目标被拒绝。换用独立 APFS 卷后，分别在复制前和复制中取消。A 已显示 17,825,792 / 201,330,688 字节时，B 未显示迁盘进度。取消后保留原件，重试进入试用，未核验开机前不能清理。回退后原盘、B 的选择及共享项目的读写授权保持不变。

本次使用 Chromium 工作台组件、停机测试盘和实际 AVM 进程，短暂停顿以观察进度。脚本代答选盘和确认框，模拟工作台消息来源。

**迁盘后先开机核对项目，再确认清理。** 原盘缺失或换上同名的其他卷时，VM 会拒绝启动。接回原盘后可以再试。迁盘和回退都要验证当前副本能启动，才能清理另一份。若目标是 exFAT，请换盘。

<details>
<summary>Intel Mac 上的选盘与迁盘复验 · AVM 0.3.2.111</summary>

**停机测试。** 两个临时 APFS 卷先后挂到同一路径，设备号和目录编号相同。换卷后，创建与迁盘的旧确认失效。复制中断后换卷也不能误用替换卷，接回原卷后可以继续或回退。 临时 exFAT 卷上的两次创建、一次预检和两次迁入均被拒绝。原文件及其 AppleDouble 元数据、两台 VM 的磁盘与当前选择都保留。

**双 VM 实测。** A 用自选 APFS 卷，B 用默认目录。A 缺盘或遇到同名替换卷时没有另建空盘，也未改动外来文件，见 [App #38](https://github.com/ceenfay/product-faywork-app/issues/38)。两次跨文件系统迁盘都拒绝在试启动前清理。第一次试用后回退，原盘启动通过再确认清理试用副本。第二次从新盘启动通过，再确认清理旧副本，见 [App #39](https://github.com/ceenfay/product-faywork-app/issues/39)。

A 在原盘、试用盘、回退后的原盘和最终新盘分别启动，测试账号、SQLite 任务标记与 SSH 授权保持一致，读写共享的项目保留四次写入。B 一直选中，同一终端进程、用户和启动身份累计回应 61 次。两台 Debian 13 VM 共完成五次正常关机，临时环境已清理。

使用 Intel VZ、临时磁盘镜像和合成账号。两台 VM 都未绑定代理。未拔插物理设备，也未测试桌面操作、浏览器登录或模型。

</details>

**旧版复现。** 在 Intel Mac 上用 AVM 0.3.2.93 预检迁盘后，把选中的空目录改名，再在同一卷的原路径新建空目录。按原预检结果确认，AVM 接受了替换目录，并将虚拟机 A 的磁盘文件复制进去。A 的源盘、原来选中的目录和另一台虚拟机 B 的文件都没变，当前虚拟机仍为 B。两台 VM 全程停机，未验证试启动。此次复现的是同卷换目录，物理换盘需另测。

Windows、macOS 和 Linux 都要能保存私有权限及稀疏磁盘。选到不支持的文件系统时请换盘。把普通文件复制到目录成功，不能证明稀疏文件和权限也会保留。参见 [Windows](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/files_windows.go)、[macOS](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/volume_darwin.go)、[Linux](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/volume_linux.go) 和[工作台目录选择](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/VmSettings.tsx)。

旧版 AVM 0.3.2.93 还允许在启用「忽略此宗卷的所有权」的 APFS 卷上创建测试环境。[AVM 0.3.2.100](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.100) 已拒绝该位置。用 Intel Mac 上两个不同的 APFS 宗卷复验，分别从 AVM 和[随桌面版分发的 Code 入口](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/cli/src/avm-binary.ts)检查创建、迁移预检和迁入。预检后把目录改名并在原路径重建，也会拒绝写入。已在旧卷上的测试环境仍可迁出，进入试用阶段。目标文件摘要与源文件一致，源副本和另一台 VM 的选择保留。使用独立目录和停机测试磁盘，未拔插物理设备。跟踪见 [App #38](https://github.com/ceenfay/product-faywork-app/issues/38) 和 [#39](https://github.com/ceenfay/product-faywork-app/issues/39)。

[Linux 磁盘热拔插](https://github.com/ceenfay/product-faywork-avm/actions/runs/50738804007/job/156569025443)使用 AVM 0.3.2.93，在无外网的 Debian 13 客体内反复接入和移除两块同名、UUID 不同的虚拟 SCSI 盘。移除 A 的盘后，AVM 提示重新连接。接入同路径的另一块盘时拒绝选择 A，接回原盘后 A 恢复可用。B 保持选中，默认目录没有生成替代盘。

另一次将 C 的 128 MiB 测试盘迁移到外接卷，在迁移进程仍运行且已复制 2 MiB 时直接移除设备。Linux 确认块设备消失，AVM 以 `identity_mismatch` 中止，没有切换到残缺副本。明确回退后，C 的源盘和 B 的磁盘摘要均未变化。本次验证了 Linux 内核对虚拟块设备热拔插的处理。用的是停机测试盘，未操作实体 USB 磁盘。

Intel Mac 使用 FayWork 0.23.2.4 的合入源码、独立安装的 Code 和 AVM 0.3.2.55，在 Apple 虚拟化框架内实际启动 Debian 13 x86_64。首次启动、重启、换盘试用、回退、撤销授权后重开共记录五次独立启动。未配置节点，客体回环可用，宿主访问和未授权更新被拒。工作台选本机时，AVM 的选择仍指向这台 VM。

两处存储位于不同的 macOS 文件系统。停机后预检并复制 1,058,799,616 字节，目标路径含中文和空格。试用盘上的新增文件没有写回旧盘，读写挂载的宿主项目改动仍在。未试启动和运行中均不能清理。回退后核对原盘身份，最终只删除这台测试 VM 和自建临时目录。没有拔插物理磁盘。

本次在 Intel Mac 上用 AVM 0.3.2.55 的发行程序验证了 14 项跨卷存储检查和 15 项同卷冷盘恢复检查。中断跨文件系统复制后，目标路径被换成同名目录时拒绝续写。原目标接回后核对摘要和权限，再试用或撤回。恢复加密备份时分别模拟用户中止和进程意外退出，检查占用记录、部分副本、同内容的替换文件与原快照。未启动客体。测试只用隔离目录，结束后已清理。

在 Intel Mac 上分别用 AVM 0.3.2.42、0.3.2.55 两个发行版完成同路径换卷测试，每轮新建两块同名 APFS 稀疏卷。将 48 MiB 的模拟冷盘复制到第 1 MiB 时中断迁移，再卸载目标卷。接入同路径的另一卷时，选择、继续和回退均拒绝，卷中已有文件未变。重接原卷后重新复制，摘要和权限一致，未验证启动时拒绝删除原件，允许回退。B 的选择和磁盘始终保留。临时卷与目录已清理。此次只测试文件系统卸载，不涉及物理拔盘或真实客体启动。

在 Intel Mac 上用合入提交 `79092218` 和 AVM 0.3.2.55 复测迁移回执丢失。在切到新盘和回退到原盘之后，分别截留成功回复。即使在工作台刷新前退出，新进程也能识别当前盘。两份文件仍各自保留，A 的身份和授权、B 的选择和磁盘不变。这里使用同卷模拟冷盘。

### 设备资料与整盘恢复

**开第二套工作台，还是带走已有环境？** Cage 的[应用分身](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/app_clones.go)会单独创建配置，复用 Debian 镜像，可选复制代理来源、线路和出口设置。新窗口首次应用时要重新验证线路，不继承项目路径和宿主授权。FayWork 在同一工作台切换 VM。要保留原机并复制磁盘，用克隆。只想换盘，用迁移。

**只向远程主机导入账号。** Cage 在[0.2.9 正式版](https://github.com/Lee-xeo/Claude-Cage/releases/tag/v0.2.9)中说明，「容器迁移」插件须更新到 0.9.2 才能通过 SSH 传递一个本机账号。[接收端](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/ssh_migration.go)会先确认远端工作台和网络可用。原账号、远端已有账号、远端设备和网络设置保留。代理、项目和磁盘不随账号传入。FayWork 的磁盘迁移不提供这种账号转移。

**设备资料和整盘备份。** [设备资料](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/migration.go)包括硬件身份、系统标识和显示设置。导入现有环境时，[工作台](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/internal/workbench/device_migration.go)会拒绝覆盖已有账号或待确认的登录。中断后要用同一份资料重试，重启后再核对设备。

[整盘备份](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/disk_backup.go)要求先停机。[恢复到新容器](https://github.com/Lee-xeo/Claude-Cage/blob/e39f2266d0bea55ace3db52ce59c878055c561f2/cmd/cage/disk_restore.go)时核对处理器架构、虚拟化驱动和磁盘依赖，保留硬件身份与[账号目录映射](07-browser-collaboration.md#第一个账号如何使用原来的浏览器)。这是对 Cage 源码的核对。

**FayWork 怎么选。** 要保留当前 VM 和工作进度，选迁盘。需要从加密备份另建环境时，AVM [恢复为新 VM](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/encrypted.go)，重新核对[项目授权](02-isolation.md#未完成的归档与目录授权)和[私网登录](03-network.md#私网授权)。客体磁盘中的账号资料可能随备份保留。

### 原盘不可用时从备份恢复

**原卷已卸载时如何恢复。** Intel Mac 用 AVM 0.3.2.111 把测试 VM 的加密备份写到另一文件系统，共 1,119,112,731 字节。卸载原 APFS 卷后，在空用户目录和全新配置中恢复到第二个卷。口令错误时没有登记 VM，目标目录保持为空。

用正确口令恢复后，Debian 13 正常启动，保留客体项目、工具、私有测试文件和合成的 SQLite 任务记录。新 VM 的管理标识和 SSH 授权密钥都已更换，宿主项目未挂载，网络没有绑定节点。原 VM 也未绑定节点。接回原卷后核对原 VM 的三项挂载授权，随后清理了测试环境和备份。此项未拔插物理设备，未使用用户项目、真实账号或模型。

Intel Mac 使用 [AVM 0.3.2.74](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.74) 启动 Debian 13，在另一个文件系统写入 1,114,917,371 字节的加密备份。卸载原 APFS 稀疏卷后，使用空的用户目录和全新的 AVM 配置，将备份恢复到另一卷。错误口令被拒绝。恢复后的 VM 实际启动，保留客体项目、工具和模拟的任务记录，换发管理身份和 SSH 密钥，没有继承宿主项目授权或网络绑定。接回原卷后核对原盘和备份，清理了两台测试 VM 和临时卷。没有拔出物理磁盘。

[Linux KVM 跨卷恢复](https://github.com/ceenfay/product-faywork-app/actions/runs/50619383818/job/156193337272)通过 20 项检查。确认备份和原盘的文件系统不同，再把原 VM 目录移开并收回测试用户的权限，实测读盘被拒绝。B 在这段时间内恢复并启动两次。重新接入 A、克隆和试用快照再撤销后，原加密备份的文件身份、大小和 SHA-256 均未变。

### 恢复时怎样识别换盘

[AVM #15](https://github.com/ceenfay/product-faywork-avm/pull/15) 修复了恢复时误登记替换盘的问题。0.3.2.91 在读回校验与写入清单之间遇到盘文件替换，仍会报告成功。现在登记前要再次核对目标父目录、VM 目录和磁盘文件的身份。发现替换盘会返回 `restore_pending`，不登记新 VM，同时保留文件和恢复记录。

在 Intel Mac 上用同一份加密备份对照两版发行程序，另执行 20 次调用。0.3.2.91 误报成功，0.3.2.93 拒绝登记，备份、替换文件和清单均未改变。放回原盘后，旧请求仍返回原来的拒绝结果。用新的请求编号重试可以恢复，重复提交只得到同一台 VM。此次没有启动客体。

如果出现此提示，先核实存储位置和原备份。用 `faywork avm list` 确认新 VM 是否已登记，避免在结果不明时重复创建。保留无法确认来源的文件，重新接好原盘后按原名称、备份和存储位置重试。

### 克隆中断时如何处理

如果桌面端未收到克隆结果，重新打开后先查 `faywork avm list` 和 `faywork avm clone --pending`。已登记的副本不用重建。确认复制已停止后再决定重试或放弃。重试会核对原盘，并从它的当前内容重新复制。放弃前核对副本和路径，将未完成列表中的 `id` 赋给变量 `copyId`，勿使用源机的 `sourceId`。确认后用 `faywork avm clone --discard --confirm "$copyId"` 放弃副本。遇到身份不符或未登记的旧盘，保留原件核实来源。见[恢复步骤](https://github.com/ceenfay/product-faywork-avm/pull/14)。

在 Intel Mac 上用 AVM 0.3.2.93、FayWork Code 0.23.2.6 和两个旧版引擎复验。351 次调用中，268 次成功，83 次按预期拒绝。另中断 3 次克隆、1 次迁盘、1 次快照回滚和 1 次加密恢复，均能恢复。多份克隆同时中断时，重试和放弃只影响指定副本。使用真实命令行进程、合成磁盘和登录，开停机由测试程序模拟。

### 已确认清理后中断

迁盘或试用快照时，先启动并检查保留的那一份，停机后才能清理另一份。复制中断可以撤销。确认清理并写入记录后，部分文件可能已移除，此时只能继续清理。

接回原盘和目标盘，恢复写权限，再到「迁移磁盘」核对未使用的副本，选择「重试清理」。若出现不认识的文件、磁盘身份不符，或旧版已缺盘却没有清理记录，请保留现有数据和清单。不要按路径猜测所有权，也不要补建空目录。

[清理恢复](https://github.com/ceenfay/product-faywork-avm/pull/8)覆盖迁盘、快照试用和撤销试用。在临时目录中让 CLI 进程在删除期间和登记前后退出，共 7 次。额外检查目录拒写、文件替换、重试和另一台 VM 的数据。使用模拟客体驱动。实际开机结果另列。

### 删除虚拟机时哪些内容会保留

[删除与复制保护](https://github.com/ceenfay/product-faywork-avm/pull/9)在首次确认前检查文件归属和目录写权限。换盘、试用快照和回退时都核对停用副本的文件身份。发现新文件、链接或同名替换盘时先保留现场。确认删除虚拟机后若中断，条目仍在，不能启动。接回原盘，在「管理环境」核对路径并选择「继续删除」，再次确认。宿主项目和其他 VM 保留。

在 Intel Mac 的模拟冷盘上，独立复验覆盖 60 个移除、复制或旧版导入场景、4 个目录权限场景，以及 16 次受控进程中断。另在迁盘和快照切换环节复验 7 次中断。对比旧版 AVM 0.3.2.55，连首次清理前放入的无关文件也能阻止删除。

Intel Mac 用 0.3.2.55 创建并启动 Debian 13，停机跨文件系统迁盘，再由 [AVM 0.3.2.70](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.70) 接手。第一次确认前和清理中断后都能拒绝无关文件。中断期间旧版拒写，Desktop 管理器重试后，旧版可以再次读取。三次启动的标识各不相同，客体原数据、试用时的新文件与读写及只读授权均保留。移除测试机后，五份宿主文件都在，测试目录已清理。

Intel Mac 上用含测试中断点的引擎执行已确认删除。重开 Desktop 管理器后，发现无关文件时拒绝继续，移走该测试文件后再次确认并清理。B 始终保持选中。另有 85 项界面与磁盘操作相关测试通过。

## 旧版升级与恢复边界

升级先只读检查旧版 FayWork 清单、所有权和原盘。接管使用独立副本。旧公网配置不能直接恢复联网，默认保留原盘以便回退。个人 Lima、Antumi 和其他配置须保持原状。克隆和快照副本未单独加密，可能带有客体内自己的账号和服务。请把加密备份与口令分开保管，宿主共享项目另行备份。

迁盘中断后，先接回原来两块盘。即使另一个卷占用同一路径，也不能直接拿它继续写入。若尚未确认清理，可用「回到原磁盘」撤销本次迁移。离线盘上的残留文件仍在。详见[迁移检查](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/migration.go)。

恢复备份中断后，先在 Desktop 刷新，或运行 `faywork avm list`。如果已经出现新环境，核对 ID 和目录。若没有，使用原备份、相同名称和存储位置重试。引擎在核实目录和文件身份后重新复制。证据不足的旧版残留与意外文件保留。详见[恢复检查](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/restore.go)。

Linux 需可用 KVM、QEMU 与 UEFI，Windows 需 Windows 虚拟机监控程序平台，macOS 使用系统虚拟化框架。macOS 临时签名仍会遇到系统信任提示。真实启动、两个文件系统之间的迁移演练和物理外接盘断开分别记录，见[验收进度](06-priorities.md)。

### macOS 的签名与首次打开

Intel Mac 上用 macOS 26.7.3 检查了 0.23.2.6 和 0.23.2.7 的 Intel、Apple Silicon 两种 DMG。下载摘要和临时签名完整性均通过。系统报告缺少公证票据，Gatekeeper 拒绝放行。这里只读挂载镜像核对应用，未启动图形桌面、未更改系统信任设置。Apple Silicon 的检查也在这台 Intel Mac 上完成。详见[安装包实测](05-architecture.md#02327-安装包实测)。

从 0.23.2.8 起，各版[打包与签名复验](05-architecture.md#当前系列的安装包复验)继续用只读挂载的 DMG 副本。Intel Mac 上两种架构的应用均被 Gatekeeper 拒绝。未关闭系统保护或尝试运行未通过检查的应用。

### 快照和备份创建中断

[AVM #16](https://github.com/ceenfay/product-faywork-avm/issues/16) 记录了旧版创建中断后的残留。Intel Mac 用 AVM 0.3.2.93 和两组测试磁盘复现。未完成的快照未列入正式列表，仍占用空间。未完成备份的路径预留可导致另一台 VM 无法共享已清空的父目录。两轮中原盘、其他 VM 和先前的完整备份均未受损，已有备份都能恢复。不要按临时文件名前缀自行批量删除。

在「管理环境」展开[未完成的快照和备份](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/packages/desktop/src/renderer/src/faywork/PendingArchives.tsx)，核对 VM、路径和空间占用。Code 通过 `faywork avm snapshot --pending` 和 `faywork avm backup --pending` 查询当前配置下所有 VM，不必先切换 VM。两条查询都会保留文件。

| 显示结果 | 如何处理 |
| --- | --- |
| 正在使用 | 等待写入结束，然后刷新 |
| 未完成 | 只在确认放弃该副本时选「清理临时文件…」，每项都要单独确认 |
| 已写入正式文件 | 保留文件，核实内容后按面板中的 `--acknowledge` 命令确认结果 |
| 无法核实归属 | 保留文件，接回原磁盘后刷新。不要按名称或路径前缀手动删除 |

[AVM](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/internal/avm/partial_archive.go) 在执行前再次核对操作、目录和文件归属。出现陌生文件、路径变化或缺少可验证的旧记录时，不能按未完成副本删除。清理中断后重新查询和确认。已有正式备份继续占用自己的路径，防止被共享为项目。另见[命令说明](https://github.com/ceenfay/product-faywork-avm/blob/da5d1e369a4868bd175513d9507506b7446d62da/docs/avm.md#interrupted-snapshot-and-backup-creation)。

### 迁盘、复制与私网登录

**迁盘试用和确认迁盘。** Intel Mac 实测中，A 在试用期间保持原来的手动断开状态。另一次确认迁盘后，A 保留了重新授予的私网身份。迁盘回退则要重新登录。B 的原终端持续应答 66 次。这里使用合成身份，详见[私网授权](03-network.md#私网授权)。

**切回原盘后要重新挂载项目吗？** 普通迁盘和迁盘回退保留已授权的宿主项目。快照回滚会清空项目挂载，撤销快照回滚也要重新授权。迁盘回退时私网身份会清除，不能从项目仍可用推断私网仍在线。

[App #37](https://github.com/ceenfay/product-faywork-app/issues/37) 将网络身份与磁盘内容分开。原 VM 重启、迁盘成功或在复制阶段取消，保留有效的私网登录和此前的连接选择。新克隆和从备份恢复的 VM 要单独登录，原 VM 不受影响。切回旧盘、快照回滚和撤销回滚都必须清掉当前登录及端口授权。即使再次出现原 VM 编号，也不能找回之前的授权。专用管理服务的范围和发布状态见[私网授权](03-network.md#私网授权)。用户自行安装在客体里的软件仍可能把其他账号资料留在磁盘上。

<details>
<summary>0.23.2.3 历史对比和早期方案</summary>

[对比目录与版本](README.md) · [环境隔离](02-isolation.md) · [架构](05-architecture.md)

**两边都能同时运行多台本地 VM。** FayWork 在一个窗口管理多台 VM。Cage 完整版每份配置对应一个本地环境，使用不同的 `CLAUDE_CAGE_CONFIG` 路径可以同时打开多个工作台。比较时要区分“换项目”和“换虚拟机”。

## 从第一次打开到再次使用

| 操作 | FayWork | Claude-Cage |
| --- | --- | --- |
| 第一次打开 | 直接进入默认工作台，本机可用。用户创建 VM 时才准备引擎和镜像 | 本地模式先完成账户、代理和环境安装引导。云端模式可单独使用服务器容器 |
| 创建与下载 | 校验引擎及 Debian 13 镜像，下载中断后可重试，下载源支持时可续传。创建期间可回到原工作台 | 校验 Debian 13 镜像，安装开发工具和浏览器。安装中断可在原记录上继续。首次升级 APT 自身时，超时或提前断流等符合条件的下载失败最多尝试三次 |
| 调整资源 | 新建时设 CPU、内存、磁盘容量。现有管理界面未提供创建后扩容入口 | 支持自动或手动配置 CPU、内存上限，保存后下次启动生效。可选择环境存储盘 |
| 同时处理两个项目 | 可在同一 VM 内开多个项目，也可分别放入两台 VM | 同一配置里的项目共用系统、工具和文件。需要独立系统时使用另一份配置 |
| 切换或隐藏 | 底栏切换当前查看环境，后台 VM、任务和工作台保持连接。停止某台 VM 需单独操作 | 隐藏窗口或锁定后后台任务可继续，退出时可选择保留环境。不同本机配置各有工作台 |
| 中断与重试 | 创建或启动可取消，已生成的磁盘可保留。重开时检查实际状态，未完成的操作可按原环境 ID 重试 | 可继续安装、重启或恢复存储。盘未接回或迁移未完成时提供恢复入口 |
| 停止、删除与升级 | 停止保留磁盘，删除会清理所属磁盘、配置和浏览器数据。重开 App 回到默认工作台 | 停止结束运行中的终端，持久文件保留。重置并重建 VM 会清除盘内文件和登录。应用更新和卸载保留个人数据，另有迁盘和备份说明 |

**停止后仍有文件，不代表进程还在运行。** 两端都应分别检查任务是否存活、文件是否仍在、工作台能否重连。FayWork 的本机、WSL、普通 SSH 设置仍沿用 Antumi 的重启流程，和底栏切换 VM 是两项操作。

## 选盘与迁移

| 用户操作 | FayWork | Claude-Cage 完整版 |
| --- | --- | --- |
| 创建时选择位置 | 可以设置虚拟磁盘容量。安装版按应用配置确定运行目录，没有逐台选盘的入口 | 初始化时可指定本地数据盘上的环境存储目录 |
| 将已有环境迁至另一块盘 | 管理窗口没有迁移命令。开发用的目录覆盖项无法迁移已有数据 | 停止环境，复制并校验，成功后切换位置。使用者重新启动核对，再决定是否清理保留的旧副本 |
| 外接盘未连接 | 已创建的 VM 缺失时不会按同名自动重建，尚无换盘恢复流程 | 提示连接原盘并重试恢复。外部共享项目保持原位置 |

FayWork 的[运行目录和清单](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-control.ts#L31-L56)与[浏览器分区](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/desktop-environments.ts#L51-L55)有关联。分区名取决于运行目录及环境 ID。若改变运行目录，单独保留 ID 仍可能找不到旧会话。迁移需要验证会话与[工作台连接目录](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/index.ts#L1516-L1537)的归属，不能仅检查磁盘复制成功。

Cage 的[迁移步骤](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/maintenance.md#L36-L45)要求目标盘支持权限与稀疏文件。[复制逻辑](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/storage_copy.go)会校验写入的副本。[存储记录](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/storagepath/storage.go)同时供项目共享检查使用，见[隔离与共享](02-isolation.md)。

## 宿主与虚拟化

| 宿主 | FayWork | Claude-Cage |
| --- | --- | --- |
| Apple Silicon Mac | Lima 调用 Apple Virtualization.framework（VZ），Debian ARM64 | 使用系统虚拟化能力，Debian ARM64 |
| Intel Mac | 同样使用 VZ，Debian x86_64 | 随附 QEMU，使用 Hypervisor.framework 加速 |
| Windows x64 | 需要 Windows 虚拟机监控程序平台（WHP）、OpenSSH 和 tar，首次使用下载并校验私有 QEMU | 需要 WHP，使用 QEMU。两个产品当前均未支持 Windows ARM64 |
| Linux | x64 和 ARM64 有运行时适配，需对应的 QEMU。当前桌面发布及双 VM 实测覆盖 x64 | x86_64 要求 KVM 与设备访问权限，指南另列 ARM64 源码构建条件 |

## Mac 首次打开与签名

FayWork 的[预发布流程](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/FAYWORK.md#L68-L77)给两个架构的 App 使用临时签名，未经 Apple 公证。v0.23.2.3 在 Intel Mac 上出现过浏览器下载后首次打开被 Gatekeeper 拦截的情况，安装包摘要和应用文件均与发布版一致。测试环境能启动 App，仍需单独验证用户下载后的首次打开。

Cage 的 [Apple Silicon](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/.github/workflows/macos-build.yml#L124-L163) 和 [Intel](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/.github/workflows/macos-intel-build.yml#L184-L226) 工作流允许手动选择签名、公证和验证。[旧 SDK 兼容修复](https://github.com/Lee-xeo/Claude-Cage/pull/1807)补齐 macOS 构建声明。签名和公证结果仍需按发布文件验证。

## 已验证到哪一步

FayWork 此前在 Intel Mac、Apple Silicon、Linux x64 和 Windows x64 上做过双 VM 验收。Windows 在非交互式的 Session 0 中运行。本次预发布版还在 Intel Mac 上验证了旧 VM 升级后保留 ID、自定义名称和工作台数据。该升级结果不能代替其他平台的同版本升级测试。

- FayWork 的[环境操作](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/docs/FAYWORK-ENVIRONMENTS.md)、[平台与驱动选择](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/main/faywork/environment-resources.ts)、[管理命令](https://github.com/ceenfay/product-faywork-app/blob/cd1845665ef6f02138afb13f640808ebaca60243/packages/desktop/src/shared/faywork-environments.ts)和[跨平台验收](../../README.md#验收进度)。
- Cage 的[系统要求](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/guest-systems.md)、[多配置并行](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/workbench.md#L95-L120)、[关闭与停止](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/workbench.md#L312-L323)、[停止与重建](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/cmd/cage/main.go#L50-L95)、[首次安装下载重试](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/internal/cage/apt-bootstrap.sh#L74-L125)和[资源与维护](https://github.com/Lee-xeo/Claude-Cage/blob/4dcedab296423102b83c7cd9737497b8739bf45d/docs/guide/maintenance.md)。

</details>
