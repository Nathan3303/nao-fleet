#!/usr/bin/env bash
# 用例 95 —— T699：通用发布助手 workbench release（prep / verify，按 release.kind 分形态）
#
# 断言分组（作用域写在标签里）：
#   AC1（主路径）：夹具任务（发版说明 待核验 / package.json 与 lock 版本一致 / qa-verify 门禁数字 /
#                 归档行已提交）+ 假 gh ⇒ `workbench release prep T950` 固定 5 节、事实逐项一致、rc=0、
#                 只读（git status 前后一致）、连跑两次逐字一致；缺项/离线夹具对应节标「未核/缺失」、
#                 rc=0 且不写成「通过」。
#   AC2（异常）：npm 形态（auto 与 kind: npm）—— latest+integrity 与本地 pack tarball 一致 ⇒ rc=0
#                 回填行含 已核验/latest/integrity/字节数；latest 不一致 / integrity 不一致 ⇒ rc=1 且
#                 输出不含「已核验」；npm view 失败 / pack 失败 ⇒ rc=2 标未核且不含「已核验」；只读。
#   AC3（边界）：tag 形态（auto 无发布包 / private 包）—— tag 在 main 上（gh 离线）⇒ rc=0 回填行；
#                 gh 在线标题裸版本非 draft ⇒ rc=0；标题非裸 / draft ⇒ rc=1；tag 缺失 / 非 main 祖先 ⇒ rc=1；
#                 kind: none ⇒ 不适用 rc=0；kind: custom ⇒ verify rc=0 通过 / rc≠0 不通过 / 缺 verify ⇒ rc=2；
#                 命令输出含「已核验」但失败时不泄露到 stdout。
#   AC4（负向闭环）：config.yaml 非法 kind（bogus / NPM）⇒ 配置加载 fail loud 点名文件:行与字段值，
#                 非 0 且 stdout 不含「已核验」；无 release: 段时 auto 行为正常（AC2/AC3 已覆盖）。
#   AC5（帮助/用法/文档）：`workbench -h` 可见 release prep|verify 与 rc 说明；用法错 rc=2 + stderr；
#                 文档同步静态断言（pm-operations 用户侧视角原则 + release 指针 / fleet-config /
#                 05-task-runtime / README / 模板）。
#
# 夹具：临时 git 仓 + 假 npm / 假 gh（PATH 桩）+ NAO_WORKBENCH_OFFLINE 离线开关；纯文件系统，零网络。
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib.sh"
t4_require_cmd git
t4_require_cmd node

R="$T4_ROOT"
FLEET="$R/.agents/scripts/nao-fleet.sh"
t4_assert_file "$FLEET" "前置：被测入口存在"

LAB="$T4_CACHE_DIR/lab95-$$"
mkdir -p "$LAB" || { t4_bad "夹具：建 $LAB 失败"; t4_exit; }

REL_RC=0; REL_OUT=""; REL_ERR=""
run_rel() { # <repo> <binprefix|-> <offline:1|0> [workbench 参数...]
  local repo="$1" bp="$2" off="$3"; shift 3
  local of ef pv="$PATH"
  [ "$bp" != "-" ] && pv="$bp:$PATH"
  of="$(mktemp)"; ef="$(mktemp)"
  if [ "$off" = "1" ]; then
    ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
        NAO_WORKBENCH_OFFLINE=1 NAO_FLEET="$R" PATH="$pv" \
        bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  else
    ( cd "$repo" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
        -u NAO_WORKBENCH_OFFLINE NAO_FLEET="$R" PATH="$pv" \
        bash "$FLEET" "$@" ) >"$of" 2>"$ef"
  fi
  REL_RC=$?; REL_OUT="$(cat "$of")"; REL_ERR="$(cat "$ef")"
  rm -f "$of" "$ef"
}

init_repo() { # <dir>
  mkdir -p "$1"
  git -C "$1" init -q
  git -C "$1" config user.email "t4@example.invalid"
  git -C "$1" config user.name "t4"
  printf 'seed\n' > "$1/.seed"
  git -C "$1" add .seed
  git -C "$1" commit -qm "init"
  git -C "$1" branch -M main
}

make_fake_npm() { # <dir>
  mkdir -p "$1"
  cat > "$1/npm" <<'EOF'
#!/usr/bin/env bash
FAKE_DIR="$(cd "$(dirname "$0")" && pwd)"
case "$1" in
  view)
    [ -f "$FAKE_DIR/npm-fail" ] && exit 1
    case "$3" in
      dist-tags.latest) cat "$FAKE_DIR/latest" ;;
      dist.integrity) cat "$FAKE_DIR/integrity" ;;
      *) exit 1 ;;
    esac ;;
  pack)
    [ -f "$FAKE_DIR/npm-fail" ] && exit 1
    [ -f "$FAKE_DIR/pack-fail" ] && exit 1
    shift
    dest=""
    while [ $# -gt 0 ]; do
      case "$1" in
        --pack-destination) dest="$2"; shift 2 ;;
        *) shift ;;
      esac
    done
    [ -n "$dest" ] || exit 1
    name="$(cat "$FAKE_DIR/tarball-name" 2>/dev/null || echo demo-pkg-0.1.0.tgz)"
    printf '%s' "$(cat "$FAKE_DIR/tarball-content" 2>/dev/null || true)" > "$dest/$name"
    printf '[{"filename":"%s"}]\n' "$name"
    ;;
  *) exit 1 ;;
