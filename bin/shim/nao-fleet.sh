#!/usr/bin/env bash
# =============================================================================
# nao-fleet.sh — 项目入口 shim（nao 机制包才是单一事实来源）
#
# 作用：定位 nao 机制包根，并把全部参数原样转发给包内
#       `<包根>/.agents/scripts/nao-fleet.sh`。
#
# 入口形态（T609）：
#   下游仓入口 = `<proj>/.pi/nao-fleet.sh`（软链指向本文件；Windows 回落为 3 行 exec 包装）。
#   本文件仍可放在 `.agents/scripts/`（旧布局兼容），但**不再由 init/migrate 生成**。
#
# 项目根定位（T609 · 不再依赖自身位置算术）：
#   候选①调用路径形状（`…/.pi/x` ⇒ 上一级；`…/.agents/scripts/x` ⇒ 上两级）
#   候选②`git rev-parse --show-toplevel`
#   候选③`$PWD`
#   取第一个含 `.pi/settings.json` 的候选；都没有则退回候选①/②（由包根解析决定成败）。
#
# 包根解析序（D6）：
#   1) NAO_FLEET（显式，优先）/ NAO_SKILLS（兼容别名）—— 直接采用（须含 .agents/scripts/nao-fleet.sh）
#   2) 项目 .pi/npm（pin 主）—— 遍历 .pi/settings.json 的 npm 声明，node resolve
#      出「含 nao 机制」的包，版本须与声明一致
#   3) ~/.pi/agent/npm —— 仅当版本与 pin 完全一致时采用
#   4) 真实路径上溯两级（T609 新增）—— 仅当含 `.agents/roles.yaml`；软链入口时
#      目标即包内 `bin/shim/nao-fleet.sh`，故真实路径的上两级就是包根
#   5) 显式失败（exit 2 + 单行 DEGRADED:）
# 约定：按机制存在性识别包，**不硬编码包名**。
#
# 防重入（D7，双防护）：
#   ① 环境标记 NAO_SHIM_ENTERED=1 已存在 ⇒ 立即失败（防 shim→shim 递归）
#   ② 解析出的包根 == shim 自身所属项目根 ⇒ 立即失败（防自指）
#
# check 探针（T609 · AC14）：
#   仅当首参数 = `check` 时，先打印「入口形态」一行 + 「活文档残留旧路径」warn 一行；
#   两者都**不改 rc**（warn-only），探针自身失败也不影响 check（`|| true`）。
#   逃生阀：`NAO_ENTRY_PROBE=off` 关闭探针。
#
# 纪律：nao 机制自身零网络；本 shim 只用 node resolve，不调用 pi / npm 可执行文件。
# 生成：T609 起由 pi 扩展 / `nao-fleet init|migrate` 铺设软链；本文件勿手工编辑。
# =============================================================================
set -euo pipefail

SHIM_SELF="${BASH_SOURCE[0]}"
SHIM_DIR="$(cd "$(dirname "$SHIM_SELF")" && pwd)"
# 统一清理环境变量名（兼容旧导出）
GLOBAL_MOD="${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}/npm/node_modules"

DEGRADED_HINT='恢复：在项目根执行 `pi install -l --approve npm:nao-fleet@<pin>`（或运行 pi 让其自动物化），再重试'

degrade() {
  printf 'DEGRADED: %s；%s\n' "$1" "$DEGRADED_HINT" >&2
  exit 2
}

# D7①：标记命中即失败（防递归；也防 stale 导出把 shim 指回自身）
[[ "${NAO_SHIM_ENTERED:-}" == "1" ]] && degrade "检测到 shim 递归调用（NAO_SHIM_ENTERED=1）"

command -v node >/dev/null 2>&1 || degrade "未找到 node（用于解析机制包根）"

# 跨平台真实路径（不用 readlink -f；node fs.realpathSync）
node_realpath() { # $1 = path；失败则原样输出
  node -e 'try{process.stdout.write(require("fs").realpathSync(process.argv[1]))}catch{process.stdout.write(process.argv[1])}' "$1" 2>/dev/null || printf '%s' "$1"
}

# ---------------------------------------------------------------------------
# 项目根：形状 + git + PWD 三候选，取第一个含 .pi/settings.json 的
# ---------------------------------------------------------------------------
shape_candidate() { # $1 = 脚本所在目录
  case "$1" in
    */.agents/scripts) printf '%s' "$(cd "$1/../.." && pwd)" ;;
    */.pi)             printf '%s' "$(cd "$1/.." && pwd)" ;;
    *)                 printf '%s' "$(cd "$1/../.." && pwd)" ;;   # 旧默认（bin/shim ⇒ 上两级）
  esac
}

