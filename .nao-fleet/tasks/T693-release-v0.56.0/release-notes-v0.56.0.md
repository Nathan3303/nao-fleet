# v0.56.0

- 版本：v0.56.0 · 发布日：2026-12-24 · 状态：已核验
- npm：`latest=0.56.0` · `dist.integrity = sha512-AfCw3QzG6ytKd8mVjDGL+ux99kETu4Tno4DmoKe8ftfujQ8/sww2njzQVS5I9oQEXr9QCsEqOHJ/MYTnNxgB6w==`（与本地 tarball 逐字节一致 · 448678 字节）

## 本次更新

- **PM 首次接手就能产出产品基线**：新增随包技能 `nao-fleet-product-brief` —— 首次接手项目（或你要求更新产品方向）时，PM 先读仓内事实，缺口最多问你 3 个问题，确认后生成 `.nao-fleet/product.md`（定位 / 目标用户 / 目标与指标 / 范围与非目标 / 约束 / 现状能力 / 方向与优先级 / 待决问题 / 事实源 / 变更记录），作为后续迭代与需求文档的理论基础；与 `AGENTS.md` 分层互链。
- **「随包技能一览」文档页**：一页看全 15 个随包技能（8 个 NaoFleet 自有 + 7 个通用；通用技能逐条标作者、来源仓库链接与许可），另列 15 份角色按需阅读的规程。
- **文档站改为用户视角 + 自动校验**：文档里机制包内的路径统一写成 `$NAO_SKILLS/.agents/...`（不再假装在你的项目仓里）；文档站构建时自动检查有没有把机制路径裸写成项目仓路径。
- **按任务查 token 用量**：`.pi/nao-fleet.sh usage <任务号>` 汇总该任务各角色的输入 / 输出 / 缓存读取 token 与估算成本，支持时间窗（`--since` / `--until`）、机读输出（`--json`）与写入任务目录（`--write`）。
- **流程与测试更稳**：合并后对应 Issue 会自动关闭、任务归档随提交一起落地；测试套件不再受宿主环境变量影响出现假红，快档也能正常运行并列出跳过的用例。

## ⚠️ 请留意

- npm 版本从 0.54.0 直接到 0.56.0（0.55.0 未发布，已跳过）；无破坏性变更。
- 升级后 `usage` 命令与 `nao-fleet-product-brief` 技能在新版机制包下可用。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.56.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T683–T688（v0.55.0 批次）· T690 测试套件健康与提速 · T691 产品交接 skill（nao-fleet-product-brief，随包技能 14→15）· T692 流程闭环（PR `Closes #<n>` 与台账归档时点前移）· T693 本发布；台账清账 PR #483。
- 门禁：`check` rc=0 · `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（SKIP=0 · DEGRADE=0）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
