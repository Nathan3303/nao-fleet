# 调研 · 同类多角色 AI 开发工作流项目

- 编号：D3
- 状态：decided（D3 已拍板；调研访问 2026-12-26）
- 关联：方向 9A · PM 工作台自动化（T698 / T699 / T703–T709）

## 结论摘要

- 同类项目多为 Claude Code / Codex 生态的「PM + 多角色/子代理 + 看板或 worktree + 人工闸门」组合，目标是把多角色协作流程沉淀为可复用的技能/命令。
- 本仓最接近的做法：
  - equipe：工单看板 + 共享记忆 + 多端；
  - agile-squad：GitHub Projects 作为单一事实 + GATE 关卡；
  - APM：批准合并（人工放行）；
  - boss-skill：产物契约 + 独立 verifier；
  - supervisor-mesh：证据绑定 + 一文档一写者。
- 未发现与 NaoFleet 同构的项目：pi-only 宿主 + 常驻多终端角色会话 + 机制 npm 包单源 + 强流程纪律（回执 / 门禁 / 验收）。

## 来源

- equipe：https://github.com/equipe-labs/equipe （访问 2026-12-26）
- agile-squad：https://github.com/congdang-agilityio/agile-squad （访问 2026-12-26）
- APM：https://github.com/Frees0u1/apm （访问 2026-12-26）
- taskbrew：https://github.com/nikhilch98/taskbrew （访问 2026-12-26）
- boss-skill：https://github.com/echovic/boss-skill （访问 2026-12-26）
- supervisor-mesh：https://github.com/minwookim-crevisse/supervisor-mesh （访问 2026-12-26）
- autonomous-dev-squad：https://github.com/hmshb/autonomous-dev-squad （访问 2026-12-26）
- 相关线索（仅检索到索引，未展开）：mavalu22/whole-team · shaggitza/agentic-pm-flow · hoangsonww/AI-Agents-Orchestrator

## 适配三栏

- **外部看板 / 工单形态（equipe、agile-squad、taskbrew）** · **本仓适配点**：已有 `.nao-fleet/task-idx.md` + `task-archive.md` 的 git 台账与 `tasks status` 看板 · **代价 / 风险**：引入外部看板/SaaS 会成为第二事实源并增加权限面；GitHub Projects 联动依赖在线凭据，不采纳外部看板，维持仓内 git 台账单一事实。
- **产物契约 + 独立 verifier（boss-skill、supervisor-mesh）** · **本仓适配点**：与 `workflow.txt` / `workflows.yaml` 的 artifacts 与 `workbench acceptance` 的 workflow 契约、gates 状态、`qa-verify` 门禁数字同向，可借鉴「证据绑定」「独立核验者」约束只读核验输出 · **代价 / 风险**：核验仍是只读辅助，未核/离线必须如实标注，不得把未核写成通过或替代 PM 判断。
- **人工闸门（agile-squad GATE、APM 批准合并）** · **本仓适配点**：已有 PM 验收 + 用户确认 + 禁 PM 亲自合并的闸门，方向一致 · **代价 / 风险**：不提供自动批准/自动合并入口，保留人工放行节点。
- **共享记忆 / 多端 / 配额 / 远程执行（equipe 等）** · **本仓适配点**：按 `.nao-fleet/product.md` 属当前非目标 / 暂不立项（9C） · **代价 / 风险**：会引入跨机身份与权限面，本批不采纳。
- **多代理编排 / worktree 并行（autonomous-dev-squad、agentic-pm-flow 等）** · **本仓适配点**：本仓已有常驻多角色会话 + worktree + `ensure --task` / 会话回收，无需外部编排器 · **代价 / 风险**：外部编排器会绕开 pi-only 约束与机制包单一事实。
- **共享看板/记忆之外的单仓工作台命令（workbench）** · **本仓适配点**：保持本仓 workbench 只读输出（acceptance/stale/draft/release）与强纪律，不内置自动发评论/合并/发版 · **代价 / 风险**：仍需 PM 按检查表人工判断。

## 未检索到

- 未检索到与 NaoFleet 同构的项目（仅 pi 宿主 + 常驻多终端角色会话 + 机制 npm 包作为单一事实源 + 强流程纪律）。
- 未检索到公开项目把「workbench 只读验收汇总 + 契约核对 + 发布形态核验」作为标准配套提供。
