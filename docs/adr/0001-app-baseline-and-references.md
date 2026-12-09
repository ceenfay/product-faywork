# 以 Antumi 为 App 基线，将上游参考代码放在 res

FayWork 使用 `src/app`（`ceenfay/product-faywork-app`）替代原 `src/cage` 产品子模块：App 的 `main` 保留 Antumi 原始提交历史并同步上游，默认分支 `ceen` 承载产品改动及后续 Cage 虚拟机能力的移植。这样保留 Antumi 的工作台与交互，同时复用 Cage 的运行环境能力。

`res/antumi` 和 `res/cage` 直接指向各自原作者仓库，仅用于开发时阅读、对照和跟踪更新，不参与构建；App 必须独立构建，实际采用的 Cage 代码及依赖由 App 自己管理。Antumi 更新通过 `main` 合并到 `ceen` 并验证，Cage 更新按实际采用的模块评估和移植，不合并两个项目的完整仓库历史。原 Cage 产品仓库与已有发布保留。

2026-12-09 补充：根据用户要求，加入 `res/agent-vm`，指向 Cage README 注明的原始上游 `sylvinus/agent-vm`，同样只用于阅读和跟踪 `main`，不参与产品构建。运行模块选型同时比较 agent-vm 和 Cage；实际采纳的源码、补丁与发行依赖由 App 管理，不因参考子模块存在而成为构建依赖。
