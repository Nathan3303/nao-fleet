#!/usr/bin/env bash
# 用例 88 —— T662–T665 overlay v1：文件覆盖 / 自定义角色 / 模板清单 / skills / 非法校验
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
R="$T4_ROOT"; FX="$(mktemp -d)"; WFX="$(mktemp -d)"; NFX="$(mktemp -d)"; AFX="$(mktemp -d)"
trap 'rm -rf "$FX" "$WFX" "$NFX" "$AFX"' EXIT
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
# ============================================================ T726 已知 gate 单源 + 契约校验 + --validate
KNOWN_OUT="$( cd "$NFX" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" bash -c '
  source "$NAO_FLEET/.agents/scripts/fleet/lib/core.sh"
  workflow_known_gates
' 2>&1 )"
t4_assert_eq "qa-verify.md check docs-build repro regression-test options-and-tradeoffs recommendation open-questions" "$KNOWN_OUT" \
  "T726 已知 gate 词表精确 8 项（单源）"
WB_GATES="$(awk '
  /^(workbench_gates_canonical_parse|workbench_gates_eval)\(\)/ { inf=1; next }
  inf && /^}/ { inf=0 }
  inf && /^[[:space:]]+[a-z][a-z0-9.-]*(\|[a-z][a-z0-9.-]*)*\)/ {
    line=$0; sub(/^[[:space:]]+/,"",line); sub(/\).*/,"",line)
    n=split(line,a,"|"); for(i=1;i<=n;i++) print a[i]
  }
' "$R/.agents/scripts/fleet/lib/workbench.sh" | sort -u | tr '\n' ' ' | sed 's/ $//')"
KNOWN_SORTED="$(printf '%s\n' "$KNOWN_OUT" | tr ' ' '\n' | sort -u | tr '\n' ' ' | sed 's/ $//')"
t4_assert_eq "$KNOWN_SORTED" "$WB_GATES" \
  "T726 防漂移：workflow_known_gates == workbench_gates_* 支持的 gate 集合（改一处不改另一处必红）"

BIN88="$WFX/bin"; mkdir -p "$BIN88" "$WFX/no-stash" "$WFX/.nao-fleet/overlay"
printf '#!/usr/bin/env bash\nprintf "herdr 0.9.5\\n"\n' > "$BIN88/herdr"
printf '#!/usr/bin/env bash\nprintf "pi 1.5.2\\n"\n' > "$BIN88/pi"
chmod +x "$BIN88/herdr" "$BIN88/pi"
cli88() { # <dir> <entry> [参数...]
  local dir="$1" entry="$2"; shift 2
  ( cd "$dir" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      bash "$R/.agents/scripts/nao-fleet.sh" "$entry" "$@" )
}
wf_check88() { # <dir> [check 参数...]
  local dir="$1"; shift
  ( cd "$dir" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
      NAO_STASH_ROOT="$WFX/no-stash" PATH="$BIN88:$PATH" \
      bash "$R/.agents/scripts/nao-fleet.sh" check "$@" 2>&1 )
}

# ---- 无 overlay：validate rc=0 固定输出无警告；check rc=0 零 workflow 告警；既有 <类型> 输出不回归
OUT="$(cli88 "$NFX" tasks workflow --validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 无 overlay validate rc=0"
t4_assert_eq "workflow 校验：OK（6 类型）" "$OUT" "T726 无 overlay validate 固定口径（6 类型，无警告）"
OUT="$(wf_check88 "$NFX")"; RC=$?
t4_assert_eq "0" "$RC" "T726 无 overlay check rc=0"
t4_assert_not_contains "$OUT" "workflow 未知 gate" "T726 无 overlay check 零 workflow 告警（零新输出）"
t4_assert_not_contains "$(printf '%s\n' "$OUT" | head -1)" "warn=" "T726 无 overlay check 摘要无 warn="
BASE_FEAT_OUT="任务类型：feat
- 描述：新功能开发流程
- 交付：T 型任务
- 允许改代码：是
- 角色：pm, arch-designer, rd-fe, rd-be, qa
- 产物：kickoff.md, prd.md, qa-verify.md
- 门禁：qa-verify.md, check"
OUT="$(cli88 "$NFX" tasks workflow feat 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 既有 tasks workflow feat rc=0"
t4_assert_eq "$BASE_FEAT_OUT" "$OUT" "T726 既有 tasks workflow <type> 输出逐字不回归（无附加警告）"

