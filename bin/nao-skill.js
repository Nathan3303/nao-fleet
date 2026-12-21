#!/usr/bin/env node
/**
 * nao-fleet — nao 多角色 AI 开发舰队安装器（可执行名 nao-fleet；`nao-skill` 为兼容别名，一个版本后弃用）
 *
 * 用法
 *   nao-fleet install [dir] [--force]  把 .agents/ 能力安装到目标项目（默认当前目录）
 *   nao-fleet --version                版本
 *   nao-fleet --help                   帮助
 *
 * 行为
 *   - 目标项目无 .agents/ → 完整复制
 *   - 已有 .agents/       → 合并：同名条目保留项目既有（--force 则备份后覆盖）
 *   - 无 AGENTS.md        → 由模板生成（项目级上下文，PM 维护）
 *   - 已有 AGENTS.md      → 提示按 PM 卡 §七 / skills/pm-operations.md §四 合并规则手动追加，不自动覆盖
 *
 * 使用（安装后）
 *   ./.pi/nao-fleet.sh check / ensure arch uiux rd-fe rd-be qa rd-infra
 *   角色卡经 fleet 拉起时 --append-system-prompt 注入；checklists 按需读取
 */
import { execFileSync, spawnSync } from 'node:child_process';
import {
  chmodSync,
  cpSync,
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  writeFileSync,
  rmSync,
  statSync,
  lstatSync,
} from 'node:fs';
import { join, resolve, basename, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ensureEntry, planEntry, ensureExcludeLine, ENTRY_LABEL } from '../.agents/extensions/nao-entry.mjs';

const PKG = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'));
const PKG_ROOT = fileURLToPath(new URL('..', import.meta.url));
const SRC = fileURLToPath(new URL('../.agents', import.meta.url));
const TEMPLATE_AGENTS = fileURLToPath(new URL('../.agents/templates/project/AGENTS.md.example', import.meta.url));
const SHIM_SRC = fileURLToPath(new URL('./shim/nao-fleet.sh', import.meta.url));

// 已知废弃路径（相对项目根）：旧版遗留，update 时备份后移除
const OBSOLETE = ['.agents/skills/checklists'];
// 安装版本标记（仅旧版 install/update 写入；shim-only 布局不再读写）
const VERSION_FILE = '.agents/.nao-version';
// T609：旧布局机制文件（migrate 直接删除，不做备份 —— 0.39.0 `init` 可重新生成，见 PRD §八）
const LEGACY_ENTRY_FILES = ['.agents/scripts/nao-fleet.sh', VERSION_FILE];

// 旧版全套安装的已知 nao 资产（迁移时**精准**备份+移除；共享目录不得整目录删）
const LEGACY_TOP_DIRS = ['prompts', 'common', 'checklists', 'templates'];
const LEGACY_TOP_FILES = ['roles.yaml'];
const LEGACY_SCRIPT_FILES = ['nao-fleet.sh', 'intercom-probe.mts', 'ui-tokens-check.sh'];
const LEGACY_SKILL_ENTRIES = [
  'nao-fleet', 'frontend-design',
  'arch-patterns.md', 'backend-ddd-details.md', 'codegraph.md', 'commit.md',
  'frontend-ddd-details.md', 'github-flow.md', 'pm-grill.md', 'pm-operations.md',
  'pm-rice.md', 'pm-routing.md', 'research.md', 'test-design.md',
];

const log = (...a) => console.log('[nao-skill]', ...a);
const warn = (...a) => console.error('[nao-skill]', ...a);

function syncTree(src, dst, { mode, force, verbose }) {
  // 递归文件级同步：mode='install'（保守）| 'update'（源优先）
  // 源文件 → 目标无：copy；同内容：same（跳过）；不同内容：install 默认 keep（--force 覆盖）/ update 总是 overwrite
  // 目标独有：不动（项目自定义保留）
  const stats = { copied: 0, overwritten: 0, same: 0, kept: 0 };
  const base = dst;
  const rel = (p) => p.replace(base + '/', '');
  const walk = (s, d) => {
    if (!existsSync(d)) mkdirSync(d, { recursive: true });
    for (const e of readdirSync(s, { withFileTypes: true })) {
      const sp = join(s, e.name);
      const dp = join(d, e.name);
      if (e.isDirectory()) { walk(sp, dp); continue; }
      if (!existsSync(dp)) {
        cpSync(sp, dp);
        stats.copied++;
        if (verbose) log(`  copy      ${rel(dp)}`);
      } else if (readFileSync(sp).equals(readFileSync(dp))) {
        stats.same++;
        if (verbose) log(`  same      ${rel(dp)}`);
      } else if (mode === 'update' || force) {
        rmSync(dp, { force: true });
        cpSync(sp, dp);
        stats.overwritten++;
        if (verbose) log(`  overwrite ${rel(dp)}`);
      } else {
        stats.kept++;
        if (verbose) log(`  keep      ${rel(dp)}（内容不同，--force 覆盖）`);
      }
    }
  };
  walk(src, dst);
  return stats;
}

// pi 宿主插件清单（T643）：包名/能力只在这里出现；核心 CLI 不硬编码宿主包名。
const PI_PLUGINS_TSV = join(SRC, 'hosts', 'pi', 'plugins.tsv');

function readPiPlugins() {
  let text;
  try {
    text = readFileSync(PI_PLUGINS_TSV, 'utf8');
  } catch {
    warn(`pi 宿主插件清单缺失：${PI_PLUGINS_TSV}（发布物损坏？）`);
    process.exit(2);
  }
  const out = {};
  const lines = text.split(/\r?\n/);
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (!line || line.startsWith('#')) continue;
    const cols = line.split('\t');
    if (cols.length < 5) {
      warn(`pi 宿主插件清单第 ${i + 1} 行列数不足（应为 5 列）: ${line}`);
      process.exit(2);
    }
    const [name, pkg, capability, required, desc] = cols;
    if (!name || !pkg || !capability || !/^(true|false)$/.test(required)) {
      warn(`pi 宿主插件清单第 ${i + 1} 行字段非法: ${line}`);
      process.exit(2);
    }
    out[name] = { pkg, capability, required: required === 'true', desc };
  }
  if (!Object.keys(out).length) {
    warn(`pi 宿主插件清单为空：${PI_PLUGINS_TSV}`);
    process.exit(2);
  }
  return out;
}

