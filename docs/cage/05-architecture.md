# 技术来源与接入边界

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
| 虚拟机引擎 | App 校验并准备上游 Lima 发行包，按宿主选择 VZ 或 QEMU。用独立的 Lima 数据目录保存每台 VM | 基于 agent-vm 演进。Go 模块指向仓库内维护的 Lima、sshocker 和 gvisor-tap-vsock 等依赖版本 |
| 连接与重连 | `VmBackend` 复用 `SshSession` 部署 Linux 后端。连接绑定到指定 VM，失效后不会悄悄改到本机或启动已停止的 VM | 本地控制服务管理 VM 与工具连接。另有 SSH 云端模式，服务器容器可独立于本机 VM 工作 |
| 桌面资源归属 | 窗口、请求、浏览器会话和插件页面跟随所属工作台。切换只更新显示与焦点 | 每份本机配置有独立工作台和浏览器画面。浏览器进程随 Linux 环境运行 |
| 网络控制 | 通过私有管理连接设置 VM 内的 nftables 规则。桌面浏览器走到 VM 的通道 | 受控虚拟网络、内置代理、出口检查和限时联网许可配合运行 |
| 扩展 | 保留 Antumi 的 Agent 适配器、插件 SDK、技能库和 MCP 接口 | 使用 Cage 的插件与权限体系，允许显式授权的宿主能力 |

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
- Cage 的[来源声明](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/README.md)、[依赖替换](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/go.mod#L7-L18)、[虚拟网络约束](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/internal/vm/networkconfined.go)、[Mihomo 管理](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/internal/managedproxy/core.go)和[云端容器](https://github.com/Lee-xeo/Claude-Cage/blob/cbdfc3c3dc8941629ca1637ecaea9d8dc1bf0024/docs/guide/cloud.md)。