# ---- 合法 overlay：自定义 artifact + 已知 gate ⇒ validate rc=0 无警告；check rc=0
cat > "$WFX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  release:
    description: 发布类型（自定义 artifact + 已知 gate）
    deliverable: T
    allow_code: true
    roles: [pm, rd-infra, qa]
    artifacts: [kickoff.md, release-notes-v1.0.0.md, qa-verify.md]
    gates: [qa-verify.md, check]
YAML
OUT="$(cli88 "$WFX" tasks workflow --validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 合法 overlay validate rc=0"
t4_assert_eq "workflow 校验：OK（7 类型）" "$OUT" "T726 合法 overlay validate 固定口径（7 类型）"
t4_assert_not_contains "$OUT" "⚠" "T726 合法 overlay validate 无警告"
OUT="$(cli88 "$WFX" tasks workflow release 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 自定义类型查询 rc=0"
t4_assert_contains "$OUT" "描述：发布类型（自定义 artifact + 已知 gate）" "T726 自定义类型描述可读"
t4_assert_contains "$OUT" "产物：kickoff.md, release-notes-v1.0.0.md, qa-verify.md" "T726 自定义 artifact 不被白名单拦"
t4_assert_contains "$OUT" "门禁：qa-verify.md, check" "T726 已知 gate 列表可读"
BASE_CHECK="$(wf_check88 "$WFX")"; RC=$?
t4_assert_eq "0" "$RC" "T726 合法 overlay check rc=0"
t4_assert_contains "$BASE_CHECK" "check: OK" "T726 合法 overlay check 摘要正锚在场"
t4_assert_not_contains "$BASE_CHECK" "workflow 未知 gate" "T726 合法 overlay check 零 workflow 告警"
BASE_SUMMARY="$(printf '%s\n' "$BASE_CHECK" | head -1)"

# ---- 未知 gate：validate rc=0 + ⚠ 点名；check rc=0 + warn-only 明细（不计 warn）；acceptance 仍未核（人工）
cat > "$WFX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  doc-extra:
    description: 未知 gate 夹具
    deliverable: T
    allow_code: true
    roles: [pm, rd-infra, qa]
    artifacts: [kickoff.md]
    gates: [qa-verify.md, doc-build]
YAML
SNAP_W_BEFORE="$(find "$WFX" -type f -not -path '*/.git/*' -exec sha1sum {} + 2>/dev/null | sort)"
OUT="$(cli88 "$WFX" tasks workflow --validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 未知 gate validate rc=0（warn-only 不阻断）"
KNOWN_LIST_DISPLAY="qa-verify.md, check, docs-build, repro, regression-test, options-and-tradeoffs, recommendation, open-questions"
EXPECT_UNK=$'workflow 校验：OK（7 类型）\n⚠ doc-extra · gate=doc-build：未知 gate（acceptance 将标未核（人工）；已知：'"$KNOWN_LIST_DISPLAY"'）'
t4_assert_eq "$EXPECT_UNK" "$OUT" "T726 未知 gate validate 输出逐字（OK 行 + ⚠ 点名 type·gate 与已知列表）"
OUT="$(wf_check88 "$WFX")"; RC=$?
t4_assert_eq "0" "$RC" "T726 未知 gate check rc=0（不改 rc）"
t4_assert_eq "$BASE_SUMMARY" "$(printf '%s\n' "$OUT" | head -1)" "T726 未知 gate check: OK 行不变（不计 warn/无 warn=）"
t4_assert_not_contains "$(printf '%s\n' "$OUT" | head -1)" "warn=" "T726 未知 gate 不计入 warn="
t4_assert_contains "$OUT" "  ! workflow 未知 gate（warn-only，不计 warn / 不改 rc）：doc-extra · doc-build（共 1 处）⇒ tasks workflow --validate 看明细" \
  "T726 未知 gate check warn-only 摘要行逐字"
t4_assert_eq "1" "$(printf '%s\n' "$OUT" | grep -c '^  ! workflow 未知 gate' || true)" "T726 未知 gate check 摘要恰一条"
OUTV="$(wf_check88 "$WFX" -v)"; RC=$?
t4_assert_eq "0" "$RC" "T726 未知 gate check -v rc=0"
t4_assert_contains "$OUTV" "  ! workflow 未知 gate（warn-only，不计 warn / 不改 rc）：doc-extra · doc-build（共 1 处）⇒ tasks workflow --validate 看明细" \
  "T726 未知 gate check -v 仍给摘要"