function piSettingsPath() {
  return join(process.env.HOME || process.env.USERPROFILE || '', '.pi', 'agent', 'settings.json');
}

function readPackages() {
  try {
    const d = JSON.parse(readFileSync(piSettingsPath(), 'utf8'));
    return Array.isArray(d.packages) ? d.packages : [];
  } catch {
    return [];
  }
}

function installedPlugins(plugins) {
  const pkgs = readPackages();
  const out = {};
  for (const [name, { pkg }] of Object.entries(plugins)) {
    out[name] = pkgs.includes(`npm:${pkg}`) || pkgs.includes(pkg);
  }
  return out;
}

function pluginsList() {
  const plugins = readPiPlugins();
  const installed = installedPlugins(plugins);
  log(`pi 宿主插件状态（清单: ${relative(PKG_ROOT, PI_PLUGINS_TSV)} · settings: ${piSettingsPath()}）`);
  for (const [name, { pkg, desc }] of Object.entries(plugins)) {
    console.log(`  ${installed[name] ? '✓' : '·'} ${name.padEnd(11)} ${pkg.padEnd(26)} ${desc}${installed[name] ? '' : '（缺失）'}`);
  }
  console.log('\n安装: nao-fleet plugins install <name...> | plugins install-all');
}

function pluginsInstall(names, all = false) {
  const plugins = readPiPlugins();
  const targets = all ? Object.keys(plugins) : names;
  const todo = [];
  const installed = installedPlugins(plugins);
  for (const n of targets) {
    const p = plugins[n];
    if (!p) { warn(`未知插件: ${n}（可用: ${Object.keys(plugins).join(', ')}）`); continue; }
    if (installed[n]) { log(`已安装: ${n}`); continue; }
    todo.push([n, p]);
  }
  if (!todo.length) { log('全部插件已就绪。'); return; }
  for (const [n, p] of todo) {
    log(`安装 ${n} → pi install npm:${p.pkg} ...`);
    try {
      execFileSync('pi', ['install', `npm:${p.pkg}`], { stdio: 'inherit' });
      log(`✓ ${n} 安装完成（重启 pi 会话后生效）`);
    } catch (e) {
      warn(`✗ ${n} 安装失败: ${e.message}（确认 pi 已安装且在 PATH）`);
    }
  }
}

function install(target, force, verbose) {
  if (!existsSync(SRC)) {
    warn(`包内 .agents 缺失：${SRC}（发布物损坏？）`);
    process.exit(1);
  }
  const dst = join(target, '.agents');
  if (!existsSync(dst)) {
    mkdirSync(dst, { recursive: true });
    cpSync(SRC, dst, { recursive: true });
    log(`已完整安装 .agents/ → ${dst}`);
  } else {
    const r = syncTree(SRC, dst, { mode: 'install', force, verbose });
    log(`合并完成：复制 ${r.copied}，覆盖 ${r.overwritten}，相同跳过 ${r.same}，保留项目版 ${r.kept}`);
    if (r.kept > 0 && !force) {
      warn('内容不同的文件保留项目既有（避免覆盖自定义）；--force 覆盖，或 update 模式源优先。');
    }
  }

  // 版本标记 + 升级/废弃检测
  const prev = readInstalledVersion(target);
  writeFileSync(join(target, VERSION_FILE), PKG.version);
  if (prev && prev !== PKG.version) {
    warn(`检测到旧版安装（v${prev} → v${PKG.version}）：建议运行 nao-skill update 升级机制文件。`);
  }
  for (const p of detectObsolete(target)) {
    warn(`发现废弃路径 ${p}（旧版遗留，可能导致 skill 冲突）：建议运行 nao-skill update 清理。`);
  }

  const agentsMd = join(target, 'AGENTS.md');
  if (!existsSync(agentsMd)) {
    let tpl = readFileSync(TEMPLATE_AGENTS, 'utf8');
    tpl = tpl.replaceAll('<项目名>', basename(resolve(target)));
    writeFileSync(agentsMd, tpl);
    log('已生成 AGENTS.md（项目级上下文，PM 维护；保持精简 <120 行）。');
  } else {
    warn('AGENTS.md 已存在：按 PM 卡 §七 / skills/pm-operations.md §四 合并规则手动追加「nao 舰队接入」区块，勿覆盖原文。');
  }

  // T609：旧版 install 也铺一份入口，避免「照抄下一步命令却找不到文件」
  installEntry(target, {});

  log('');
  log('✔ 安装完成。下一步：');
  log('  ./.pi/nao-fleet.sh check                       # 体检');
  log('  ./.pi/nao-fleet.sh status                      # 在线状态');
  log('  ./.pi/nao-fleet.sh ensure arch uiux rd-fe rd-be qa rd-infra  # 拉起舰队');
  log('  角色卡：$NAO_FLEET/.agents/prompts/ · 技能：$NAO_FLEET/.agents/skills/ · 交付清单：$NAO_FLEET/.agents/checklists/');
}

