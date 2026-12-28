#!/usr/bin/env bash
# =============================================================================
# fleet/lib/workbench.sh — T698 · PM 工作台命令（只读验收汇总 + 生命周期巡检）
#
#   `nao-fleet.sh workbench acceptance <任务号> [--json]`：固定 7 节检查表 + 可粘贴验收评论草稿；
#     --json 输出单对象机读 JSON（schema:1，与文本版同事实）。
#   `nao-fleet.sh workbench stale [--all]`：本地台账/任务/分支 + 在线 gh 巡检（离线降级为「未核」）；
#     --all 按调用方仓根联动仓清单逐仓只读聚合本地 stale。
#   `nao-fleet.sh workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色]`：只读草稿（只 stdout）。
#   `nao-fleet.sh workbench draft release-notes <任务号> <X.Y.Z>`：发版说明草稿（只读 stdout）。
#   `nao-fleet.sh workbench draft feedback [<任务号>]`：机制反馈 Issue 正文草稿（只读 stdout，对齐机制模板）。
#   `nao-fleet.sh workbench release prep|verify ...`：发布前核对（含 notes 用户正文核对）/ 发布后核验。
#
# 红线（PRD §五）：
#   · 纯 stdout 只读：不写文件、不调 gh 写操作、不发评论、不合并、不关单、不打 tag。
#   · 未核不阻断：无 gh / 未认证 / 超时 / 缺文件 ⇒ 对应项标「未核（原因）」或「无记录」，
#     其它项照出，rc=0；绝不把未核写成 ✅/通过。
#   · 用法错误（未知子模式 / acceptance 缺任务号）⇒ stderr 提示 + rc=2。
#   · 输出确定性：固定节顺序、条目按任务号/原因排序；不依赖网络/全局变量。
# =============================================================================

# gh 可用性（离线开关供夹具控制；真实无 gh 上自然降级）
workbench_gh_ok() {
  case "${NAO_WORKBENCH_OFFLINE:-}" in
    1|[Tt][Rr][Uu][Ee]|[Yy][Ee][Ss]|on) return 1 ;;
  esac
  command -v gh >/dev/null 2>&1 || return 1
  return 0
}

# gh 只读调用（有 timeout 则加 10s 上限；失败由调用方标未核）
workbench_gh() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 10s gh "$@"
  else
    gh "$@"
  fi
}

# 任务目录：先查 task-idx / task-archive 登记目录，再回退唯一 glob
workbench_task_dir() { # <任务号> → 目录路径（stdout；找不到返回 1）
  local id="$1" root path="" f d
  root="$(tasks_index_root)"
  if [[ -r "$root/task-idx.md" ]]; then
    path="$(tasks_index_parse "$root/task-idx.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $7; exit }')"
  fi
  if [[ -z "$path" && -r "$root/task-archive.md" ]]; then
    path="$(tasks_index_parse_archive "$root/task-archive.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $6; exit }')"
  fi
  if [[ -n "$path" ]]; then
    printf '%s\n' "$root/${path%/}"
    return 0
  fi
  shopt -s nullglob
  local -a cands=("$root/tasks/${id}"-*/)
  shopt -u nullglob
  if (( ${#cands[@]} == 1 )); then
    printf '%s\n' "${cands[0]%/}"
    return 0
  fi
  return 1
}

# 任务分支：台账分支列 → 任务目录内 feat/... → 本地/远端含任务号的 ref；不猜当前分支
workbench_task_branch() { # <任务号> → 分支名（stdout；找不到返回 1）
  local id="$1" num root br dir
  num="${id#T}"
  root="$(tasks_index_root)"
  if [[ -r "$root/task-idx.md" ]]; then
    br="$(tasks_index_parse "$root/task-idx.md" 2>/dev/null | awk -F'\t' -v id="$id" '$3 == id { print $6; exit }')"
    if [[ -n "$br" && "$br" != "—" ]]; then
      printf '%s\n' "$br"
      return 0
    fi
  fi
  if dir="$(workbench_task_dir "$id" 2>/dev/null)" && [[ -d "$dir" ]]; then
    br="$(grep -rhoE 'feat/[A-Za-z0-9._/-]+' "$dir" 2>/dev/null | head -1 || true)"
    if [[ -n "$br" ]]; then
      printf '%s\n' "${br%/}"
      return 0
    fi
  fi
  command -v git >/dev/null 2>&1 || return 1
  br="$(git for-each-ref --format='%(refname:short)' refs/heads refs/remotes/origin 2>/dev/null \
    | sed 's#^origin/##' \
    | grep -E "(^|[-/])(${id}|${num})([-/]|$)" | head -1 || true)"
  if [[ -n "$br" ]]; then
    printf '%s\n' "$br"
    return 0
  fi
  return 1
}

# 任务关联 Issue：任务目录 markdown 的 `Issue #N` / `Issue [#N]` → 分支 `feat/<issue>-...`
workbench_task_issue() { # <任务号> → 纯数字 Issue 号（stdout；找不到返回 1）
  local id="$1" dir n br
  if dir="$(workbench_task_dir "$id" 2>/dev/null)" && [[ -d "$dir" ]]; then
    n="$(grep -rhoEi 'Issue[[:space:]]*\[?#[0-9]+' "$dir"/*.md 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
    if [[ -n "$n" ]]; then
      printf '%s\n' "$n"
      return 0
    fi
  fi
  if br="$(workbench_task_branch "$id" 2>/dev/null)"; then
    n="$(printf '%s\n' "$br" | sed -nE 's#^feat/([0-9]+)(-|$).*#\1#p')"
    if [[ -n "$n" ]]; then
      printf '%s\n' "$n"
      return 0
    fi
  fi
  return 1
}

# workflow 声明：任务目录 workflow.txt（单行类型名，trim 空白/空行；忽略 CR）
# → STATUS<US>TYPE<US>ARTIFACTS<US>GATES
#   STATUS=ok（合法类型，来自 workflows.yaml 含 overlay）/ undeclared（缺失或空白）/ unknown（未知类型）
workbench_workflow_info() { # <任务目录>
  local dir="${1-}" f line val="" n=0 rows kind t k v
  f="$dir/workflow.txt"
  if [[ -z "$dir" || ! -f "$f" ]]; then
    printf 'undeclared\x1f\x1f\x1f\x1f\n'; return 0
  fi
  if [[ ! -r "$f" ]]; then
    printf 'unknown\x1f（workflow.txt 不可读）\x1f\x1f\n'; return 0
  fi
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    line="$(printf '%s' "$line" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [[ -z "$line" ]] && continue
    if (( n == 0 )); then val="$line"; else val="$val/$line"; fi
    n=$((n + 1))
  done < "$f"
  if (( n == 0 )); then
    printf 'undeclared\x1f\x1f\x1f\x1f\n'; return 0
  fi
  rows="$(workflow_effective_rows 2>/dev/null || true)"
  local found=0 artifacts="" gates=""
  while IFS=$'\t' read -r kind t k v; do
    [[ "$kind" == "TYPE" && "$t" == "$val" ]] || continue
    found=1
    case "$k" in
      artifacts) artifacts="$v" ;;
      gates) gates="$v" ;;
    esac
  done <<< "$rows"
  if (( found )); then
    printf 'ok\x1f%s\x1f%s\x1f%s\n' "$val" "$artifacts" "$gates"
  else
    printf 'unknown\x1f%s\x1f\x1f\n' "$val"
  fi
  return 0
}

# QA 门禁 canonical「门禁结果」行（仅 qa-verify.md；只读）
# → key<US>value<US>line<US>raw 行（固定四类 gate，首行命中、重复取首、未知键忽略、无 key=val 不算）
workbench_gates_canonical_parse() { # <qa-verify.md>
  local qaf="${1-}" line rest normalized out seg key val raw ln=0 any=0
  local -A seen=()
  [[ -n "$qaf" && -r "$qaf" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    ln=$((ln + 1))
    line="${line%$'\r'}"
    [[ "$line" =~ ^[[:space:]]*([-*][[:space:]]+)?门禁结果(：|:)[[:space:]]*(.*)$ ]] || continue
    rest="${BASH_REMATCH[3]}"
    normalized="$(printf '%s' "$rest" | sed 's/[·,，;；]/\n/g')"
    any=0
    out=""
    while IFS= read -r seg || [[ -n "$seg" ]]; do
      seg="${seg#"${seg%%[![:space:]]*}"}"
      seg="${seg%"${seg##*[![:space:]]}"}"
      [[ -n "$seg" ]] || continue
      [[ "$seg" =~ ^([A-Za-z][A-Za-z0-9-]*)[[:space:]]*=[[:space:]]*([^[:space:]=]+)$ ]] || continue
      key="${BASH_REMATCH[1],,}"
      val="${BASH_REMATCH[2]}"
      raw="$seg"
      any=1
      case "$key" in
        check|docs-build|repro|regression-test) ;;
        *) continue ;;
      esac
      [[ -n "${seen[$key]:-}" ]] && continue
      seen[$key]=1
      out+="$key"$'\x1f'"$val"$'\x1f'"$ln"$'\x1f'"$raw"$'\n'
    done <<< "$normalized"
    if (( any )); then
      printf '%s' "$out"
      return 0
    fi
  done < "$qaf"
  return 0
}

# 逐 gate 评估（canonical 优先；缺失/非四类回退既有启发式）
# → gate<US>text<US>status<US>value<US>source<US>file<US>line<US>raw
workbench_gates_eval() { # <任务目录> <gates 逗号列表>
  local dir="${1-}" gates="${2-}" qaf="" g st status value source file line raw val vlow
  local pat vals v any0 anybad f nf hit ck cv cl cr
  local -a arr=()
  local -A C_VAL=() C_LINE=() C_RAW=() seen=()
  qaf=""; [[ -n "$dir" ]] && qaf="$dir/qa-verify.md"
  while IFS=$'\x1f' read -r ck cv cl cr; do
    [[ -n "$ck" ]] || continue
    C_VAL["$ck"]="$cv"; C_LINE["$ck"]="$cl"; C_RAW["$ck"]="$cr"
  done < <(workbench_gates_canonical_parse "$qaf")
  IFS=',' read -ra arr <<< "$gates"
  for g in "${arr[@]}"; do
    g="$(printf '%s' "$g" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    [[ -n "$g" ]] || continue
    # 1) canonical 优先（仅四类可机读 gate；命中即不回退启发式）
    if [[ -n "${C_VAL[$g]:-}" ]]; then
      val="${C_VAL[$g]}"; value=""
      if [[ "$val" =~ ^[0-9]+$ ]]; then
        value=$((10#$val))
        if (( value == 0 )); then st="✅"; status="ok"; else st="❌"; status="fail"; fi
      else
        vlow="${val,,}"
        case "$vlow" in
          na|n-a|未跑|未适用) st="未核（未跑）"; status="not_run" ;;
          *) st="未核（格式无效）"; status="invalid" ;;
        esac
      fi
      source="canonical"; file="qa-verify.md"; line="${C_LINE[$g]}"; raw="${C_RAW[$g]}"
      printf '%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\n' \
        "$g" "$st" "$status" "$value" "$source" "$file" "$line" "$raw"
      continue
    fi
    # 2) 既有启发式（无 canonical 项时回退）
    st="未核（人工）"; status="unverified"; value=""; source="none"; file=""; line=""; raw=""
    case "$g" in
      qa-verify.md)
        if [[ -n "$dir" && -r "$qaf" ]]; then st="✅"; status="ok"; source="heuristic"; file="qa-verify.md"
        else st="❌"; status="missing"; source="heuristic"; file="qa-verify.md"; fi ;;
      repro)
        st="❌"; status="missing"; source="heuristic"
        if [[ -n "$dir" ]]; then
          for f in "$dir"/repro.*; do
            if [[ -f "$f" ]]; then st="✅"; status="ok"; source="heuristic"; file="$(basename "$f")"; break; fi
          done
        fi ;;
      check|docs-build)
        if [[ -n "$dir" && -r "$qaf" ]]; then
          if [[ "$g" == "check" ]]; then
            pat='(^|[^A-Za-z0-9_-])check([^A-Za-z0-9_-]|$)'
          else
            pat='(^|[^A-Za-z0-9_-])(docs-build|build)([^A-Za-z0-9_-]|$)'
          fi
          vals="$(grep -iE "$pat" "$qaf" 2>/dev/null | grep -ioE '(exit|rc)[[:space:]]*[=:]?[[:space:]]*[0-9]+' | grep -oE '[0-9]+$' || true)"
          if [[ -n "$vals" ]]; then
            any0=0; anybad=0
            while IFS= read -r v; do
              [[ -n "$v" ]] || continue
              if [[ "$v" == "0" ]]; then any0=1; else anybad=1; fi
            done <<< "$vals"
            if (( anybad )); then st="❌"; status="fail"; elif (( any0 )); then st="✅"; status="ok"; fi
            source="heuristic"; file="qa-verify.md"
          fi
        fi ;;
      regression-test)
        if [[ -n "$dir" && -r "$qaf" ]] && grep -qiE '回归|regression' "$qaf" 2>/dev/null; then
          st="✅"; status="ok"; source="heuristic"; file="qa-verify.md"
        fi ;;
      options-and-tradeoffs|recommendation|open-questions)
        nf=""; hit=0
        [[ -n "$dir" ]] && nf="$dir/notes.md"
        if [[ -n "$nf" && -r "$nf" ]]; then
          case "$g" in
            options-and-tradeoffs) grep -qiE '选项|options' "$nf" 2>/dev/null && hit=1 ;;
            recommendation) grep -qiE '倾向|推荐|决策|recommendation' "$nf" 2>/dev/null && hit=1 ;;
            open-questions) grep -qiE '未决|待决|open[[:space:]]+questions' "$nf" 2>/dev/null && hit=1 ;;
          esac
        fi
        if (( hit )); then st="✅"; status="ok"; source="heuristic"; file="notes.md"; fi ;;
      *) ;;
    esac
    printf '%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\n' \
      "$g" "$st" "$status" "$value" "$source" "$file" "$line" "$raw"
  done
}

workbench_gates_line() { # <任务目录> <gates 逗号列表> → gates：逐项可核状态（只读，不执行门禁）
  local dir="${1-}" gates="${2-}" g t status value source file line raw out=""
  while IFS=$'\x1f' read -r g t status value source file line raw; do
    [[ -n "$g" ]] || continue
    out="${out:+$out · }$g $t"
  done < <(workbench_gates_eval "$dir" "$gates")
  printf 'gates：%s\n' "$out"
}

# 讨论目录 artifacts（acceptance D<n> 与 stale 共用同一份规则，只读）
workbench_discussion_artifacts() { # <讨论目录> → `<文件名>\t<状态>` 行（notes.md / research.md）
  local ddir="${1-}" a
  for a in notes.md research.md; do
    if [[ -f "$ddir/$a" ]]; then
      printf '%s\t%s\n' "$a" "✅ 存在"
    else
      printf '%s\t%s\n' "$a" "❌ 缺失"
    fi
  done
}

# 讨论 iteration 三 gate（与 acceptance D<n> 同源：固定三 gate + workbench_gates_line）
workbench_discussion_gates_line() { # <讨论目录> → gates 行
  workbench_gates_line "${1-}" "options-and-tradeoffs,recommendation,open-questions"
}

