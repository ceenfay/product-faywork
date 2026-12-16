## Agent skills

### Issue tracker

在主仓库创建、读取或更新议题时，使用 GitHub Issues。见 [议题跟踪约定](docs/agents/issue-tracker.md)。

### Triage labels

给议题分流时，按[分流标签映射](docs/agents/triage-labels.md)选择标签。

### Domain docs

主仓库使用一份术语表和一组架构决策记录。分析领域概念或提出架构变更前，先读[领域文档约定](docs/agents/domain.md)。

### FayWork 与 Claude-Cage 对比

每次更新 FayWork App（包括合入 Antumi、发布或补充验收），以及拉取、同步或发现 Claude-Cage 上游更新时，按[对比维护步骤](docs/cage/README.md#每次更新怎么核对)复核双方差异。在总库运行 `sh docs/cage/check.sh`，另查尚未推送的本地改动。同步更新 `docs/cage/` 中受影响的主题、验收建议和索引，记录核对日期及提交。结论不变也要记录复核范围。未核实的一侧保留原基准。文档核对不改变参考子模块的检出位置。
