# 开工确认卡 · T744

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T744（Issue [#605](https://github.com/Nathan3303/nao-fleet/issues/605)） |
| 目标（一句话） | 适配 T742 默认角色模型后的既有全量用例 18/24/32（DEF-T743-01/02/03），不改生产默认模型语义。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：立项 / 验收 / 归档行随 PR<br>2. **`rd-infra`**：只改 `tests/t4/` 夹具/期望 + 写 `fix-note.md`；开 PR（`Closes #605`）+ 合并<br>3. **`qa`**：目标用例复验 + 关闭证据；T743 复验轮再跑全量 |
| AC 指针 | ——（fix 类型无 prd；以下为本单 AC）<br>**AC1**：用例 18 / 24 / 32 当前可复现失败，修复后各自 PASS（不放宽原判据）。<br>**AC2**：只改测试夹具/期望（`tests/t4/`）与 `fix-note.md`；不改 `.agents/**` 生产行为、角色卡、文档、版本号、product.md。<br>**AC3**：修复不削弱断言（保留 case 24 `--append-system-prompt`/路径通道、case 18 `warn=1`+`codegraph !` 不掩蔽+`rc=0`、case 32 真 herdr+真 pi 生命周期与布局断言）。<br>**AC4**：目标用例 PASS 且有 QA 复验证据；DEF-T743-01/02/03 可关闭。 |
| 门禁 | `check` rc=0（roles=7 files=139 或守恒）· `check:agents` rc=0 · `--case 18` / `--case 24` / `--case 32` 各 PASS · 全量 `test:t4:full` 交 T743 复验轮（QA，只跑一次不并行） |
| 红线 | 不改 `.agents/**`（除非证明必须且先报 PM）· 不改生产默认模型语义/roles.yaml·不改文档站/README/INSTALL/版本号/product.md/历史任务/notes · 不放宽断言 · 不 npm publish · 不建 tag |
| 缺陷依据 | `.nao-fleet/tasks/T743-release-v0.67.0/defects.md` DEF-T743-01/02/03（Open · P1）· `qa-verify.md` · 分支 `feat/603-release-v0.67.0` 提交 `0f82087` |
| 设计类 | 不适用：测试夹具/期望适配 |
| 用户确认结论 | **2026-12-30/31 用户已确认默认模型组合下发**；本单为实现闭环的测试适配（QA 全量暴露 3 例） |

## "完成"定义

- [ ] 3 个目标用例 PASS + 门禁 rc=0
- [ ] `fix-note.md`（根因 / 修复 / 影响面 / 自测/变异说明 / 回归）
- [ ] QA 复验 PASS（目标用例）并写 `qa-verify.md` 或按 QA 复验回执；T743 复验全量 87/87
- [ ] PR 正文含「文档同步」节（无文档改动，说明原因）与 `Closes #605`

## 变更记录（字段改动只追加，不改原文）

- 无