# QA 证据提交：解析 qa-verify.md 记录的提交 hash 并与当前 HEAD 比对（只读，不改 rc）
# → STATUS<US>SHA<US>HEAD<US>CHANGED(<RS> 分隔)<US>TOTAL<US>NOTE<US>LINE
#   status: ok / stale_docs / stale_code / not_comparable / unrecorded / unknown / no_record
workbench_qa_evidence() { # <任务目录>
  local dir="${1-}" qaf sha_raw="" sha="" head="" status="" changed_join="" total=0 note="" line=""
  local f is_git=0 any_code=0 any_doc=0 sample_str="" i=0 rs=$'\x1e'
  local -a changed_arr=()
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    printf 'no_record\x1f\x1f\x1f\x1f0\x1f无记录（任务目录不存在）\x1f证据提交：无记录（任务目录不存在）\n'
    return 0
  fi
  qaf="$dir/qa-verify.md"
  if [[ ! -r "$qaf" ]]; then
    printf 'no_record\x1f\x1f\x1f\x1f0\x1f无记录（缺 qa-verify.md）\x1f证据提交：无记录（缺 qa-verify.md）\n'
    return 0
  fi
  # 1) 「被测…提交 `<hex7-40>`」优先
  sha_raw="$(grep -E '被测.*提交' "$qaf" 2>/dev/null | head -1 | sed -nE 's/.*提交[^0-9A-Fa-f]*`?([0-9A-Fa-f]{7,40})`?([^0-9A-Fa-f].*|$).*/\1/p' | head -1)"
  # 2) 独立 `HEAD=<hex7-40>`（允许反引号/空白/：/=）
  if [[ -z "$sha_raw" ]]; then
    sha_raw="$(grep -oE 'HEAD[[:space:]]*[=:：][[:space:]]*`?[0-9A-Fa-f]{7,40}`?([^0-9A-Fa-f]|$)' "$qaf" 2>/dev/null | head -1 | grep -oE '[0-9A-Fa-f]{7,40}' | head -1)"
  fi
  # 3) 其它含「提交」的行（`- 提交：`abc1234`` 等）
  if [[ -z "$sha_raw" ]]; then
    sha_raw="$(grep -E '提交' "$qaf" 2>/dev/null | head -1 | sed -nE 's/.*提交[^0-9A-Fa-f]*`?([0-9A-Fa-f]{7,40})`?([^0-9A-Fa-f].*|$).*/\1/p' | head -1)"
  fi
  if git rev-parse --git-dir >/dev/null 2>&1; then
    is_git=1
    head="$(git rev-parse HEAD 2>/dev/null || true)"
  fi
  if [[ -z "$sha_raw" ]]; then
    status="unrecorded"; note="未记录（人工核）"; line="证据提交：未记录（人工核）"
  elif (( ! is_git )); then
    status="unknown"; note="未核（非 git 仓）"; line="证据提交：未核（非 git/无法解析）"
  elif [[ -z "$head" ]]; then
    status="unknown"; note="未核（无法解析 HEAD）"; line="证据提交：未核（非 git/无法解析）"
  elif ! sha="$(git rev-parse --verify "${sha_raw}^{commit}" 2>/dev/null)"; then
    sha=""; status="unknown"; note="未核（无法解析提交 ${sha_raw}）"; line="证据提交：未核（非 git/无法解析）"
  elif [[ "$sha" == "$head" ]]; then
    status="ok"; note="✅ 一致（证据提交 = 当前 HEAD ${sha:0:7}）"; line="证据提交：✅ 一致"
  elif ! git merge-base --is-ancestor "$sha" "$head" >/dev/null 2>&1; then
    status="not_comparable"; note="⚠️ 证据不可比（需人工：${sha_raw} 不是当前 HEAD 祖先）"; line="证据提交：⚠️ 证据不可比（需人工）"
  else
    local changed=""
    changed="$(git diff --name-only "$sha"..HEAD 2>/dev/null || true)"
    while IFS= read -r f; do
      [[ -n "$f" ]] || continue
      changed_arr+=("$f")
      case "$f" in
        .nao-fleet/*|docs/*|*.md) any_doc=1 ;;
        *) any_code=1 ;;
      esac
    done <<< "$changed"
    total="${#changed_arr[@]}"
    for f in "${changed_arr[@]}"; do
      (( i < 3 )) || break
      sample_str+="${sample_str:+、}${f}"
      i=$((i + 1))
    done
    (( total > 3 )) && sample_str+=" 等"
    for f in "${changed_arr[@]}"; do
      changed_join+="${changed_join:+$rs}${f}"
    done
    if (( total == 0 )); then
      status="not_comparable"; note="⚠️ 证据不可比（需人工：提交不同但无文件差异）"; line="证据提交：⚠️ 证据不可比（需人工）"
    elif (( any_code )); then
      status="stale_code"; note="⚠️ 证据过期（代码等变更 ×${total} 文件，需 QA 复验：${sample_str}）"
      line="证据提交：${note}"
    else
      status="stale_docs"; note="⚠️ 证据过期（仅文档/台账变更 ×${total} 文件：${sample_str}）"
      line="证据提交：${note}"
    fi
  fi
  printf '%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\x1f%s\n' \
    "$status" "$sha" "$head" "$changed_join" "$total" "$note" "$line"
}

# acceptance --json：单对象机读输出（stdout 只有 JSON；事实来自与文本同一次计算）
workbench_acceptance_json() { # 位置参数固定顺序见下（41 项）
  node -e '
const g = (i) => (process.argv[i + 1] === undefined ? "" : process.argv[i + 1]);
const splitLines = (t) => (t === "" ? [] : t.split("\n"));
const artifacts = splitLines(g(28)).map((l) => {
  const p = l.indexOf("\t");
  const name = p < 0 ? l : l.slice(0, p);
  const status = p < 0 ? "" : l.slice(p + 1);
  return { name, status, present: status.indexOf("✅") === 0 };
});
const gatesText = g(29);
const gatesBody = gatesText.replace(/^gates：/, "");
const gates = gatesBody === "" ? [] : gatesBody.split(" · ").filter(Boolean).map((p) => {
  const i = p.lastIndexOf(" ");
  return i < 0 ? { name: p, status: "" } : { name: p.slice(0, i), status: p.slice(i + 1) };
});
const gatesEvidenceRaw = g(40);
const gates_evidence = {};
if (gatesEvidenceRaw !== "") {
  for (const l of gatesEvidenceRaw.split("\n")) {
    if (l === "") continue;
    const p = l.split("\x1f");
    const name = p[0];
    if (!name) continue;
    const valRaw = p[3] === undefined ? "" : p[3];
    const lineRaw = p[6] === undefined ? "" : p[6];
    const fileRaw = p[5] === undefined ? "" : p[5];
    const rawRaw = p[7] === undefined ? "" : p[7];
    gates_evidence[name] = {
      status: p[2] || "",
      value: valRaw === "" ? null : (/^-?[0-9]+$/.test(valRaw) ? Number(valRaw) : valRaw),
      source: p[4] || "",
      file: fileRaw === "" ? null : fileRaw,
      line: lineRaw === "" ? null : Number(lineRaw),
      raw: rawRaw === "" ? null : rawRaw
    };
  }
}
const acLines = splitLines(g(23));
const acs = acLines.map((l) => {
  const m = l.match(/^- (AC[^：:]+)[：:](.*)$/);
  if (m) return { id: m[1].trim(), text: m[2].trim() };
  return { id: "", text: l.replace(/^- /, "") };
});
const usageSummary = g(25);
const um = usageSummary.match(/calls=([0-9]+) · token=([0-9]+) · cost=([0-9.]+) USD/);
const usage = { summary: usageSummary, line: usageSummary };
if (um) { usage.calls = Number(um[1]); usage.tokens = Number(um[2]); usage.cost = Number(um[3]); }
else if (/^未核/.test(usageSummary)) usage.state = usageSummary;
else if (usageSummary === "无记录") usage.state = "无记录";
const prNumber = g(5);
const pr = {
  number: prNumber === "" ? null : (/^[0-9]+$/.test(prNumber) ? Number(prNumber) : prNumber),
  state: g(1), draft: g(2), mergeable: g(3), closes: g(4), summary: g(6),
  lines: [
    `- 状态：${g(1)}`,
    `- Draft：${g(2)}`,
    `- 可合并：${g(3)}`,
    `- 正文含 Closes #n：${g(4)}`
  ]
};
const branch = {
  current: g(7), task_branch: g(8), unpushed: g(9), workspace: g(10), summary: g(11),
  lines: [
    `- 当前分支：${g(7) || "—"}`,
    `- 任务分支：${g(8) || "—"}`,
    `- 未推送提交：${g(9)}`,
    `- 工作区：${g(10)}`
  ]
};
const archive = { task_idx: g(12), task_archive: g(13), summary: g(14) };
const qa = {
  line: g(15), summary: g(16), exit: g(17), pass: g(18), skip: g(19),
  degrade: g(20), note: g(21), fail: g(22)
};
const evChanged = g(36) === "" ? [] : g(36).split("\x1e").filter(Boolean);
const qa_evidence = {
  status: g(33), sha: g(34) === "" ? null : g(34), head: g(35) === "" ? null : g(35),
  changed_files: evChanged, changed_files_total: Number(g(37) || 0), note: g(38), line: g(39)
};
const obj = {
  schema: 1,
  task: g(0),
  workflow: {
    status: g(26), type: g(27), artifacts, gates,
    missing: Number(g(30) || 0), line: g(31)
  },
  workflow_type: g(27),
  artifacts,
  gates,
  gates_line: gatesText,
  gates_evidence,
  pr,
  branch,
  archive,
  qa,
  qa_line: g(15),
  qa_summary: g(16),
  acs,
  ac_lines: acLines,
  ac_draft: g(24),
  usage,
  usage_summary: usageSummary,
  qa_evidence,
  draft: g(32)
};
process.stdout.write(JSON.stringify(obj, null, 2) + "\n");
' "$@"
}

# ---------------------------------------------------------------------------
# acceptance：固定 7 节检查表 + 验收评论草稿
workbench_acceptance() { # <任务号>
  local task="$1" root idx arch dir br cur
  local pr_summary pr_l1 pr_l2 pr_l3 pr_l4
  local branch_summary unpushed ws
  local idx_state arch_state archive_summary
  local qa_summary qa_line
  local qa_exit="未核" qa_pass="未核" qa_skip="未核" qa_degrade="未核" qa_note="未核" qa_fail=""
  local ac_lines ac_draft
  local usage_summary
  local ev_status ev_sha ev_head ev_changed ev_total ev_note ev_line ev_raw
  local wf_info wf_status wf_type wf_artifacts wf_gates wf_line wf_gates_line wf_gates_evidence="" wf_missing=0
  local -a wf_art_lines=()
  local pr_num="" pr_state="未核（离线）" pr_draft="未核（离线）" pr_merge="未核（离线）" pr_closes="未核（离线）"

  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  # D 编号（讨论目录 artifacts/gates，仅 iteration 契约；只读、不调 gh）
  if [[ "$task" =~ ^D[0-9]+$ ]]; then
    local -a dcands=()
    shopt -s nullglob
    dcands=("$root/discussions/${task}-"*/)
    shopt -u nullglob
    if (( ${#dcands[@]} == 0 )); then
      if $JSON_OUT; then
        workbench_acceptance_json \
          "$task" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "" "未核（不适用）" \
          "" "" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" \
          "- 未核（未找到讨论目录）" "未核（未找到讨论目录）" "未核" "未核" "未核" "未核" "未核" "" \
          "" "" "无记录" "unknown" "iteration" "" "workflow：未核（未找到讨论目录）" "0" "workflow：未核（未找到讨论目录）" \
          "未找到讨论目录 $task" \
          "not_applicable" "" "" "" "0" "不适用（讨论 D<编号>）" "证据提交：不适用（讨论 D<编号>）" \
          ""
      else
        printf '工作台 · 验收汇总 · %s\n' "$task"
        printf '\n未找到讨论目录 %s\n' "$task"
      fi
      return 0
    fi
    local ddir="${dcands[0]%/}" a missing=0 d_art_lines="" d_gates_line d_gates_evidence=""
    d_art_lines="$(workbench_discussion_artifacts "$ddir")"
    missing="$(printf '%s\n' "$d_art_lines" | grep -c '❌ 缺失' || true)"
    d_gates_line="$(workbench_discussion_gates_line "$ddir")"
    d_gates_evidence="$(workbench_gates_eval "$ddir" "options-and-tradeoffs,recommendation,open-questions")"
    if $JSON_OUT; then
      workbench_acceptance_json \
        "$task" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "" "未核（不适用）" \
        "" "" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" "未核（不适用）" \
        "- 未核（iteration 契约）" "未核（iteration 契约）" "未核" "未核" "未核" "未核" "未核" "" \
        "" "" "无记录" "ok" "iteration" "$d_art_lines" "$d_gates_line" "$missing" "类型：iteration" "验收汇总草稿 · $task（workflow iteration）" \
        "not_applicable" "" "" "" "0" "不适用（讨论 D<编号>）" "证据提交：不适用（讨论 D<编号>）" \
        "$d_gates_evidence"
    else
      printf '工作台 · 验收汇总 · %s\n' "$task"
      printf '\n== workflow 契约 ==\n'
      printf '类型：iteration\n'
      while IFS=$'\t' read -r a st; do
        [[ -n "$a" ]] || continue
        printf -- '- %s：%s\n' "$a" "$st"
      done <<< "$d_art_lines"
      printf '%s\n' "$d_gates_line"
      printf '缺产物：%d 个\n' "$missing"
    fi
    return 0
  fi
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  if br="$(workbench_task_branch "$task" 2>/dev/null)"; then :; else br=""; fi
  cur="$(git symbolic-ref --short -q HEAD 2>/dev/null || true)"
  [[ -n "$br" ]] || br="$cur"

  # ---- 1. PR（gh 在线；不可用一律未核）----
  if workbench_gh_ok; then
    local pr_raw pr_fields="" pr_ok=0
    if [[ -n "$br" ]]; then
      pr_raw="$(workbench_gh pr view "$br" --json number,state,isDraft,mergeable,body,url 2>/dev/null)" && pr_ok=1
    fi
    if (( pr_ok )) && [[ -n "$pr_raw" ]]; then
      if command -v node >/dev/null 2>&1; then
        pr_fields="$(printf '%s\n' "$pr_raw" | node -e '
          let s = "";
          try { s = require("node:fs").readFileSync(0, "utf8"); } catch (e) {}
          let j;
          try { j = JSON.parse(s); } catch (e) { process.exit(2); }
          const body = typeof j.body === "string" ? j.body : "";
          const nums = [];
          const re = /Closes\s+#([0-9]+)/gi;
          let m;
          while ((m = re.exec(body))) nums.push(m[1]);
          const closes = nums.length ? ("是（" + nums.map((n) => "#" + n).join(" ") + "）") : "否";
          const draft = j.isDraft === true ? "是" : "否";
          process.stdout.write([j.number === undefined ? "" : j.number, String(j.state || "未核"), draft, String(j.mergeable || "未核"), closes].join("\x1f"));
        ' 2>/dev/null)" || pr_fields=""
      fi
    fi
    if [[ -n "$pr_fields" ]]; then
      IFS=$'\x1f' read -r pr_num pr_state pr_draft pr_merge pr_closes <<< "$pr_fields"
      pr_l1="- 状态：$pr_state"
      pr_l2="- Draft：$pr_draft"
      pr_l3="- 可合并：$pr_merge"
      pr_l4="- 正文含 Closes #n：$pr_closes"
      pr_summary="PR #${pr_num:-未核} · ${pr_state} · Draft=${pr_draft} · 可合并=${pr_merge} · 正文 Closes：${pr_closes}"
    else
      pr_l1="- 状态：未核（离线）"
      pr_l2="- Draft：未核（离线）"
      pr_l3="- 可合并：未核（离线）"
      pr_l4="- 正文含 Closes #n：未核（离线）"
      pr_summary="未核（离线）"
    fi
  else
    pr_l1="- 状态：未核（离线）"
    pr_l2="- Draft：未核（离线）"
    pr_l3="- 可合并：未核（离线）"
    pr_l4="- 正文含 Closes #n：未核（离线）"
    pr_summary="未核（离线）"
  fi

  # ---- 2. 分支（未推送提交 / 工作区）----
  if [[ -n "$br" ]] && git show-ref --verify --quiet "refs/heads/$br"; then
    if git show-ref --verify --quiet "refs/remotes/origin/$br"; then
      unpushed="$(git rev-list --count "refs/remotes/origin/$br..refs/heads/$br" 2>/dev/null || echo "未核")"
    elif git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
      local up
      up="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"
      unpushed="$(git rev-list --count "$up..$br" 2>/dev/null || echo "未核")"
    else
      unpushed="未核（无远端追踪分支 origin/$br）"
    fi
  elif [[ -n "$br" ]] && git show-ref --verify --quiet "refs/remotes/origin/$br"; then
    unpushed="0（仅远端 ref，本地无同名分支）"
  else
    unpushed="未核（本地无分支 ${br:-—}）"
  fi
  if git rev-parse --git-dir >/dev/null 2>&1; then
    if [[ -z "$(git status --porcelain 2>/dev/null)" ]]; then ws="干净"; else ws="有未提交改动"; fi
  else
    ws="未核（非 git 仓）"
  fi
  branch_summary="当前分支 ${cur:-—} · 任务分支 ${br:-—} · 未推送提交 ${unpushed} · 工作区 ${ws}"

  # ---- 3. 归档（task-idx 删除 / task-archive 有行）----
  if [[ -r "$idx" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$idx"; then
      idx_state="仍存在 ${task} 行（未删除）"
    else
      idx_state="已删除 ${task} 行"
    fi
  else
    idx_state="未核（缺 task-idx.md）"
  fi
  if [[ -r "$arch" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$arch"; then
      arch_state="有归档行"
    else
      arch_state="缺归档行"
    fi
  else
    arch_state="未核（缺 task-archive.md）"
  fi
  archive_summary="task-idx：${idx_state} · task-archive：${arch_state}"

  # ---- 4. QA 门禁（解析 qa-verify.md 当前格式）----
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    qa_line="- 未核（任务目录不存在：${task}）"
    qa_summary="未核（任务目录不存在）"
  elif [[ ! -r "$dir/qa-verify.md" ]]; then
    qa_line="- 未核（缺 qa-verify.md）"
    qa_summary="未核（缺 qa-verify.md）"
  else
    local qaf="$dir/qa-verify.md" key vals exit_val
    declare -A qv=()
    for key in exit rc PASS SKIP DEGRADE NOTE FAIL; do
      vals="$(grep -oE "(^|[^A-Za-z0-9_])${key}=[0-9]+" "$qaf" 2>/dev/null | grep -oE '[0-9]+$' | awk '!s[$0]++' | paste -sd/ -)"
      qv[$key]="$vals"
    done
    exit_val="${qv[exit]:-${qv[rc]:-}}"
    if [[ -z "$exit_val" && -z "${qv[PASS]:-}" && -z "${qv[SKIP]:-}" && -z "${qv[DEGRADE]:-}" && -z "${qv[NOTE]:-}" && -z "${qv[FAIL]:-}" ]]; then
      qa_line="- 未核（qa-verify.md 无门禁数字）"
      qa_summary="未核（qa-verify.md 无门禁数字）"
    else
      qa_line="- exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      qa_summary="exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      [[ -n "${qv[FAIL]:-}" ]] && { qa_line="$qa_line · FAIL=${qv[FAIL]}"; qa_summary="$qa_summary · FAIL=${qv[FAIL]}"; }
      qa_exit="${exit_val:-未核}"; qa_pass="${qv[PASS]:-未核}"; qa_skip="${qv[SKIP]:-未核}"
      qa_degrade="${qv[DEGRADE]:-未核}"; qa_note="${qv[NOTE]:-未核}"; qa_fail="${qv[FAIL]:-}"
    fi
  fi

  # ---- 5. AC 列表（prd.md §七 的 `- **ACn**`，宽松解析）----
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    ac_lines="- 未解析（任务目录不存在：${task}）"
  elif [[ ! -r "$dir/prd.md" ]]; then
    ac_lines="- 未解析（缺 prd.md）"
  else
    ac_lines="$(awk '
      function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
      { sub(/\r$/, "", $0) }
      /^##[[:space:]]*七/ { sec = 1; next }
      sec && /^##[[:space:]]/ { sec = 0 }
      sec && /^[[:space:]]*-[[:space:]]+\*\*AC[0-9A-Za-z]+\*\*/ {
        line = $0
        sub(/^[[:space:]]*-[[:space:]]+/, "", line)
        id = line; sub(/^\*\*/, "", id); sub(/\*\*.*/, "", id)
        body = line; sub(/^\*\*[^*]+\*\*/, "", body); sub(/^[[:space:]：:]+/, "", body)
        printf "- %s：%s\n", id, trim(body)
      }
    ' "$dir/prd.md" 2>/dev/null || true)"
    if [[ -z "$ac_lines" ]]; then ac_lines="- 未解析"; fi
  fi
  ac_draft="$(printf '%s\n' "$ac_lines" | sed 's/^- /  - /')"

  # ---- 6. 用量（读任务目录 token-usage.json；不存在 ⇒ 无记录）----
  if [[ -z "$dir" || ! -d "$dir" || ! -f "$dir/token-usage.json" ]]; then
    usage_summary="无记录"
  elif ! command -v node >/dev/null 2>&1; then
    usage_summary="未核（缺 node，无法解析 token-usage.json）"
  else
    local uout
    if uout="$(node -e '
      const fs = require("node:fs");
      let j;
      try { j = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); } catch (e) { process.exit(2); }
      const t = j && j.total;
      if (!t || typeof t !== "object" || typeof t.cost !== "number" || !Number.isFinite(t.cost)) process.exit(3);
      const num = (k) => (typeof t[k] === "number" && Number.isFinite(t[k]) ? t[k] : 0);
      const calls = num("calls");
      const tokens = num("input") + num("output") + num("cacheRead") + num("cacheWrite");
      process.stdout.write(`calls=${calls} · token=${tokens} · cost=${t.cost.toFixed(6)} USD`);
    ' "$dir/token-usage.json" 2>/dev/null)"; then
      usage_summary="$uout"
    else
      usage_summary="未核（token-usage.json 无法解析）"
    fi
  fi

  # ---- workflow 契约事实（文本与 JSON 共用同一份计算；只报告事实，不阻断）----
  wf_info="$(workbench_workflow_info "$dir")"
  IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$wf_info"
  case "$wf_status" in
    ok)
      wf_line="类型：$wf_type"
      local -a wf_arts=()
      local a
      IFS=',' read -ra wf_arts <<< "$wf_artifacts"
      for a in "${wf_arts[@]}"; do
        a="$(printf '%s' "$a" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
        [[ -n "$a" ]] || continue
        if [[ -n "$dir" && -f "$dir/$a" ]]; then
          wf_art_lines+=("$a"$'\t'"✅ 存在")
        else
          wf_art_lines+=("$a"$'\t'"❌ 缺失")
          wf_missing=$((wf_missing + 1))
        fi
      done
      wf_gates_line="$(workbench_gates_line "$dir" "$wf_gates")"
      wf_gates_evidence="$(workbench_gates_eval "$dir" "$wf_gates")"
      ;;
    unknown)
      wf_line="workflow：未核（未知 workflow 类型：$wf_type）"
      ;;
    *)
      wf_line="workflow：未声明（跳过契约核对）"
      ;;
  esac

  # ---- 证据提交（qa-verify.md 记录 hash 与当前 HEAD 比对；只读，不改 rc）----
  ev_raw="$(workbench_qa_evidence "${dir:-}")"
  IFS=$'\x1f' read -r ev_status ev_sha ev_head ev_changed ev_total ev_note ev_line <<< "$ev_raw"

  # ---- JSON 分支（stdout 只有单个合法 JSON 对象；事实与文本版同源）----
  if $JSON_OUT; then
    local json_arts="" aline
    for aline in "${wf_art_lines[@]}"; do
      json_arts+="${json_arts:+$'\n'}${aline}"
    done
    local draft_text
    draft_text="$(printf '验收汇总草稿 · %s\n- PR：%s\n- 分支：%s\n- 归档：%s\n- QA 门禁：%s\n- 用量：%s\n- AC（仅列事实，是否满足由 PM 人工判定）：\n%s' \
      "$task" "$pr_summary" "$branch_summary" "$archive_summary" "$qa_summary" "$usage_summary" "$ac_draft")"
    workbench_acceptance_json "$task" "$pr_state" "$pr_draft" "$pr_merge" "$pr_closes" "$pr_num" "$pr_summary" \
      "$cur" "$br" "$unpushed" "$ws" "$branch_summary" \
      "$idx_state" "$arch_state" "$archive_summary" \
      "$qa_line" "$qa_summary" "$qa_exit" "$qa_pass" "$qa_skip" "$qa_degrade" "$qa_note" "$qa_fail" \
      "$ac_lines" "$ac_draft" "$usage_summary" \
      "$wf_status" "$wf_type" "$json_arts" "$wf_gates_line" "$wf_missing" "$wf_line" \
      "$draft_text" \
      "$ev_status" "$ev_sha" "$ev_head" "$ev_changed" "$ev_total" "$ev_note" "$ev_line" \
      "$wf_gates_evidence"
    return 0
  fi

  # ---- 输出（固定 7 节）----
  printf '工作台 · 验收汇总 · %s\n' "$task"
  printf '\n== PR ==\n'
  printf '%s\n%s\n%s\n%s\n' "$pr_l1" "$pr_l2" "$pr_l3" "$pr_l4"
  printf '\n== 分支 ==\n'
  printf -- '- 当前分支：%s\n' "${cur:-—}"
  printf -- '- 任务分支：%s\n' "${br:-—}"
  printf -- '- 未推送提交：%s\n' "$unpushed"
  printf -- '- 工作区：%s\n' "$ws"
  printf '\n== 归档 ==\n'
  printf -- '- task-idx：%s\n' "$idx_state"
  printf -- '- task-archive：%s\n' "$arch_state"
  printf '\n== QA 门禁 ==\n'
  printf '%s\n' "$qa_line"
  printf '%s\n' "$ev_line"
  printf '\n== AC 列表 ==\n'
  printf '%s\n' "$ac_lines"
  printf '\n== 用量 ==\n'
  printf -- '- %s\n' "$usage_summary"
  printf '\n== 验收评论草稿 ==\n'
  printf '验收汇总草稿 · %s\n' "$task"
  printf -- '- PR：%s\n' "$pr_summary"
  printf -- '- 分支：%s\n' "$branch_summary"
  printf -- '- 归档：%s\n' "$archive_summary"
  printf -- '- QA 门禁：%s\n' "$qa_summary"
  printf -- '- 用量：%s\n' "$usage_summary"
  printf -- '- AC（仅列事实，是否满足由 PM 人工判定）：\n'
  printf '%s\n' "$ac_draft"

  # ---- workflow 契约（末尾追加；只报告事实，不阻断）----
  printf '\n== workflow 契约 ==\n'
  case "$wf_status" in
    ok)
      printf '%s\n' "$wf_line"
      local wline
      for wline in "${wf_art_lines[@]}"; do
        printf -- '- %s\n' "${wline/$'\t'/：}"
      done
      printf '%s\n' "$wf_gates_line"
      printf '缺产物：%d 个\n' "$wf_missing"
      ;;
    *)
      printf '%s\n' "$wf_line"
      ;;
  esac
  return 0
}