function update(target, verbose) {
  // 源优先升级：机制文件以包为权威（项目定制应放 AGENTS.md，不在机制文件里改）
  const dst = join(target, '.agents');
  if (!existsSync(dst)) {
    log('目标无 .agents/，直接完整安装。');
    return install(target, false, verbose);
  }
  const r = syncTree(SRC, dst, { mode: 'update', force: true, verbose });
  log(`升级完成：复制 ${r.copied}，覆盖 ${r.overwritten}，相同跳过 ${r.same}（项目自定义保留）`);
  // 清理已知废弃路径（先备份到 .agents/.nao-obsolete/）
  for (const p of OBSOLETE) {
    const full = join(target, p);
    if (existsSync(full)) {
      const bakDir = join(dst, '.nao-obsolete');
      mkdirSync(bakDir, { recursive: true });
      cpSync(full, join(bakDir, `${basename(p)}-${Date.now()}`), { recursive: true });
      rmSync(full, { recursive: true, force: true });
      log(`废弃路径已备份并移除: ${p}（备份于 .agents/.nao-obsolete/）`);
    }
  }
  // 项目自定义文件保留（源没有的不动）
  writeFileSync(join(target, VERSION_FILE), PKG.version);
  log(`✔ 升级完成：机制文件以 v${PKG.version} 为准，项目自定义已保留。`);
}

function readInstalledVersion(target) {
  try { return readFileSync(join(target, VERSION_FILE), 'utf8').trim(); } catch { return null; }
}

function detectObsolete(target) {
  return OBSOLETE.filter((p) => existsSync(join(target, p)));
}

// ---------------------------------------------------------------------------
// shim（项目内转发层）：定位包内机制，不复制机制副本
// ---------------------------------------------------------------------------
function shimContent() {
  return readFileSync(SHIM_SRC, 'utf8');
}

function installShim(target, verbose) {
  const dir = join(target, '.agents', 'scripts');
  mkdirSync(dir, { recursive: true });
  const dst = join(dir, 'nao-fleet.sh');
  const content = shimContent();
  const changed = !existsSync(dst) || readFileSync(dst, 'utf8') !== content;
  if (changed) writeFileSync(dst, content);
  chmodSync(dst, 0o755);
  if (verbose) log(`  入口 ${changed ? 'write' : 'same '}  .pi/nao-fleet.sh`);
  return changed;
}

function writeVersion(target) {
  mkdirSync(join(target, '.agents'), { recursive: true });
  writeFileSync(join(target, VERSION_FILE), PKG.version);
}

function hasNaoPackageDeclared(target) {
  try {
    const s = JSON.parse(readFileSync(join(target, '.pi', 'settings.json'), 'utf8'));
    return (s.packages || []).some((p) => String(p).startsWith(`npm:${PKG.name}`));
  } catch {
    return false;
  }
}

// 旧版全套安装探测：返回命中的已知 nao 资产（相对项目根）
// 注意：shim-only 项目里 .agents/scripts/nao-fleet.sh 就是 shim，不算旧版资产
function isShimFile(p) {
  try { return readFileSync(p, 'utf8').includes('NAO_SHIM_ENTERED'); } catch { return false; }
}

function detectLegacyAssets(target) {
  const hits = [];
  for (const d of LEGACY_TOP_DIRS) if (existsSync(join(target, '.agents', d))) hits.push(`.agents/${d}/`);
  for (const f of LEGACY_TOP_FILES) if (existsSync(join(target, '.agents', f))) hits.push(`.agents/${f}`);
  for (const f of LEGACY_SCRIPT_FILES) {
    const p = join(target, '.agents', 'scripts', f);
    if (!existsSync(p)) continue;
    // T609：旧入口（含旧 shim 复制品）一律视为旧布局，由 migrate 清除
    hits.push(`.agents/scripts/${f}`);
  }
  // T609：`.agents/.nao-version` 纯记账（shim-only 布局零读点），迁移即删
  if (existsSync(join(target, VERSION_FILE))) hits.push(VERSION_FILE);
  for (const e of LEGACY_SKILL_ENTRIES) if (existsSync(join(target, '.agents', 'skills', e))) hits.push(`.agents/skills/${e}`);
  return hits;
}

// T613：`.pi/.gitignore` —— pin（settings.json）与入口（nao-fleet.sh）都属本机声明，升级不应产生提交。
//   硬规则：**已存在即跳过（零写入）**；只有不存在才创建（含机制标记块，便于识别）。只忽略两个名字，禁通配。
const PI_GITIGNORE_REL = '.pi/.gitignore';
function piGitignoreContent() {
  return [
    '# >>> nao-fleet（工具层：机制包声明与入口，升级不产生提交）>>>',
    'settings.json',
    'nao-fleet.sh',
    '# <<< nao-fleet <<<',
    '',
  ].join('\n');
}
function piGitignorePlan(target) {
  const path = join(target, PI_GITIGNORE_REL);
  let exists = false;
  try { lstatSync(path); exists = true; } catch { /* 不存在 */ }
  return { path, exists, content: piGitignoreContent() };
}
function ensurePiGitignore(target, { dryRun = false, verbose = false } = {}) {
  const plan = piGitignorePlan(target);
  if (plan.exists) {
    // AC2 硬规则：无论覆盖是否齐全都**不改写**（覆盖不齐由 check 报告，机制不代改）
    if (dryRun) log(`  ${PI_GITIGNORE_REL}: skip（已存在，零写入）`);
    else if (verbose) log(`  ${PI_GITIGNORE_REL}: 已存在，跳过（未改动）`);
    return 'skip';
  }
  if (dryRun) {
    log(`  ${PI_GITIGNORE_REL}: create（将写入：）`);
    for (const line of plan.content.replace(/\n$/, '').split('\n')) log(`    ${line}`);
    return 'create';
  }
  try {
    mkdirSync(join(target, '.pi'), { recursive: true });
    writeFileSync(plan.path, plan.content);
    if (verbose) log(`  ${PI_GITIGNORE_REL}: create`);
    return 'create';
  } catch (e) {
    // AC5：失败一行 warn，其余步骤继续（rc 不受影响）
    warn(`写 ${PI_GITIGNORE_REL} 失败（仅 warn，其余步骤继续）：${e instanceof Error ? e.message : String(e)}`);
    return 'failed';
  }
}

