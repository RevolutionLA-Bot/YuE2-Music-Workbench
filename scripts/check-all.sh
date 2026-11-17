#!/usr/bin/env bash
# 一键跑完全部门禁（等价于 .github/workflows/ci.yml 里的那些 step）。
#
# 仓库托管在 GitCode，平台不执行 .github/workflows/，那份 CI 不会自动跑。
# 门禁本身没有失效，失效的只是「谁来自动跑」。
#
#   bash scripts/check-all.sh
#
# 依赖：pip install ruff pytest
# 退出码：0 全过 / 1 有门禁判红
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

fail=0
step() {
  local name="$1"; shift
  printf '\n=== %s\n' "$name"
  if "$@"; then
    printf '  -> 通过\n'
  else
    printf '  -> 失败\n'
    fail=1
  fi
}

step "UI 源码同步（build_ui --check）"   python scripts/build_ui.py --check
step "app.py 拆分止损门"                 python -m pytest tests/test_app_budget.py -q
step "发布卫生检查"                      python scripts/check_release_hygiene.py --release
step "ruff 语法级（判红）"               ruff check . --select E9 --exclude .ruff_cache
step "ruff F 类（仅报告，不判红）"        ruff check . --select F --exclude .ruff_cache --exit-zero

if [ "$fail" -ne 0 ]; then
  printf '\n有门禁判红，详见上面的输出。\n'
  exit 1
fi
printf '\n全部门禁通过。\n'
