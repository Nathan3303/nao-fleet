# 开工确认卡 · T723

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T723（Issue [#562](https://github.com/Nathan3303/nao-fleet/issues/562)） |
| 目标（一句话） | 文档站参考手册新增「角色与模型推荐搭配」页：默认 pi 默认模型 + 按角色配置方式 + 能力画像推荐 + 踩坑。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：新文档页 + 侧栏/互链 + 自查<br>3. **`qa`**：独立核对 AC1–AC4 与门禁 |
| AC 指针 | 本卡（docs 类型 = kickoff + qa-verify，无 prd.md）：AC1 页面内容齐全且与实现一致、不硬编码模型/品牌默认值；AC2 配置优先级/白名单/示例与实现逐字核对（roles.models / --role-model / -m / NAO_MODEL_WHITELIST / pi 默认）；AC3 参考手册侧栏加入 + README / fleet-config 页互链 + user-view-check rc=0 + 文档站 build/check:links rc=0；AC4 门禁全绿 + 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` / `--case 74` PASS（及触达用例）；全量归发版前 |
| 红线 | 纯文档（不改代码/脚本/测试/配置/角色卡/产品基线 product.md）· 不改历史任务/讨论/发布说明 · 用户视角 `$NAO_SKILLS` 路径 · 页面无表格（按 deliverable-docs 默认列表承载；配置示例用代码块）· 台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-27「将这个文档站点的更新任务排在最后，一起做完后再发版」；**待拍**：无 |
| 设计类 | 不适用：文档页 |
| 发布节奏 | PATCH（docs）→ 随 T724 v0.63.0 |
| 用户确认结论 | **2026-12-27 用户确认清单（含 T723）** |

## 派单要点（页面内容，路径按现有结构自定，建议 `apps/document/content/reference/model-recommendations.md`）

1. **定位与默认策略**：NaoFleet 不自带、不硬编码任何模型默认值；不配置 = 所有角色继承 pi 的默认模型/provider；provider/认证/模型列表由 pi 负责；开箱即用。
2. **按角色配置方式**（与实现逐字核对后写，示例用占位 `<模型 id>`）：
   - `.nao-fleet/config.yaml`：
     ```yaml
     version: 1
     roles:
       models:
         pm: <模型 id>
         qa: <模型 id>
     ```
     说明：键是角色 id（pm / arch-designer / uiux-designer / rd-fe / rd-be / qa / rd-infra，不是别名）；未写角色回退下一层；配置随仓库提交（团队共享）。
   - CLI：`$NAO_SKILLS/.agents/scripts/nao-fleet.sh ensure --role-model pm=<模型 id> --role-model qa=<模型 id> pm qa`；`ensure -m <模型 id> pm qa`（本次全部角色）。
   - 优先级：`--role-model` > `-m` > `.nao-fleet/config.yaml roles.models` > 包内 `roles.yaml model` > pi 默认模型（不传 `--model`）。
   - 可选白名单：`NAO_MODEL_WHITELIST`（按实现核对校验范围/格式/未设置行为后如实写）。
   - 拉起机制一句：解析出模型时 pi 启动命令追加 `--model <id>`，否则用 pi 默认。
3. **角色能力画像与推荐方向**（列表，不写死品牌/具体模型 id；可举「如你的 provider 是 OpenCode Go 或其他，按 pi 里实际可用模型 id 填」但不推荐唯一品牌/型号；示例只给占位）：
   - pm：强推理 / 规划 / 长上下文 / 指令遵循（派单、验收、抓遗漏与证据）
   - arch-designer：系统设计 / 强推理 / 读代码长上下文
   - uiux-designer：审美 + 前端代码；多模态/视觉理解（若 provider 支持）
   - rd-fe / rd-be：编码能力 / 工具调用 / 长上下文
   - qa：强推理偏挑错、严格指令遵循、证据化输出；可选建议与 RD 用不同模型以减少同模型盲区（非硬性）
   - rd-infra：shell/工具使用严谨、长上下文、低幻觉
   - 组合原则：默认统一同模型即可；资源有限优先给 PM/QA/arch 强推理；独立性可选（PM 与 QA 分模型）。
4. **踩坑与建议**：
   - 模型 id 写法以 pi 实际展示/可用列表为准；不同 provider 同名模型效果与配额不同；
   - 共享仓的 `config.yaml` 不要提交个人/供应商绑定模型 id（成员 provider 不同会起不来）；个人用 CLI 覆盖更合适（或团队统一约定）；
   - 换模型后先验证 tool-calling / 长上下文 / 指令遵循（可先用小任务试跑）；
   - `NAO_MODEL_WHITELIST` 是可选校验，不是必需；未设置不校验；
   - NaoFleet 不管理 provider/密钥；相关配置属于 pi。
5. **接入/互链**：参考手册侧栏（`.vitepress/config.mts`）加入；`apps/document/content/advanced/fleet-config.md` 的 `roles.models` 字段处链接本页；`README.md` 如有配置/模型说明补一句链接；用户视角 `$NAO_SKILLS`；user-view-check 不报红；文档站 build/check:links rc=0。
6. 自查门禁：`check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `--case 62` / `--case 74` PASS（精确数字；如 docs 页触达其它用例一并给）。全量勿跑。
7. 开 Draft PR 到 main（正文含「文档同步」节与 `Closes #562`），回执给 PR 号。
