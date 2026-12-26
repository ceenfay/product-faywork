# 以 Antumi 为 App 基线，将上游参考代码放在 res

FayWork 使用 `src/app`（`ceenfay/product-faywork-app`）替代原 `src/cage` 产品子模块：App 的 `main` 保留 Antumi 原始提交历史并同步上游，默认分支 `ceen` 承载产品改动及后续 Cage 虚拟机能力的移植。这样保留 Antumi 的工作台与交互，同时复用 Cage 的运行环境能力。

`res/antumi` 和 `res/cage` 直接指向各自原作者仓库，仅用于开发时阅读、对照和跟踪更新，不参与构建；App 必须独立构建，实际采用的 Cage 代码及依赖由 App 自己管理。Antumi 更新通过 `main` 合并到 `ceen` 并验证，Cage 更新按实际采用的模块评估和移植，不合并两个项目的完整仓库历史。原 Cage 产品仓库与已有发布保留。

2026-12-09 补充：根据用户要求，加入 `res/agent-vm`，指向 Cage README 注明的原始上游 `sylvinus/agent-vm`，同样只用于阅读和跟踪 `main`，不参与产品构建。运行模块选型同时比较 agent-vm 和 Cage；实际采纳的源码、补丁与发行依赖由 App 管理，不因参考子模块存在而成为构建依赖。

2026-12-09 进一步澄清：Cage 是实现目标与技术参考，不要求移植其代码，也不限定在 Cage 和 agent-vm 之间二选一。FayWork 可直接使用它们采用的底层上游、选择性采用补丁或自行实现衔接，以环境/网络能力、接入成本及长期可维护性决定。Antumi 继续提供 Agent、插件、技能和 MCP 体系，其执行部分应在所属 VM 内支持；Cage 的对应产品体系和账户/工作台不构成默认依赖。上文“移植”据此理解为能力接入，不代表整套代码迁入。

## 2026-12-17　虚拟机引擎独立为 AVM

为让 Desktop 和 CLI 共用同一套虚拟机管理能力，总库在 `src/avm` 引入 `ceenfay/product-faywork-avm`。其 `main` 保留 `sylvinus/agent-vm` 的原始历史，默认分支 `ceen` 用于产品开发。`res/agent-vm` 继续只作上游参考。

此前由 App 统一维护的运行模块按职责拆分。AVM 负责虚拟机引擎及其依赖，App 负责工作台、跨环境选择和 AVM 接入。本机、WSL 和普通 SSH 仍由 App 管理。两仓独立构建，沿用 [ADR 0002](0002-antumi-first-environment-lifecycle.md) 的环境切换与停止规则。在建立仓库基线时，App 仍使用原来的虚拟机实现。

## 2026-12-21　两个客户端使用同一版本的引擎

App 的 Desktop 和 Code 均通过 AVM 命令与结构化协议管理新 VM。[版本锁](https://github.com/ceenfay/product-faywork-app/blob/c0e6f255baef212198451737f7e0fd414ea2a8da/avm.lock.json)指定引擎、协议、各架构归档与客体依赖。安装时核验摘要。更换引擎需更新锁并重新做联合验收。App 保留旧版 Lima 的只读识别、兼容连接和显式接管路径。

AVM 独立维护虚拟机清单、普通工作账号、磁盘、项目授权、节点库和出站策略。工作台后端、浏览器接入和多环境选择归 App 管理。上游参考子模块仍然不参与构建。

## 2026-12-23　兼容性检查

Desktop 和 Code 在可能创建磁盘或启动 VM 前核对引擎支持的操作。协议号相同仍需检查安全停机与联合切换等能力。无法确认能力时，保留查询及其他环境的使用，提示升级。对未完成的归档记录，旧引擎无法解释时拒绝写入。详见[版本兼容性](../cage/05-architecture.md#不同版本共用同一组虚拟机)。
