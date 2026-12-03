# v0.43.0 — 随包技能进场，体检能发现「声明丢了」

> 状态：**已核验**（2026-12-03 · `dist-tags.latest = 0.43.0` · `dist.integrity` 与本地 `git archive v0.43.0` + `npm pack` **逐字节一致**：`sha512-R6aXtHUOoHnyVsUualYpds8nlgGDOiVUGqGquUMP3RY20n0vNDCozv3v8ytOOZpTUNg91Tjx32p83Lfoq3vpyQ==` · 379,978 B · `dist.shasum ba63c6b4…`）

日期：2026-12-03 · 归属任务：**T617**（本版另含 T618–T623 六单）· 类型：**MINOR**

## 一句话

这版带来 7 个随包技能（装上就能被 `pi` 自动调用），并修了一个会静默降级的坑：版本声明被删掉时，以前体检还说 OK，现在它会告诉你「声明丢了，技能与扩展不会加载」。

## 本次更新

- **7 个随包技能进场**：`grill-me`（开工前拷问需求）· `doc-coauthoring`（文档协作）· `architecture`（ADR 与系统设计）· `brand-guidelines`（品牌规范）· `api-designer`（接口建模）· `webapp-testing`（浏览器测试）· 外加更新过的 `frontend-design`。它们随机制包分发，装上即可被 `pi` 按需加载，不用往项目里放文件。
- **体检能发现「声明丢了」**：`.pi/settings.json`（记着用哪一版机制包）不进 Git 之后，它一旦被删、换机器或新 clone 没装，以前体检仍报 OK —— 但 `pi` 其实已经不加载技能与扩展。现在体检会给两条提示：声明缺失 / 声明在但包没装（附可复制的恢复命令）。
- **引用结构收敛**：`templates/` 按落点分成 `project/ task/ ui/` 三类，删掉两代重复的旧模板（PRD 与发布说明各一份）；`skills/README.md` 说清「目录式技能 vs 扁平参考文档」的区别；`user-guide-writing` 补进可加载清单。
- **对我自己的约束**：角色卡行数预算 200 → 300（不再为凑预算删内容）；`AGENTS.md` 瘦身 43 → 30 行（机制条款搬回 `.agents/`，只留项目属性与指针）；发版前新增「文档同步」闸门（含下游仓无站点时显式跳过）。

## 请留意

- **升级方式不变**：改 `.pi/settings.json` 的版本号 → `pi update --extensions`。声明仍只在本机，升级不产生提交。
- **声明千万别删**：删了之后入口照样能跑，但技能与扩展会静默消失（体检现在会提示）。恢复：`pi install --local npm:nao-fleet@0.43.0`。
- **用上 7 个新技能要重开会话**：技能清单在会话启动时确定，已在跑的会话看不到新技能。
- 角色卡的 `## 一·bis` 与「阶段导航」只影响我怎么跟你说话与调度，不影响命令行为。

## 文档同步

本次核对了用户可见文档与本版行为一致（站点存在，已核）：

- `README.md`：安装小节「新增三样」表述修正（`.pi/.gitignore` 替代 `settings.json` 入库）· 目录树去掉「进仓库」· 新增「随包技能」一节
- 文档站：首页问答同步「三样」口径 · 术语表新增「随包技能」词条 · 站点构建通过（`npm run build`，4.12s）
- `docs/INSTALL.md`：声明缺失的代价与恢复命令（本版新增探针对应的说明）

## 技术细节（可略过）

- 外部技能正文**逐字保留**上游（仅 frontmatter 增 `license`/`source`/`updated`/`modified`；`architecture` 另改 1 行 CONNECTORS 死链），许可全文随目录分发，来源与上游 commit 登记在 `.agents/skills/README.md`。
- 探针：`check_pi_gitignore` 扩展两条 warn-only（声明缺失 / 未物化或版本不符），谓词只认「声明 ∨ 机制块 ∨ 入口 ∨ `.pi/npm` 物化」，普通仓（哪怕有编辑器 `.pi/.gitignore`）零输出；判据载体 `tests/t4/cases/65` A10a–f。
- 模板重分类：`templates/{project,task,ui}/`；旧根 `prd.md.example` / `release-notes.md.example` 已删（面向停产的 `docs/prds/`、`docs/releases/`）；`bin/nao-skill.js` 的模板路径与两条用例同步。
- 门禁（发布前实测 @ 发布分支 HEAD `37c12d6`）：`check` rc=0 · roles=7 · files=99 · 零 warn。
  默认档 `npm test`：**55 例 55 PASS / 0 FAIL** · SKIP=1（`cases/32` 的 `form=app` 环境面）· NOTE=18（白名单）· 断言行 **3448**（0 FAIL）。
  `npm run test:t4:full`：**55/55 PASS、0 FAIL**，rc=1 仅因 `T4_REQUIRE_FULL=1` 撞 `cases/32` 的环境 SKIP（与 0.39–0.42 同口径）。
- 决策留痕：`docs/T617-import-skills/`（技能引入）· `docs/T618-pin-probe/` · `docs/T619-ref-audit/` · `docs/T620-card-budget/` · `docs/T621-agents-slim/` · `docs/T622-templates-reorg/` · `docs/T623-doc-sync-gate/`。