// T609：入口铺设（扩展与 CLI 共用同一实现，避免双源）
function installEntry(target, { noEntry = false, dryRun = false } = {}) {
  const env = noEntry ? { ...process.env, NAO_ENTRY: 'off' } : process.env;
  const plan = planEntry({ proj: target, env });
  if (dryRun) {
    if (plan.action === 'skip') log(`  入口 .pi/nao-fleet.sh：跳过（${plan.reason}）`);
    else if (plan.action === 'keep') log('  入口 .pi/nao-fleet.sh：已正确（零写）');
    else log(`  入口 .pi/nao-fleet.sh：${plan.action}（${plan.form} → ${plan.targetRel}）`);
    return plan;
  }
  const r = ensureEntry({ proj: target, env });
  for (const w of r.warnings) warn(w);
  if (r.action !== 'skip') {
    log(`入口 ${ENTRY_LABEL}：${r.action === 'keep' ? 'same' : r.action} ${r.form}`);
  }
  return r;
}

// ---------------------------------------------------------------------------
// F4 shim 判定式：needsShim = A ∨ A′ ∨ B（Node 实现，无 shell grep / 无网络时间依赖）
//   A  旧版真脚本存在 · A′ 已存在 shim · B 存在外部调用点
//   IGNORE = .git/** · node_modules/** · .pi/** · .agents/.nao-obsolete/** · 二进制 · >1MiB
//   B 额外排除待移除旧资产（legacyAssetPaths）；.pi/** 必须排除，否则已物化仓恒真
// ---------------------------------------------------------------------------
const SHIM_SCAN_IGNORE_TOP = new Set(['.git', 'node_modules', '.pi']);
const SHIM_REF_RE = /nao-fleet|nao-skill|NAO_SKILLS/;

function detectShimNeed(target) {
  const shim = join(target, '.agents', 'scripts', 'nao-fleet.sh');
  if (existsSync(shim)) return { needed: true, reason: isShimFile(shim) ? 'shim-present' : 'legacy-script' };
  const legacyRel = detectLegacyAssets(target);
  const isLegacyPath = (rel) => legacyRel.some((l) => (l.endsWith('/') ? rel.startsWith(l) : rel === l));
  const stack = [target];
  while (stack.length) {
    const dir = stack.pop();
    let entries;
    try { entries = readdirSync(dir, { withFileTypes: true }); } catch { continue; }
    for (const e of entries) {
      const p = join(dir, e.name);
      const rel = relative(target, p);
      if (e.isSymbolicLink()) continue;
      if (e.isDirectory()) {
        if (SHIM_SCAN_IGNORE_TOP.has(rel.split('/')[0]) || e.name === 'node_modules') continue;
        if (rel === '.agents/.nao-obsolete' || rel.startsWith('.agents/.nao-obsolete/')) continue;
        stack.push(p);
        continue;
      }
      if (!e.isFile() || isLegacyPath(rel)) continue;
      let st;
      try { st = statSync(p); } catch { continue; }
      if (st.size > 1024 * 1024) continue;
      let buf;
      try { buf = readFileSync(p); } catch { continue; }
      if (buf.includes(0)) continue;   // 二进制（含 NUL 字节）
      if (SHIM_REF_RE.test(buf.toString('utf8'))) return { needed: true, reason: `reference:${rel}` };
    }
  }
  return { needed: false, reason: 'no-reference' };
}

function resolveShim(target, mode) {
  if (mode === 'shim') return { needed: true, reason: 'forced' };
  if (mode === 'no-shim') return { needed: false, reason: 'forced-off' };
  return detectShimNeed(target);
}

function applyShim(target, decision, verbose) {
  if (decision.needed) { installShim(target, verbose); return; }
  if (decision.reason === 'forced-off') {
    warn('按 --no-entry（旧名 --no-shim）跳过入口铺设（项目内将没有 .pi/nao-fleet.sh；需要时用 --entry 覆盖）。');
  } else {
    warn('未铺设入口（可用 --entry 强制）。');
  }
}

// ---------------------------------------------------------------------------
// init：干净项目 —— 建入口 `.pi/nao-fleet.sh` + AGENTS.md（不复制机制；机制在 .pi/npm 包内）
// ---------------------------------------------------------------------------
const NAO_FLEET_TPL = join(SRC, 'templates', 'nao-fleet');

function ensureNaoFleet(target, { dryRun = false, verbose = false } = {}) {
  const root = join(target, '.nao-fleet');
  const files = [
    ['README.md.example', 'README.md'],
    ['task-idx.md.example', 'task-idx.md'],
    ['task-archive.md.example', 'task-archive.md'],
    ['config.yaml.example', 'config.yaml'],
  ];
  const dirs = ['tasks', 'epics', 'discussions', 'local'];
  if (dryRun) {
    log(`  将会：${existsSync(root) ? '保留' : '创建'} .nao-fleet/（索引 + tasks/epics/discussions/local）`);
    return;
  }
  mkdirSync(root, { recursive: true });
  for (const d of dirs) mkdirSync(join(root, d), { recursive: true });
  for (const [srcName, dstName] of files) {
    const dst = join(root, dstName);
    if (existsSync(dst)) continue;
    const src = join(NAO_FLEET_TPL, srcName);
    if (!existsSync(src)) { warn(`模板缺失：${src}`); continue; }
    writeFileSync(dst, readFileSync(src, 'utf8'));
    if (verbose) log(`  创建 .nao-fleet/${dstName}`);
  }
  // 只忽略 local/，不忽略整个 .nao-fleet（索引/任务文档要随 Git 提交）
  const gi = join(target, '.gitignore');
  const line = '.nao-fleet/local/';
  let body = existsSync(gi) ? readFileSync(gi, 'utf8') : '';
  if (!body.split(/\r?\n/).includes(line)) {
    if (body && !body.endsWith('\n')) body += '\n';
    writeFileSync(gi, body + line + '\n');
    if (verbose) log(`  .gitignore += ${line}`);
  }
}

