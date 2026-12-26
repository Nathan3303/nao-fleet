---
name: nao-fleet-release
description: 当准备发布 NaoFleet 版本、写 release notes、跑发版门禁、创建 tag/GitHub Release 或核验 npm 发布结果时加载。PM/rd-infra 按本协议准备和核验；npm publish 永远由用户在本地执行，skill 不代跑发布。
---

# NaoFleet 发布与核验

发布是闸门流程，不是跑一条命令。先准备事实，再让用户 publish，最后按真实 npm 输出回填；未核验不得写「已核验」。

## 何时加载

- 用户说“准备发版 / 发 vX.Y.Z / 发 release / 核验 npm”。
- 发布前需要版本号、发版说明、门禁、tag/Release 或发布后归档。

## 发布流程

1. **确定范围与版本**：收集自上个 tag 合并的任务/变更；SemVer（feat 升 MINOR，fix 升 PATCH，破坏性升 MAJOR）；在当前台账建/使用发布任务目录。
2. **文档同步闸门**：核对 `README.md`、`docs/INSTALL.md`、`apps/document` 用户可见内容是否覆盖本版行为；在发布 PR/任务记录列出路径，无站点则写明理由。
3. **发版门禁**：以真实输出为准：
   ```bash
   bash .agents/scripts/nao-fleet.sh check
   npm run check:agents
   npm run docs:build
   ```
   发布前全量门禁按项目约定执行（如 `npm run test:t4:full`），要求 rc=0 且 SKIP=0、DEGRADE=0；测试执行归 QA，不伪造结果。
4. **写 release notes**：落归属任务目录的 `release-notes-v<X.Y.Z>.md`；面向用户「本次更新」置顶，内部任务号/文件名/属性名放「技术细节」；状态先写「待核验（npm 核验前禁写已核验）」。遵守 `.agents/common/release-notes.md`。
5. **准备 tag / GitHub Release**：版本号写入 `package.json`；先 `git tag -a v<X.Y.Z> -m ...` → `git push origin v<X.Y.Z>` → `gh release create v<X.Y.Z> --title "v<X.Y.Z>" --notes-file <path> --verify-tag`。不要用 `--target` 指向未 push 的短 sha。
6. **交给用户发布**：明确告诉用户版本号；**不要运行 `npm publish`**。发版前跑 `workbench release prep <任务号>` 核对准备项，发布后跑 `workbench release verify <版本号>` 核验并回填（未核不写已核验）；未通过/未核实不得写「已核验」。用户执行后再做核验：
   - `npm view nao-fleet version` 确认 `latest`
   - 对比 `npm view nao-fleet dist.integrity` 与本地 tarball 的 sha512，确认逐字节一致
   - 只有全部通过后，才把 release notes 状态改为「已核验」、归档发布任务并汇报摘要。
7. **发布环境防呆（干净目录 / worktree）**：`npm publish` 会触发 `prepack`（本仓为 `npm run test:agents`，需要 `tsc`）。干净检出的目录缺 `node_modules` 时先 `npm ci`，否则 `prepack` 会因缺 `node_modules/.bin/tsc` 失败；门禁已由 QA 跑过时可用 `npm publish --ignore-scripts`。`workbench release prep <任务号>` 在 `package.json` 含 `prepack` 且缺 `node_modules/.bin/tsc` 时会打印这一行提示。

## 发布后核验异常

- npm `latest` 不是目标版本、integrity 不一致、发布缺文件、门禁未过：不写「已核验」，记录实际值并报给用户。
- 已 push 的 tag 不删除；需要修正时发下一个 PATCH，不 force-push。
- release notes / 状态归档等发布后事实按仓库流程回填，不能凭记忆编造。

## 红线

- 不替用户执行 `npm publish`，不猜 npm 结果。
- 不跳过文档同步/门禁；不把 `SKIP`、`DEGRADE` 或失败输出写成发布成功。
- 不覆盖尚未核验的 notes；不在未确认前改版本号或删 tag。
