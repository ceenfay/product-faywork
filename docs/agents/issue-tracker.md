# 议题跟踪

主仓库的工程议题和规格记录在 `ceenfay/product-faywork` 的 GitHub Issues。
该仓库公开，议题正文和评论也会公开。使用 `gh` 时显式指定
`-R ceenfay/product-faywork`，从子模块目录运行时也能选中主仓库。

- 发布议题或规格时，使用 `gh issue create --title "<标题>" --body-file <文件>`。
- 读取议题时，使用 `gh issue view <编号> --json number,title,body,labels,comments`。
- 查询待处理议题时，使用 `gh issue list --state open`，可用 `--label` 筛选。
- 拆分任务时，使用 `gh issue create --parent <父议题编号>` 建立子议题。
- 记录阻塞关系时，使用 `gh issue edit <被阻塞议题> --add-blocked-by <前置议题>`。所有前置议题关闭后，该任务才解除阻塞。
- 调整分流标签时，使用 `gh issue edit <编号> --add-label` 或 `--remove-label` 指定对应标签。
- 关闭议题时，先用 `gh issue comment` 记录结论，再用 `gh issue close` 关闭。

PRs as a request surface: no.