function init(target, force, verbose, shimMode = 'entry', decision = null, dryRun = false) {
  const noEntry = shimMode === 'no-shim';
  const legacy = detectLegacyAssets(target);
  if (dryRun) {
    if (legacy.length) {
      if (!force) {
        warn('检测到旧版 .agents/ 机制文件（入口/版本戳/机制副本）：');
        for (const p of legacy) warn(`  - ${p}`);
        warn('请先运行 `nao-skill migrate`（删除旧入口 + 建 .pi/nao-fleet.sh），勿直接 init。');
        process.exit(1);
      }
      log('预演（--dry-run，不写盘）：init --force 会改走 migrate。');
      return migrateDryRun(target, legacyRemovalPlan(target), { needed: !noEntry, reason: noEntry ? 'forced-off' : 'entry' }, verbose, newStamp(), legacy);
    }
    const agentsMd = join(target, 'AGENTS.md');
    log('预演（--dry-run，不写盘）：未发现旧版 .agents/ 机制文件（无可移除项），按 init 处理。');
    installEntry(target, { noEntry, dryRun: true });
    ensurePiGitignore(target, { dryRun: true });
    ensureNaoFleet(target, { dryRun: true });
    log(`  将会：${existsSync(agentsMd) ? '保留既有 AGENTS.md（不覆盖）' : '生成 AGENTS.md（模板）'}`);
    if (!hasNaoPackageDeclared(target)) warn(`（预演）未在 .pi/settings.json 发现 npm:${PKG.name} 声明；真跑时会提示先 pi install。`);
    log('预演完成：盘面未改动。');
    return;
  }
  if (legacy.length) {
    if (!force) {
      warn('检测到旧版 .agents/ 机制文件（入口/版本戳/机制副本）：');
      for (const p of legacy) warn(`  - ${p}`);
      warn('请先运行 `nao-skill migrate`（删除旧入口 + 建 .pi/nao-fleet.sh），勿直接 init。');
      process.exit(1);
    }
    // F2：--force 不得绕过迁移守卫（否则旧副本残留 = 混装）
    log('init --force 检测到旧版 .agents/：改走 migrate（精准移除 + 入口铺设），避免混装。');
    return migrate(target, true, verbose, noEntry ? 'no-shim' : 'entry');
  }
  if (!hasNaoPackageDeclared(target)) {
    warn(`未在 .pi/settings.json 发现 npm:${PKG.name} 声明；请先执行 pi install --local npm:${PKG.name}@<pin>。`);
  }
  installEntry(target, { noEntry });
  ensurePiGitignore(target, { verbose });
  ensureNaoFleet(target, { verbose });

  const agentsMd = join(target, 'AGENTS.md');
  if (!existsSync(agentsMd)) {
    let tpl = readFileSync(TEMPLATE_AGENTS, 'utf8');
    tpl = tpl.replaceAll('<项目名>', basename(resolve(target)));
    writeFileSync(agentsMd, tpl);
    log('已生成 AGENTS.md（项目级上下文，PM 维护；保持精简 <120 行）。');
  } else {
    warn('AGENTS.md 已存在：按 PM 卡 §七 合并规则手动追加「nao 舰队接入」区块，勿覆盖原文。');
  }

  log('');
  log('✔ 初始化完成（项目内仅 .pi/nao-fleet.sh 入口，机制在 .pi/npm 包内）。下一步：');
  log('  ./.pi/nao-fleet.sh check     # 体检');
  log('  ./.pi/nao-fleet.sh status    # 在线状态');
  log('  ./.pi/nao-fleet.sh ensure pm arch-designer uiux-designer rd-fe rd-be qa rd-infra');
}

// ---------------------------------------------------------------------------
// migrate：旧版全套安装 → 精准备份 .agents/.nao-obsolete/ + 移除 + shim 就位
// ---------------------------------------------------------------------------
function newStamp() {
  return new Date().toISOString().replace(/[:.]/g, '-');
}

// 迁移**动作清单**单一来源：真跑（migrateLegacy）与预演（--dry-run）同引 ——
//   两边逐项相等由用例断言（AC5）；这里只按「已存在的旧资产」过滤，顺序固定。
function legacyRemovalPlan(target) {
  const rels = [];
  for (const d of LEGACY_TOP_DIRS) rels.push(`.agents/${d}`);
  for (const f of LEGACY_TOP_FILES) rels.push(`.agents/${f}`);
  for (const f of LEGACY_SCRIPT_FILES) rels.push(`.agents/scripts/${f}`);
  for (const f of LEGACY_ENTRY_FILES) rels.push(f);
  for (const e of LEGACY_SKILL_ENTRIES) rels.push(`.agents/skills/${e}`);
  rels.push('.agents/skills/checklists');
  return [...new Set(rels)].filter((rel) => existsSync(join(target, rel)));
}

