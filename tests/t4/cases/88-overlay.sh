#!/usr/bin/env bash
# 用例 88 —— T662–T665 overlay v1：文件覆盖 / 自定义角色 / 模板清单 / skills / 非法校验
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; trap 'rm -rf "$FX"' EXIT
mkdir -p "$FX/.nao-fleet/overlay/prompts" "$FX/.nao-fleet/overlay/checklists" "$FX/.nao-fleet/overlay/templates/task" "$FX/.nao-fleet/overlay/skills/security-review"
printf '# overlay pm\n' > "$FX/.nao-fleet/overlay/prompts/product-manager.md"
printf '# overlay checklist\n' > "$FX/.nao-fleet/overlay/checklists/rd-be.md"
printf '# overlay template\n' > "$FX/.nao-fleet/overlay/templates/task/prd.md"
printf -- '---\nname: security-review\ndescription: overlay skill\n---\n# Security\n' > "$FX/.nao-fleet/overlay/skills/security-review/SKILL.md"
cat > "$FX/.nao-fleet/overlay/roles.yaml" <<'YAML'
version: 1
roles:
  security-reviewer:
    card: prompts/security-reviewer.md
    description: 安全审查
    base: custom
  pm:
    card: prompts/product-manager.md
    description: 覆盖 PM
    base: override
YAML
printf -- '---\nrole: security-reviewer\nversion: 1\nupdated: 2026-12-22\n---\n# Security Reviewer\n' > "$FX/.nao-fleet/overlay/prompts/security-reviewer.md"
mkdir -p "$FX/.nao-fleet/tasks/T1-a"; printf '## Tasks\n## Epics\n## Discussions\n' > "$FX/.nao-fleet/task-idx.md"

run_ov() { ( cd "$FX" && env -u NAO_TASKS_STATE -u NAO_TASKS_ROOT "${T4_NAO_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  "$@"
' _ "$@" ); }
OUT="$(run_ov overlay_resolve prompts product-manager.md 2>&1)"
t4_assert_contains "$OUT" "/.nao-fleet/overlay/prompts/product-manager.md" "① prompt overlay 覆盖"
OUT="$(run_ov overlay_resolve checklists rd-be.md 2>&1)"
t4_assert_contains "$OUT" "/.nao-fleet/overlay/checklists/rd-be.md" "① checklist overlay 覆盖"
OUT="$(run_ov overlay_resolve templates task/prd.md 2>&1)"
t4_assert_contains "$OUT" "/.nao-fleet/overlay/templates/task/prd.md" "① template overlay 覆盖"
OUT="$(run_ov overlay_resolve skills security-review/SKILL.md 2>&1)"
t4_assert_contains "$OUT" "/.nao-fleet/overlay/skills/security-review/SKILL.md" "① skill overlay 解析"
OUT="$(run_ov overlay_resolve prompts not-found.md 2>&1)"
t4_assert_contains "$OUT" "$R/.agents/prompts/not-found.md" "① 缺 overlay 回落包内"

OUT="$(run_ov overlay_validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "② overlay 校验通过"
OUT="$(run_ov bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/config.sh"
  source "$NAO_FLEET/.agents/scripts/fleet/lib/manifest.sh"
  load_manifest
  printf "roles=%s\n" "${ROLE_ORDER[*]}"
  printf "pm=%s\nsecurity=%s\n" "${ROLE_CARDS[pm]}" "${ROLE_CARDS[security-reviewer]}"
' 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "③ load_manifest rc=0"
t4_assert_contains "$OUT" "security-reviewer" "③ 自定义角色纳入有效表"
t4_assert_contains "$OUT" "pm=product-manager.md" "③ 内置角色覆盖 card"
t4_assert_contains "$OUT" "security=security-reviewer.md" "③ 自定义角色 card 路径"

# ④ 非法 overlay：禁止顶层目录 / 符号链接 / 角色缺卡
mkdir -p "$FX/.nao-fleet/overlay/common"; OUT="$(run_ov overlay_validate 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "④ 禁止覆盖 common/"
t4_assert_contains "$OUT" "不允许的顶层条目" "④ 禁止目录点名"
rmdir "$FX/.nao-fleet/overlay/common"
ln -s /etc/passwd "$FX/.nao-fleet/overlay/prompts/evil.md"; OUT="$(run_ov overlay_validate 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "④ 符号链接拒绝"
t4_assert_contains "$OUT" "符号链接" "④ 符号链接点名"
rm -f "$FX/.nao-fleet/overlay/prompts/evil.md"
cat > "$FX/.nao-fleet/overlay/roles.yaml" <<'YAML'
version: 1
roles:
  broken:
    card: prompts/missing.md
    base: custom
YAML
OUT="$(run_ov load_manifest 2>&1)"; RC=$?
t4_assert_ne "0" "$RC" "④ 自定义角色缺卡拒绝"
t4_assert_contains "$OUT" "card 不存在" "④ 缺卡点名"
t4_exit
