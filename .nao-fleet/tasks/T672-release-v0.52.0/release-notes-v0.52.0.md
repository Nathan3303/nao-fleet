# v0.52.0

- 版本：v0.52.0 · 发布日：2026-12-23 · 状态：已核验
- npm：`latest=0.52.0` · `dist.integrity = sha512-IsaIooJDARSmhoisSv0qBuwf8dhtXfqVvrKCCMoF1anu3PjuZEYI5KCveD83iSlo9d/CtydZzirAkKy3bswxVA==`（与本地 tarball 逐字节一致）

## 本次更新

- **overlay/workflow 语义校验**：`check` 校验 workflow.yaml 的 roles/artifacts/gates/description，未知角色与重复类型 fail loud。
- **`tasks workflow` 增强**：支持 `description` 展示与 `--list` 列出类型；未知类型列出可用类型。
- **Hooks 可靠性**：`task.beforeLand`/`task.afterLand` 增加超时控制（默认 60s，`NAO_HOOK_TIMEOUT_SEC` 可调）与审计日志（状态/耗时/摘要）。
- **Overlay 解析与交叉引用**：overlay 根支持从 git 子目录解析；`check_cross_refs` 纳入 overlay 文件。
- **任务状态**：`tasks status` 展示 `.nao-fleet/local/merge-queue.tsv` 合并队列。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.52.0
pi update --extensions
```

## 技术细节

- 任务：T671 overlay 质量收口。
- 门禁：`check` rc=0；`npm run test:agents`；用例 06/88/89/90；全量 `npm test` 发布前 QA。