function backupAndRemove(target, rel, stamp, verbose) {
  const src = join(target, rel);
  if (!existsSync(src)) return false;
  const bak = join(target, '.agents', '.nao-obsolete', stamp, rel.replace(/^\.agents\//, ''));
  mkdirSync(join(bak, '..'), { recursive: true });
  const isDir = statIsDir(src);
  cpSync(src, bak, { recursive: true });
  rmSync(src, { recursive: isDir, force: true });
  if (verbose) log(`  backup+remove ${rel} → .agents/.nao-obsolete/${stamp}/`);
  return true;
}

// 共享目录精准删除：只删已知 nao 资产（保留项目其它 skill / 脚本）
// T609：旧入口/版本戳**直接删**（不做 .nao-obsolete 备份，否则迁移后下游仍留机制文件面）
function migrateLegacy(target, stamp, verbose) {
  const removed = [];
  let backedUp = false;
  for (const rel of legacyRemovalPlan(target)) {
    if (LEGACY_ENTRY_FILES.includes(rel)) {
      rmSync(join(target, rel), { recursive: statIsDir(join(target, rel)), force: true });
      if (verbose) log(`  backup+remove ${rel} → （旧入口/版本戳，直接删除）`);
      removed.push(rel);
      continue;
    }
    if (backupAndRemove(target, rel, stamp, verbose)) { removed.push(rel); backedUp = true; }
  }
  // BR6/AC15：备份目录本地忽略（不改 tracked .gitignore），迁移后 git status 不因备份而脏
  if (backedUp && existsSync(join(target, '.agents', '.nao-obsolete'))) {
    ensureExcludeLine(target, '.agents/.nao-obsolete/');
  }
  return removed;
}

// 文本级移除 JSON 对象的某个属性：仅删该属性所占字节，其余字节（含缩进/空白）不变
function findJsonValueEnd(s, i) {
  const ch = s[i];
  if (ch === '{' || ch === '[') {
    const close = ch === '{' ? '}' : ']';
    let depth = 0, inStr = false, esc = false;
    for (let k = i; k < s.length; k++) {
      const c = s[k];
      if (inStr) {
        if (esc) esc = false;
        else if (c === '\\') esc = true;
        else if (c === '"') inStr = false;
        continue;
      }
      if (c === '"') { inStr = true; continue; }
      if (c === ch) depth++;
      else if (c === close) { depth--; if (depth === 0) return k + 1; }
    }
    return -1;
  }
  if (ch === '"') {
    let esc = false;
    for (let k = i + 1; k < s.length; k++) {
      const c = s[k];
      if (esc) esc = false;
      else if (c === '\\') esc = true;
      else if (c === '"') return k + 1;
    }
    return -1;
  }
  const m = /^[^,\s}\]\n]+/.exec(s.slice(i));
  return m ? i + m[0].length : -1;
}

function removeJsonProperty(raw, key) {
  const re = new RegExp(`"${key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}"\\s*:`);
  const m = re.exec(raw);
  if (!m) return null;
  let vs = m.index + m[0].length;
  while (vs < raw.length && /\s/.test(raw[vs])) vs++;
  const ve = findJsonValueEnd(raw, vs);
  if (ve < 0) return null;
  // 行级删除（保缩进/其余字节）：仅当该属性独占一行（行首即 key）时适用
  let lineStart = m.index;
  while (lineStart > 0 && raw[lineStart - 1] !== '\n') lineStart--;
  let nl = raw.indexOf('\n', lineStart);
  if (nl === -1) nl = raw.length;
  if (raw.slice(lineStart, nl).trim().startsWith(`"${key}"`)) {
    // 本属性值闭合所在行之后（含换行）
    let lineEnd = ve;
    while (lineEnd < raw.length && raw[lineEnd] !== '\n') lineEnd++;
    if (lineEnd < raw.length) lineEnd++;
    // 是否还有后续属性（值后跟逗号）
    let after = ve;
    while (after < raw.length && (raw[after] === ' ' || raw[after] === '\t')) after++;
    if (raw[after] === ',') {
      return raw.slice(0, lineStart) + raw.slice(lineEnd);
    }
    // 末位属性：删本行，并去掉前一属性末尾的逗号
    let out = raw.slice(0, lineStart) + raw.slice(lineEnd);
    let p = lineStart;
    while (p > 0 && /[ \t\r\n]/.test(out[p - 1])) p--;
    if (out[p - 1] === ',') out = out.slice(0, p - 1) + out.slice(p);
    return out;
  }
  // F7 属性级回退（单行/异形格式）：删「属性 token + 一个分隔逗号」，其余字节不动
  let after = ve;
  while (after < raw.length && /\s/.test(raw[after])) after++;
  if (raw[after] === ',') return raw.slice(0, m.index) + raw.slice(after + 1);
  // 末位属性：删前一个分隔逗号 + 本属性 token
  let p = m.index;
  while (p > 0 && /[ \t\r\n]/.test(raw[p - 1])) p--;
  if (raw[p - 1] === ',') return raw.slice(0, p - 1) + raw.slice(ve);
  return null;
}

// §12-C：nao 包为唯一来源 —— 移除 skills-lock.json 里重复的 frontend-design 条目（原文件先备份）
// F1：文本级删除单条，保留原缩进与其余字节（4 空格 / 2 空格均不重排）
// F7：三态返回 ok | absent | failed；failed 时恰一行 warn（不静默）且不改写
// 去重计划（只读）：真跑与 --dry-run 共用同一判据（避免预演与会话动作各说各话）
function planLockStrip(target) {
  const lock = join(target, 'skills-lock.json');
  if (!existsSync(lock)) return { action: 'absent' };
  const raw = readFileSync(lock, 'utf8');
  let data;
  try { data = JSON.parse(raw); } catch { return { action: 'absent' }; }
  if (!data.skills || !data.skills['frontend-design']) return { action: 'absent' };
  const next = removeJsonProperty(raw, 'frontend-design');
  if (next == null) return { action: 'failed', reason: 'trim' };
  try {
    const parsed = JSON.parse(next);
    if (!parsed.skills || 'frontend-design' in parsed.skills) return { action: 'failed', reason: 'dup' };
  } catch { return { action: 'failed', reason: 'trim' }; }
  return { action: 'ok', next };
}

