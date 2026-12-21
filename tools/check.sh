#!/bin/sh
# 只读比较对比表中的 App、AVM 和 Cage 基准，忽略历史记录。
set -eu
CDPATH= cd "$(dirname "$0")/../docs/cage" || exit 2
if [ ! -r README.md ]; then
    echo "无法读取 docs/cage/README.md" >&2
    exit 2
fi
export GIT_TERMINAL_PROMPT=0
result=0

check_branch() {
    repo=$1
    branch=$2
    url="https://github.com/$repo"
    base=$(sed -n '/^## 当前基准$/,/^## /p' README.md | sed -n "s|.*$url/commit/\\([0-9a-f]\\{40\\}\\)).*|\\1|p")
    if [ "${#base}" -ne 40 ]; then
        echo "$repo 在 docs/cage/README.md 中没有唯一的基准提交链接" >&2
        result=2
        return
    fi
    if ! ref=$(git ls-remote --exit-code "$url.git" "refs/heads/$branch"); then
        echo "$repo 无法核实 ${branch}，保留原基准" >&2
        result=2
        return
    fi
    head=$(printf '%s\n' "$ref" | sed -n "s|^\\([0-9a-f]\\{40\\}\\)[[:space:]]refs/heads/$branch$|\\1|p")
    if [ "${#head}" -ne 40 ]; then
        echo "$repo 的远端分支结果无效，保留原基准" >&2
        result=2
        return
    fi
    if [ "$base" = "$head" ]; then
        echo "$repo $branch 与文档基准一致 $head"
    else
        echo "$repo $branch 需要复核"
        echo "$url/compare/$base...$head"
        if [ "$result" -eq 0 ]; then result=1; fi
    fi
}

check_branch ceenfay/product-faywork-app ceen
check_branch ceenfay/product-faywork-avm ceen
check_branch Lee-xeo/Claude-Cage main
exit "$result"
