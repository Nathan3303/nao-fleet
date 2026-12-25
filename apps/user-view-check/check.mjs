#!/usr/bin/env node
/**
 * 文档站用户视角校验 app（T685 / Issue #479）。
 *
 * 读者是下游用户，文档站里提到的机制文件都在 npm 包内，必须写成 `$NAO_SKILLS/.agents/...`
 * （或用户入口 `.pi/nao-fleet.sh`）。本 app 扫描 `apps/document/content/**`：
 *   1. 在临时目录里放一个最小项目夹具（`.pi/settings.json` 声明 npm:nao-fleet +
 *      已物化的机制包 shim），执行真实 `node bin/nao-skill.js init`，把它的产出作为
 *      「用户仓里本来就有的路径」判定基准（机制 `.agents/` 不在其中）。
 *   2. 确属用户仓、但 init 不生成的路径走显式白名单（见下），打印可见、不静默：
 *        - `.agents/fleet.yaml`（旧联动仓清单，迁移兼容期）
 *        - `.agents/fleet-scope`（旧 scope 提示文件）
 *        - `.agents/prompts/<名>.md`（按需角色卡）
 *        - `.agents/skills/<自定义目录>/...`（项目自定义技能；扁平 `.agents/skills/<名>.md`
 *          是机制包里的按需读规程，不豁免）
 *   3. 其余裸写 `.agents/...` 一律判违规（fail-closed），退出码 1 并逐条打印
 *      `文件:行: 命中路径`。
 *
 * 退出码：0 = 通过；1 = 发现违规；2 = 环境/夹具/参数错误。
 */
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const APP_DIR = path.dirname(fileURLToPath(import.meta.url))
const REPO_ROOT = path.resolve(APP_DIR, '..', '..')
const CLI_PATH = path.join(REPO_ROOT, 'bin', 'nao-skill.js')
const SHIM_SRC = path.join(REPO_ROOT, 'bin', 'shim', 'nao-fleet.sh')
const DEFAULT_CONTENT = path.join(REPO_ROOT, 'apps', 'document', 'content')

const SCAN_EXTS = new Set(['.md', '.markdown', '.vue', '.html', '.txt'])