esac
EOF
  chmod +x "$1/npm"
}
set_fake_npm() { # <dir> <latest> <integrity> <content> [tarball-name]
  printf '%s\n' "$2" > "$1/latest"
  printf '%s\n' "$3" > "$1/integrity"
  printf '%s' "$4" > "$1/tarball-content"
  printf '%s' "${5:-demo-pkg-0.1.0.tgz}" > "$1/tarball-name"
  rm -f "$1/npm-fail" "$1/pack-fail"
}
sig512() { printf '%s' "$1" | node -e '
  const fs=require("node:fs"),c=require("node:crypto");
  const b=fs.readFileSync(0);
  process.stdout.write("sha512-"+c.createHash("sha512").update(b).digest("base64"));
'; }

make_fake_gh() { # <dir>
  mkdir -p "$1"
  cat > "$1/gh" <<'EOF'
#!/usr/bin/env bash
FAKE_DIR="$(cd "$(dirname "$0")" && pwd)"
case "$1 $2" in
  "pr view") [ -f "$FAKE_DIR/pr.json" ] && cat "$FAKE_DIR/pr.json" || exit 1 ;;
  "release view") [ -f "$FAKE_DIR/release.json" ] && cat "$FAKE_DIR/release.json" || exit 1 ;;
  *) exit 1 ;;
esac
EOF
  chmod +x "$1/gh"
}

write_cfg_commit() { # <repo> <cfg-content>
  mkdir -p "$1/.nao-fleet"
  printf '%s\n' "$2" > "$1/.nao-fleet/config.yaml"
  git -C "$1" add .nao-fleet/config.yaml
  git -C "$1" commit -qm "chore: config"
}

# ============================================================ AC1 主路径 prep
REPO_PREP="$LAB/repo-prep"
init_repo "$REPO_PREP"
git -C "$REPO_PREP" checkout -q -b feat/512-release
mkdir -p "$REPO_PREP/.nao-fleet/tasks/T950-demo"
cat > "$REPO_PREP/package.json" <<'EOF'
{"name":"demo-pkg","version":"0.5.0","private":false}
EOF
cat > "$REPO_PREP/package-lock.json" <<'EOF'
{"name":"demo-pkg","version":"0.5.0","lockfileVersion":3,"packages":{"":{"name":"demo-pkg","version":"0.5.0"}}}
EOF
cat > "$REPO_PREP/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
printf -- '- T950 · 发布夹具 · 已合并 · 2026-12-25 · tasks/T950-demo/\n' > "$REPO_PREP/.nao-fleet/task-archive.md"
cat > "$REPO_PREP/.nao-fleet/tasks/T950-demo/kickoff.md" <<'EOF'
# 开工卡 · 发布夹具

