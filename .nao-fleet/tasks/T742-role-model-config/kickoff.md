# 开工确认卡 · T742

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T742（Issue [#601](https://github.com/Nathan3303/nao-fleet/issues/601)） |
| 目标（一句话） | 在本仓新增 `.nao-fleet/config.yaml`，为 qa / rd-fe 分配 OpenCode Go 中低端默认模型。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：新增 config.yaml + 验证解析 + 开 PR<br>3. **`qa`**：独立核对 AC1–AC3 与门禁 |
| AC 指针 | 本卡（chore 类型 = kickoff + qa-verify，无 prd.md）：AC1 `.nao-fleet/config.yaml` 合法且 `roles.models` 恰为 `qa: claude-haiku-5-5`、`rd-fe: glm-5.3-flash`（其它角色不写=继承 pi 默认）；AC2 仅新增该文件（不改 `.agents/roles.yaml`/角色卡/文档/product.md/其它脚本/配置；不部署发布）；AC3 `check` rc=0 · `npm run check:agents` rc=0 · 配置加载与角色模型解析/生效值验证（用现有 CLI/函数或配置 tests 证明 qa→claude-haiku-5-5、rd-fe→glm-5.3-flash、其它角色无覆盖；抽检受影响配置用例如 78/74 等按实）· 文档站 build/check:links 与 user-view-check 不受影响（可抽跑）· 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 配置/触达用例如 `--case 78`（如适用）/相关 config 用例 PASS · 文档站 build/check:links rc=0 · user-view-check rc=0；全量归发版前 |
| 红线 | 只新增 `.nao-fleet/config.yaml`（可加 1 行注释说明来源/角色；不写模型进 `.agents/roles.yaml` 或包内默认）· 不改功能代码/脚本/测试/角色卡/workflow/历史任务/讨论/发布说明/product.md · 不改 task-idx 快照/归档行（PM 合前提交）· 不执行 publish/不部署 |
| 待澄清 / 待拍 | **已拍**：用户 2026-12-30 确认模型分配（qa=claude-haiku-5-5、rd-fe=glm-5.3-flash；在中低端约束下推荐；其它角色继续默认 pi 模型） |
| 设计类 | 不适用：项目配置 |
| 发布节奏 | 本轮不发布 |
| 用户确认结论 | **2026-12-30 用户确认模型分配** |

## 派单要点

1. 新增 `.nao-fleet/config.yaml`：
   ```yaml
   version: 1
   roles:
     models:
       qa: claude-haiku-5-5
       rd-fe: glm-5.3-flash
   ```
   （可加简短注释说明由用户确认、来自 OpenCode Go 订阅中低端档；不写其它角色/其它键；不要写 provider 前缀除非实现校验需要——先按 `roles.models` 现有格式验证 `claude-haiku-5-5`/`glm-5.3-flash` 可被 pi 解析；如配置解析要求 `provider/model` 形式，请在 PR 说明并改用实际可生效写法，但不要改其它文件。）
2. 验证：
   - `check` rc=0（配置解析/roles.models 键合法；注意 check 是否校验 `NAO_MODEL_WHITELIST` 未设置时不校验）；
   - 用现有 CLI/配置加载函数证实 `roles.models` 生效：qa→`claude-haiku-5-5`、rd-fe→`glm-5.3-flash`、其它角色无覆盖（如 `config_load`/`manifest`/可见 CLI 方式；回执写命令与结果）；
   - 确认两个 model id 存在于 `~/.pi/agent/models-store.json` 的 opencode-go 列表（只读核对，写回执；不安装/不联网/不改 models-store）；
   - 抽跑 `bash tests/t4/run.sh --case 78`（若覆盖 config 校验/读取）或合适 config 用例 + `--case 06`/`62`；docs build/check:links + user-view-check（文档未改应为绿）。
   - 全量勿跑。
3. 开 Draft PR 到 main（正文含「文档同步」节（说明仅项目级 `.nao-fleet/config.yaml`，不改用户侧文档/包默认）+ `Closes #601`），回执给 PR 号 + 验证结果 + 门禁数字。
