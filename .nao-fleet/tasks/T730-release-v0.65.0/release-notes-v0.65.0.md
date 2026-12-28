# v0.65.0

- 版本：v0.65.0 · 发布日：2026-12-28 · 状态：已核验
- npm：`latest=0.65.0` · `dist.integrity = sha512-OnxJVwdqOnwvo5vKdAZ7FAsXY9/U7ik32A/My+TJ71OD391KsR/N381eIGLPUM2lyWqzBDzwYHugkm9rb4gNOA==`（与本地 tarball 逐字节一致 · 500168 字节）

## 本次更新

- **机制反馈有了闭环工具**：新增 `workbench draft feedback [<任务号>]`，一键生成符合源仓「机制缺陷」模板的 Issue 草稿——现象（期望 vs 实际）、复现（命令与真实输出）、机制版本、影响面、环境，顶部注释自带去重命令、必须经用户确认的提醒与 `gh issue create` 提交示例；自动填入机制版本、操作系统、pi 版本（取不到就占位），可选带任务上下文（发现于哪个任务/分支/提交）；草稿只读输出，不写文件、不联网、不调 gh、不会自动提交。
- **源仓可配置**：项目配置新增可选 `feedback.source_repo`（默认 `Nathan3303/nao-fleet`）；格式必须为 `owner/repo`，非法值加载配置时直接报错并指出位置。
- **自迭代外循环写进协议**：下游发现机制缺陷走「草稿 → 去重 → 用户确认 → 该仓 PM 向源仓提交」；源仓收到机制问题后按立项三问/证据门槛分诊（讨论、立任务或关闭回告）；不自动跨仓开单、不自动修改自身。
- **模型配置文档口径统一**：快速上手、故障排查、FAQ 三页与实现对齐——模型优先级补上项目配置文件一层（角色覆盖 > 全局指定 > 项目配置 > 包内默认 > pi 默认），白名单是可选环境变量校验而不是写死清单，并互链「角色与模型推荐搭配」页。
- **小维护**：测试入口脚本补上执行位（可直接执行，原有调用方式照常可用）；文档版本检查把任务/讨论过程记录与任务级验收记录排除在「现行文档」扫描外（现行用户文档的版本门槛检查保持不变）。

## ⚠️ 请留意

- 无破坏性变更；npm 版本 0.64.0 → 0.65.0。
- `draft feedback` 是只读草稿：不会替你提交跨仓 Issue；跨仓/源仓 Issue 必须经用户确认后由 PM 提交。
- `feedback.source_repo` 只接受 `owner/repo`；不配置就用默认源仓。
- 测试入口脚本现在可以直接执行；原有调用方式照常可用。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.65.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T728 机制反馈闭环（draft feedback + feedback.source_repo + 外循环/triage 口径）· T729 OBS-1 文档模型口径清理 + `tests/t4/run.sh` 100755 + E2-1 扫描面豁免 `.nao-fleet/(tasks|discussions)/` · T730 产品基线同步 + 本发布。
- 实现要点：`workbench_draft_feedback`（对齐 `.github/ISSUE_TEMPLATE/mechanism.md`；源仓读 `feedback.source_repo`；只读）；`config.sh` 校验 `feedback.source_repo`（非法 fail loud 文件:行 rc=1）；协议指针 `pm-operations.md`、`mechanism-evolution.md`、`mechanism.md`；`functions.txt` 378；`files=135`；用例 94（PASS=782 → 现含 feedback 断言）、78（PASS=50）、06（PASS=401，E2-1 边界断言）、62/74/95/96 同步；文档站 3 页修正。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力补 T728/T729（draft feedback/配置/外循环；文档清理），已发布版本与事实源指针更新（v0.65.0 核验后回填）。
- 文档同步：`apps/document/content/quickstart/fleet.md`、`quickstart/troubleshoot.md`、`faq.md`、`reference/workbench.md`、`advanced/fleet-config.md`、`docs/INSTALL.md`、`README.md`、`nao-fleet-customize`/机制沉淀规程。
- 门禁：`check` rc=0（roles=7 · files=135）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（85 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