- Issue [#512]
- 分支：feat/512-release
EOF
cat > "$REPO_PREP/.nao-fleet/tasks/T950-demo/prd.md" <<'EOF'
# PRD · 发布夹具

## 七、AC

- **AC1**：prep 输出 5 节
EOF
cat > "$REPO_PREP/.nao-fleet/tasks/T950-demo/qa-verify.md" <<'EOF'
# QA 验收

- 门禁：exit=0 · PASS=42 · SKIP=0 · DEGRADE=0 · NOTE=1
EOF
cat > "$REPO_PREP/.nao-fleet/tasks/T950-demo/release-notes-v0.5.0.md" <<'EOF'
# v0.5.0

- 版本：v0.5.0 · 发布日：2026-12-25 · 状态：待核验

## 本次更新

- 新功能可用。

## 技术细节（可略过）

- 任务：T950 · 实现 workbench_notes_lint · stdout · rc=0
EOF
git -C "$REPO_PREP" add -A
git -C "$REPO_PREP" commit -qm "feat(512): prep 夹具"
git -C "$REPO_PREP" update-ref refs/remotes/origin/feat/512-release HEAD
git -C "$REPO_PREP" update-ref refs/remotes/origin/main refs/heads/main

BIN_GH="$LAB/bin-gh"
make_fake_gh "$BIN_GH"
cat > "$BIN_GH/pr.json" <<'EOF'
{"number":950,"state":"OPEN","isDraft":false,"body":"文档同步：README.md / apps/document\n\nCloses #512"}
EOF
SNAP_PREP="$(git -C "$REPO_PREP" status --porcelain)"
run_rel "$REPO_PREP" "$BIN_GH" 0 workbench release prep T950
t4_assert_eq "0" "$REL_RC" "AC1 prep T950 rc=0"
t4_assert_eq "" "$REL_ERR" "AC1 prep 正常路径 stderr 空"
for sec in "发版说明" "版本一致性" "PR 检查" "门禁数字" "归档·工作区"; do
  t4_assert_contains "$REL_OUT" "== $sec ==" "AC1 prep 固定 5 节标题可见：$sec"
done
t4_assert_contains "$REL_OUT" "- 存在：是（release-notes-v0.5.0.md）" "AC1 发版说明存在"
t4_assert_contains "$REL_OUT" "- 状态：待核验" "AC1 发版说明状态=待核验"
t4_assert_contains "$REL_OUT" "- 表格：无表格" "AC1 发版说明无表格"
t4_assert_contains "$REL_OUT" "- 标题版本：v0.5.0（与文件名一致）" "AC1 发版说明标题版本一致"
t4_assert_contains "$REL_OUT" "- 一致：package.json=0.5.0 · package-lock.json=0.5.0" "AC1 版本一致性事实"
t4_assert_contains "$REL_OUT" "- PR：#950 · OPEN" "AC1 PR 事实来自假 gh"
t4_assert_contains "$REL_OUT" "- 正文含「文档同步」：是" "AC1 PR 正文含文档同步"
t4_assert_contains "$REL_OUT" "- 正文含 Closes #n：是（#512）" "AC1 PR 正文 Closes #512"
t4_assert_contains "$REL_OUT" "exit=0 · PASS=42 · SKIP=0 · DEGRADE=0 · NOTE=1" "AC1 门禁数字与 qa-verify 一致"
t4_assert_contains "$REL_OUT" "- task-idx：已删除 T950 行" "AC1 归档 task-idx 已删行"
t4_assert_contains "$REL_OUT" "- task-archive：有归档行" "AC1 归档 task-archive 有行"
t4_assert_contains "$REL_OUT" "- 工作区：干净" "AC1 工作区干净"
t4_assert_eq "$SNAP_PREP" "$(git -C "$REPO_PREP" status --porcelain)" "AC1 prep 只读（git status 不变）"
PREP_RUN1="$REL_OUT"
run_rel "$REPO_PREP" "$BIN_GH" 0 workbench release prep T950
t4_assert_eq "$PREP_RUN1" "$REL_OUT" "AC1 prep 连跑两次逐字一致（确定性）"
t4_assert_contains "$REL_OUT" "notes 用户正文核对：✅ 无内部痕迹" "T718 AC1 整洁 notes（用户正文干净、技术细节含内部词）标 ✅ 无内部痕迹"
t4_assert_not_contains "$REL_OUT" "workbench_notes_lint" "T718 AC1 技术细节节内部词不进入核对结果"

# ---- AC1 缺项 + 离线：标缺失/未核、rc=0、不得写成通过 ----
REPO_MISS="$LAB/repo-miss"
init_repo "$REPO_MISS"
git -C "$REPO_MISS" checkout -q -b feat/951-miss
mkdir -p "$REPO_MISS/.nao-fleet/tasks/T951-miss"
cat > "$REPO_MISS/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

- T951 · 缺项夹具 · 进行中 · rd-infra · feat/951-miss · tasks/T951-miss/

## Epics

## Discussions
EOF
printf '# 技能/任务归档（layout 1）\n' > "$REPO_MISS/.nao-fleet/task-archive.md"
cat > "$REPO_MISS/.nao-fleet/tasks/T951-miss/kickoff.md" <<'EOF'
# 开工卡 · 缺项夹具

- Issue [#513]
- 分支：feat/951-miss
EOF
git -C "$REPO_MISS" add -A
git -C "$REPO_MISS" commit -qm "feat(513): 缺项夹具"
git -C "$REPO_MISS" update-ref refs/remotes/origin/feat/951-miss HEAD
git -C "$REPO_MISS" update-ref refs/remotes/origin/main refs/heads/main
run_rel "$REPO_MISS" - 1 workbench release prep T951
t4_assert_eq "0" "$REL_RC" "AC1 缺项/离线 prep rc=0（不阻断）"
t4_assert_eq "" "$REL_ERR" "AC1 缺项/离线 prep stderr 空"
for sec in "发版说明" "版本一致性" "PR 检查" "门禁数字" "归档·工作区"; do
  t4_assert_contains "$REL_OUT" "== $sec ==" "AC1 缺项/离线仍输出 5 节：$sec"
done
t4_assert_contains "$REL_OUT" "- 存在：缺失（任务目录无 release-notes-v*.md）" "AC1 缺发版说明标缺失"
t4_assert_contains "$REL_OUT" "- n/a（无 package.json / package-lock.json）" "AC1 无 package 文件标 n/a"
t4_assert_contains "$REL_OUT" "- 状态：未核（离线）" "AC1 无 gh PR 标未核（离线）"
t4_assert_contains "$REL_OUT" "- 未核（缺 qa-verify.md）" "AC1 缺 qa-verify 标未核"
t4_assert_contains "$REL_OUT" "- task-archive：缺归档行" "AC1 缺归档行"
t4_assert_contains "$REL_OUT" "- task-idx：仍存在 T951 行（未删除）" "AC1 task-idx 行仍存在"
t4_assert_not_contains "$REL_OUT" "通过" "AC1 缺项/离线输出不含「通过」"
t4_assert_not_contains "$REL_OUT" "✅" "AC1 缺项/离线输出不含 ✅"
t4_assert_not_contains "$REL_OUT" "notes 用户正文核对" "T718 AC1 无 notes 沿用既有口径（不新增核对行/不重复报）"

# ============================================================ T718 I：notes 用户正文核对（命中/行号/上限/只读/变异）
REPO_NOTES="$LAB/repo-notes"
init_repo "$REPO_NOTES"
mkdir -p "$REPO_NOTES/.nao-fleet/tasks/T952-notes"
cat > "$REPO_NOTES/.nao-fleet/task-idx.md" <<'EOF'
# 任务/Epic/讨论索引（layout 1）

## Tasks

## Epics

## Discussions
EOF
printf '# 技能/任务归档（layout 1）\n' > "$REPO_NOTES/.nao-fleet/task-archive.md"
cat > "$REPO_NOTES/.nao-fleet/tasks/T952-notes/kickoff.md" <<'EOF'
# 开工卡 · notes 夹具

- Issue [#514]
- 分支：feat/514-notes
EOF
cat > "$REPO_NOTES/.nao-fleet/tasks/T952-notes/prd.md" <<'EOF'
# PRD · notes 夹具

## 七、AC

- **AC1**：notes 用户正文核对
EOF
cat > "$REPO_NOTES/.nao-fleet/tasks/T952-notes/qa-verify.md" <<'EOF'
# QA 验收

- 门禁：exit=0 · PASS=1 · SKIP=0 · DEGRADE=0 · NOTE=0
EOF
cat > "$REPO_NOTES/.nao-fleet/tasks/T952-notes/release-notes-v0.2.0.md" <<'EOF'
# v0.2.0

- 版本：v0.2.0 · 发布日：2026-12-25 · 状态：待核验

## 本次更新

- 新功能可用（schema:1 兼容）。
- 修复任务 T999 的问题。

## ⚠️ 请留意

- 详见 .nao-fleet/x、docs/、prd.md 与 qa-verify.md 说明。

## 技术细节（可略过）

- 实现：workbench_notes_lint；内部术语 stdout、rc=0；任务 T718。
EOF
git -C "$REPO_NOTES" add -A
git -C "$REPO_NOTES" commit -qm "feat(514): notes 夹具"
SNAP_NOTES="$(git -C "$REPO_NOTES" status --porcelain)"
run_rel "$REPO_NOTES" - 1 workbench release prep T952
t4_assert_eq "0" "$REL_RC" "T718 AC1 notes 命中 prep rc=0（不阻断）"
t4_assert_eq "" "$REL_ERR" "T718 AC1 notes 命中 stderr 空"
for sec in "发版说明" "版本一致性" "PR 检查" "门禁数字" "归档·工作区"; do
  t4_assert_contains "$REL_OUT" "== $sec ==" "T718 AC1 notes 命中仍保留既有 5 节：$sec"
done
t4_assert_contains "$REL_OUT" "notes 用户正文核对：⚠️ 6 处疑似内部痕迹（L7: schema:1；L8: T999；L12: .nao-fleet/；L12: docs/；L12: qa-verify.md；…共 6 处）" "T718 AC1 notes 命中列行号 + 最多 5 条 + 总数"
t4_assert_contains "$REL_OUT" "——建议移入技术细节节（由 PM/QA 判断）" "T718 AC1 notes 命中给处置建议"
t4_assert_not_contains "$REL_OUT" "L12: prd.md" "T718 AC1 超出 5 条不展开（封顶）"
t4_assert_not_contains "$REL_OUT" "L16" "T718 AC1 技术细节节行号不报"
t4_assert_not_contains "$REL_OUT" "workbench_notes_lint" "T718 AC1 技术细节节标识不报"
t4_assert_not_contains "$REL_OUT" "stdout" "T718 AC1 技术细节节术语不报"
t4_assert_eq "$SNAP_NOTES" "$(git -C "$REPO_NOTES" status --porcelain)" "T718 AC1 notes 核对只读（git status 不变）"
NOTES_RUN1="$REL_OUT"
run_rel "$REPO_NOTES" - 1 workbench release prep T952
t4_assert_eq "$NOTES_RUN1" "$REL_OUT" "T718 AC1 notes 核对连跑两次一致（确定性）"
# 变异 1：去掉词表中的 .nao-fleet/ ⇒ 漏报（原命中断言必红）
MUT_NOTES_WORD="$LAB/mut-notes-word-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_NOTES_WORD" >/dev/null || { t4_bad "T718 变异夹具 1：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF '.nao-fleet/ .agents/ docs/ qa-verify.md' "$MUT_NOTES_WORD/fleet/lib/workbench.sh" || true)" "T718 变异锚点 1：词表单源恰 1 处"
sed -i 's|\.nao-fleet/ \.agents/|.agents/|' "$MUT_NOTES_WORD/fleet/lib/workbench.sh"
MUT_NOTES_WORD_OUT="$( cd "$REPO_NOTES" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_NOTES_WORD/nao-fleet.sh" workbench release prep T952 2>/dev/null )"
t4_assert_not_contains "$MUT_NOTES_WORD_OUT" "L12: .nao-fleet/" "T718 变异自证：去词表 .nao-fleet/ ⇒ 漏报（原断言必红）"
t4_assert_contains "$MUT_NOTES_WORD_OUT" "L7: schema:1" "T718 变异后仍报其它词（非空转）"
run_rel "$REPO_NOTES" - 1 workbench release prep T952
t4_assert_contains "$REL_OUT" "L12: .nao-fleet/" "T718 变异复位：原脚本命中复绿"
# 变异 2：误扫技术细节节 ⇒ 内部术语进入核对（原 not_contains 断言必红）
MUT_NOTES_SCOPE="$LAB/mut-notes-scope-$$"
t4_fleet_clone "$R/.agents/scripts" "$MUT_NOTES_SCOPE" >/dev/null || { t4_bad "T718 变异夹具 2：克隆 scripts 失败"; t4_exit; }
t4_assert_eq "1" "$(grep -cF 'sec = 0; next' "$MUT_NOTES_SCOPE/fleet/lib/workbench.sh" || true)" "T718 变异锚点 2：节结束判定恰 1 处"
sed -i 's/^\([[:space:]]*\)sec = 0; next$/\1sec = 1; next/' "$MUT_NOTES_SCOPE/fleet/lib/workbench.sh"
MUT_NOTES_SCOPE_OUT="$( cd "$REPO_NOTES" && env "${T4_NAO_UNSET_ARGS[@]}" "${T4_HERDR_UNSET_ARGS[@]}" \
  NAO_FLEET="$R" NAO_WORKBENCH_OFFLINE=1 bash "$MUT_NOTES_SCOPE/nao-fleet.sh" workbench release prep T952 2>/dev/null )"
t4_assert_contains "$MUT_NOTES_SCOPE_OUT" "⚠️ 10 处疑似内部痕迹" "T718 变异自证：误扫技术细节 ⇒ 命中数 6→10（原 6 处断言必红）"
run_rel "$REPO_NOTES" - 1 workbench release prep T952
t4_assert_contains "$REL_OUT" "⚠️ 6 处疑似内部痕迹" "T718 变异复位：原脚本不扫技术细节复绿（仍 6 处）"

# ============================================================ AC2 npm 形态
REPO_NPM="$LAB/repo-npm"
init_repo "$REPO_NPM"
cat > "$REPO_NPM/package.json" <<'EOF'
{"name":"demo-pkg","version":"0.1.0"}
EOF
git -C "$REPO_NPM" add package.json
git -C "$REPO_NPM" commit -qm "feat: npm 包"
BIN_NPM="$LAB/bin-npm"
make_fake_npm "$BIN_NPM"
CONTENT="tarball-bytes-123"
SIG="$(sig512 "$CONTENT")"
BYTES="$(printf '%s' "$CONTENT" | wc -c | tr -d ' ')"

set_fake_npm "$BIN_NPM" "0.1.0" "$SIG" "$CONTENT" "demo-pkg-0.1.0.tgz"
SNAP_NPM="$(git -C "$REPO_NPM" status --porcelain)"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "0" "$REL_RC" "AC2 auto⇒npm verify 0.1.0 rc=0"
t4_assert_eq "" "$REL_ERR" "AC2 npm verify 正常路径 stderr 空"
t4_assert_contains "$REL_OUT" "发布形态：npm" "AC2 auto 命中 npm 形态"
t4_assert_contains "$REL_OUT" "状态：已核验" "AC2 通过输出已核验"
t4_assert_contains "$REL_OUT" "latest=0.1.0" "AC2 回填行含 latest"
t4_assert_contains "$REL_OUT" "integrity=$SIG" "AC2 回填行含 integrity"
t4_assert_contains "$REL_OUT" "字节数=$BYTES" "AC2 回填行含字节数"
t4_assert_eq "$SNAP_NPM" "$(git -C "$REPO_NPM" status --porcelain)" "AC2 npm verify 只读（git status 不变）"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify v0.1.0
t4_assert_eq "0" "$REL_RC" "AC2 verify 接受 v 前缀"
t4_assert_contains "$REL_OUT" "状态：已核验" "AC2 v 前缀同样输出已核验"

# kind: npm 显式配置
write_cfg_commit "$REPO_NPM" $'version: 1\nrelease:\n  kind: npm'
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "0" "$REL_RC" "AC2 kind: npm 显式配置 rc=0"
t4_assert_contains "$REL_OUT" "发布形态：npm" "AC2 kind: npm 生效"

# latest 不一致 ⇒ rc=1 且不含已核验
set_fake_npm "$BIN_NPM" "0.0.9" "$SIG" "$CONTENT" "demo-pkg-0.1.0.tgz"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "1" "$REL_RC" "AC2 latest 不一致 rc=1"
t4_assert_contains "$REL_OUT" "latest=0.0.9" "AC2 latest 不一致输出实测值"
t4_assert_contains "$REL_OUT" "不通过" "AC2 latest 不一致标不通过"
t4_assert_not_contains "$REL_OUT" "已核验" "AC2 latest 不一致不含已核验"

# integrity 不一致 ⇒ rc=1 且不含已核验
set_fake_npm "$BIN_NPM" "0.1.0" "sha512-WRONG==" "$CONTENT" "demo-pkg-0.1.0.tgz"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "1" "$REL_RC" "AC2 integrity 不一致 rc=1"
t4_assert_contains "$REL_OUT" "不通过（integrity 与本地 tarball 不一致）" "AC2 integrity 不一致标不通过"
t4_assert_not_contains "$REL_OUT" "已核验" "AC2 integrity 不一致不含已核验"

# npm view 失败（无网络/无 npm）⇒ rc=2 未核 且不含已核验
set_fake_npm "$BIN_NPM" "0.1.0" "$SIG" "$CONTENT" "demo-pkg-0.1.0.tgz"
: > "$BIN_NPM/npm-fail"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "2" "$REL_RC" "AC2 npm view 失败 rc=2"
t4_assert_contains "$REL_OUT" "未核" "AC2 npm view 失败标未核"
t4_assert_not_contains "$REL_OUT" "已核验" "AC2 npm view 失败不含已核验"

# npm pack 失败 ⇒ rc=2 未核 且不含已核验
rm -f "$BIN_NPM/npm-fail"
: > "$BIN_NPM/pack-fail"
run_rel "$REPO_NPM" "$BIN_NPM" 0 workbench release verify 0.1.0
t4_assert_eq "2" "$REL_RC" "AC2 npm pack 失败 rc=2"
t4_assert_contains "$REL_OUT" "未核（npm pack 失败）" "AC2 npm pack 失败标未核"
t4_assert_not_contains "$REL_OUT" "已核验" "AC2 npm pack 失败不含已核验"

# ============================================================ AC3 tag / none / custom
REPO_TAG="$LAB/repo-tag"
init_repo "$REPO_TAG"
git -C "$REPO_TAG" tag v1.0.0
git -C "$REPO_TAG" checkout -q -b side
printf 'side\n' > "$REPO_TAG/side.txt"
git -C "$REPO_TAG" add side.txt
git -C "$REPO_TAG" commit -qm "side commit"
git -C "$REPO_TAG" tag v2.0.0
git -C "$REPO_TAG" checkout -q main
SNAP_TAG="$(git -C "$REPO_TAG" status --porcelain)"
run_rel "$REPO_TAG" - 1 workbench release verify 1.0.0
t4_assert_eq "0" "$REL_RC" "AC3 tag 在 main 上（gh 离线）rc=0"
t4_assert_contains "$REL_OUT" "发布形态：tag" "AC3 auto 无发布包 ⇒ tag"
t4_assert_contains "$REL_OUT" "状态：已核验" "AC3 tag 通过输出已核验"
t4_assert_contains "$REL_OUT" "tag=v1.0.0" "AC3 回填行含 tag"
t4_assert_contains "$REL_OUT" "未核（离线）" "AC3 gh 离线如实标未核"
t4_assert_eq "$SNAP_TAG" "$(git -C "$REPO_TAG" status --porcelain)" "AC3 tag verify 只读"

# gh 在线：标题裸版本 + 非 draft ⇒ rc=0
BIN_GHREL="$LAB/bin-ghrel"
make_fake_gh "$BIN_GHREL"
printf '%s\n' '{"title":"v1.0.0","isDraft":false}' > "$BIN_GHREL/release.json"
run_rel "$REPO_TAG" "$BIN_GHREL" 0 workbench release verify v1.0.0
t4_assert_eq "0" "$REL_RC" "AC3 tag + gh 标题裸版本非 draft rc=0"
t4_assert_contains "$REL_OUT" "状态：已核验" "AC3 gh 在线通过输出已核验"

# gh 在线：标题非裸 ⇒ rc=1 不含已核验
printf '%s\n' '{"title":"v1.0.0 发布说明","isDraft":false}' > "$BIN_GHREL/release.json"
run_rel "$REPO_TAG" "$BIN_GHREL" 0 workbench release verify 1.0.0
t4_assert_eq "1" "$REL_RC" "AC3 gh Release 标题非裸版本 rc=1"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 标题非裸不含已核验"

# gh 在线：draft ⇒ rc=1 不含已核验
printf '%s\n' '{"title":"v1.0.0","isDraft":true}' > "$BIN_GHREL/release.json"
run_rel "$REPO_TAG" "$BIN_GHREL" 0 workbench release verify 1.0.0
t4_assert_eq "1" "$REL_RC" "AC3 gh Release draft rc=1"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 draft 不含已核验"

# tag 不存在 / 非 main 祖先 ⇒ rc=1 不含已核验
run_rel "$REPO_TAG" - 1 workbench release verify 9.9.9
t4_assert_eq "1" "$REL_RC" "AC3 tag 不存在 rc=1"
t4_assert_contains "$REL_OUT" "不通过（tag 不存在）" "AC3 tag 不存在标不通过"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 tag 不存在不含已核验"
run_rel "$REPO_TAG" - 1 workbench release verify 2.0.0
t4_assert_eq "1" "$REL_RC" "AC3 tag 非 main 祖先 rc=1"
t4_assert_contains "$REL_OUT" "不通过（tag 不是 main 的祖先）" "AC3 非 main 祖先标不通过"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 非 main 祖先不含已核验"

# auto：package.json 为 private ⇒ tag（不判 npm）
REPO_TAGP="$LAB/repo-tagp"
init_repo "$REPO_TAGP"
cat > "$REPO_TAGP/package.json" <<'EOF'
{"name":"demo-private","version":"1.0.0","private":true}
EOF
git -C "$REPO_TAGP" add package.json
git -C "$REPO_TAGP" commit -qm "chore: private package"
git -C "$REPO_TAGP" tag v1.0.0
run_rel "$REPO_TAGP" - 1 workbench release verify 1.0.0
t4_assert_eq "0" "$REL_RC" "AC3 private 包 auto 走 tag rc=0"
t4_assert_contains "$REL_OUT" "发布形态：tag" "AC3 private 包 auto 判为 tag"

# kind: none ⇒ 不适用 rc=0（不输出已核验）
REPO_NONE="$LAB/repo-none"
init_repo "$REPO_NONE"
write_cfg_commit "$REPO_NONE" $'version: 1\nrelease:\n  kind: none'
run_rel "$REPO_NONE" - 1 workbench release verify 0.1.0
t4_assert_eq "0" "$REL_RC" "AC3 kind: none rc=0"
t4_assert_contains "$REL_OUT" "不适用" "AC3 kind: none 输出不适用"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 kind: none 不输出已核验"

# kind: custom 三态
REPO_CUSTOM="$LAB/repo-custom"
init_repo "$REPO_CUSTOM"
write_cfg_commit "$REPO_CUSTOM" $'version: 1\nrelease:\n  kind: custom\n  verify: "true"'
run_rel "$REPO_CUSTOM" - 1 workbench release verify 0.1.0
t4_assert_eq "0" "$REL_RC" "AC3 custom verify rc=0 通过"
t4_assert_contains "$REL_OUT" "状态：已核验" "AC3 custom 通过输出回填行"
t4_assert_contains "$REL_OUT" "形态=custom" "AC3 custom 回填行含形态"

: > "$REPO_CUSTOM/.nao-fleet/config.yaml"
write_cfg_commit "$REPO_CUSTOM" $'version: 1\nrelease:\n  kind: custom\n  verify: "bash -c \'echo 已核验; exit 3\'"'
SNAP_CUSTOM="$(git -C "$REPO_CUSTOM" status --porcelain)"
run_rel "$REPO_CUSTOM" - 1 workbench release verify 0.1.0
t4_assert_eq "1" "$REL_RC" "AC3 custom 命令 rc≠0 不通过"
t4_assert_contains "$REL_OUT" "verify 命令 rc=3" "AC3 custom 失败点名 rc"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 custom 失败不输出命令里的已核验（变异自证）"
t4_assert_eq "$SNAP_CUSTOM" "$(git -C "$REPO_CUSTOM" status --porcelain)" "AC3 custom 只读"

write_cfg_commit "$REPO_CUSTOM" $'version: 1\nrelease:\n  kind: custom'
run_rel "$REPO_CUSTOM" - 1 workbench release verify 0.1.0
t4_assert_eq "2" "$REL_RC" "AC3 custom 缺 verify ⇒ rc=2"
t4_assert_contains "$REL_OUT" "未核（缺 release.verify 命令）" "AC3 custom 缺 verify 标未核"
t4_assert_not_contains "$REL_OUT" "已核验" "AC3 custom 缺 verify 不含已核验"

# ============================================================ AC4 config 非法值 fail loud
REPO_BADCFG="$LAB/repo-badcfg"
init_repo "$REPO_BADCFG"
mkdir -p "$REPO_BADCFG/.nao-fleet"
printf 'version: 1\nrelease:\n  kind: bogus\n' > "$REPO_BADCFG/.nao-fleet/config.yaml"
run_rel "$REPO_BADCFG" - 1 workbench release verify 0.1.0
t4_assert_ne "0" "$REL_RC" "AC4 非法 kind ⇒ rc≠0（fail loud）"
t4_assert_contains "$REL_ERR" ".nao-fleet/config.yaml:3:" "AC4 非法 kind 点名 文件:行"
t4_assert_contains "$REL_ERR" "release.kind 非法值: bogus" "AC4 非法 kind 点名字段与值"
t4_assert_not_contains "$REL_OUT" "已核验" "AC4 非法 kind 时 stdout 不含已核验"
run_rel "$REPO_BADCFG" - 1 workbench stale
t4_assert_ne "0" "$REL_RC" "AC4 其他读取 config 的命令同样 fail loud"
t4_assert_contains "$REL_ERR" "release.kind" "AC4 其他命令 stderr 同样点名字段"

printf 'version: 1\nrelease:\n  kind: NPM\n' > "$REPO_BADCFG/.nao-fleet/config.yaml"
run_rel "$REPO_BADCFG" - 1 workbench release verify 0.1.0
t4_assert_ne "0" "$REL_RC" "AC4 大小写非法值 kind: NPM ⇒ rc≠0"
t4_assert_contains "$REL_ERR" "release.kind 非法值: NPM" "AC4 点名非法值 NPM"

# ============================================================ AC5 帮助 / 用法错误 / 文档
run_rel "$REPO_NPM" - 1 workbench -h
t4_assert_eq "0" "$REL_RC" "AC5 workbench -h rc=0"
t4_assert_contains "$REL_OUT" "nao-fleet.sh workbench release prep <任务号>" "AC5 -h 可见 release prep 用法"
t4_assert_contains "$REL_OUT" "nao-fleet.sh workbench release verify <版本号>" "AC5 -h 可见 release verify 用法"
t4_assert_contains "$REL_OUT" "rc=2" "AC5 -h 含 rc 说明"

run_rel "$REPO_NPM" - 1 workbench release
t4_assert_eq "2" "$REL_RC" "AC5 release 缺子模式 ⇒ rc=2"
t4_assert_contains "$REL_ERR" "需要子模式" "AC5 release 缺子模式 stderr 提示"
run_rel "$REPO_NPM" - 1 workbench release prep
t4_assert_eq "2" "$REL_RC" "AC5 release prep 缺任务号 ⇒ rc=2"
run_rel "$REPO_NPM" - 1 workbench release verify
t4_assert_eq "2" "$REL_RC" "AC5 release verify 缺版本号 ⇒ rc=2"
run_rel "$REPO_NPM" - 1 workbench release verify abc
t4_assert_eq "2" "$REL_RC" "AC5 release verify 非法版本号 ⇒ rc=2"
t4_assert_contains "$REL_ERR" "版本号非法" "AC5 非法版本号 stderr 提示"
run_rel "$REPO_NPM" - 1 workbench release prep T1 extra
t4_assert_eq "2" "$REL_RC" "AC5 release prep 多余参数 ⇒ rc=2"
run_rel "$REPO_NPM" - 1 workbench release bogus T1
t4_assert_eq "2" "$REL_RC" "AC5 release 未知子模式 ⇒ rc=2"
t4_assert_contains "$REL_ERR" "未知 workbench release 子模式" "AC5 未知子模式 stderr 点名"

PMOPS="$R/.agents/skills/pm-operations.md"
t4_assert_eq "1" "$(grep -cF '用户侧视角原则' "$PMOPS" || true)" "AC5 pm-operations 含用户侧视角原则 1 条"
t4_assert_contains "$(cat "$PMOPS")" "workbench release prep" "AC5 pm-operations 含 workbench release 指针"
FC="$R/apps/document/content/advanced/fleet-config.md"
t4_assert_contains "$(cat "$FC")" "release:" "AC5 fleet-config 含 release 配置"
t4_assert_contains "$(cat "$FC")" "kind: custom" "AC5 fleet-config 含 custom 形态示例"
t4_assert_contains "$(cat "$FC")" "kind: tag" "AC5 fleet-config 含 tag 形态示例"
t4_assert_contains "$(cat "$FC")" "kind: npm" "AC5 fleet-config 含 npm 形态示例"
RT="$R/apps/document/content/advanced/05-task-runtime.md"
t4_assert_contains "$(cat "$RT")" "workbench release prep" "AC5 05-task-runtime 含 release prep 用法"
t4_assert_contains "$(cat "$RT")" "workbench release verify" "AC5 05-task-runtime 含 release verify 用法"
t4_assert_contains "$(cat "$R/README.md")" "workbench release verify" "AC5 README 含 release verify 命令说明"
t4_assert_contains "$(cat "$R/.agents/templates/nao-fleet/config.yaml.example")" "release:" "AC5 配置模板含 release 示例"

t4_exit