PROJ_ROOT=""
SHAPE_ROOT="$(shape_candidate "$SHIM_DIR" 2>/dev/null || true)"
# 快路径：调用路径形状已能定位项目（`.pi/x` / `.agents/scripts/x` 且根有 settings）⇒ 不 fork git
if [[ -n "$SHAPE_ROOT" && -f "$SHAPE_ROOT/.pi/settings.json" ]]; then
  PROJ_ROOT="$SHAPE_ROOT"
else
  GIT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  CWD_ROOT="$(pwd)"
  for cand in "$GIT_ROOT" "$CWD_ROOT"; do
    [[ -n "$cand" && -f "$cand/.pi/settings.json" ]] && { PROJ_ROOT="$cand"; break; }
  done
  # 无 settings 时退回形状/git 候选（包根解析仍可能成功；失败由 degrade 报出）
  [[ -n "$PROJ_ROOT" ]] || PROJ_ROOT="${SHAPE_ROOT:-${GIT_ROOT:-$CWD_ROOT}}"
fi
SETTINGS="$PROJ_ROOT/.pi/settings.json"

# 在给定 node_modules 里找「含 nao 机制」的包（不硬编码包名）
# 输出：<包根>\t<已装版本>\t<settings pin 版本>（未命中则空）
resolve_nao_pkg() { # $1 = node_modules 目录
  node -e '
    (() => {
    const fs = require("fs"), path = require("path");
    const mod = process.argv[1], settings = process.argv[2];
    const names = [];
    try {
      const s = JSON.parse(fs.readFileSync(settings, "utf8"));
      for (const raw of (s.packages || [])) {
        const m = /^npm:(.+?)(?:@([^@/]+))?$/.exec(String(raw));
        if (!m) continue;
        let name = m[1], ver = m[2] || "";
        if (name.startsWith("@") && name.includes("/@")) {
          const i = name.indexOf("/@");
          ver = name.slice(i + 2);
          name = name.slice(0, i);
        }
        names.push([name, ver]);
      }
    } catch {}
    for (const [name, pin] of names) {
      let pj;
      try { pj = require.resolve(name + "/package.json", { paths: [mod] }); } catch { continue; }
      const root = path.dirname(pj);
      let installed = "";
      try { installed = JSON.parse(fs.readFileSync(pj, "utf8")).version || ""; } catch {}
      if (!fs.existsSync(path.join(root, ".agents", "scripts", "nao-fleet.sh"))) continue;
      process.stdout.write(root + "\t" + installed + "\t" + pin);
      return;
    }
    })();
  ' "$1" "$SETTINGS" 2>/dev/null || true
}

PKG_ROOT=""
PIN_VER=""

# 1) 显式包根：NAO_FLEET 优先（T594 起），NAO_SKILLS 为兼容别名
PKG_ENV_NAME=""
[[ -n "${NAO_FLEET:-}" ]] && PKG_ENV_NAME="NAO_FLEET"
[[ -z "$PKG_ENV_NAME" && -n "${NAO_SKILLS:-}" ]] && PKG_ENV_NAME="NAO_SKILLS"
if [[ -n "$PKG_ENV_NAME" ]]; then
  PKG_ROOT_RAW="${!PKG_ENV_NAME}"
  [[ -d "$PKG_ROOT_RAW" ]] || degrade "$PKG_ENV_NAME 不是目录：$PKG_ROOT_RAW"
  PKG_ROOT="$(cd "$PKG_ROOT_RAW" && pwd)"
  [[ -f "$PKG_ROOT/.agents/scripts/nao-fleet.sh" ]] || degrade "$PKG_ENV_NAME 指向的不是 nao 机制包：$PKG_ROOT"