t4_assert_contains "$OUTV" "    · doc-extra · gate=doc-build：未知 gate（acceptance 将标未核（人工）；已知：$KNOWN_LIST_DISPLAY）" \
  "T726 未知 gate check -v 逐条列明细（含已知列表）"
SNAP_W_AFTER="$(find "$WFX" -type f -not -path '*/.git/*' -exec sha1sum {} + 2>/dev/null | sort)"
t4_assert_eq "$SNAP_W_BEFORE" "$SNAP_W_AFTER" "T726 validate/check 只读（夹具文件快照不变）"

# acceptance：未知 gate 仍标未核（人工），不伪造通过
mkdir -p "$AFX/.nao-fleet/overlay" "$AFX/.nao-fleet/tasks/T900-unk"
cat > "$AFX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  unk-gate:
    description: 未知 gate 验收夹具
    deliverable: T
    allow_code: true
    roles: [pm, qa]
    artifacts: [kickoff.md]
    gates: [qa-verify.md, doc-build]
YAML
cat > "$AFX/.nao-fleet/task-idx.md" <<'IDX'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T900 · 未知 gate 验收夹具 · 进行中 · rd-infra · feat/900-unk · tasks/T900-unk/

## Epics

## Discussions
IDX
printf '# kickoff\n' > "$AFX/.nao-fleet/tasks/T900-unk/kickoff.md"
printf 'unk-gate\n' > "$AFX/.nao-fleet/tasks/T900-unk/workflow.txt"
printf '# QA\n\n- 门禁：exit=0\n' > "$AFX/.nao-fleet/tasks/T900-unk/qa-verify.md"
git -C "$AFX" init -q >/dev/null 2>&1 || true
git -C "$AFX" config user.email "t4@example.invalid"
git -C "$AFX" config user.name "t4"
git -C "$AFX" checkout -q -b feat/900-unk 2>/dev/null || true
git -C "$AFX" add -A
git -C "$AFX" commit -qm "chore: T726 未知 gate 验收夹具" >/dev/null 2>&1 || true
OUT="$( cd "$AFX" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 \
  bash "$R/.agents/scripts/nao-fleet.sh" workbench acceptance T900 2>&1 )"; RC=$?
t4_assert_eq "0" "$RC" "T726 未知 gate workbench acceptance rc=0"
t4_assert_contains "$OUT" "gates：qa-verify.md ✅ · doc-build 未核（人工）" "T726 未知 gate acceptance 仍标未核（人工）"
t4_assert_not_contains "$(printf '%s\n' "$OUT" | grep '^gates：' || true)" "doc-build ✅" "T726 未知 gate 不伪造通过"

# ---- 结构错 / 重复项：validate 与 check 均 rc=1 且点名
wf_struct_case() { # <标签> <期望点名> < yaml
  local label="$1" expect="$2" out rc
  cat > "$WFX/.nao-fleet/overlay/workflow.yaml"
  out="$(cli88 "$WFX" tasks workflow --validate 2>&1)"; rc=$?
  t4_assert_eq "1" "$rc" "T726 结构错 validate rc=1：$label"
  t4_assert_contains "$out" "$expect" "T726 结构错 validate 点名：$label"
  out="$(wf_check88 "$WFX")"; rc=$?
  t4_assert_eq "1" "$rc" "T726 结构错 check rc=1：$label"
  t4_assert_contains "$out" "$expect" "T726 结构错 check 点名：$label"
}
wf_struct_case "缺 roles" "workflow: bad: 缺 roles" <<'YAML'
version: 1
types:
  bad:
    description: 缺 roles
    deliverable: T
    allow_code: true
    artifacts: [kickoff.md]
    gates: [check]
YAML
wf_struct_case "未知角色" "workflow: bad: 未知角色: ghost" <<'YAML'
version: 1
types:
  bad:
    description: 未知角色
    deliverable: T
    allow_code: true
    roles: [pm, ghost]
    artifacts: [kickoff.md]
    gates: [check]
