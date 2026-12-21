# 虚拟机、资源与生命周期

[对比目录与版本](README.md) · [验收进度](06-priorities.md)

## 怎样创建和切换

打开 FayWork 默认进入本机工作台。底栏可以选择本机、WSL 2、SSH 或多台 VM。切换工作台不会中断其他环境。若选择的是已停机的 VM，系统会记住目标，原工作台可以继续显示。桌面端创建后请求启动，`faywork avm create dev` 先登记一台已停止的虚拟机，工作命令再启动。首次查看才安装工作台后端。详见[环境操作](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-ENVIRONMENTS.md)和 [AVM 使用条件](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/docs/avm.md)。

[AVM #17](https://github.com/ceenfay/product-faywork-avm/issues/17) 的处理要求是只允许正常停机。关机超时应保留运行状态并提示重试，不得自动强停，也不提供强停入口。**已发布的 AVM 0.3.2.93 仍有风险**，Linux 上底层 QEMU 在正常关机失败或超时后可能强制退出。请先保存工作，再停止 VM。

工作账号 `avm-tailnet` 留给私网服务。新建 VM 时，工作台和 AVM 都会拦截该名称。旧 VM 已用该账号的，可以继续工作，但不显示私网入口。

| 操作 | FayWork | Cage |
| --- | --- | --- |
| 选择存储 | 按 VM 选择现有父目录，以独立 ID 建子目录。可查看容量、可用空间、账号、主机名、语言和时区。盘失联时先核实身份。 | 以配置为单位维护环境存储位置，记录迁移状态并检查存储使用锁。见[维护说明](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/maintenance.md)。 |
| 迁盘 | 停机复制并校验。复制中断后先核对已有副本，再重新复制。[首次确认前替换目录](#存储故障复验)仍有风险。试用期间保留旧盘，确认后清理，或回退到旧副本。回退前先另存试用期间的新改动。 | 关闭环境后迁移，保留位置和故障恢复记录。[存储实现](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/storage.go)仍由主机管理。 |
| 克隆与恢复 | 克隆获得独立身份，快照提供回滚点，加密备份可离开原盘单独保存。恢复后复核账号、授权和自动任务。 | [环境维护](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/maintenance.md)按备份、重装、卸载分别说明保留范围。比较恢复时要核对磁盘和账号，而不能只看导入配置。 |
| 更新系统 | AVM 负责基础镜像和工具依赖，Desktop 提供受校验的离线 Node.js 归档。 | [APT 初始化](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/apt-bootstrap.sh)增强了下载中断后的续传和校验。[客体系统说明](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/docs/guide/guest-systems.md)列出平台和旧环境差异。 |

FayWork [创建 VM](https://github.com/ceenfay/product-faywork-app/blob/f3a34847bc2dddc91992b479d07cbdecb6b19623/docs/FAYWORK-ENVIRONMENTS.md)时可以指定处理器、内存和磁盘容量。Cage 的[自动分配](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/resource_limits.go)保留 8 GiB 内存上限，[手动分配](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/resources.go)在未指定宿主占比时可以提高到约四分之三。提高上限时为宿主预留 4 GiB 和两个逻辑核心，小主机的原有额度与平台限制仍生效。多台 VM 同时运行要按总占用检查。

Cage [更新环境组件](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/environment_versions.go)时先关闭业务外网，重启浏览器和编辑器，保留工作台终端。[同步主页](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/browser-agent.mjs)只保存地址，待网络复检通过再加载启动页。恢复[原代理](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/workbench/runtime.go)时仍尊重用户的暂停选择。安装或升级客体工具仍可能需要下载。

Cage 对 [Apple Silicon 上的 VZ](https://github.com/Lee-xeo/Claude-Cage/blob/9d3c52fd95e89740824fb30435f11e6b209f8859/internal/cage/resources.go)保留内存上限并观测压力，停止主动收缩。FayWork 按创建配置分配资源。比较双机场景时，应分别测量两台同时运行、只查看其中一台和明确停机后的占用。

## 旧版虚拟机接管

[Linux 双版本启动](https://github.com/ceenfay/product-faywork-app/actions/runs/50754854827/job/156619935439)使用 0.23.2.3 和 0.23.2.6 的 DEB。先开旧版，再开新版，后者退出并沿用旧进程和原窗口，两条旧环境记录及受保护数据未变，界面没有提示版本不同。重复打开同一新版也复用原窗口。升级时请先完全退出旧版，再打开新版核对版本。这项检查没有执行 VM 接管。

[Windows x64 WHPX](https://github.com/ceenfay/product-faywork-app/actions/runs/50455381207/job/155685980611) 使用 Lima 2.3.1，[Apple Silicon VZ](https://github.com/ceenfay/product-faywork-app/actions/runs/50456103204/job/155684903611) 使用 Lima 2.1.1。两边均采用 App `a3a126c3` 的接管代码和 AVM 0.3.2.55 的发布包。使用旧版 0.23.2.3 的创建模块和隔离的工作台记录，各完成四次独立启动。运行中拒绝接管，停机后用独立副本启动并更新连接密钥。回退后原盘摘要、工作台记录、离线策略和 VM B 的磁盘保持不变。所有临时环境已清理，未接触用户的磁盘。

此前的 [Windows](https://github.com/ceenfay/product-faywork-app/actions/runs/50337298016/job/155287597072) 和 [Apple Silicon](https://github.com/ceenfay/product-faywork-app/actions/runs/50352705338/job/155333888350) 记录对应 AVM 0.3.2.42。

用合入提交 `79092218` 的工作台管理器和 AVM 0.3.2.55 在隔离目录里复测。分别在准备记录写入、旧登记移除、提交记录写入、导入结果持久化、原登记恢复后中断。另一次在引擎导入成功后截留回执，重开并重放同一个请求，只有一个目标，文件身份、时间戳和摘要均未变化。回退后保留原有 A 和 B。该组测试使用模拟冷盘。

[首次导入启动中断](https://github.com/ceenfay/product-faywork-app/actions/runs/50474557116/job/155742938724)用 FayWork 0.23.2.4 的合入提交验证了 11 项操作。Lima 和 QEMU 已附盘、连续两次报告启动中后取消。重开工作台并重放请求没有自动开机，显式重试复用原盘，撤销导入可回到原有历史和登录。B 保持关机。

用 0.23.2.3 的任务库和会话库建立两套独立 SQLite 数据，再用 0.23.2.4 的合入代码读取。126 条有序数据库迁移一致。首次接管时中断事务，重试后保留项目、任务和聊天。只在副本上停用原日程与模拟授权，同一 VM 迁盘时保留新授权。旧版重新打开原件，两份摘要均未变。

## 存储故障复验

**选盘到确认之间请保持原目录和磁盘不变。** 若目录被重建或换了同名磁盘，请放弃这次确认并重新选盘。[迁盘预检](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/migration.go#L40-L67)未把目标父目录的身份带到后续确认。已登记磁盘和已有迁盘副本的身份检查不能保护这段时间。

在 Intel Mac 上用 AVM 0.3.2.93 预检迁盘后，把选中的空目录改名，再在同一卷的原路径新建空目录。按原预检结果确认，AVM 接受了替换目录，并将虚拟机 A 的磁盘文件复制进去。A 的源盘、原来选中的目录和另一台虚拟机 B 的文件都没变，当前虚拟机仍为 B。两台 VM 全程停机，未验证试启动。此次复现的是同卷换目录，物理换盘需另测。

[Windows 选盘](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/files_windows.go#L189-L203)会检查持久权限与稀疏文件支持。[macOS 和 Linux](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/files_unix.go#L19-L24)在此处只检查目录可写和可进入。创建请求提交后，表单的「取消」会收起表单。要中断实际启动，请在相应虚拟机行点「取消操作…」。跟踪见 [App #38](https://github.com/ceenfay/product-faywork-app/issues/38) 和 [#39](https://github.com/ceenfay/product-faywork-app/issues/39)。

AVM 0.3.2.93 还允许在启用「忽略此宗卷的所有权」的 APFS 卷上创建测试环境。请使用能保留私有权限的目录。创建和迁移时复核目录身份、私有权限与稀疏文件的改动仍在本地开发，未进入 0.23.2.6 的版本锁。

[Linux 磁盘热拔插](https://github.com/ceenfay/product-faywork-avm/actions/runs/50738804007/job/156569025443)使用 AVM 0.3.2.93，在无外网的 Debian 13 客体内反复接入和移除两块同名、UUID 不同的虚拟 SCSI 盘。移除 A 的盘后，AVM 提示重新连接。接入同路径的另一块盘时拒绝选择 A，接回原盘后 A 恢复可用。B 保持选中，默认目录没有生成替代盘。

另一次将 C 的 128 MiB 测试盘迁移到外接卷，在迁移进程仍运行且已复制 2 MiB 时直接移除设备。Linux 确认块设备消失，AVM 以 `identity_mismatch` 中止，没有切换到残缺副本。明确回退后，C 的源盘和 B 的磁盘摘要均未变化。本次验证了 Linux 内核对虚拟块设备热拔插的处理。用的是停机测试盘，未操作实体 USB 磁盘。

Intel Mac 使用 FayWork 0.23.2.4 的合入源码、独立安装的 Code 和 AVM 0.3.2.55，在 Apple 虚拟化框架内实际启动 Debian 13 x86_64。首次启动、重启、换盘试用、回退、撤销授权后重开共记录五次独立启动。未配置节点，客体回环可用，宿主访问和未授权更新被拒。工作台选本机时，AVM 的选择仍指向这台 VM。

两处存储位于不同的 macOS 文件系统。停机后预检并复制 1,058,799,616 字节，目标路径含中文和空格。试用盘上的新增文件没有写回旧盘，读写挂载的宿主项目改动仍在。未试启动和运行中均不能清理。回退后核对原盘身份，最终只删除这台测试 VM 和自建临时目录。没有拔插物理磁盘。

本次在 Intel Mac 上用 AVM 0.3.2.55 的发行程序验证了 14 项跨卷存储检查和 15 项同卷冷盘恢复检查。中断跨文件系统复制后，目标路径被换成同名目录时拒绝续写。原目标接回后核对摘要和权限，再试用或撤回。恢复加密备份时分别模拟用户中止和进程意外退出，检查占用记录、部分副本、同内容的替换文件与原快照。未启动客体。测试只用隔离目录，结束后已清理。

在 Intel Mac 上分别用 AVM 0.3.2.42、0.3.2.55 两个发行版完成同路径换卷测试，每轮新建两块同名 APFS 稀疏卷。将 48 MiB 的模拟冷盘复制到第 1 MiB 时中断迁移，再卸载目标卷。接入同路径的另一卷时，选择、继续和回退均拒绝，卷中已有文件未变。重接原卷后重新复制，摘要和权限一致，未验证启动时拒绝删除原件，允许回退。B 的选择和磁盘始终保留。临时卷与目录已清理。此次只测试文件系统卸载，不涉及物理拔盘或真实客体启动。

在 Intel Mac 上用合入提交 `79092218` 和 AVM 0.3.2.55 复测迁移回执丢失。在切到新盘和回退到原盘之后，分别截留成功回复。即使在工作台刷新前退出，新进程也能识别当前盘。两份文件仍各自保留，A 的身份和授权、B 的选择和磁盘不变。这里使用同卷模拟冷盘。

### 原盘不可用时从备份恢复

Intel Mac 使用 [AVM 0.3.2.74](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.74) 启动 Debian 13，在另一个文件系统写入 1,114,917,371 字节的加密备份。卸载原 APFS 稀疏卷后，使用空的用户目录和全新的 AVM 配置，将备份恢复到另一卷。错误口令被拒绝。恢复后的 VM 实际启动，保留客体项目、工具和模拟的任务记录，换发管理身份和 SSH 密钥，没有继承宿主项目授权或网络绑定。接回原卷后核对原盘和备份，清理了两台测试 VM 和临时卷。没有拔出物理磁盘。

[Linux KVM 跨卷恢复](https://github.com/ceenfay/product-faywork-app/actions/runs/50619383818/job/156193337272)通过 20 项检查。确认备份和原盘的文件系统不同，再把原 VM 目录移开并收回测试用户的权限，实测读盘被拒绝。B 在这段时间内恢复并启动两次。重新接入 A、克隆和试用快照再撤销后，原加密备份的文件身份、大小和 SHA-256 均未变。

### 恢复时怎样识别换盘

[AVM #15](https://github.com/ceenfay/product-faywork-avm/pull/15) 修复了恢复时误登记替换盘的问题。0.3.2.91 在读回校验与写入清单之间遇到盘文件替换，仍会报告成功。现在登记前要再次核对目标父目录、VM 目录和磁盘文件的身份。发现替换盘会返回 `restore_pending`，不登记新 VM，同时保留文件和恢复记录。

在 Intel Mac 上用同一份加密备份对照两版发行程序，另执行 20 次调用。0.3.2.91 误报成功，0.3.2.93 拒绝登记，备份、替换文件和清单均未改变。放回原盘后，旧请求仍返回原来的拒绝结果。用新的请求编号重试可以恢复，重复提交只得到同一台 VM。此次没有启动客体。

如果出现此提示，先核实存储位置和原备份。用 `faywork avm list` 确认新 VM 是否已登记，避免在结果不明时重复创建。保留无法确认来源的文件，重新接好原盘后按原名称、备份和存储位置重试。

### 克隆中断时如何处理

如果桌面端未收到克隆结果，重新打开后先查 `faywork avm list` 和 `faywork avm clone --pending`。已登记的副本不用重建。确认复制已停止后再决定重试或放弃。重试会核对原盘，并从它的当前内容重新复制。 放弃前核对副本 ID 和路径，使用 `faywork avm clone --discard --confirm 副本ID`。遇到身份不符或未登记的旧盘，保留原件核实来源。见[恢复步骤](https://github.com/ceenfay/product-faywork-avm/pull/14)。

在 Intel Mac 上用 AVM 0.3.2.93、FayWork Code 0.23.2.6 和两个旧版引擎复验。351 次调用中，268 次成功，83 次按预期拒绝。另中断 3 次克隆、1 次迁盘、1 次快照回滚和 1 次加密恢复，均能恢复。多份克隆同时中断时，重试和放弃只影响指定副本。使用真实命令行进程、合成磁盘和登录，开停机由测试程序模拟。

### 已确认清理后中断

迁盘或试用快照时，先启动并检查保留的那一份，停机后才能清理另一份。复制中断可以撤销。确认清理并写入记录后，部分文件可能已移除，此时只能继续清理。

接回原盘和目标盘，恢复写权限，再到「迁移磁盘」核对未使用的副本，选择「重试清理」。若出现不认识的文件、磁盘身份不符，或旧版已缺盘却没有清理记录，请保留现有数据和清单。不要按路径猜测所有权，也不要补建空目录。

[清理恢复](https://github.com/ceenfay/product-faywork-avm/pull/8)覆盖迁盘、快照试用和撤销试用。在临时目录中让 CLI 进程在删除期间和登记前后退出，共 7 次。额外检查目录拒写、文件替换、重试和另一台 VM 的数据。使用模拟客体驱动。实际开机结果另列。

### 删除虚拟机时哪些内容会保留

[删除与复制保护](https://github.com/ceenfay/product-faywork-avm/pull/9)在首次确认前检查文件归属和目录写权限。换盘、试用快照和回退时都核对停用副本的文件身份。发现新文件、链接或同名替换盘时先保留现场。确认删除虚拟机后若中断，条目仍在，不能启动。接回原盘，在「管理环境」核对路径并选择「继续删除」，再次确认。宿主项目和其他 VM 保留。

在 Intel Mac 的模拟冷盘上，独立复验覆盖 60 个移除、复制或旧版导入场景、4 个目录权限场景，以及 16 次受控进程中断。另在迁盘和快照切换环节复验 7 次中断。对比旧版 AVM 0.3.2.55，连首次清理前放入的无关文件也能阻止删除。

Intel Mac 用 0.3.2.55 创建并启动 Debian 13，停机跨文件系统迁盘，再由 [AVM 0.3.2.70](https://github.com/ceenfay/product-faywork-avm/releases/tag/v0.3.2.70) 接手。第一次确认前和清理中断后都能拒绝无关文件。中断期间旧版拒写，Desktop 管理器重试后，旧版可以再次读取。三次启动的标识各不相同，客体原数据、试用时的新文件与读写及只读授权均保留。移除测试机后，五份宿主文件都在，测试目录已清理。

## 旧版升级与恢复边界

升级先只读检查旧版 FayWork 清单、所有权和原盘。接管使用独立副本。旧公网配置不能直接恢复联网，默认保留原盘以便回退。个人 Lima、Antumi 和其他配置须保持原状。克隆和快照副本未单独加密，可能带有客体内自己的账号和服务。请把加密备份与口令分开保管，宿主共享项目另行备份。

迁盘中断后，先接回原来两块盘。即使另一个卷占用同一路径，也不能直接拿它继续写入。若尚未确认清理，可用「回到原磁盘」撤销本次迁移。离线盘上的残留文件仍在。详见[迁移检查](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/migration.go)。

恢复备份中断后，先在 Desktop 刷新，或运行 `faywork avm list`。如果已经出现新环境，核对 ID 和目录。若没有，使用原备份、相同名称和存储位置重试。引擎在核实目录和文件身份后重新复制。证据不足的旧版残留与意外文件保留。详见[恢复检查](https://github.com/ceenfay/product-faywork-avm/blob/37961756f9eac2b59e8a0c88e16deddcddc6d7da/internal/avm/restore.go)。

Linux 需可用 KVM、QEMU 与 UEFI，Windows 需 Windows 虚拟机监控程序平台，macOS 使用系统虚拟化框架。macOS 临时签名仍会遇到系统信任提示。真实启动、两个文件系统之间的迁移演练和物理外接盘断开分别记录，见[验收进度](06-priorities.md)。

Intel Mac 上用含测试中断点的引擎执行已确认删除。重开 Desktop 管理器后，发现无关文件时拒绝继续，移走该测试文件后再次确认并清理。B 始终保持选中。另有 85 项界面与磁盘操作相关测试通过。

### 快照和备份创建中断

[AVM #16](https://github.com/ceenfay/product-faywork-avm/issues/16) 跟踪快照或备份**创建中断**后的残留。Intel Mac 用 AVM 0.3.2.93 和两组测试磁盘复现。未完成的快照未列入正式列表，仍占用空间。未完成备份的路径预留可导致另一台 VM 无法共享已清空的父目录。两轮中原盘、其他 VM 和先前的完整备份均未受损，已有备份都能恢复。不要按临时文件名前缀自行批量删除。

清理规则已确定。只允许用户逐项确认后清除能证明属于该次中断操作的临时文件。正在写入、已经发布、归属不明，或路径和磁盘身份发生变化时都应保留。已发布的快照或备份即使仍有待确认记录，也不能按临时文件删除。相关处理仍在本地开发，0.23.2.6 配套的 AVM 0.3.2.93 不提供这项清理。

### 迁盘、复制与私网登录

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