function stripLockDuplicate(target, stamp, verbose) {
  const lock = join(target, 'skills-lock.json');
  const plan = planLockStrip(target);
  if (plan.action === 'absent') return 'absent';
  // D6：失败两形态文案分家 —— ① 唯一 key 但末位无法安全裁剪 ≠ ② 真重复（两条都要求手工移除）
  if (plan.action === 'failed') {
    if (plan.reason === 'dup') warn('skills-lock.json 存在重复 frontend-design：请手工移除该条目；其余迁移步骤不受影响。');
    else warn('skills-lock.json 未能安全去重 frontend-design（文本形态不支持自动裁剪）：请手工移除该条目；其余迁移步骤不受影响。');
    return 'failed';
  }
  const next = plan.next;
  const bak = join(target, '.agents', '.nao-obsolete', stamp, 'skills-lock.json');
  mkdirSync(join(bak, '..'), { recursive: true });
  cpSync(lock, bak);
  writeFileSync(lock, next);
  if (verbose) log('  strip  skills-lock.json → 文本级移除 frontend-design（其余字节不变）');
  return 'ok';
}

// --dry-run（B1 · 预演阀门）：只打印将备份/移除的清单与目标，**盘面零写入**
//   （不 mkdir .nao-obsolete、不删、不写 settings/版本文件；只读锁判定与文件 existence）。
function migrateDryRun(target, plan, decision, verbose, stamp, legacy) {
  const lockPlan = planLockStrip(target);
  if (!legacy.length) {
    log('预演（--dry-run，不写盘）：未发现旧版 .agents/ 机制文件（无可移除项），按 init 处理。');
    installEntry(target, { noEntry: decision.reason === 'forced-off', dryRun: true });
    log(`  将会：${existsSync(join(target, 'AGENTS.md')) ? '保留既有 AGENTS.md（不覆盖）' : '生成 AGENTS.md（模板）'}`);
    if (!hasNaoPackageDeclared(target)) warn(`（预演）未在 .pi/settings.json 发现 npm:${PKG.name} 声明；真跑时会提示先 pi install。`);
    log('预演完成：盘面未改动。');
    return;
  }
  log(`预演（--dry-run，不写盘）：发现 ${legacy.length} 处旧版 nao 资产。`);
  log(`  将备份到 .agents/.nao-obsolete/${stamp}/ 后移除：`);
  for (const rel of plan) {
    if (LEGACY_ENTRY_FILES.includes(rel)) log(`  remove ${rel}（旧入口/版本戳，直接删除）`);
    else log(`  remove ${rel}（备份 .agents/.nao-obsolete/${stamp}/）`);
  }
  if (lockPlan.action === 'ok') {
    log(`  将移除 skills-lock.json 的重复 frontend-design 条目（文本级，其余字节不变；备份 .agents/.nao-obsolete/${stamp}/）`);
  } else if (lockPlan.action === 'failed') {
    log(`  skills-lock.json 去重会失败（${lockPlan.reason === 'dup' ? '存在重复' : '未能安全去重'}）⇒ 真跑只 warn、不改写`);
  }
  installEntry(target, { noEntry: decision.reason === 'forced-off', dryRun: true });
  ensurePiGitignore(target, { dryRun: true });
  log(`预演完成：将移除 ${plan.length} 项（盘面未改动）。`);
}

function migrate(target, force, verbose, shimMode = 'auto', dryRun = false) {
  const legacy = detectLegacyAssets(target);
  const stamp = newStamp();
  // 入口开关：--no-shim/--no-entry ⇒ forced-off；其余一律铺入口
  const decision = { needed: shimMode !== 'no-shim', reason: shimMode === 'no-shim' ? 'forced-off' : 'entry' };
  if (dryRun) return migrateDryRun(target, legacyRemovalPlan(target), decision, verbose, stamp, legacy);
  // B2：去重置于早退判断之前 —— 无 legacy 资产（走 init 路径）时同样生效
  stripLockDuplicate(target, stamp, verbose);
  if (!legacy.length) {
    log('未发现旧版 .agents/ 机制文件（无可移除项）；按 init 处理。');
    return init(target, force, verbose, shimMode, decision);
  }
  log(`迁移：发现 ${legacy.length} 处旧版 nao 资产，移除（机制资产备份到 .agents/.nao-obsolete/${stamp}/）。`);
  const removed = migrateLegacy(target, stamp, verbose);
  installEntry(target, { noEntry: shimMode === 'no-shim' });
  ensurePiGitignore(target, { verbose });
  log(`✔ 迁移完成：移除 ${removed.length} 项旧资产（旧入口/版本戳直接删除；机制副本如存在已备份在 .agents/.nao-obsolete/${stamp}/）。`);
  if (decision.needed) log('  新入口照跑：./.pi/nao-fleet.sh check / ensure ...');
}

// ---------------------------------------------------------------------------
// exec：CI / 脚本用 —— 定位本包真实 nao-fleet.sh 并转发（不依赖 pi/npm）
// ---------------------------------------------------------------------------
function execFleet(args) {
  const target = join(PKG_ROOT, '.agents', 'scripts', 'nao-fleet.sh');
  if (!existsSync(target)) {
    warn(`包内机制脚本缺失：${target}`);
    process.exit(2);
  }
  const r = spawnSync('bash', [target, ...args], {
    stdio: 'inherit',
    env: { ...process.env, NAO_SKILLS: PKG_ROOT, NAO_SHIM_ENTERED: '1' },
  });
  process.exit(r.status ?? 1);
}