else
  # 2) 项目 .pi/npm（pin 主）
  FOUND="$(resolve_nao_pkg "$PROJ_ROOT/.pi/npm/node_modules")"
  # 3) ~/.pi/agent/npm（须版本与 pin 一致才采用）
  if [[ -z "$FOUND" ]]; then
    CAND="$(resolve_nao_pkg "$GLOBAL_MOD")"
    if [[ -n "$CAND" ]]; then
      c_inst="${CAND#*$'\t'}"; c_inst="${c_inst%%$'\t'*}"
      c_pin="${CAND##*$'\t'}"
      [[ -n "$c_pin" && "$c_inst" == "$c_pin" ]] && FOUND="$CAND"
    fi
  fi
  # 4) 真实路径上溯两级（T609）：软链入口 → 包内 bin/shim ⇒ 上两级即包根
  if [[ -z "$FOUND" ]]; then
    REAL_SELF="$(node_realpath "$SHIM_SELF")"
    REAL_DIR="$(cd "$(dirname "$REAL_SELF")" && pwd 2>/dev/null || true)"
    REAL_PKG="$(cd "$REAL_DIR/../.." && pwd 2>/dev/null || true)"
    if [[ -n "$REAL_PKG" && -f "$REAL_PKG/.agents/roles.yaml" && -f "$REAL_PKG/.agents/scripts/nao-fleet.sh" ]]; then
      r_inst="$(node -e 'try{process.stdout.write(JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).version||"")}catch{}' "$REAL_PKG/package.json" 2>/dev/null || true)"
      # 同包名的 pin（settings 里可能有多个 npm 包；只认包根 package.json 的 name）
      r_pin="$(node -e '
        const fs=require("fs");
        try{
          const name=JSON.parse(fs.readFileSync(process.argv[2],"utf8")).name||"";
          const s=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
          for(const raw of (s.packages||[])){
            const m=/^npm:(.+?)(?:@([^@/]+))?$/.exec(String(raw)); if(!m) continue;
            let n=m[1], ver=m[2]||"";
            if(n.startsWith("@")&&n.includes("/@")){const i=n.indexOf("/@");ver=n.slice(i+2);n=n.slice(0,i);}
            if(n===name){process.stdout.write(ver);process.exit(0);}
          }
        }catch{}
      ' "$SETTINGS" "$REAL_PKG/package.json" 2>/dev/null || true)"
      FOUND="$REAL_PKG"$'\t'"$r_inst"$'\t'"$r_pin"
    fi
  fi
  [[ -n "$FOUND" ]] || degrade "机制包未物化（.pi/npm 与 ~/.pi/agent/npm 均未找到含 .agents/scripts/nao-fleet.sh 的包）"

  PKG_ROOT="${FOUND%%$'\t'*}"
  REST="${FOUND#*$'\t'}"
  INSTALLED="${REST%%$'\t'*}"
  PIN_VER="${REST#*$'\t'}"
  if [[ -n "$PIN_VER" && -n "$INSTALLED" && "$INSTALLED" != "$PIN_VER" ]]; then
    degrade "机制包版本不符（pin=$PIN_VER，实得=$INSTALLED）"
  fi
fi

# D7②：包根 != shim 自身所属项目根
[[ "$PKG_ROOT" != "$PROJ_ROOT" ]] || degrade "解析出的包根与本项目根相同（$PKG_ROOT；shim 自指）"

TARGET="$PKG_ROOT/.agents/scripts/nao-fleet.sh"
[[ -f "$TARGET" ]] || degrade "机制包缺少 $TARGET"

# ---------------------------------------------------------------------------
# check 探针（AC14 · warn-only）：入口形态 + 活文档残留旧路径
#   只读；任何失败 `|| true`；不改变 check 的 rc。
# ---------------------------------------------------------------------------
entry_probe() {
  [[ "${NAO_ENTRY_PROBE:-}" == "off" ]] && return 0
  local entry="$PROJ_ROOT/.pi/nao-fleet.sh" form="missing"
  if [[ -L "$entry" ]]; then
    local t; t="$(readlink "$entry" 2>/dev/null || true)"
    if [[ -e "$entry" ]]; then form="symlink→$t"; else form="dangling→$t"; fi
  elif [[ -f "$entry" ]]; then
    form="wrapper"
  fi
  printf '  · 入口形态 .pi/nao-fleet.sh：%s\n' "$form"

  # 活文档残留旧路径（归档 docs/{reports,prds,adr,research,releases,T*} 不算）
  local hits
  # 只扫「活文档推荐面」（README/AGENTS/docs/项目技能），排除归档、tests、机制包自身脚本目录；
  #   否则下游仓的 tests/ 会把历史引用当残留，造成每次 check 永久 warn（P3）。
  # T611：① 排除 `archive`（历史归档）；② 命中判据收紧为**命令形态**——
  #   「bash .agents/scripts/nao-fleet.sh …」或「行首路径」；迁移说明句（旧的 … 已移除）与叙述不算残留。
  hits="$(cd "$PROJ_ROOT" 2>/dev/null && grep -rlE --include='*.md' \
      --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.pi \
      --exclude-dir=reports --exclude-dir=prds --exclude-dir=adr \
      --exclude-dir=research --exclude-dir=releases --exclude-dir=archive \
      --exclude-dir=tests --exclude-dir='T[0-9]*' --exclude-dir=scripts \
      '(^|[^A-Za-z0-9_])bash[[:space:]]+\.agents/scripts/nao-fleet\.sh|^[[:space:]]*\.agents/scripts/nao-fleet\.sh' \
      README.md AGENTS.md docs .agents 2>/dev/null || true)"
  local n=0
  [[ -n "$hits" ]] && n="$(printf '%s\n' "$hits" | grep -c . || true)"
  if (( n > 0 )); then
    printf '  ! 活文档残留旧路径：%d 个文件仍写 .agents/scripts/nao-fleet.sh（建议改 .pi/nao-fleet.sh；warn-only）\n' "$n"
  fi
  return 0
}

if [[ "${1:-}" == "check" ]]; then
  entry_probe || true
fi

# 进入包内真实脚本（置标记；NAO_SKILLS=机制包根）
export NAO_SHIM_ENTERED=1
export NAO_SKILLS="$PKG_ROOT"
exec bash "$TARGET" "$@"
