// .agents/extensions/nao-entry.mjs
// T609 —— 下游仓入口铺设（`.pi/nao-fleet.sh` → 包内 bin/shim/nao-fleet.sh）
//
// 契约点：
//   BR1 单一入口  ：`<proj>/.pi/nao-fleet.sh`（软链；symlink 失败回落 5 行 exec 包装）
//   BR2 零副本    ：入口不含机制逻辑（软链或纯 exec 包装），升级后自动指新版（路径不含版本）
//   BR4 幂等      ：已正确 ⇒ 零写（连跑两次 mtime/content 不变）；缺失/错误/悬空 ⇒ 重建
//   BR5 不阻塞    ：任何失败仅 warn 一行，绝不 throw、不影响 pi 启动
//   BR6 不污染    ：忽略规则只写 `.git/info/exclude`（本地），不改 tracked `.gitignore`
//   BR10 逃生阀   ：`NAO_ENTRY=off` ⇒ 不建链、不写 exclude；
//                   `NAO_ENTRY_SYMLINK=off` ⇒ 强制包装形态（Windows / 测试注入 EPERM）
//
// 工厂期执行：模块被 pi 加载时（default 工厂内）立即检查一次；不注册定时器、不起子进程、不联网。

import {
  existsSync,
  lstatSync,
  mkdirSync,
  readFileSync,
  readlinkSync,
  realpathSync,
  symlinkSync,
  unlinkSync,
  writeFileSync,
  appendFileSync,
} from "node:fs";
import { dirname, isAbsolute, join, relative, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const EXT_DIR = dirname(fileURLToPath(import.meta.url));
export const PKG_ROOT = resolve(EXT_DIR, "..", "..");

function readJsonSafe(p) {
  try {
    return JSON.parse(readFileSync(p, "utf8"));
  } catch {
    return null;
  }
}

export const PKG_NAME = readJsonSafe(join(PKG_ROOT, "package.json"))?.name || "nao-fleet";

const ENTRY_REL = join(".pi", "nao-fleet.sh");
export const ENTRY_LABEL = ".pi/nao-fleet.sh";

export function warn(msg) {
  try {
    console.warn(`[nao-entry] ${msg}`);
  } catch {
    /* 日志失败不得影响会话 */
  }
}

/** 自 start 向上找项目根：优先含 `.pi/settings.json`，其次 `.git`（文件或目录）。找不到返回 null。 */
export function resolveProjectRoot(start = process.cwd()) {
  let cur = resolve(start);
  let gitFallback = null;
  for (;;) {
    if (existsSync(join(cur, ".pi", "settings.json"))) return cur;
    if (!gitFallback && existsSync(join(cur, ".git"))) gitFallback = cur;
    const up = dirname(cur);
    if (up === cur) return gitFallback;
    cur = up;
  }
}

/** `.pi/settings.json` 是否声明了本包（`npm:<PKG_NAME>` / 带版本）。 */
export function declaresPackage(proj, name = PKG_NAME) {
  const s = readJsonSafe(join(proj, ".pi", "settings.json"));
  if (!s || !Array.isArray(s.packages)) return false;
  return s.packages.some((raw) => {
    const m = /^npm:(.+?)(?:@[^@/]+)?$/.exec(String(raw));
    const n = m ? m[1] : String(raw);
    return n === name || n === `npm:${name}`;
  });
}

/** 入口应指向的绝对路径：优先项目内物化副本（`.pi/npm/node_modules/<name>/…`）。 */
export function entryTarget({ proj, pkgRoot = PKG_ROOT, name = PKG_NAME }) {
  const local = join(proj, ".pi", "npm", "node_modules", name, "bin", "shim", "nao-fleet.sh");
  if (existsSync(local)) return local;
  const inPkg = join(pkgRoot, "bin", "shim", "nao-fleet.sh");
  if (existsSync(inPkg) && isUnder(proj, inPkg)) return inPkg;
  return null;
}

function isUnder(parent, child) {
  const rel = relative(resolve(parent), resolve(child));
  return rel && !rel.startsWith("..") && !isAbsolute(rel);
}

/** 包装形态（symlink 被拒时的回落）。含缺失守卫：目标缺失 ⇒ 单行 DEGRADED + rc=2（AC10）。 */
export function wrapperContent(targetRel, name = PKG_NAME) {
  const q = targetRel.replace(/'/g, `'\\''`);
  const g = `\${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}/npm/node_modules/${name}/bin/shim/nao-fleet.sh`;
  const guard =
    "if [[ ! -e \"$t\" ]]; then t=\"" + g + "\"; fi\n" +
    "if [[ ! -e \"$t\" ]]; then printf 'DEGRADED: 机制包未物化（%s）；恢复：在项目根执行 `pi install -l --approve npm:nao-fleet@<pin>`（或运行 pi 让其自动物化），再重试\\n' \"$t\" >&2; exit 2; fi";
  return [
    "#!/usr/bin/env bash",
    "# nao-fleet 入口（由 nao-fleet 扩展生成；勿手改）",
    't="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/' + q + '"',
    guard,
    'exec bash "$t" "$@"',
    "",
  ].join("\n");
}

/**
 * 只读计划：算出动作（不写盘）。
 * @returns {{action:"skip"|"keep"|"create"|"replace"|"downgrade", reason:string,
 *            path:string, form:"symlink"|"wrapper", targetRel:string|null, content:string|null}}
 */
export function planEntry({ proj, pkgRoot = PKG_ROOT, name = PKG_NAME, env = process.env }) {
  const entry = join(proj, ENTRY_REL);
  const base = { path: entry, targetRel: null, content: null };

  if (String(env.NAO_ENTRY || "").toLowerCase() === "off") {
    return { ...base, action: "skip", reason: "NAO_ENTRY=off", form: "symlink" };
  }
  if (!declaresPackage(proj, name)) {
    return { ...base, action: "skip", reason: "settings 未声明本包", form: "symlink" };
  }
  const targetAbs = entryTarget({ proj, pkgRoot, name });
  if (!targetAbs) {
    return { ...base, action: "skip", reason: "机制包未在项目内物化（先 pi install -l）", form: "symlink" };
  }
  const targetRel = relative(join(proj, ".pi"), targetAbs);
  const wantSymlink = String(env.NAO_ENTRY_SYMLINK || "").toLowerCase() !== "off";
  const form = wantSymlink ? "symlink" : "wrapper";
  const content = wrapperContent(targetRel, name);

  let st = null;
  try {
    st = lstatSync(entry);
  } catch {
    return { ...base, action: "create", reason: "入口缺失", form, targetRel, content: wantSymlink ? null : content };
  }

  if (st.isSymbolicLink()) {
    let cur = "";
    try {
      cur = readlinkSync(entry);
    } catch {
      /* 读失败按错误处理 */
    }
    if (wantSymlink) {
      if (cur === targetRel && existsSync(entry)) return { ...base, action: "keep", reason: "软链已正确", form, targetRel, content: null };
      return { ...base, action: "replace", reason: cur ? "软链目标不符/悬空" : "软链不可读", form, targetRel, content: null };
    }
    return { ...base, action: "replace", reason: "需包装形态", form, targetRel, content };
  }

  if (st.isFile()) {
    let cur = "";
    try {
      cur = readFileSync(entry, "utf8");
    } catch {
      /* ignore */
    }
    if (!wantSymlink) {
      if (cur === content) return { ...base, action: "keep", reason: "包装已正确", form, targetRel, content };
      return { ...base, action: "replace", reason: "包装内容不符", form, targetRel, content };
    }
    return { ...base, action: "replace", reason: "入口应为软链", form, targetRel, content: null };
  }

  return { ...base, action: "replace", reason: "入口不是常规文件/软链", form, targetRel, content };
}

/** 幂等追加一行到 `.git/info/exclude`（本地忽略，不改 tracked .gitignore）。非 git / 写失败 ⇒ false。 */
export function ensureExcludeLine(proj, relLine) {
  const gitDir = join(proj, ".git");
  if (!existsSync(gitDir)) return false;
  let infoDir = gitDir;
  try {
    const st = lstatSync(gitDir);
    if (st.isFile()) {
      const m = /^gitdir:\s*(.+)$/m.exec(readFileSync(gitDir, "utf8"));
      if (!m) return false;
      infoDir = isAbsolute(m[1].trim()) ? m[1].trim() : resolve(proj, m[1].trim());
    }
  } catch {
    return false;
  }
  const exclude = join(infoDir, "info", "exclude");
  let cur = "";
  try {
    cur = readFileSync(exclude, "utf8");
  } catch {
    try {
      mkdirSync(dirname(exclude), { recursive: true });
    } catch {
      return false;
    }
  }
  const line = `/${relLine.replace(/\\/g, "/")}`;
  if (cur.split("\n").includes(line)) return true;
  try {
    appendFileSync(exclude, `${cur && !cur.endsWith("\n") ? "\n" : ""}${line}\n`);
    return true;
  } catch {
    return false;
  }
}

function ensureExclude(proj, entryRel, env, warnings) {
  if (String(env.NAO_ENTRY_SYMLINK || "").toLowerCase() === "off") return;
  if (!ensureExcludeLine(proj, entryRel)) {
    // 非 git 属正常（AC5）；写失败仅提示
    if (existsSync(join(proj, ".git"))) warnings.push("写 .git/info/exclude 失败（入口仍已创建）");
  }
}

/**
 * 执行铺设（幂等）。绝不 throw；返回 { ok, action, form, reason, warnings, path }。
 */
export function ensureEntry({ proj, pkgRoot = PKG_ROOT, name = PKG_NAME, env = process.env, dryRun = false } = {}) {
  const warnings = [];
  const p = planEntry({ proj, pkgRoot, name, env });
  const out = { ok: true, action: p.action, form: p.form, reason: p.reason, warnings, path: p.path, dryRun };
  if (p.action === "skip") {
    if (p.reason !== "NAO_ENTRY=off" && p.reason !== "settings 未声明本包") warnings.push(`跳过入口铺设：${p.reason}`);
    return out;
  }
  if (p.action === "keep") return out;
  if (dryRun) return out;

  try {
    mkdirSync(dirname(p.path), { recursive: true });
  } catch (e) {
    warnings.push(`创建 .pi 目录失败：${e instanceof Error ? e.message : String(e)}`);
    out.ok = false;
    return out;
  }

  if (p.action === "replace") {
    try {
      unlinkSync(p.path);
    } catch {
      /* ignore */
    }
  }

  if (p.form === "symlink") {
    try {
      symlinkSync(p.targetRel, p.path);
    } catch (e) {
      // AC6：symlinkSync 被拒（EPERM 等）⇒ 回落 3 行 exec 包装（含缺失守卫）
      warnings.push(`建软链失败（${e instanceof Error ? e.code || e.message : String(e)}）⇒ 回落 exec 包装`);
      try {
        writeFileSync(p.path, p.content || wrapperContent(p.targetRel, name), { mode: 0o755 });
        out.form = "wrapper";
        out.action = "create";
      } catch (e2) {
        warnings.push(`写包装失败：${e2 instanceof Error ? e2.message : String(e2)}`);
        out.ok = false;
        return out;
      }
    }
  } else {
    try {
      writeFileSync(p.path, p.content || wrapperContent(p.targetRel, name), { mode: 0o755 });
    } catch (e) {
      warnings.push(`写包装失败：${e instanceof Error ? e.message : String(e)}`);
      out.ok = false;
      return out;
    }
  }
  ensureExclude(proj, ENTRY_REL.replace(/\\/g, "/"), env, warnings);
  return out;
}

/**
 * pi 扩展工厂（薄 glue）：工厂期执行一次（PRD 要求）。
 * 任何失败仅 warn 一行，绝不 throw。
 */
export default function naoEntry(pi) {
  try {
    const proj = resolveProjectRoot(process.cwd());
    if (!proj) return () => {};
    const r = ensureEntry({ proj });
    // 异常路径恰一行 warn（AC4）：多条内部失败只取首条，避免刷屏
    if (r.warnings.length) warn(r.warnings[0]);
  } catch (e) {
    warn(`入口铺设失败（仅 warn）：${e instanceof Error ? e.message : String(e)}`);
  }
  try {
    if (pi && typeof pi.on === "function") {
      // 不注册生命周期动作：工厂期已完成；这里只保留可观测锚点，避免重复写盘。
      pi.on("session_start", () => {});
    }
  } catch {
    /* ignore */
  }
  return () => {};
}
