# v0.53.0

- 版本：v0.53.0 · 发布日：2026-12-23 · 状态：已核验 · npm latest=0.53.0

## 本次更新

- **内置 workflow 预设**：机制包默认提供 `feat`、`fix`、`iteration` 三类流程；项目 overlay 可按类型覆盖或新增。
- **workflow 新字段**：`deliverable: T|D` 与 `allow_code: true|false`；旧 overlay 未写字段时按 `T/true` 兼容。
- **iteration D-only**：`iteration` 仅产出 D 型讨论（PM 头脑风暴 → arch-designer 架构调研 → `discussions/D.../notes.md` + `research.md`），不允许改代码，不创建 T 任务/分支/worktree/PR；promoted 后再进入 feat/fix。
- **查询与校验增强**：`tasks workflow --list` 展示 `[T]/[D]`；`tasks workflow iteration` 展示 D-only 约束；`check` 校验内置 + overlay 合并后的 workflow 语义与 D/allow_code 约束。
- **模板与评测**：D 讨论模板补 `promoted-to`；新增 `tests/eval` iteration 场景与用例 91。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.53.0
pi update --extensions
```

## 技术细节

- 任务：T673 workflow schema/内置预设 · T674 iteration D-only · T675 评测/文档。
- 门禁：`check` rc=0；`npm run test:agents`；用例 06/83/88/89/90/91；全量 `npm test` 发布前 QA。