YAML
wf_struct_case "非法 deliverable" "workflow: bad: deliverable 非法（T|D）: X" <<'YAML'
version: 1
types:
  bad:
    description: 非法 deliverable
    deliverable: X
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
YAML
wf_struct_case "重复 gate" "workflow: 重复 gate: bad · check" <<'YAML'
version: 1
types:
  bad:
    description: 重复 gate
    deliverable: T
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check, check]
YAML
wf_struct_case "重复 artifact" "workflow: 重复 artifact: bad · kickoff.md" <<'YAML'
version: 1
types:
  bad:
    description: 重复 artifact
    deliverable: T
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md, kickoff.md]
    gates: [check]
YAML
wf_struct_case "解析错（未知键）" "未知键: bogus" <<'YAML'
version: 1
types:
  bad:
    description: 未知键
    deliverable: T
    allow_code: true
    roles: [pm]
    artifacts: [kickoff.md]
    gates: [check]
    bogus: 1
YAML

# ---- 用法错：--validate 与类型混用/多余参数 ⇒ rc=2
for args in "feat --validate" "--validate extra" "--validate feat"; do
  # shellcheck disable=SC2086
  OUT="$(cli88 "$WFX" tasks workflow $args 2>&1)"; RC=$?
  t4_assert_eq "2" "$RC" "T726 用法错 rc=2：tasks workflow $args"
  t4_assert_contains "$OUT" "tasks workflow --validate 不接受其它参数" "T726 用法错点名：tasks workflow $args"
done

# ---- 变异自证（整棵 scripts 副本）
cat > "$WFX/.nao-fleet/overlay/workflow.yaml" <<'YAML'
version: 1
types:
  doc-extra:
    description: 未知 gate 变异夹具
    deliverable: T
    allow_code: true
    roles: [pm, rd-infra, qa]
    artifacts: [kickoff.md]
    gates: [qa-verify.md, doc-build]
YAML
# ① 去掉未知 gate 判定（workflow_unknown_gates 直接 return 0）⇒ ⚠ 断言必红
MUT88_UNK="$T4_CACHE_DIR/mut88-unk-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT88_UNK" >/dev/null || { t4_bad "T726 变异夹具①：克隆 scripts 失败"; t4_exit; }
awk '
  /^workflow_unknown_gates\(\)/ { print; print "  return 0"; inf=1; next }
  inf && /^}/ { inf=0; print; next }
  !inf { print }
' "$MUT88_UNK/fleet/lib/core.sh" > "$MUT88_UNK/fleet/lib/core.sh.new" && mv "$MUT88_UNK/fleet/lib/core.sh.new" "$MUT88_UNK/fleet/lib/core.sh"
OUT="$(cd "$WFX" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT88_UNK/nao-fleet.sh" tasks workflow --validate 2>&1)"; RC=$?
t4_assert_eq "0" "$RC" "T726 变异①：去未知 gate 判定后 validate 仍 rc=0（静默）"
t4_assert_not_contains "$OUT" "⚠" "T726 变异①：原 ⚠ 断言必红（去掉判定后不再输出警告）"

# ② 把未知 gate 当结构错（overlay_validate_workflow 遇到未知 gate 即 return 1）⇒ validate/check rc 变 1 必红
MUT88_ERR="$T4_CACHE_DIR/mut88-err-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT88_ERR" >/dev/null || { t4_bad "T726 变异夹具②：克隆 scripts 失败"; t4_exit; }
awk '
  /^overlay_validate_workflow\(\)/ { inf=1; print; next }
  inf && /^  return 0$/ { print "  if [[ -n \"$(workflow_unknown_gates)\" ]]; then return 1; fi"; inf=0; print; next }
  { print }
' "$MUT88_ERR/fleet/lib/core.sh" > "$MUT88_ERR/fleet/lib/core.sh.new" && mv "$MUT88_ERR/fleet/lib/core.sh.new" "$MUT88_ERR/fleet/lib/core.sh"
OUT="$(cd "$WFX" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  bash "$MUT88_ERR/nao-fleet.sh" tasks workflow --validate 2>&1)"; RC=$?
t4_assert_eq "1" "$RC" "T726 变异②：未知当结构错 ⇒ validate rc 变 1（原 rc=0 断言必红）"
OUT="$(cd "$WFX" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" NAO_FLEET="$R" \
  NAO_STASH_ROOT="$WFX/no-stash" PATH="$BIN88:$PATH" \
  bash "$MUT88_ERR/nao-fleet.sh" check 2>&1)"; RC=$?
t4_assert_eq "1" "$RC" "T726 变异②：未知当结构错 ⇒ check rc 变 1（原 rc=0 断言必红）"

t4_exit