# ---------------------------------------------------------------------------
# stale 本地巡检（单仓规则；--all 每仓在子 shell 里复用同一函数，只读、不调 gh）
workbench_stale_local_lines() {
  local root idx arch
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  local -a findings=()
  if [[ ! -r "$idx" ]]; then
    printf -- '- 未核（缺 task-idx.md：%s）\n' "$idx"
    return 0
  fi
  local active_out arch_out
  if ! active_out="$(tasks_index_parse "$idx" 2>/dev/null)"; then
    printf -- '- 未核（task-idx.md 解析失败：%s）\n' "$idx"
    return 0
  fi
  arch_out="$(tasks_index_parse_archive "$arch" 2>/dev/null || true)"
  declare -A A_STATUS=() A_PATH=() A_BRANCH=() ARCH_STATUS=() ARCH_PATH=()
  local type line id st owner br path d
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ "$type" == "T" ]] || continue
    A_STATUS[$id]="$st"; A_PATH[$id]="$path"; A_BRANCH[$id]="$br"
  done <<< "$active_out"
  while IFS=$'\t' read -r type line id st d path; do
    [[ "$type" == "T" ]] || continue
    ARCH_STATUS[$id]="$st"; ARCH_PATH[$id]="$path"
  done <<< "$arch_out"

  local base git_ok=1 repo_root=""
  git rev-parse --git-dir >/dev/null 2>&1 || git_ok=0
  (( git_ok )) && repo_root="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  base="$(tasks_base_ref 2>/dev/null || true)"

  # 1) active 任务：残留已归档 / 归档缺行 / 任务目录产物 / live 分支证据
  local -a active_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && active_ids+=("$id")
  done <<< "$(printf '%s\n' "${!A_STATUS[@]}" | LC_ALL=C sort)"
  for id in "${active_ids[@]}"; do
    st="${A_STATUS[$id]}"
    if [[ -n "${ARCH_STATUS[$id]:-}" ]]; then
      findings+=("${id}"$'\t'"task-idx 残留已归档行（${idx}）")
    fi
    case "$st" in
      已合并|已发布|已关闭)
        if [[ -z "${ARCH_STATUS[$id]:-}" ]]; then
          findings+=("${id}"$'\t'"归档缺行（${arch} 无 ${id}）")
        fi ;;
    esac
    d="$root/${A_PATH[$id]%/}"
    if [[ ! -d "$d" ]]; then
      findings+=("${id}"$'\t'"任务目录缺失（${d}）")
    else
      if [[ "$st" == "待验收" && ! -f "$d/qa-verify.md" ]]; then
        local qrel="${d}/qa-verify.md"
        if [[ -n "$repo_root" && "$qrel" == "$repo_root"/* ]]; then
          qrel="${qrel#"$repo_root"/}"
        elif [[ "$qrel" == "$PWD"/* ]]; then
          qrel="${qrel#"$PWD"/}"
        fi
        findings+=("${id}"$'\t'"待验收缺 qa-verify.md（${qrel}）")
      fi
      local wf_info wf_status wf_type wf_artifacts wf_gates wf_active=0
      wf_info="$(workbench_workflow_info "$d")"
      IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$wf_info"
      case "$st" in 进行中|待验收) wf_active=1 ;; esac
      if [[ "$wf_status" == "ok" ]]; then
        if (( wf_active )); then
          local a
          local -a wf_arts=()
          IFS=',' read -ra wf_arts <<< "$wf_artifacts"
          for a in "${wf_arts[@]}"; do
            a="$(printf '%s' "$a" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
            [[ -n "$a" ]] || continue
            [[ -f "$d/$a" ]] || findings+=("${id}"$'\t'"任务目录缺 ${a}（${d}）")
          done
        fi
      elif [[ "$wf_status" == "unknown" ]]; then
        if (( wf_active )); then
          findings+=("${id}"$'\t'"未知 workflow 类型：${wf_type}（${d}/workflow.txt）")
        fi
      else
        [[ -f "$d/kickoff.md" ]] || findings+=("${id}"$'\t'"任务目录缺 kickoff.md（${d}）")
        [[ -f "$d/prd.md" ]] || findings+=("${id}"$'\t'"任务目录缺 prd.md（${d}）")
        [[ -f "$d/qa-verify.md" ]] || findings+=("${id}"$'\t'"任务目录缺 qa-verify.md（${d}）")
      fi
    fi
    if [[ "$st" == "进行中" || "$st" == "待验收" ]]; then
      br="${A_BRANCH[$id]}"
      if [[ -z "$br" || "$br" == "—" ]]; then
        findings+=("${id}"$'\t'"分支列为 —（${st} 任务缺分支）")
      elif (( git_ok == 0 )); then
        findings+=("${id}"$'\t'"未核（非 git 仓，无法核对分支 ${br}）")
      else
        if ! git show-ref --verify --quiet "refs/heads/$br" && ! git show-ref --verify --quiet "refs/remotes/origin/$br"; then
          findings+=("${id}"$'\t'"分支缺失（${br}）")
        else
          local ev kind tip ahead unpushed last
          ev="$(tasks_ref_evidence "$br" "$base")"
          IFS=$'\x1f' read -r kind tip ahead unpushed last <<< "$ev"
          if [[ "$kind" == "local" ]]; then
            findings+=("${id}"$'\t'"远端无分支 origin/${br}（仅本地）")
          fi
          if [[ -n "$ahead" && "$ahead" == "0" ]]; then
            findings+=("${id}"$'\t'"分支 0 提交（${br}）")
          fi
        fi
      fi
    fi
  done

  # 2) 归档行：目录缺失 / active 重复（残留已由上段报）
  local -a arch_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && arch_ids+=("$id")
  done <<< "$(printf '%s\n' "${!ARCH_STATUS[@]}" | LC_ALL=C sort)"
  for id in "${arch_ids[@]}"; do
    d="$root/${ARCH_PATH[$id]%/}"
    if [[ ! -d "$d" && -z "${A_PATH[$id]:-}" ]]; then
      findings+=("${id}"$'\t'"归档目录缺失（${d}）")
    fi
  done

  # 3) 目录未登记（tasks/T*-*/ 但不在 active/archive）
  local active_paths arch_paths rel relid
  active_paths="$(for k in "${!A_PATH[@]}"; do printf '%s/\n' "${A_PATH[$k]%/}"; done | LC_ALL=C sort)"
  arch_paths="$(for k in "${!ARCH_PATH[@]}"; do printf '%s/\n' "${ARCH_PATH[$k]%/}"; done | LC_ALL=C sort)"
  shopt -s nullglob
  for d in "$root"/tasks/T*/; do
    [[ -d "$d" ]] || continue
    rel="${d#"$root"/}"; rel="${rel%/}/"
    if ! grep -qxF -- "$rel" <<< "$active_paths" && ! grep -qxF -- "$rel" <<< "$arch_paths"; then
      relid="${rel#tasks/}"; relid="${relid%%-*}"
      findings+=("${relid}"$'\t'"任务目录未在 task-idx/task-archive 登记（${rel}）")
    fi
  done
  shopt -u nullglob

  # 4) open D 讨论：缺 artifacts / iteration 三 gate 证据未核（与 acceptance D<n> 同源；
  #    decided/promoted/dropped 不报；无 discussions 目录自然零输出）
  local ddir dbase did a d_art_lines d_gates_line seg uv
  shopt -s nullglob
  for ddir in "$root"/discussions/D*/; do
    [[ -d "$ddir" ]] || continue
    ddir="${ddir%/}"
    dbase="${ddir##*/}"
    did="${dbase%%-*}"
    [[ "$did" =~ ^D[0-9]+$ ]] || did="$dbase"
    # 读 notes.md 头部状态：只有 `- 状态：open` 才扫；缺 notes.md 无法判非 open ⇒ 继续报缺产物
    if [[ -f "$ddir/notes.md" ]] && ! tr -d '\r' < "$ddir/notes.md" 2>/dev/null | grep -qE '^[[:space:]]*-[[:space:]]*状态[：:][[:space:]]*open([[:space:]]|[（(]|$)' 2>/dev/null; then
      continue
    fi
    d_art_lines="$(workbench_discussion_artifacts "$ddir")"
    while IFS=$'\t' read -r a st; do
      [[ -n "$a" ]] || continue
      [[ "$st" == "❌ 缺失" ]] && findings+=("${did}"$'\t'"讨论目录缺 ${a}（${ddir}）")
    done <<< "$d_art_lines"
    d_gates_line="$(workbench_discussion_gates_line "$ddir")"
    uv=""
    while IFS= read -r seg; do
      [[ -n "$seg" ]] || continue
      seg="${seg%% 未核*}"
      uv="${uv:+${uv}, }${seg}"
    done < <(printf '%s\n' "${d_gates_line#gates：}" | awk -F' · ' '{ for (i = 1; i <= NF; i++) print $i }' | grep '未核' || true)
    [[ -n "$uv" ]] && findings+=("${did}"$'\t'"讨论 iteration gate 证据未核：${uv}（${ddir}）")
  done
  shopt -u nullglob

  # 5) 发布说明待核验且本地 tag 已存在（发布后忘回填；无 tasks / 非 git 仓零输出不崩）
  if [[ -n "$repo_root" ]]; then
    local rn_file rn_tid rn_base rn_ver rn_hdr rn_rel
    shopt -s nullglob
    for rn_file in "$root"/tasks/*/release-notes-v*.md; do
      [[ -f "$rn_file" ]] || continue
      rn_tid="${rn_file%/*}"; rn_tid="${rn_tid##*/}"; rn_tid="${rn_tid%%-*}"
      [[ "$rn_tid" =~ ^T[0-9]+$ ]] || continue
      rn_base="${rn_file##*/}"
      rn_ver="$(printf '%s' "$rn_base" | sed -nE 's/^release-notes-(v[0-9]+\.[0-9]+\.[0-9]+[0-9A-Za-z._-]*)\.md$/\1/p')"
      [[ -n "$rn_ver" ]] || continue
      rn_hdr="$(head -n 20 "$rn_file" 2>/dev/null || true)"
      if printf '%s\n' "$rn_hdr" | grep -qE '状态[：:][[:space:]]*(\*{0,2})待核验' \
         && ! printf '%s\n' "$rn_hdr" | grep -qE '状态[：:][[:space:]]*(\*{0,2})已核验'; then
        git -C "$repo_root" rev-parse -q --verify "refs/tags/$rn_ver" >/dev/null 2>&1 || continue
        rn_rel="${rn_file#"$repo_root"/}"
        if [[ "$rn_rel" == "$rn_file" ]]; then
          rn_rel="${rn_file#"$PWD"/}"
        fi
        findings+=("${rn_tid}"$'\t'"发布说明待核验（${rn_rel}；tag ${rn_ver} 已存在）")
      fi
    done
    shopt -u nullglob
  fi

  # 输出本地（确定性排序）
  if (( ${#findings[@]} == 0 )); then
    printf -- '- 无残留\n'
  else
    while IFS=$'\t' read -r id path; do
      [[ -n "$id" ]] || continue
      printf -- '- %s · %s\n' "$id" "$path"
    done < <(printf '%s\n' "${findings[@]}" | LC_ALL=C sort)
  fi
  return 0
}

# stale --all：按调用方仓根联动仓清单逐仓只读扫本地 stale（不跨仓调 gh）
workbench_stale_all() {
  local repo_root stream
  repo_root="$(fleet_manifest_root "$PWD")"
  printf '工作台 · 生命周期巡检（--all 联动仓本地只读）\n'
  if ! stream="$(fleet_manifest_load "$repo_root" lenient)"; then
    return 2
  fi
  fleet_manifest_warn_deprecated "$stream"
  case "$stream" in
    NONE|"") printf '\n无联动仓（--all 无可扫）\n'; return 0 ;;
  esac
  local -a r_codes=() r_paths=()
  local -A r_missing=()
  local kind a b c
  while IFS=$'\t' read -r kind a b c; do
    case "$kind" in
      REPO) r_codes+=("$a"); r_paths+=("$b") ;;
      MISSING) r_missing["$a"]="$c" ;;
    esac
  done <<< "$stream"
  if (( ${#r_codes[@]} == 0 )); then
    printf '\n无联动仓（--all 无可扫）\n'
    return 0
  fi
  local i code rpath local_out
  for i in "${!r_codes[@]}"; do
    code="${r_codes[$i]}"; rpath="${r_paths[$i]}"
    printf '\n仓 %s（%s）\n' "$code" "$rpath"
    case "${r_missing[$code]:-}" in
      missing)
        printf -- '- 未核（路径不存在）\n'
        continue ;;
      notdir)
        printf -- '- 未核（路径不是目录）\n'
        continue ;;
    esac
    local_out="$( ( cd "$rpath" 2>/dev/null || exit 1; NAO_TASKS_ROOT="$rpath/.nao-fleet"; export NAO_TASKS_ROOT; workbench_stale_local_lines ) 2>/dev/null )"
    if [[ -n "$local_out" ]]; then
      printf '%s\n' "$local_out"
    else
      printf -- '- 未核（无法进入仓路径）\n'
    fi
  done
  return 0
}

# ---------------------------------------------------------------------------
# stale：本地台账/任务/分支 + 在线 gh 巡检（只报告候选修补项，只读）
workbench_stale() {
  local root idx arch
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  local -a online_lines=()
  printf '工作台 · 生命周期巡检\n'
  if [[ ! -r "$idx" ]]; then
    printf '\n== 本地巡检 ==\n'
    workbench_stale_local_lines
    printf '\n== 在线复核 ==\n- 未核（离线）\n'
    return 0
  fi
  local active_out
  if ! active_out="$(tasks_index_parse "$idx" 2>/dev/null)"; then
    printf '\n== 本地巡检 ==\n'
    workbench_stale_local_lines
    printf '\n== 在线复核 ==\n- 未核（离线）\n'
    return 0
  fi
  printf '\n== 本地巡检 ==\n'
  workbench_stale_local_lines

  local arch_out
  arch_out="$(tasks_index_parse_archive "$arch" 2>/dev/null || true)"
  declare -A A_STATUS=() A_PATH=() A_BRANCH=() ARCH_STATUS=() ARCH_PATH=()
  local type line id st owner br path d
  while IFS=$'\t' read -r type line id st owner br path; do
    [[ "$type" == "T" ]] || continue
    A_STATUS[$id]="$st"; A_PATH[$id]="$path"; A_BRANCH[$id]="$br"
  done <<< "$active_out"
  while IFS=$'\t' read -r type line id st d path; do
    [[ "$type" == "T" ]] || continue
    ARCH_STATUS[$id]="$st"; ARCH_PATH[$id]="$path"
  done <<< "$arch_out"

  local -a active_ids=() arch_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && active_ids+=("$id")
  done <<< "$(printf '%s\n' "${!A_STATUS[@]}" | LC_ALL=C sort)"
  while IFS= read -r id; do
    [[ -n "$id" ]] && arch_ids+=("$id")
  done <<< "$(printf '%s\n' "${!ARCH_STATUS[@]}" | LC_ALL=C sort)"

  # 4) 在线复核：已合并/已发布的 active 与 archive 任务
  local -A MERGED=()
  for id in "${active_ids[@]}"; do
    case "${A_STATUS[$id]}" in 已合并|已发布) MERGED[$id]=1 ;; esac
  done
  for id in "${arch_ids[@]}"; do
    case "${ARCH_STATUS[$id]:-}" in 已合并|已发布) MERGED[$id]=1 ;; esac
  done
  local -a merged_ids=()
  while IFS= read -r id; do
    [[ -n "$id" ]] && merged_ids+=("$id")
  done <<< "$(printf '%s\n' "${!MERGED[@]}" | LC_ALL=C sort)"

  local gh_ok=1
  workbench_gh_ok || gh_ok=0
  local gh_broken=0
  if (( ${#merged_ids[@]} == 0 )); then
    online_lines+=("无需在线复核（0 个已合并任务）")
  elif (( gh_ok == 0 )); then
    online_lines+=("未核（离线）")
  else
    for id in "${merged_ids[@]}"; do
      local issue='' br='' raw state pr_raw pr_fields pr_num pr_has
      issue="$(workbench_task_issue "$id" 2>/dev/null || true)"
      br="$(workbench_task_branch "$id" 2>/dev/null || true)"
      # gh 已判定不可用（失败/不可解析）时不再调用，但后续每个已合并任务都要点名未核，禁止静默跳过
      if (( gh_broken )); then
        if [[ -n "$issue" ]]; then
          online_lines+=("${id} · Issue #${issue}：未核（离线）")
        else
          online_lines+=("${id} · Issue：未核（离线）")
        fi
        if [[ -n "$br" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
        else
          online_lines+=("${id} · PR：未核（离线）")
        fi
        continue
      fi
      if [[ -n "$issue" ]]; then
        if ! raw="$(workbench_gh issue view "$issue" --json state,number 2>/dev/null)" || [[ -z "$raw" ]]; then
          online_lines+=("${id} · Issue #${issue}：未核（离线）")
          gh_broken=1
        else
          state="$(printf '%s\n' "$raw" | node -e '
            let s=""; try { s=require("node:fs").readFileSync(0,"utf8"); } catch (e) {}
            let j; try { j=JSON.parse(s); } catch (e) { process.exit(2); }
            process.stdout.write(String(j.state || "").toUpperCase());
          ' 2>/dev/null)" || state=""
          if [[ -z "$state" ]]; then
            online_lines+=("${id} · Issue #${issue}：未核（gh 返回不可解析）")
            gh_broken=1
          elif [[ "$state" == "OPEN" ]]; then
            online_lines+=("${id} · Issue #${issue} 仍 Open（已合并任务）")
          fi
        fi
      else
        online_lines+=("${id} · Issue：未核（未找到 Issue 编号）")
      fi
      if (( gh_broken )); then
        if [[ -n "$br" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
        else
          online_lines+=("${id} · PR：未核（离线）")
        fi
        continue
      fi
      if [[ -z "$br" ]]; then
        online_lines+=("${id} · PR：未核（未找到任务分支）")
      else
        if ! pr_raw="$(workbench_gh pr view "$br" --json number,body,state 2>/dev/null)" || [[ -z "$pr_raw" ]]; then
          online_lines+=("${id} · PR（${br}）：未核（离线）")
          gh_broken=1
        else
          pr_fields="$(printf '%s\n' "$pr_raw" | WB_ISSUE="$issue" node -e '
            let s=""; try { s=require("node:fs").readFileSync(0,"utf8"); } catch (e) {}
            let j; try { j=JSON.parse(s); } catch (e) { process.exit(2); }
            const body = typeof j.body === "string" ? j.body : "";
            const iss = process.env.WB_ISSUE || "";
            const re = iss ? new RegExp("Closes\\s+#" + iss + "(?![0-9])", "i") : /Closes\\s+#[0-9]+/i;
            process.stdout.write([j.number === undefined ? "?" : j.number, re.test(body) ? "是" : "否"].join("\x1f"));
          ' 2>/dev/null)" || pr_fields=""
          if [[ -z "$pr_fields" ]]; then
            online_lines+=("${id} · PR（${br}）：未核（gh 返回不可解析）")
            gh_broken=1
          else
            IFS=$'\x1f' read -r pr_num pr_has <<< "$pr_fields"
            if [[ "$pr_has" != "是" ]]; then
              if [[ -n "$issue" ]]; then
                online_lines+=("${id} · PR #${pr_num} 正文缺 Closes #${issue}")
              else
                online_lines+=("${id} · PR #${pr_num} 正文缺 Closes")
              fi
            fi
          fi
        fi
      fi
    done
  fi

  printf '\n== 在线复核 ==\n'
  local ol
  while IFS= read -r ol; do
    [[ -n "$ol" ]] || continue
    printf -- '- %s\n' "$ol"
  done <<< "$(printf '%s\n' "${online_lines[@]}" | LC_ALL=C sort)"
  return 0
}

# ---------------------------------------------------------------------------
# draft：立项/开工卡/派单草稿（T703；只读 stdout，不写文件、不调 gh/intercom）

# 从 prd.md 提取 AC 编号范围（§七 优先，否则全文；连续数字压 AC1–ACN，否则逗号列表）
workbench_draft_ac_label() { # <prd.md> → AC 编号范围（stdout；无 AC 返回 1）
  local prd="$1" ids label
  ids="$(awk '
    { sub(/\r$/, "", $0) }
    /^##[[:space:]]*七/ { sec = 1; next }
    sec && /^##[[:space:]]/ { sec = 0 }
    sec && match($0, /\*\*AC[0-9A-Za-z]+\*\*/) {
      s = substr($0, RSTART + 2, RLENGTH - 4)
      if (!(s in seen)) { seen[s] = 1; print s }
    }
  ' "$prd" 2>/dev/null || true)"
  if [[ -z "$ids" ]]; then
    ids="$(awk '
      { sub(/\r$/, "", $0) }
      match($0, /\*\*AC[0-9A-Za-z]+\*\*/) {
        s = substr($0, RSTART + 2, RLENGTH - 4)
        if (!(s in seen)) { seen[s] = 1; print s }
      }
    ' "$prd" 2>/dev/null || true)"
  fi
  [[ -n "$ids" ]] || return 0
  label="$(printf '%s\n' "$ids" | awk '
    {
      id = $0; if (id in seen) next; seen[id] = 1
      order[++k] = id; isnum[k] = 0; num[k] = 0
      if (id ~ /^AC[0-9]+$/) { tmp = id; sub(/^AC/, "", tmp); num[k] = tmp + 0; isnum[k] = 1 }
    }
    END {
      if (k == 0) exit
      ok = 1
      for (i = 1; i <= k; i++) if (!isnum[i]) ok = 0
      if (ok) for (i = 2; i <= k; i++) if (num[i] != num[i - 1] + 1) ok = 0
      if (ok && k > 1) printf "AC%d–AC%d", num[1], num[k]
      else if (ok) printf "%s", order[1]
      else { for (i = 1; i <= k; i++) printf "%s%s", order[i], (i < k ? ", " : "") }
    }
  ')"
  printf '%s\n' "$label"
}

workbench_draft_issue() { # <任务号> → Issue 正文草稿（只读）
  local task="$1" dir prd prd_rel tl ac prio
  local wf_info wf_status wf_type wf_artifacts wf_gates wf_line prd_hint
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  wf_info="$(workbench_workflow_info "${dir:-}")"
  IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$wf_info"
  wf_line=""; prd_hint=""
  case "$wf_status" in
    ok) wf_line="workflow：${wf_type}（必需产物：${wf_artifacts}；gates：${wf_gates}）"
        [[ -n "$wf_artifacts" && ",${wf_artifacts// /}," != *",prd.md,"* ]] && prd_hint="契约提示：本类型免 prd.md（9 模块 PRD 不适用）" ;;
    unknown) wf_line="workflow：未核（未知 workflow 类型：${wf_type}）" ;;
  esac
  printf '工作台 · Issue 草稿 · %s（仅草稿，未创建）\n' "$task"
  [[ -n "$wf_line" ]] && printf '%s\n' "$wf_line"
  [[ -n "$prd_hint" ]] && printf '%s\n' "$prd_hint"
  printf '\n'
  if [[ -z "$dir" || ! -r "$dir/prd.md" ]]; then
    printf '## 摘要（TL;DR）\n- <待填（未找到任务目录 / 未找到 prd.md）>\n'
    printf '\n## AC 编号范围\n- <待填（未找到 prd.md）>\n'
    printf '\n## 优先级\n- <待填（未找到 prd.md）>\n'
    printf '\n## PRD 指针\n- <待填（未找到 prd.md）>\n'
    return 0
  fi
  prd="$dir/prd.md"
  case "$prd" in
    "$PWD"/*) prd_rel="${prd#"$PWD"/}" ;;
    *) prd_rel="$prd" ;;
  esac
  tl="$(awk '
    { sub(/\r$/, "", $0) }
    /^##[[:space:]]*TL;DR[[:space:]]*$/ { sec = 1; next }
    sec && /^##[[:space:]]/ { exit }
    sec { line = $0; sub(/[[:space:]]+$/, "", line); if (line != "") print line }
  ' "$prd" 2>/dev/null || true)"
  ac="$(workbench_draft_ac_label "$prd" 2>/dev/null || true)"
  prio="$(awk '
    { sub(/\r$/, "", $0) }
    /MoSCoW[[:space:]]*=/ {
      s = $0; sub(/.*MoSCoW[[:space:]]*=[[:space:]]*/, "", s); sub(/[[:space:]；;，,。].*/, "", s)
      if (s != "") { print s; exit }
    }
    /优先级[^：:]*[：:]/ {
      s = $0; sub(/.*优先级[^：:]*[：:][[:space:]]*/, "", s); sub(/[[:space:]；;，,。].*/, "", s)
      if (s != "") { print s; exit }
    }
  ' "$prd" 2>/dev/null || true)"
  printf '## 摘要（TL;DR）\n'
  if [[ -n "$tl" ]]; then printf '%s\n' "$tl"; else printf -- '- <待填（prd.md 未找到 TL;DR 段）>\n'; fi
  printf '\n## AC 编号范围\n'
  if [[ -n "$ac" ]]; then printf -- '- %s\n' "$ac"; else printf -- '- <待填（prd.md 未解析出 AC 条目）>\n'; fi
  printf '\n## 优先级\n'
  if [[ -n "$prio" ]]; then printf -- '- %s\n' "$prio"; else printf -- '- <待填（prd.md 未找到优先级）>\n'; fi
  printf '\n## PRD 指针\n- %s\n' "$prd_rel"
  return 0
}

workbench_draft_kickoff() { # <任务号> → 开工确认卡草稿（10 字段骨架）
  local task="$1" dir prd_path prd_rel ac ac_point
  local wf_info wf_status wf_type wf_artifacts wf_gates wf_line prd_hint
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  wf_info="$(workbench_workflow_info "${dir:-}")"
  IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$wf_info"
  wf_line=""; prd_hint=""
  case "$wf_status" in
    ok) wf_line="workflow：${wf_type}（必需产物：${wf_artifacts}；gates：${wf_gates}）"
        [[ -n "$wf_artifacts" && ",${wf_artifacts// /}," != *",prd.md,"* ]] && prd_hint="契约提示：本类型免 prd.md（9 模块 PRD 不适用）" ;;
    unknown) wf_line="workflow：未核（未知 workflow 类型：${wf_type}）" ;;
  esac
  if [[ -n "$dir" && -r "$dir/prd.md" ]]; then
    prd_path="$dir/prd.md"
    case "$prd_path" in
      "$PWD"/*) prd_rel="${prd_path#"$PWD"/}" ;;
      *) prd_rel="$prd_path" ;;
    esac
    ac="$(workbench_draft_ac_label "$dir/prd.md" 2>/dev/null || true)"
    if [[ -n "$ac" ]]; then ac_point="${prd_rel} §七（${ac}）"; else ac_point="${prd_rel} §七（AC 未解析）"; fi
  else
    ac_point="<待填（未找到任务目录 / 未找到 prd.md）>"
  fi
  printf '工作台 · 开工确认卡草稿 · %s（仅草稿，未写入文件）\n' "$task"
  [[ -n "$wf_line" ]] && printf '%s\n' "$wf_line"
  [[ -n "$prd_hint" ]] && printf '%s\n' "$prd_hint"
  printf '\n'
  printf '| 字段 | 内容 |\n| :--- | :--- |\n'
  printf '| 任务号 | %s |\n' "$task"
  printf '| 目标（一句话） | <待填> |\n'
  printf '| 角色链 | <待填> |\n'
  printf '| AC 指针 | %s |\n' "$ac_point"
  printf '| 门禁 | <待填> |\n'
  printf '| 红线 | <待填> |\n'
  printf '| 待澄清 / 待拍 | <待填> |\n'
  printf '| 设计类 | <待填> |\n'
  printf '| 发布节奏 | <待填> |\n'
  printf '| 用户确认结论 | <待填> |\n'
  return 0
}

workbench_draft_dispatch() { # <任务号> <角色> → 派单消息草稿（仅 stdout）
  local task="$1" role="$2" dir prd_path kick_path prd_ref kick_ref br ac ac_ref
  local wf_info wf_status wf_type wf_artifacts wf_gates wf_line prd_hint
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  wf_info="$(workbench_workflow_info "${dir:-}")"
  IFS=$'\x1f' read -r wf_status wf_type wf_artifacts wf_gates <<< "$wf_info"
  wf_line=""; prd_hint=""
  case "$wf_status" in
    ok) wf_line="workflow：${wf_type}（必需产物：${wf_artifacts}；gates：${wf_gates}）"
        [[ -n "$wf_artifacts" && ",${wf_artifacts// /}," != *",prd.md,"* ]] && prd_hint="契约提示：本类型免 prd.md（9 模块 PRD 不适用）" ;;
    unknown) wf_line="workflow：未核（未知 workflow 类型：${wf_type}）" ;;
  esac
  if [[ -n "$dir" ]]; then
    if [[ -r "$dir/prd.md" ]]; then
      prd_path="$dir/prd.md"
      case "$prd_path" in
        "$PWD"/*) prd_ref="${prd_path#"$PWD"/}" ;;
        *) prd_ref="$prd_path" ;;
      esac
      ac="$(workbench_draft_ac_label "$dir/prd.md" 2>/dev/null || true)"
      if [[ -n "$ac" ]]; then ac_ref="$ac"; else ac_ref="<待填>"; fi
    else
      prd_ref="<待填（未找到 prd.md）>"
      ac_ref="<待填>"
    fi
    if [[ -r "$dir/kickoff.md" ]]; then
      kick_path="$dir/kickoff.md"
      case "$kick_path" in
        "$PWD"/*) kick_ref="${kick_path#"$PWD"/}" ;;
        *) kick_ref="$kick_path" ;;
      esac
    else
      kick_ref="<待填（未找到 kickoff.md）>"
    fi
  else
    prd_ref="<待填（未找到任务目录 / 未找到 prd.md）>"
    kick_ref="<待填（未找到任务目录 / 未找到 kickoff.md）>"
    ac_ref="<待填>"
  fi
  br="$(workbench_task_branch "$task" 2>/dev/null || true)"
  [[ -n "$br" ]] || br="<待填>"
  printf '工作台 · 派单消息草稿 · %s · %s（仅草稿，未发送）\n\n' "$task" "$role"
  printf '[%s] 派单 · %s · 回执 done(lite)\n\n' "$task" "$role"
  printf '范围：<待填（一句话范围 + 交付物）>\n'
  printf 'PRD：%s\n' "$prd_ref"
  printf '开工卡：%s\n' "$kick_ref"
  printf '分支：%s\n' "$br"
  printf 'AC：%s\n' "$ac_ref"
  [[ -n "$wf_line" ]] && printf '%s\n' "$wf_line"
  [[ -n "$prd_hint" ]] && printf '%s\n' "$prd_hint"
  printf '\n'
  printf '三身份字段（回执必带）：\n'
  printf '可否：<待填：能 / 不能(<卡点>) / 需先定(<1–2 项>)>\n'
  printf '范围外（未做）：<待填>\n'
  printf '发现：<待填>\n\n'
  printf '数据通道：<待填>\n'
  printf '各态断言：<待填>\n'
  printf '作用域+变异：<待填>\n\n'
  printf '省 token：读文件先定位再取行段；搜索先 -l/-c 看命中面、同轮不重复；写文件一次到位、后续 edit 增量。\n\n'
  printf '回执必须经 intercom 发到本会话；写在自己会话里的文字我看不到。\n'
  return 0
}

workbench_draft_release_notes() { # <任务号> <版本号> → 发版说明草稿（仅 stdout，只读）
  local task="$1" ver="$2" dir today is_git=0 prev="" range="" range_note=""
  local log_lines="" h s subj t dir_rel task_list upd_list ncommits=0
  local -a pairs=() subjects=() tasks=()
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  today="$(date +%Y-%m-%d 2>/dev/null || printf '—')"
  if git rev-parse --git-dir >/dev/null 2>&1; then
    is_git=1
    prev="$(git describe --tags --abbrev=0 --exclude "v$ver" --exclude "$ver" 2>/dev/null || true)"
  fi
  if (( ! is_git )); then
    range_note="未找到 git 仓：无法确定提交范围（降级：请手工指定范围后补全）"
  elif [[ -z "$prev" ]]; then
    range_note="未找到上一 tag：无法确定提交范围（降级：请手工指定范围，如补打上一 tag 或对照 git log --oneline 手工填写）"
  else
    range="$prev..HEAD"
    log_lines="$(git log --pretty=format:'%h%x1f%s' "$range" 2>/dev/null || true)"
  fi
  if [[ -n "$log_lines" ]]; then
    while IFS=$'\x1f' read -r h s; do
      [[ -n "$h" ]] || continue
      pairs+=("${h}"$'\t'"${s}")
      subj="$(printf '%s\n' "$s" | sed -E 's/^[A-Za-z]+(\([A-Za-z0-9_-]+\))?!?:[[:space:]]*//')"
      subjects+=("$subj")
      while IFS= read -r t; do
        [[ -n "$t" ]] && tasks+=("$t")
      done < <(printf '%s\n' "$s" | grep -oE 'T[0-9]+|\([0-9]+\)' | sed -E 's/^\(([0-9]+)\)$/T\1/' || true)
    done <<< "$log_lines"
  fi
  tasks+=("$task")
  task_list="$(printf '%s\n' "${tasks[@]}" | awk 'NF && !seen[$0]++' | sort -V | paste -sd'、' -)"
  upd_list=""
  if (( ${#subjects[@]} > 0 )); then
    upd_list="$(printf '%s\n' "${subjects[@]}" | awk 'NF && !seen[$0]++')"
  fi
  ncommits="${#pairs[@]}"
  printf '# v%s\n\n' "$ver"
  printf -- '- 版本：v%s · 发布日：%s · 状态：待核验\n' "$ver" "$today"
  printf -- '- npm：待核验后回填（latest= / dist.integrity=）\n'
  if [[ -n "$range" ]]; then
    printf -- '- 范围：%s（草稿：源自 git log %s）\n' "$range" "$range"
  else
    printf -- '- 范围：未核（%s）\n' "$range_note"
  fi
  printf '\n## 本次更新\n\n'
  if [[ -n "$range" ]]; then
    printf '> 草稿：源自 git log %s，请 PM 改写为用户语言并核对。\n\n' "$range"
    if [[ -n "$upd_list" ]]; then
      while IFS= read -r subj; do
        [[ -n "$subj" ]] && printf -- '- %s\n' "$subj"
      done <<< "$upd_list"
    else
      printf -- '- （自上一 tag %s 以来无提交）\n' "$prev"
    fi
  else
    printf '> %s\n\n' "$range_note"
    printf -- '- <待填：无法自动生成提交条目，请手工补全本次更新>\n'
  fi
  printf '\n## ⚠️ 请留意\n\n'
  printf -- '- <待填：破坏性变更 / 行为变化 / 需用户注意的事项>\n'
  printf '\n## 升级说明\n\n'
  printf '```\n'
  printf 'pi install --local npm:nao-fleet@%s\n' "$ver"
  printf 'pi update --extensions\n'
  printf '```\n'
  printf '\n## 技术细节（可略过）\n\n'
  printf -- '- 任务号：%s\n' "$task_list"
  if [[ -n "$dir" ]]; then
    case "$dir" in "$PWD"/*) dir_rel="${dir#"$PWD"/}" ;; *) dir_rel="$dir" ;; esac
  else
    dir_rel="未找到（${task}）"
  fi
  printf -- '- 任务目录：%s\n' "$dir_rel"
  if [[ -n "$range" ]]; then
    printf -- '- 提交范围：%s（%d 条提交）\n' "$range" "$ncommits"
    if (( ncommits > 0 )); then
      printf -- '- 提交清单：\n'
      while IFS=$'\t' read -r h s; do
        [[ -n "$h" ]] && printf '  - %s %s\n' "$h" "$s"
      done <<< "$(printf '%s\n' "${pairs[@]}")"
    fi
  else
    printf -- '- 提交范围：未核（%s）\n' "$range_note"
  fi
  return 0
}

workbench_draft_acceptance_comment() { # <任务号> → 验收评论草稿（只读 stdout）
  local task="$1" root idx arch dir qaf issue="" br="" closes
  local qa_summary="未核（无 QA 报告）" key vals exit_val
  local idx_state arch_state archive_summary
  local ev_raw ev_status ev_sha ev_head ev_changed ev_total ev_note ev_line ev_extra
  local head_short="待提交" ac_rows="" ac_sum="" id body
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"

  # QA 门禁（与 acceptance 同一解析口径）
  if [[ -n "$dir" && -r "$dir/qa-verify.md" ]]; then
    qaf="$dir/qa-verify.md"
    declare -A qv=()
    for key in exit rc PASS SKIP DEGRADE NOTE FAIL; do
      vals="$(grep -oE "(^|[^A-Za-z0-9_])${key}=[0-9]+" "$qaf" 2>/dev/null | grep -oE '[0-9]+$' | awk '!s[$0]++' | paste -sd/ -)"
      qv[$key]="$vals"
    done
    exit_val="${qv[exit]:-${qv[rc]:-}}"
    if [[ -z "$exit_val" && -z "${qv[PASS]:-}" && -z "${qv[SKIP]:-}" && -z "${qv[DEGRADE]:-}" && -z "${qv[NOTE]:-}" && -z "${qv[FAIL]:-}" ]]; then
      qa_summary="未核（qa-verify.md 无门禁数字）"
    else
      qa_summary="exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      [[ -n "${qv[FAIL]:-}" ]] && qa_summary="$qa_summary · FAIL=${qv[FAIL]}"
    fi
    unset qv
  fi

  # 证据提交（复用 workbench_qa_evidence）
  ev_raw="$(workbench_qa_evidence "${dir:-}")"
  IFS=$'\x1f' read -r ev_status ev_sha ev_head ev_changed ev_total ev_note ev_line <<< "$ev_raw"
  ev_extra=""
  [[ -n "$ev_sha" ]] && ev_extra="提交 ${ev_sha:0:7}"
  [[ -n "$ev_head" ]] && ev_extra="${ev_extra:+$ev_extra / }HEAD ${ev_head:0:7}"

  # 归档摘要（与 acceptance 同口径）
  if [[ -r "$idx" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$idx"; then
      idx_state="仍存在 ${task} 行（未删除）"
    else
      idx_state="已删除 ${task} 行"
    fi
  else
    idx_state="未核（缺 task-idx.md）"
  fi
  if [[ -r "$arch" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$arch"; then arch_state="有归档行"; else arch_state="缺归档行"; fi
  else
    arch_state="未核（缺 task-archive.md）"
  fi
  archive_summary="task-idx：${idx_state} · task-archive：${arch_state}"
  if git rev-parse --git-dir >/dev/null 2>&1; then
    head_short="$(git rev-parse --short HEAD 2>/dev/null || true)"
    [[ -n "$head_short" ]] || head_short="待提交"
  fi

  # Issue：kickoff/任务目录 `Issue [#n]` → 在线 PR 关闭号（只读 gh）→ 占位
  issue="$(workbench_task_issue "$task" 2>/dev/null || true)"
  if [[ -z "$issue" ]] && workbench_gh_ok; then
    br="$(workbench_task_branch "$task" 2>/dev/null || true)"
    if [[ -n "$br" ]]; then
      issue="$(workbench_gh pr view "$br" --json body 2>/dev/null | grep -oE 'Closes[[:space:]]+#[0-9]+' | head -1 | grep -oE '[0-9]+' || true)"
    fi
  fi
  [[ -n "$issue" ]] || issue="<编号>"
  closes="#$issue"

  # AC 列表（prd.md §七 `- **ACn**：…`，截首句 ≤60 字符）
  if [[ -n "$dir" && -r "$dir/prd.md" ]]; then
    ac_rows="$(awk '
      function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
      { sub(/\r$/, "", $0) }
      /^##[[:space:]]*七/ { sec = 1; next }
      sec && /^##[[:space:]]/ { sec = 0 }
      sec && /^[[:space:]]*-[[:space:]]+\*\*AC[0-9A-Za-z]+\*\*/ {
        line = $0
        sub(/^[[:space:]]*-[[:space:]]+/, "", line)
        id = line; sub(/^\*\*/, "", id); sub(/\*\*.*/, "", id)
        body = line; sub(/^\*\*[^*]+\*\*/, "", body); sub(/^[[:space:]：:]+/, "", body)
        printf "%s\t%s\n", id, trim(body)
      }
    ' "$dir/prd.md" 2>/dev/null || true)"
  fi

  printf '**%s PM 验收：通过 / 不放行（请二选一，删另一项）**\n\n' "$task"
  printf '仅列事实，是否满足由 PM 人工判定。\n\n'
  printf -- '- 门禁：%s\n' "$qa_summary"
  printf -- '- 证据提交：%s%s\n' "${ev_line#证据提交：}" "${ev_extra:+（$ev_extra）}"
  printf -- '- 归档：%s\n' "$archive_summary"
  printf -- '- 归档行：随本分支提交（%s）\n' "$head_short"
  printf -- '- Closes %s\n\n' "$closes"
  printf '逐 AC：\n'
  if [[ -z "$ac_rows" ]]; then
    printf -- '- 未核（无 prd.md / 无 §七 AC）\n'
  else
    while IFS=$'\t' read -r id body; do
      [[ -n "$id" ]] || continue
      if command -v node >/dev/null 2>&1; then
        ac_sum="$(node -e '
          const s = process.argv[1] || "";
          let t = s.split(/[。！？!?\n]/)[0].trim() || s.trim();
          const cs = Array.from(t);
          if (cs.length > 60) t = cs.slice(0, 60).join("") + "…";
          process.stdout.write(t);
        ' "$body" 2>/dev/null || printf '%s' "$body")"
      else
        ac_sum="$(printf '%s' "$body" | awk -F '。' '{ print $1 }')"
      fi
      printf -- '- **%s**：待填（事实：%s）\n' "$id" "$ac_sum"
    done <<< "$ac_rows"
  fi
  printf '\n验收通过 = 授权合并；由 RD 执行 squash 合并（正文含 `Closes %s`）。\n' "$closes"
  return 0
}

workbench_draft_feedback() { # [<任务号>] → 机制反馈 Issue 正文草稿（只读 stdout；不写文件/不调 gh/不联网）
  local task="${1-}" root dir="" repo pkg ver="" os pi_ver="" br="" sha="" title=""
  local impact="" parts="" meta="" f
  repo="${CFG_FEEDBACK_SOURCE_REPO:-Nathan3303/nao-fleet}"
  root="$(tasks_index_root)"
  # 机制版本：机制包 package.json（读不到解码；不依赖网络）
  pkg="$SKILLS_DIR/package.json"
  if [[ -r "$pkg" ]]; then
    if command -v node >/dev/null 2>&1; then
      ver="$(node -e '
        try {
          const fs = require("node:fs");
          const j = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
          if (j && typeof j.version === "string") process.stdout.write(j.version.trim());
        } catch (e) {}
      ' "$pkg" 2>/dev/null || true)"
    fi
    if [[ -z "$ver" ]]; then
      ver="$(awk -F'"' '/^[[:space:]]*"version"[[:space:]]*:/ { print $4; exit }' "$pkg" 2>/dev/null || true)"
    fi
  fi
  [[ -n "$ver" ]] || ver="未核（无法读取机制版本）"
  # 环境：OS / pi（失败降级 <待填>；不联网、不阻塞）
  os="$(uname -srm 2>/dev/null || true)"
  os="$(printf '%s' "$os" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
  [[ -n "$os" ]] || os="<待填>"
  pi_ver=""
  if command -v pi >/dev/null 2>&1; then
    if command -v timeout >/dev/null 2>&1; then
      pi_ver="$(timeout 5s pi --version 2>/dev/null | head -1 || true)"
    else
      pi_ver="$(pi --version 2>/dev/null | head -1 || true)"
    fi
    pi_ver="$(printf '%s' "$pi_ver" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
  fi
  [[ -n "$pi_ver" ]] || pi_ver="<待填>"
  # 任务上下文（可选 <任务号>；命名与既有 draft 降级口径一致：未知任务仍 rc=0）
  if [[ -n "$task" ]]; then
    dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
    if [[ -n "$dir" && -d "$dir" ]]; then
      br="$(workbench_task_branch "$task" 2>/dev/null || true)"
      if command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
        sha="$(git rev-parse --short HEAD 2>/dev/null || true)"
      fi
      for f in "$root/task-idx.md" "$root/task-archive.md"; do
        [[ -r "$f" ]] || continue
        title="$(awk -v id="$task" '
          { sub(/\r$/, "", $0) }
          $0 ~ "^-[[:space:]]+" id "[[:space:]]*·" {
            line = $0; sub(/^-[[:space:]]+/, "", line)
            n = split(line, p, /[[:space:]]*·[[:space:]]*/)
            if (p[1] == id && p[2] != "") { print p[2]; exit }
          }
        ' "$f" 2>/dev/null || true)"
        [[ -n "$title" ]] && break
      done
      [[ -n "$br" ]] && parts="分支 \`${br}\`"
      [[ -n "$sha" ]] && parts="${parts:+$parts，}提交 \`${sha}\`"
      [[ -n "$title" ]] && meta="${parts:+$parts；}${title}"
      if [[ -n "$meta" ]]; then
        impact="- 发现于任务 ${task}（${meta}）"
      else
        impact="- 发现于任务 ${task}"
      fi
    else
      impact="- 发现于任务 ${task}（未找到任务目录，已省略分支/提交/标题）"
    fi
  fi
  printf '<!--\n'
  printf '提交前两件事（缺一不可）：\n'
  printf '1. 去重：gh issue list -R %s --search "<关键词>" --state open\n' "$repo"
  printf '   —— 命中就补评论，不要新开。\n'
  printf '2. 用户确认：本仓 issue 一律经该仓 PM 提交，且须用户确认。worker 只能在本仓内自行开单。\n'
  printf '   未经用户确认不得提交跨仓 / 源仓 Issue；本稿由 workbench draft feedback 只读生成（不写文件、不调 gh、不联网）。\n'
  printf '提交示例：gh issue create -R %s --label mechanism --title "[机制] <一句话标题>" --body-file <file>\n' "$repo"
  printf -- '-->\n\n'
  printf '## 现象（期望 vs 实际）\n\n'
  printf '<!-- 一句话说清「应该怎样」和「实际怎样」。 -->\n\n'
  printf -- '- **期望**：<待填>\n'
  printf -- '- **实际**：<待填>\n\n'
  printf '## 复现（命令 + 输出）\n\n'
  printf '```text\n# 实际执行过的机制命令（粘贴原样，不要转述）\n```\n\n'
  printf '```text\n# 其真实输出（含 exit code）\n```\n\n'
  printf -- '- **机制版本**：%s（`./.pi/nao-fleet.sh --version` 或 `.pi/settings.json` 的 pin）\n\n' "$ver"
  printf '## 影响面\n\n'
  [[ -n "$impact" ]] && printf '%s\n' "$impact"
  printf '<!-- 哪个角色 / 哪条流程被卡住；是否影响已发布版本（影响则记 tag）。 -->\n\n'
  printf '## 环境\n\n'
  printf -- '- 宿主：herdr（TUI / app 联动仓）\n'
  printf -- '- pi 版本：%s\n' "$pi_ver"
  printf -- '- OS：%s\n\n' "$os"
  printf '**提交前自检**：只填机制命令与输出，不含下游业务代码、凭证、绝对家目录路径。\n'
  return 0
}

# ---------------------------------------------------------------------------
# release · 发布形态解析（auto：仓根 package.json 可发布 ⇒ npm，否则 tag）
workbench_release_kind() {
  local k="${CFG_RELEASE_KIND:-auto}" root pkg
  case "$k" in
    auto)
      root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
      pkg="$root/package.json"
      if [[ -r "$pkg" ]] && command -v node >/dev/null 2>&1; then
        if node -e '
          const fs = require("node:fs");
          let j;
          try { j = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); } catch (e) { process.exit(1); }
          const name = j && typeof j.name === "string" ? j.name.trim() : "";
          const ver = j && typeof j.version === "string" ? j.version.trim() : "";
          if (name && ver && j.private !== true) process.exit(0);
          process.exit(1);
        ' "$pkg" 2>/dev/null; then
          printf 'npm\n'; return 0
        fi
      fi
      printf 'tag\n'; return 0 ;;
    npm|tag|none|custom) printf '%s\n' "$k"; return 0 ;;
    *) return 1 ;;
  esac
}

