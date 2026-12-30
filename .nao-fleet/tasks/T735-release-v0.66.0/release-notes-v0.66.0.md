# v0.66.0

- 版本：v0.66.0 · 发布日：2026-12-29 · 状态：已核验
- npm：`latest=0.66.0` · `dist.integrity = sha512-CIh4ZchYSr932jb0xyCpoC6uX/K+c88JTXgN3w+OgNDMShLUnz9OXzP5CYtaIHPzw3/lUiiamKW0oHXV7URl8w==`（与本地 tarball 逐字节一致 · 508639 字节）

## 本次更新

- **新增 Taste（长期偏好记忆）**：每个仓库可以有一份共享偏好文件（跨角色的用户偏好 / PM 协作习惯）和各角色自己的偏好文件（长期偏好）；记录的是**跨任务、有证据、会改变未来做法**的偏好（例如「验收先看证据再下结论」「汇报短一点」「UI 默认不做没必要的花活」）。条目格式固定为 `- [用户|PM] 日期：一句话偏好（证据：任务号/来源）`。
- **角色被唤醒时自动读到**：`tasks brief [--role <角色>]` 与 `ensure` 拉起会话（含常驻会话与 `--task` 任务会话）会自动附上「生效」条目——先共享、后角色，按文件顺序取用；候选与格式不对的条目不会生效；超出配额会截断并注明省略；没有 taste 文件的仓库保持原有输出完全不变。
- **候选与生效分开，防止乱写**：用户明确说「记住 / 以后都这样」→ 直接生效；同类纠正出现 2 次且带证据 → 可升级为生效；只出现 1 次先留候选；任务级决定不进 taste（进任务 brief/PRD 并同步 PM）。防止大模型把什么都写进去：写入门槛（跨任务 / 有证据 / 可执行 / 非已有规则）+ 硬配额（共享 10 条、角色 5 条、候选各 3 条、单条约 80 字）+ 定期复盘清理；`check` 新增 taste 只提示不拦截的检查（格式/日期/证据/超长/超量/重复/未知文件，`-v` 看明细；不计失败、不影响通过）。
- **优先级与红线**：用户当前指令 > 任务 PRD / AC / 门禁 / 安全红线 > 生效的用户 taste > 生效的 PM taste > 默认风格；taste 只能影响做法、详略、优先级与审美取舍，**不能削弱必交产物、门禁、回执或安全**，也不能让 worker 隐瞒风险与异议；PM 习惯与用户偏好冲突时按用户执行并告知 PM。
- **来源双轨**：worker 可以提炼用户或 PM 的决策习惯——自己的观察写进自己角色文件；跨角色偏好通过收尾回执里的可选「taste 候选」行汇报，由 PM 汇总写入共享文件；一文档一写者，随仓库提交、可审阅、可回滚。
- **文档与规程**：新增按需规程「Taste 记忆」（文档站 `/skills` 现 17 份）与文档站「Taste 决策习惯记忆」页；新增共享/角色两份可复制模板；回执模板补可选 taste 候选行；`05-task-runtime` 补 brief 注入说明。角色卡无需改动。

## ⚠️ 请留意

- 新增能力，无破坏性变更；npm 版本 0.65.1 → 0.66.0。
- 没有设置偏好文件的仓库：`tasks brief`、`ensure`、`check` 的输出与行为保持原样（零新增噪音）。
- 首版不做 `tasks taste` 管理命令：先用纯文件 + 模板 + `check` 提示 + 注入；观察使用后如有需要再补。
- 不做记忆系统 MCP / 向量库 / 跨机跨仓同步 / 多用户归属；taste 默认随仓库提交（不做本地私有覆盖）。
- 本版同时加入了讨论记录（Taste 决策习惯记忆）与对应决策，便于追溯。

## 升级说明

```bash
pi install --local npm:nao-fleet@0.66.0
pi update --extensions
```

## 技术细节（可略过）

- 任务：T734 Taste 决策习惯记忆（文件、注入、候选提炼与防滥用）· T735 产品基线同步 + 本发布。
- 实现要点：`tasks_taste_section`（shared 10 / role 5、文件顺序、`- （共享·用户）DATE：…` / `- （qa·PM）…`、省略行 `（Taste 已省略 N 条…）`；跳过候选/畸形；CRLF 兼容）；`tasks brief <T> [--role <id>]`（`--role` 只认 roles.yaml 角色 id，否则 rc=2；无角色仅 shared）；`build_system_prompt` 增 role 参数（ensure 常驻/任务注入一次不重复）；`check_taste` warn-only（摘要 + `-v` 明细，无 taste 零输出）；新增 `.agents/skills/taste-memory.md`（≤120 行）、`.agents/templates/taste/{_shared,role}.md.example`、`apps/document/content/advanced/taste.md`、`tests/t4/cases/98-taste.sh`（PASS=169；`--list` 87）；`functions.txt` 384；`files=138`；D4 notes decided + promoted-to T734 + 决策 7 条；`product.md` 100 行 / 10 章 / 无表格。
- 产品基线 `.nao-fleet/product.md` 同步：现状能力/Taste 与规程 17 份/87 例已随 T734 落地；本发布更新已发布版本与事实源指针（v0.66.0 核验后回填）。
- 文档同步：`apps/document/content/advanced/taste.md`、`05-task-runtime.md`、`skills.md`（17 份）、`README.md`、`docs/INSTALL.md`、`comm-templates.md`、`pm-operations.md`、`task-completion.md`。
- 门禁：`check` rc=0（roles=7 · files=138）· `npm run check:agents` rc=0 · 发布前全量 `npm run test:t4:full`（87 例全 PASS · SKIP=0 · DEGRADE=0 · NOTE 白名单）· 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0。