// 裸路径匹配：`.agents` 后跟若干 `/段`（段内允许占位符 `<名>`，便于命中 `<文件名>.md`）。
const AGENTS_PATH_RE = /(?<![A-Za-z0-9_-])\.agents(?:\/(?:[A-Za-z0-9._*{}+@-]|<[^<>\s`]+>)+)*\/?/g

const WHITELIST_RULES = [
  '.agents/fleet.yaml（旧联动仓清单，迁移兼容期；新路径为 .nao-fleet/collaborations.yaml）',
  '.agents/fleet-scope（旧 scope 提示文件）',
  '.agents/prompts/<名>.md（按需角色卡）',
  '.agents/skills/<自定义目录>/...（项目自定义技能；扁平 .md 不豁免）',
]

function printHelp() {
  console.log(`用法：node apps/user-view-check/check.mjs [--verbose] [路径...]

  --verbose, -v   额外打印 init 夹具产出的路径清单
  --help, -h      显示本帮助

不带路径时默认扫描 apps/document/content。路径可以是目录或单个文件。
退出码：0 通过 · 1 发现裸写机制路径 · 2 环境/夹具/参数错误。`)
}

class ExitError extends Error {
  constructor(message, code = 2) {
    super(message)
    this.exitCode = code
  }
}

function fail(message, code = 2) {
  console.error(`✗ ${message}`)
  throw new ExitError(message, code)
}

function walkTree(dir, { dirsWithSlash = false } = {}) {
  const out = []
  const stack = [dir]
  while (stack.length) {
    const cur = stack.pop()
    let entries
    try {
      entries = fs.readdirSync(cur, { withFileTypes: true })
    } catch {
      continue
    }
    entries.sort((a, b) => a.name.localeCompare(b.name))
    for (const entry of entries) {
      const full = path.join(cur, entry.name)
      if (entry.isDirectory()) {
        if (dirsWithSlash) out.push(`${full}/`)
        stack.push(full)
      } else {
        out.push(full)
      }
    }
  }
  return out
}

function snapshotEntries(proj) {
  const entries = new Set()
  for (const p of walkTree(proj)) {
    entries.add(path.relative(proj, p).split(path.sep).join('/'))
  }
  for (const p of walkTree(proj, { dirsWithSlash: true })) {
    if (!p.endsWith(path.sep)) continue
    entries.add(`${path.relative(proj, p).split(path.sep).join('/')}/`)
  }
  return entries
}

/**
 * 真实 init 夹具：临时目录 + 已声明包 + 已物化 shim，跑 `node bin/nao-skill.js init`。
 * 产出路径集合是「用户仓实际拥有的文件面」的判定基准（不含机制 `.agents/`）。
 */
function createInitFixture(onTempCreated) {
  if (!fs.existsSync(CLI_PATH)) throw new Error(`缺少安装器 CLI：${CLI_PATH}`)
  if (!fs.existsSync(SHIM_SRC)) throw new Error(`缺少入口 shim：${SHIM_SRC}`)

  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'nao-user-view-check-'))
  onTempCreated?.(tmp)
  const proj = path.join(tmp, 'user-repo')
  const materialized = path.join(proj, '.pi', 'npm', 'node_modules', 'nao-fleet', 'bin', 'shim')
  fs.mkdirSync(materialized, { recursive: true })
  fs.writeFileSync(
    path.join(proj, '.pi', 'settings.json'),
    `${JSON.stringify({ packages: ['npm:nao-fleet'] }, null, 2)}\n`,
  )
  fs.copyFileSync(SHIM_SRC, path.join(materialized, 'nao-fleet.sh'))
  fs.mkdirSync(path.join(proj, '.git'), { recursive: true })
  const presetEntries = snapshotEntries(proj)

  const result = spawnSync(process.execPath, [CLI_PATH, 'init'], {
    cwd: proj,
    encoding: 'utf8',
  })
  if (result.error) throw new Error(`拉起 init 失败：${result.error.message}`)
  if (result.status !== 0) {
    throw new Error(`init 夹具失败（rc=${result.status}）：${(result.stderr || result.stdout || '').trim()}`)
  }

  // 双守卫：init 没产出预期用户仓文件 ⇒ 判定基准不可信，直接报错（避免假绿）
  for (const required of ['AGENTS.md', '.pi/nao-fleet.sh', '.nao-fleet/config.yaml']) {
    if (!fs.existsSync(path.join(proj, required))) {
      throw new Error(`init 夹具缺少预期产出：${required}`)
    }
  }

  const entries = snapshotEntries(proj)
  const initEntries = new Set([...entries].filter((entry) => !presetEntries.has(entry)))
  return { tmp, proj, entries, presetEntries, initEntries }
}

function packageSkillNames() {
  const skillsDir = path.join(REPO_ROOT, '.agents', 'skills')
  try {
    return new Set(fs.readdirSync(skillsDir))
  } catch {
    return new Set()
  }
}

function fixtureHas(relPath, fixtureEntries) {
  const normalized = relPath.replace(/\/+$/, '')
  return fixtureEntries.has(normalized) || fixtureEntries.has(`${normalized}/`)
}

function classifyPath(rawPath, fixtureEntries, pkgSkillNames) {
  if (fixtureHas(rawPath, fixtureEntries)) return { allowed: true, rule: 'init-fixture' }

  const normalized = rawPath.replace(/\/+$/, '')

  if (normalized === '.agents/fleet.yaml' || normalized === '.agents/fleet-scope') {
    return { allowed: true, rule: 'whitelist' }
  }

  if (normalized === '.agents/prompts') return { allowed: true, rule: 'whitelist' }
  if (rawPath.startsWith('.agents/prompts/')) {
    const rest = rawPath.slice('.agents/prompts/'.length).replace(/\/+$/, '')
    if (!rest) return { allowed: true, rule: 'whitelist' }
    if (!rest.includes('/') && rest.endsWith('.md')) return { allowed: true, rule: 'whitelist' }
    return { allowed: false, reason: 'prompts 下只允许用户按需角色卡 .md' }
  }

  if (normalized === '.agents/skills') return { allowed: true, rule: 'whitelist' }
  if (rawPath.startsWith('.agents/skills/')) {
    const rest = rawPath.slice('.agents/skills/'.length)
    const restNoSlash = rest.replace(/\/+$/, '')
    if (!restNoSlash) return { allowed: true, rule: 'whitelist' }
    if (!restNoSlash.includes('/')) {
      if (restNoSlash.endsWith('.md')) {
        return { allowed: false, reason: '包内扁平按需读规程（机制路径）' }
      }
      return { allowed: true, rule: 'whitelist' }
    }
    const first = restNoSlash.split('/')[0]
    if (pkgSkillNames.has(first)) {
      return { allowed: false, reason: `包内随包技能目录（${first}）` }
    }
    return { allowed: true, rule: 'whitelist' }
  }

  return { allowed: false, reason: '裸写机制路径（用户仓不存在，应带 $NAO_SKILLS/ 前缀）' }
}

function collectFiles(inputs) {
  const files = new Set()
  for (const input of inputs) {
    const abs = path.resolve(input)
    let st
    try {
      st = fs.statSync(abs)
    } catch {
      fail(`扫描路径不存在：${input}`)
    }
    if (st.isFile()) {
      files.add(abs)
      continue
    }
    if (!st.isDirectory()) fail(`扫描路径既不是文件也不是目录：${input}`)
    for (const file of walkTree(abs)) {
      const ext = path.extname(file).toLowerCase()
      if (SCAN_EXTS.has(ext)) files.add(file)
    }
  }
  return [...files].sort((a, b) => a.localeCompare(b))
}

function scanFile(file, fixtureEntries, pkgSkillNames) {
  const violations = []
  let raw
  try {
    raw = fs.readFileSync(file, 'utf8')
  } catch {
    return { violations, scanned: false }
  }
  if (raw.includes('\u0000')) return { violations, scanned: false }

  const lines = raw.split(/\r?\n/)
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i]
    if (!line.includes('.agents')) continue
    for (const match of line.matchAll(AGENTS_PATH_RE)) {
      const matchedPath = match[0]
      const before = line.slice(0, match.index)
      // 包内写法：紧邻前缀为 $NAO_SKILLS/ 或 ${NAO_SKILLS}/
      if (before.endsWith('$NAO_SKILLS/') || before.endsWith('${NAO_SKILLS}/')) continue
      const cls = classifyPath(matchedPath, fixtureEntries, pkgSkillNames)
      if (!cls.allowed) {
        violations.push({
          file,
          line: i + 1,
          path: matchedPath,
          reason: cls.reason,
        })
      }
    }
  }
  return { violations, scanned: true }
}

function main() {
  let fixture
  try {
    const args = process.argv.slice(2)
    let verbose = false
    const inputs = []
    for (const arg of args) {
      if (arg === '--verbose' || arg === '-v') verbose = true
      else if (arg === '--help' || arg === '-h') {
        printHelp()
        return
      } else if (arg.startsWith('-')) {
        fail(`未知参数：${arg}`)
      } else {
        inputs.push(arg)
      }
    }
    if (!inputs.length) inputs.push(DEFAULT_CONTENT)

    fixture = createInitFixture((tmp) => {
      fixture = { tmp }
    })
    const pkgSkillNames = packageSkillNames()
    const files = collectFiles(inputs)

    const agentsEntries = [...fixture.entries].filter(
      (entry) => entry === '.agents' || entry === '.agents/' || entry.startsWith('.agents/'),
    )
    console.log(
      `· 判定基准：真实 init 夹具（临时目录）共 ${fixture.entries.size} 项用户仓路径（夹具预置 ${fixture.presetEntries.size} 项 + init 产出 ${fixture.initEntries.size} 项），其中 .agents/ 下 ${agentsEntries.length} 项（机制不在用户仓）`,
    )
    console.log('· 显式白名单（init 不生成、但确属用户仓的路径）：')
    for (const rule of WHITELIST_RULES) console.log(`    - ${rule}`)
    if (verbose) {
      console.log(`· 夹具预置项（非 init 产出，${fixture.presetEntries.size} 项）：`)
      for (const entry of [...fixture.presetEntries].sort()) console.log(`    ${entry}`)
      console.log(`· init 产出项（${fixture.initEntries.size} 项）：`)
      for (const entry of [...fixture.initEntries].sort()) console.log(`    ${entry}`)
    }

    const violations = []
    let scannedCount = 0
    for (const file of files) {
      const { violations: found, scanned } = scanFile(file, fixture.entries, pkgSkillNames)
      if (scanned) scannedCount += 1
      violations.push(...found)
    }

    if (violations.length) {
      console.error(`\n✗ 发现 ${violations.length} 处裸写机制路径（未带 $NAO_SKILLS/）：`)
      for (const v of violations) {
        const rel = path.relative(REPO_ROOT, v.file).split(path.sep).join('/')
        console.error(`  ${rel}:${v.line}: ${v.path} — ${v.reason}`)
      }
      console.error('修复：机制文件在 npm 包内，写成 `$NAO_SKILLS/.agents/...`；用户入口用 `.pi/nao-fleet.sh`。')
      process.exitCode = 1
      return
    }

    console.log(`✓ 扫描 ${scannedCount} 个文件，未发现裸写机制路径（rc=0）`)
  } catch (err) {
    if (err instanceof ExitError) {
      process.exitCode = err.exitCode
    } else {
      console.error(`✗ ${err instanceof Error ? err.message : String(err)}`)
      process.exitCode = 2
    }
  } finally {
    if (fixture?.tmp) fs.rmSync(fixture.tmp, { recursive: true, force: true })
  }
}

main()