# notes 用户正文核对（T718）：只扫 `## 本次更新` / `## ⚠️ 请留意` 到下一个 `## `；`技术细节` 不扫。
# 词表集中在本函数的 awk 内（单源；参考页同步口径）；只读、不阻断 release prep。
workbench_notes_lint() { # <release-notes 文件> → 核对结论行（只读 stdout）
  local f="${1-}"
  awk '
    { sub(/\r$/, "", $0) }
    function add(tok) {
      total++
      if (total <= 5) shown = shown (shown == "" ? "" : "；") "L" NR ": " tok
    }
    function isword(c) { return c ~ /^[A-Za-z0-9_]$/ }
    function scan(line,    i, n, rest, tok, pre, post, words, lits) {
      # 路径 / 文件名（区分大小写）
      n = split(".nao-fleet/ .agents/ docs/ qa-verify.md prd.md kickoff.md task-idx.md workflows.yaml workflow.txt functions.txt release-notes-v fix-note.md notes.md research.md", words, " ")
      for (i = 1; i <= n; i++) if (index(line, words[i]) > 0) add(words[i])
      # 内部任务号（词边界 T + 3–4 位数字）
      rest = line
      while (match(rest, /T[0-9]+/)) {
        tok = substr(rest, RSTART, RLENGTH)
        pre = (RSTART > 1) ? substr(rest, RSTART - 1, 1) : ""
        post = (RSTART + RLENGTH <= length(rest)) ? substr(rest, RSTART + RLENGTH, 1) : ""
        if (length(tok) >= 4 && length(tok) <= 5 && (pre == "" || !isword(pre)) && (post == "" || !isword(post))) add(tok)
        rest = substr(rest, RSTART + RLENGTH)
      }
      # 内部术语 / 实现词
      rest = line
      while (match(rest, /schema:[0-9]/)) {
        add(substr(rest, RSTART, RLENGTH))
        rest = substr(rest, RSTART + RLENGTH)
      }
      n = split("schema 仍为|warn-only|stdout|stderr|rc=|exit=|HEAD=", lits, "|")
      for (i = 1; i <= n; i++) if (index(line, lits[i]) > 0) add(lits[i])
      # 内部标识（小写下划线函数名）
      rest = line
      while (match(rest, /(workbench|tasks|check)_[a-z_]+/)) {
        add(substr(rest, RSTART, RLENGTH))
        rest = substr(rest, RSTART + RLENGTH)
      }
    }
    /^##[[:space:]]/ {
      if ($0 ~ /^##[[:space:]]*本次更新/) { sec = 1; next }
      if ($0 ~ /^##[[:space:]]*.*请留意/) { sec = 1; next }
      sec = 0; next
    }
    sec { scan($0) }
    END {
      if (total == 0) printf "✅ 无内部痕迹\n"
      else if (total <= 5) printf "⚠️ %d 处疑似内部痕迹（%s）——建议移入技术细节节（由 PM/QA 判断）\n", total, shown
      else printf "⚠️ %d 处疑似内部痕迹（%s；…共 %d 处）——建议移入技术细节节（由 PM/QA 判断）\n", total, shown, total
    }
  ' "$f" 2>/dev/null || printf '未核（无法读取发版说明）\n'
}

# release prep：发布前只读核对（固定 5 节；缺项/离线标未核/缺失，不阻断）
workbench_release_prep() { # <任务号>
  local task="$1" root idx arch dir repo_root notes_file=""
  root="$(tasks_index_root)"; idx="$root/task-idx.md"; arch="$root/task-archive.md"
  dir="$(workbench_task_dir "$task" 2>/dev/null || true)"
  repo_root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

  # ---- 1. 发版说明 ----
  local -a rn_lines=()
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    rn_lines=(
      "- 存在：缺失（任务目录不存在：$task）"
      "- 状态：未核（缺发版说明）"
      "- 表格：未核（缺发版说明）"
      "- 标题版本：未核（缺发版说明）"
    )
  else
    shopt -s nullglob
    local -a rn_files=("$dir"/release-notes-v*.md)
    shopt -u nullglob
    if (( ${#rn_files[@]} == 0 )); then
      rn_lines=(
        "- 存在：缺失（任务目录无 release-notes-v*.md）"
        "- 状态：未核（缺发版说明）"
        "- 表格：未核（缺发版说明）"
        "- 标题版本：未核（缺发版说明）"
      )
    else
      local rn_file rn_base rn_status rn_table rn_title rn_expected tline h1
      rn_file="$(printf '%s\n' "${rn_files[@]}" | LC_ALL=C sort | head -1)"
      notes_file="$rn_file"
      rn_base="${rn_file##*/}"
      if tr -d '\r' < "$rn_file" 2>/dev/null | grep -qE '状态[:：][[:space:]]*待核验' 2>/dev/null; then
        rn_status="待核验"
      elif tr -d '\r' < "$rn_file" 2>/dev/null | grep -qE '状态[:：][[:space:]]*已核验' 2>/dev/null; then
        rn_status="已核验"
      else
        rn_status="$(tr -d '\r' < "$rn_file" 2>/dev/null | grep -oE '状态[:：][[:space:]]*[^ ·]+' | head -1 | sed -E 's/^状态[:：][[:space:]]*//' || true)"
        [[ -n "$rn_status" ]] || rn_status="未核（未找到状态行）"
      fi
      tline="$(tr -d '\r' < "$rn_file" 2>/dev/null | grep -nE '^[[:space:]]*\|.*\|' | head -1 | cut -d: -f1 || true)"
      if [[ -n "$tline" ]]; then rn_table="有表格（第 ${tline} 行）"; else rn_table="无表格"; fi
      h1="$(tr -d '\r' < "$rn_file" 2>/dev/null | grep -m1 -E '^#[[:space:]]+' | sed -E 's/^#[[:space:]]+//; s/[[:space:]]+$//' || true)"
      rn_expected="$(printf '%s' "$rn_base" | sed -nE 's/^release-notes-(v?[0-9][0-9A-Za-z._-]*)\.md$/\1/p')"
      if [[ -z "$h1" ]]; then
        rn_title="未核（缺一级标题）"
      elif [[ -n "$rn_expected" && "$h1" == "$rn_expected" ]]; then
        rn_title="${h1}（与文件名一致）"
      elif [[ -n "$rn_expected" && "$h1" == *"$rn_expected"* ]]; then
        rn_title="${h1}（含版本 ${rn_expected}）"
      elif [[ -n "$rn_expected" ]]; then
        rn_title="${h1}（与文件名 ${rn_expected} 不一致）"
      else
        rn_title="${h1}（文件名未含版本）"
      fi
      rn_lines=(
        "- 存在：是（${rn_base}）"
        "- 状态：${rn_status}"
        "- 表格：${rn_table}"
        "- 标题版本：${rn_title}"
      )
    fi
  fi

  # ---- 2. 版本一致性（package.json / package-lock.json；不存在 n/a）----
  local -a ver_lines=()
  local pkgf="$repo_root/package.json" lockf="$repo_root/package-lock.json"
  if [[ ! -f "$pkgf" && ! -f "$lockf" ]]; then
    ver_lines=("- n/a（无 package.json / package-lock.json）")
  elif [[ ! -f "$pkgf" ]]; then
    ver_lines=("- n/a（无 package.json，仅有 package-lock.json）")
  elif ! command -v node >/dev/null 2>&1; then
    ver_lines=("- 未核（缺 node，无法解析版本）")
  else
    local vin="" pv="" lv="" lock_exists=""
    if vin="$(node -e '
      const fs = require("node:fs");
      const p = process.argv[1], l = process.argv[2];
      let pkg;
      try { pkg = JSON.parse(fs.readFileSync(p, "utf8")); } catch (e) { process.exit(2); }
      const pv = pkg && typeof pkg.version === "string" ? pkg.version.trim() : "";
      let lv = "", exists = "0";
      if (fs.existsSync(l)) {
        exists = "1";
        let lock;
        try { lock = JSON.parse(fs.readFileSync(l, "utf8")); } catch (e) { process.exit(3); }
        if (lock && typeof lock.version === "string") lv = lock.version.trim();
        else if (lock && lock.packages && lock.packages[""] && typeof lock.packages[""].version === "string") lv = lock.packages[""].version.trim();
      }
      process.stdout.write(pv + "\x1f" + lv + "\x1f" + exists);
    ' "$pkgf" "$lockf" 2>/dev/null)"; then
      IFS=$'\x1f' read -r pv lv lock_exists <<< "$vin"
      if [[ -z "$pv" ]]; then
        ver_lines=("- 未核（package.json 缺 version）")
      elif [[ "$lock_exists" != "1" ]]; then
        ver_lines=("- package.json=${pv} · package-lock.json=n/a（不存在）")
      elif [[ -z "$lv" ]]; then
        ver_lines=("- 未核（package-lock.json 缺 version）")
      elif [[ "$pv" == "$lv" ]]; then
        ver_lines=("- 一致：package.json=${pv} · package-lock.json=${lv}")
      else
        ver_lines=("- 不一致：package.json=${pv} · package-lock.json=${lv}")
      fi
    else
      ver_lines=("- 未核（package.json 或 package-lock.json 无法解析）")
    fi
  fi

  # ---- 3. PR 检查（gh 在线核「文档同步」+ Closes #n；离线未核）----
  local -a pr_lines=()
  local br="" pr_raw="" pr_fields=""
  br="$(workbench_task_branch "$task" 2>/dev/null || true)"
  if ! workbench_gh_ok; then
    pr_lines=(
      "- 状态：未核（离线）"
      "- 正文含「文档同步」：未核（离线）"
      "- 正文含 Closes #n：未核（离线）"
    )
  elif [[ -z "$br" ]]; then
    pr_lines=(
      "- 状态：未核（未找到任务分支）"
      "- 正文含「文档同步」：未核（未找到任务分支）"
      "- 正文含 Closes #n：未核（未找到任务分支）"
    )
  else
    pr_raw="$(workbench_gh pr view "$br" --json number,state,isDraft,body 2>/dev/null || true)"
    if [[ -n "$pr_raw" ]] && command -v node >/dev/null 2>&1; then
      pr_fields="$(printf '%s\n' "$pr_raw" | node -e '
        let s = ""; try { s = require("node:fs").readFileSync(0, "utf8"); } catch (e) {}
        let j; try { j = JSON.parse(s); } catch (e) { process.exit(2); }
        const body = typeof j.body === "string" ? j.body : "";
        const doc = /文档同步/.test(body) ? "是" : "否";
        const nums = []; const re = /Closes\s+#([0-9]+)/gi; let m;
        while ((m = re.exec(body))) nums.push(m[1]);
        const closes = nums.length ? ("是（" + nums.map((n) => "#" + n).join(" ") + "）") : "否";
        process.stdout.write([j.number === undefined ? "?" : j.number, String(j.state || "未核"), doc, closes].join("\x1f"));
      ' 2>/dev/null)" || pr_fields=""
    fi
    if [[ -n "$pr_fields" ]]; then
      local pr_num pr_state pr_doc pr_closes
      IFS=$'\x1f' read -r pr_num pr_state pr_doc pr_closes <<< "$pr_fields"
      pr_lines=(
        "- PR：#${pr_num} · ${pr_state}"
        "- 正文含「文档同步」：${pr_doc}"
        "- 正文含 Closes #n：${pr_closes}"
      )
    else
      pr_lines=(
        "- 状态：未核（gh 查询失败）"
        "- 正文含「文档同步」：未核（gh 查询失败）"
        "- 正文含 Closes #n：未核（gh 查询失败）"
      )
    fi
  fi

  # ---- 4. 门禁数字（解析 qa-verify.md）----
  local -a gate_lines=()
  if [[ -z "$dir" || ! -d "$dir" ]]; then
    gate_lines=("- 未核（任务目录不存在：$task）")
  elif [[ ! -r "$dir/qa-verify.md" ]]; then
    gate_lines=("- 未核（缺 qa-verify.md）")
  else
    local qaf="$dir/qa-verify.md" qa_line key vals exit_val
    declare -A qv=()
    for key in exit rc PASS SKIP DEGRADE NOTE FAIL; do
      vals="$(grep -oE "(^|[^A-Za-z0-9_])${key}=[0-9]+" "$qaf" 2>/dev/null | grep -oE '[0-9]+$' | awk '!s[$0]++' | paste -sd/ -)"
      qv[$key]="$vals"
    done
    exit_val="${qv[exit]:-${qv[rc]:-}}"
    if [[ -z "$exit_val" && -z "${qv[PASS]:-}" && -z "${qv[SKIP]:-}" && -z "${qv[DEGRADE]:-}" && -z "${qv[NOTE]:-}" && -z "${qv[FAIL]:-}" ]]; then
      gate_lines=("- 未核（qa-verify.md 无门禁数字）")
    else
      qa_line="- exit=${exit_val:-未核} · PASS=${qv[PASS]:-未核} · SKIP=${qv[SKIP]:-未核} · DEGRADE=${qv[DEGRADE]:-未核} · NOTE=${qv[NOTE]:-未核}"
      [[ -n "${qv[FAIL]:-}" ]] && qa_line="$qa_line · FAIL=${qv[FAIL]}"
      gate_lines=("$qa_line")
    fi
    unset qv
  fi

  # ---- 5. 归档·工作区 ----
  local idx_state arch_state ws
  if [[ -r "$idx" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$idx"; then
      idx_state="仍存在 ${task} 行（未删除）"
    else
      idx_state="已删除 ${task} 行"
    fi
  else
    idx_state="未核（缺 task-idx.md）"
  fi
  if [[ -r "$arch" ]]; then
    if grep -qE "^- ${task}([[:space:]]|·)" "$arch"; then
      arch_state="有归档行"
    else
      arch_state="缺归档行"
    fi
  else
    arch_state="未核（缺 task-archive.md）"
  fi
  if git rev-parse --git-dir >/dev/null 2>&1; then
    if [[ -z "$(git status --porcelain 2>/dev/null)" ]]; then ws="干净"; else ws="有未提交改动"; fi
  else
    ws="未核（非 git 仓）"
  fi

  # ---- 发布环境防呆（T703：有 prepack 且缺 tsc ⇒ 仅提示，不改 rc/节）----
  local prepack_present=0
  if [[ -r "$pkgf" ]]; then
    if command -v node >/dev/null 2>&1; then
      if node -e '
        const fs = require("node:fs");
        let pkg; try { pkg = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); } catch (e) { process.exit(1); }
        const p = pkg && pkg.scripts && typeof pkg.scripts.prepack === "string" ? pkg.scripts.prepack.trim() : "";
        process.exit(p ? 0 : 1);
      ' "$pkgf" 2>/dev/null; then prepack_present=1; fi
    elif grep -qE '"prepack"[[:space:]]*:[[:space:]]*"[^"]+"' "$pkgf" 2>/dev/null; then
      prepack_present=1
    fi
  fi

  # ---- 输出（固定 5 节）----
  printf '工作台 · 发布前核对 · %s\n' "$task"
  printf '\n== 发版说明 ==\n'
  printf '%s\n' "${rn_lines[@]}"
  printf '\n== 版本一致性 ==\n'
  printf '%s\n' "${ver_lines[@]}"
  printf '\n== PR 检查 ==\n'
  printf '%s\n' "${pr_lines[@]}"
  printf '\n== 门禁数字 ==\n'
  printf '%s\n' "${gate_lines[@]}"
  printf '\n== 归档·工作区 ==\n'
  printf -- '- task-idx：%s\n' "$idx_state"
  printf -- '- task-archive：%s\n' "$arch_state"
  printf -- '- 工作区：%s\n' "$ws"
  if [[ -n "$notes_file" && -r "$notes_file" ]]; then
    printf '\nnotes 用户正文核对：%s\n' "$(workbench_notes_lint "$notes_file")"
  fi
  if (( prepack_present )) && [[ ! -e "$repo_root/node_modules/.bin/tsc" ]]; then
    printf '\n提示：package.json 含 prepack 且缺 node_modules/.bin/tsc；发布前先 npm ci，或门禁已过时用 npm publish --ignore-scripts。\n'
  fi
  return 0
}

# release verify：发布后核验（rc 0 通过 / 1 不通过 / 2 未核；未通过绝不输出「已核验」）
# T699 契约：这是用户显式调用的核验命令，npm view / gh release 只允许出现在本函数体内，
# 不是 ensure/spawn 路径的静默联网；静态守卫作用域见 tests/t4/cases/23 AC7（curl/wget 仍全局禁止）。
workbench_release_verify() { # <版本号>
  local ver_raw="$1" ver="${1#v}" kind
  local root; root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  if ! kind="$(workbench_release_kind)"; then
    printf '工作台 · 发布核验 · %s\n发布形态：未知\n\n== 核验结果 ==\n- 结果：未核（release.kind 非法）\n' "$ver_raw"
    return 2
  fi
  printf '工作台 · 发布核验 · %s\n' "$ver_raw"
  printf '发布形态：%s\n' "$kind"

  if [[ "$kind" == "npm" ]]; then
    local pkgf="$root/package.json" pkg="" latest="" reg_int=""
    if [[ -r "$pkgf" ]] && command -v node >/dev/null 2>&1; then
      pkg="$(node -e '
        const fs = require("node:fs");
        try { const j = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
          if (j && typeof j.name === "string") process.stdout.write(j.name.trim());
        } catch (e) {}
      ' "$pkgf" 2>/dev/null || true)"
    fi
    if [[ -z "$pkg" ]]; then
      printf '\n== 核验结果 ==\n- 结果：未核（缺 package.json name）\n'
      return 2
    fi
    if ! command -v npm >/dev/null 2>&1; then
      printf '\n== 核验结果 ==\n- 结果：未核（无 npm）\n'
      return 2
    fi
    latest="$(npm view "$pkg" dist-tags.latest 2>/dev/null | tr -d '\r\n' || true)"
    reg_int="$(npm view "$pkg" dist.integrity 2>/dev/null | tr -d '\r\n' || true)"
    if [[ -z "$latest" || -z "$reg_int" ]]; then
      printf '\n== 核验结果 ==\n- 结果：未核（npm view 失败或网络不可用）\n'
      return 2
    fi
    local pack_dir="" pack_json="" tarball="" hash_info="" tarball_int="" tarball_bytes=""
    pack_dir="$(mktemp -d "${TMPDIR:-/tmp}/nao-release-pack-XXXXXX" 2>/dev/null || true)"
    if [[ -z "$pack_dir" || ! -d "$pack_dir" ]]; then
      printf '\n== 核验结果 ==\n- 结果：未核（无法创建 npm pack 临时目录）\n'
      return 2
    fi
    if ! pack_json="$(npm pack --json --ignore-scripts --pack-destination "$pack_dir" 2>/dev/null)"; then
      rm -rf "$pack_dir"
      printf '\n== 核验结果 ==\n- 结果：未核（npm pack 失败）\n'
      return 2
    fi
    if command -v node >/dev/null 2>&1; then
      tarball="$(printf '%s\n' "$pack_json" | node -e '
        let s = ""; try { s = require("node:fs").readFileSync(0, "utf8"); } catch (e) {}
        let j; try { j = JSON.parse(s); } catch (e) { process.exit(2); }
        const rec = Array.isArray(j) ? j[0] : j;
        process.stdout.write(rec && typeof rec.filename === "string" ? rec.filename : "");
      ' 2>/dev/null || true)"
    fi
    if [[ -n "$tarball" && "$tarball" != /* ]]; then tarball="$pack_dir/$tarball"; fi
    if [[ -z "$tarball" || ! -f "$tarball" ]]; then
      rm -rf "$pack_dir"
      printf '\n== 核验结果 ==\n- 结果：未核（npm pack 未产出 tarball）\n'
      return 2
    fi
    if command -v node >/dev/null 2>&1; then
      hash_info="$(node -e '
        const fs = require("node:fs"), crypto = require("node:crypto");
        const b = fs.readFileSync(process.argv[1]);
        process.stdout.write("sha512-" + crypto.createHash("sha512").update(b).digest("base64") + "\x1f" + b.length);
      ' "$tarball" 2>/dev/null || true)"
    fi
    rm -rf "$pack_dir"
    if [[ -z "$hash_info" ]]; then
      printf '\n== 核验结果 ==\n- 结果：未核（无法计算 tarball 摘要）\n'
      return 2
    fi
    IFS=$'\x1f' read -r tarball_int tarball_bytes <<< "$hash_info"
    if [[ "$latest" != "$ver" ]]; then
      printf '\n== 核验结果 ==\n- latest=%s · 目标=%s\n- 结果：不通过（latest 与目标版本不一致）\n' "$latest" "$ver"
      return 1
    fi
    if [[ "$tarball_int" != "$reg_int" ]]; then
      printf '\n== 核验结果 ==\n- latest=%s\n- 本地 integrity=%s\n- registry integrity=%s\n- 结果：不通过（integrity 与本地 tarball 不一致）\n' "$latest" "$tarball_int" "$reg_int"
      return 1
    fi
    printf '\n== 可粘贴回填行 ==\n'
    printf -- '- 版本：v%s · 状态：已核验 · latest=%s · integrity=%s · 字节数=%s\n' "$ver" "$latest" "$reg_int" "$tarball_bytes"
    return 0

  elif [[ "$kind" == "tag" ]]; then
    local tag="v$ver"
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
      printf '\n== 核验结果 ==\n- 结果：未核（非 git 仓）\n'
      return 2
    fi
    if ! git show-ref --verify --quiet "refs/tags/$tag"; then
      printf '\n== 核验结果 ==\n- tag=%s\n- 结果：不通过（tag 不存在）\n' "$tag"
      return 1
    fi
    if ! git rev-parse --verify --quiet main >/dev/null 2>&1; then
      printf '\n== 核验结果 ==\n- tag=%s\n- 结果：未核（缺 main 分支）\n' "$tag"
      return 2
    fi
    if ! git merge-base --is-ancestor "$tag" main 2>/dev/null; then
      printf '\n== 核验结果 ==\n- tag=%s\n- 结果：不通过（tag 不是 main 的祖先）\n' "$tag"
      return 1
    fi
    local gh_note="未核（离线）"
    if workbench_gh_ok; then
      local rel_raw="" rel_fields="" rel_title="" rel_draft=""
      rel_raw="$(workbench_gh release view "$tag" --json title,isDraft 2>/dev/null || true)"
      if [[ -n "$rel_raw" ]] && command -v node >/dev/null 2>&1; then
        rel_fields="$(printf '%s\n' "$rel_raw" | node -e '
          let s = ""; try { s = require("node:fs").readFileSync(0, "utf8"); } catch (e) {}
          let j; try { j = JSON.parse(s); } catch (e) { process.exit(2); }
          const title = typeof j.title === "string" ? j.title : "";
          process.stdout.write(title + "\x1f" + (j.isDraft === true ? "true" : "false"));
        ' 2>/dev/null || true)"
      fi
      if [[ -z "$rel_fields" ]]; then
        printf '\n== 核验结果 ==\n- tag=%s · 在 main 上=是\n- 结果：未核（gh release 查询失败）\n' "$tag"
        return 2
      fi
      IFS=$'\x1f' read -r rel_title rel_draft <<< "$rel_fields"
      if [[ "$rel_draft" == "true" ]]; then
        printf '\n== 核验结果 ==\n- tag=%s · 在 main 上=是\n- 结果：不通过（Release 仍是 draft）\n' "$tag"
        return 1
      fi
      if [[ "$rel_title" != "$tag" ]]; then
        printf '\n== 核验结果 ==\n- tag=%s · 在 main 上=是\n- 结果：不通过（Release 标题非裸版本：%s）\n' "$tag" "${rel_title:-空}"
        return 1
      fi
      gh_note="Release=标题裸版本且非 draft"
    fi
    printf '\n== 可粘贴回填行 ==\n'
    printf -- '- 版本：v%s · 状态：已核验 · tag=%s · 在 main 上=是 · %s\n' "$ver" "$tag" "$gh_note"
    return 0

  elif [[ "$kind" == "none" ]]; then
    printf '\n== 核验结果 ==\n- 结果：不适用（release.kind=none）\n'
    return 0

  elif [[ "$kind" == "custom" ]]; then
    local vcmd="${CFG_RELEASE_VERIFY:-}"
    if [[ -z "$vcmd" ]]; then
      printf '\n== 核验结果 ==\n- 结果：未核（缺 release.verify 命令）\n'
      return 2
    fi
    local vrc=0
    ( cd "$root" && bash -c "$vcmd" ) >/dev/null 2>&1 || vrc=$?
    if (( vrc == 0 )); then
      printf '\n== 可粘贴回填行 ==\n'
      printf -- '- 版本：v%s · 状态：已核验 · 形态=custom · verify rc=0\n' "$ver"
      return 0
    fi
    printf '\n== 核验结果 ==\n- 形态=custom · 结果：不通过（verify 命令 rc=%s）\n' "$vrc"
    return 1
  fi

  printf '\n== 核验结果 ==\n- 结果：未核（未知 release.kind：%s）\n' "$kind"
  return 2
}

# ---------------------------------------------------------------------------
# 入口：workbench <acceptance|stale|draft|release> [任务号/子模式] [...]
cmd_workbench() { # [<子模式>] [<参数...>]
  local sub="${1:-}" arg="${2:-}" extra="${3:-}" extra2="${4:-}" extra3="${5:-}"
  if $JSON_OUT && [[ "$sub" != "acceptance" ]]; then
    printf '[fleet] --json 仅用于 workbench acceptance <任务号>：nao-fleet.sh workbench acceptance <任务号> --json（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
    return 2
  fi
  case "$sub" in
    draft)
      local dsub="${arg}" darg="${extra}" drole="${extra2}"
      if [[ -n "$extra3" ]]; then
        printf '[fleet] workbench draft 参数过多：nao-fleet.sh workbench draft issue|kickoff|dispatch|acceptance-comment <任务号> [角色] | release-notes <任务号> <X.Y.Z> | feedback [<任务号>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      case "$dsub" in
        issue|kickoff|acceptance-comment)
          if [[ -z "$darg" ]]; then
            printf '[fleet] workbench draft %s 需要任务号：nao-fleet.sh workbench draft %s <任务号>（%s）\n' "$dsub" "$dsub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$darg" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench draft %s 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$dsub" "$darg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ -n "$drole" ]]; then
            printf '[fleet] workbench draft %s 只接受一个任务号：nao-fleet.sh workbench draft %s <任务号>（%s）\n' "$dsub" "$dsub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          case "$dsub" in
            issue) workbench_draft_issue "$darg" ;;
            kickoff) workbench_draft_kickoff "$darg" ;;
            acceptance-comment) workbench_draft_acceptance_comment "$darg" ;;
          esac
          return $? ;;
        dispatch)
          if [[ -z "$darg" ]]; then
            printf '[fleet] workbench draft dispatch 需要任务号：nao-fleet.sh workbench draft dispatch <任务号> <角色>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$darg" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench draft dispatch 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$darg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ -z "$drole" ]]; then
            printf '[fleet] workbench draft dispatch 需要角色：nao-fleet.sh workbench draft dispatch <任务号> <角色>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$drole" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench draft dispatch 角色非法: %s（仅字母/数字/-/_）（%s）\n' "$drole" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          workbench_draft_dispatch "$darg" "$drole"
          return $? ;;
        release-notes)
          if [[ -z "$darg" ]]; then
            printf '[fleet] workbench draft release-notes 需要任务号：nao-fleet.sh workbench draft release-notes <任务号> <X.Y.Z>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$darg" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench draft release-notes 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$darg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ -z "$drole" ]]; then
            printf '[fleet] workbench draft release-notes 需要版本号：nao-fleet.sh workbench draft release-notes <任务号> <X.Y.Z>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$drole" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            printf '[fleet] workbench draft release-notes 版本号非法: %s（须 X.Y.Z，例如 0.62.0；%s）\n' "$drole" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          workbench_draft_release_notes "$darg" "$drole"
          return $? ;;
        feedback)
          if [[ -n "$drole" ]]; then
            printf '[fleet] workbench draft feedback 只接受一个任务号：nao-fleet.sh workbench draft feedback [<任务号>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ -n "$darg" && ! "$darg" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench draft feedback 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$darg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          workbench_draft_feedback "${darg:-}"
          return $? ;;
        "")
          printf '[fleet] workbench draft 需要子模式：issue|kickoff|dispatch|acceptance-comment <任务号> [角色] | release-notes <任务号> <X.Y.Z> | feedback [<任务号>]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2 ;;
        *)
          printf '[fleet] 未知 workbench draft 子模式：%s（可用：issue / kickoff / dispatch / acceptance-comment / release-notes / feedback；%s）\n' "$dsub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2 ;;
      esac ;;
    acceptance)
      if [[ -n "$extra" || -n "$extra2" ]]; then
        printf '[fleet] workbench acceptance 只接受一个任务号：nao-fleet.sh workbench acceptance <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      if [[ -z "$arg" ]]; then
        printf '[fleet] workbench acceptance 需要任务号：nao-fleet.sh workbench acceptance <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      if [[ ! "$arg" =~ ^[A-Za-z0-9_-]+$ ]]; then
        printf '[fleet] workbench acceptance 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$arg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      workbench_acceptance "$arg"
      return $? ;;
    stale)
      if [[ "$arg" == "--all" ]]; then
        if [[ -n "$extra" || -n "$extra2" ]]; then
          printf '[fleet] workbench stale --all 不接受额外参数：nao-fleet.sh workbench stale --all（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2
        fi
        workbench_stale_all
        return $?
      fi
      if [[ -n "$arg" || -n "$extra" || -n "$extra2" ]]; then
        printf '[fleet] workbench stale 只接受 --all（或省略）：nao-fleet.sh workbench stale [--all]（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      workbench_stale
      return $? ;;
    release)
      local rsub="${arg}" rarg="${extra}"
      if [[ -n "$extra2" ]]; then
        printf '[fleet] workbench release %s 参数过多：nao-fleet.sh workbench release prep <任务号> | verify <版本号>（%s）\n' "${rsub:-?}" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
        return 2
      fi
      case "$rsub" in
        prep)
          if [[ -z "$rarg" ]]; then
            printf '[fleet] workbench release prep 需要任务号：nao-fleet.sh workbench release prep <任务号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$rarg" =~ ^[A-Za-z0-9_-]+$ ]]; then
            printf '[fleet] workbench release prep 任务号非法: %s（仅字母/数字/-/_）（%s）\n' "$rarg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          workbench_release_prep "$rarg"
          return $? ;;
        verify)
          if [[ -z "$rarg" ]]; then
            printf '[fleet] workbench release verify 需要版本号：nao-fleet.sh workbench release verify <版本号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          if [[ ! "$rarg" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([-+][0-9A-Za-z.-]+)?$ ]]; then
            printf '[fleet] workbench release verify 版本号非法: %s（示例：0.57.0 或 v0.57.0；%s）\n' "$rarg" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
            return 2
          fi
          workbench_release_verify "$rarg"
          return $? ;;
        "")
          printf '[fleet] workbench release 需要子模式：prep <任务号> | verify <版本号>（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2 ;;
        *)
          printf '[fleet] 未知 workbench release 子模式：%s（可用：prep / verify；%s）\n' "$rsub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
          return 2 ;;
      esac ;;
    "")
      printf '[fleet] workbench 需要子模式：acceptance <任务号> | stale | draft issue|kickoff|dispatch|acceptance-comment|release-notes|feedback | release prep|verify（%s）\n' "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
    *)
      printf '[fleet] 未知 workbench 子模式：%s（可用：acceptance <任务号> / stale / draft issue|kickoff|dispatch|acceptance-comment|release-notes|feedback / release prep|verify；%s）\n' "$sub" "${FLEET_HELP_HINT:-加 -h 看用法}" >&2
      return 2 ;;
  esac
}
