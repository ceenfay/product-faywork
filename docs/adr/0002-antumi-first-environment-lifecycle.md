---
status: accepted
---

# 保留 Antumi 产品能力，独立管理虚拟机生命周期与查看位置

根据 2026-12-09 的产品讨论，FayWork 保留 Antumi 的工作台、默认本机运行及已有功能，增加多个持久虚拟机环境；切换仅改变当前查看对象，未被查看的环境继续运行，停止是独立操作。这样优先复用 Antumi 的产品能力，并使后续合入上游的改动集中在必要接入处，而不继续实施旧版 business 文档中的 Cage 客户端重设计、单激活或切走自动挂起方案。

本决策延续 [ADR 0001](0001-app-baseline-and-references.md) 的仓库分工与按能力选择实现的原则，领域用语见 [术语表](../../GLOSSARY.md)。每环境后端部署、桌面切换以及 VM/网络底层组合的选型属于本次源码研究的建议，需要通过[实施方案](https://github.com/ceenfay/product-faywork-business/blob/ceen/docs/antumi-cage-integration-plan.md)中的验证关口；此 ADR 不把尚未实测的接入路线标记为已经实现。