function help() {
  console.log(`nao-fleet v${PKG.version} — nao 多角色 AI 开发舰队（pi 原生分发）

用法（命令主名 nao-fleet；\`nao-skill\` 是兼容别名，一个版本后弃用，两者等价）:
  nao-fleet init [dir] [-v] [--dry-run] [--entry|--no-entry]     干净项目：建 .pi/nao-fleet.sh 入口 + AGENTS.md
  nao-fleet migrate [dir] [-v] [--dry-run] [--entry|--no-entry]  迁移旧布局：删 .agents/scripts/nao-fleet.sh + .nao-version 并建入口
  nao-fleet exec <参数...>            转发给包内 nao-fleet.sh（CI/脚本用；NAO_FLEET=包根，NAO_SKILLS 兼容）
  nao-fleet plugins list              列出 pi 宿主插件（清单 hosts/pi/plugins.tsv）与安装状态
  nao-fleet plugins install <名...>   安装指定插件（intercom/ask-me/subagents/web-access/codegraph）
  nao-fleet plugins install-all       安装 pi 宿主的全部插件
  nao-fleet --version                 显示版本
  nao-fleet --help                    显示本帮助

预演（--dry-run，仅 init/migrate）:
  只打印将移除/备份的清单与入口动作，**盘面零写入**。去掉 --dry-run 才真跑。
  与 --force 互斥（exit 2）；未知/不支持的组合一律 exit 2。

入口（T609）:
  默认在 .pi/nao-fleet.sh 铺软链 → .pi/npm/node_modules/<包>/bin/shim/nao-fleet.sh
  （软链被拒 ⇒ 回落 exec 包装；路径不含版本 ⇒ 升级后自动指新版）。
  --no-entry（旧名 --no-shim）跳过入口；--entry（旧名 --shim）强制铺入口。

兼容（旧流程，建议迁移到 init/migrate）:
  nao-fleet install [dir] [--force]   复制全套 .agents/ 到项目（--plugins 顺带装插件）
  nao-fleet update [dir]              源优先覆盖升级旧版全套安装

安装后: ./.pi/nao-fleet.sh check / ensure pm arch-designer uiux-designer rd-fe rd-be qa rd-infra
说明: 新形态项目内只有 .pi/nao-fleet.sh 入口；机制单一事实来源在 npm 包内（pi install --local 物化到 .pi/npm）。
`);
}

function statIsDir(p) {
  try { return statSync(p).isDirectory(); } catch { return false; }
}

const args = process.argv.slice(2);
const cmd = args[0];

if (cmd === '--version' || cmd === '-v' || cmd === 'version') {
  console.log(PKG.version);
} else if (cmd === '--help' || cmd === '-h' || cmd === 'help' || !cmd) {
  help();
} else if (cmd === 'init' || cmd === 'migrate') {
  let target = process.cwd();
  let force = false;
  let verbose = false;
  let wantShim = false;
  let wantNoShim = false;
  let dryRun = false;
  const rest = args.slice(1);
  for (let i = 0; i < rest.length; i++) {
    if (rest[i] === '--force' || rest[i] === '-f') force = true;
    else if (rest[i] === '--verbose' || rest[i] === '-v') verbose = true;
    else if (rest[i] === '--shim' || rest[i] === '--entry') wantShim = true;
    else if (rest[i] === '--no-shim' || rest[i] === '--no-entry') wantNoShim = true;
    else if (rest[i] === '--dry-run') dryRun = true;
    else if (rest[i] === '--target') target = resolve(rest[++i]);
    else if (!rest[i].startsWith('-')) target = resolve(rest[i]);
    else { warn(`未知参数: ${rest[i]}`); process.exit(2); }
  }
  if (wantShim && wantNoShim) {
    warn('--shim 与 --no-shim 互斥，不能同时使用。');
    process.exit(2);
  }
  if (dryRun && force) {
    warn('--dry-run 与 --force 互斥：预演不写盘，force 的覆盖语义无从表达（去掉 --force 再预演）。');
    process.exit(2);
  }
  if (!statIsDir(target)) {
    warn(`目标目录无效: ${target}`);
    process.exit(2);
  }
  const shimMode = wantShim ? 'entry' : wantNoShim ? 'no-shim' : (cmd === 'init' ? 'entry' : 'auto');
  if (cmd === 'init') init(target, force, verbose, shimMode, null, dryRun);
  else migrate(target, force, verbose, shimMode, dryRun);
} else if (cmd === 'exec') {
  execFleet(args.slice(1));
} else if (cmd === 'install' || cmd === 'i') {
  let target = process.cwd();
  let force = false;
  let withPlugins = false;
  let verbose = false;
  const rest = args.slice(1);
  for (let i = 0; i < rest.length; i++) {
    if (rest[i] === '--force' || rest[i] === '-f') force = true;
    else if (rest[i] === '--plugins') withPlugins = true;
    else if (rest[i] === '--verbose' || rest[i] === '-v') verbose = true;
    else if (rest[i] === '--target') target = resolve(rest[++i]);
    else if (!rest[i].startsWith('-')) target = resolve(rest[i]);
    else { warn(`未知参数: ${rest[i]}`); process.exit(2); }
  }
  if (!statIsDir(target)) {
    warn(`目标目录无效: ${target}`);
    process.exit(2);
  }
  install(target, force, verbose);
  if (withPlugins) pluginsInstall([], true);
} else if (cmd === 'plugins' || cmd === 'plugin') {
  const sub = args[1];
  const rest = args.slice(2);
  if (sub === 'list' || sub === 'ls' || !sub) {
    pluginsList();
  } else if (sub === 'install' || sub === 'add') {
    pluginsInstall(rest);
  } else if (sub === 'install-all' || sub === 'installAll') {
    pluginsInstall([], true);
  } else {
    warn(`未知插件命令: ${sub}（可用: list / install / install-all）`);
    process.exit(2);
  }
} else if (cmd === 'update' || cmd === 'u') {
  let target = process.cwd();
  let verbose = false;
  const rest = args.slice(1);
  for (let i = 0; i < rest.length; i++) {
    if (rest[i] === '--verbose' || rest[i] === '-v') verbose = true;
    else if (rest[i] === '--target') target = resolve(rest[++i]);
    else if (!rest[i].startsWith('-')) target = resolve(rest[i]);
    else { warn(`未知参数: ${rest[i]}`); process.exit(2); }
  }
  if (!statIsDir(target)) {
    warn(`目标目录无效: ${target}`);
    process.exit(2);
  }
  update(target, verbose);
} else {
  warn(`未知命令: ${cmd}（可用: init, migrate, exec, install, update, plugins）`);
  process.exit(2);
}
