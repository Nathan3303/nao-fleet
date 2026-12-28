# 开工确认卡 · T729

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T729（Issue [#574](https://github.com/Nathan3303/nao-fleet/issues/574)） |
| 目标（一句话） | 清理 OBS-1 三页旧模型/白名单口径（与实现/model-recommendations/fleet-config 对齐）+ 给 tests/t4/run.sh 加执行位。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：三页文档修正 + chmod +x + 自查<br>3. **`qa`**：独立核对 AC1–AC3 与门禁 |
| AC 指针 | 本卡（chore 类型 = kickoff + qa-verify，无 prd.md）：AC1 `quickstart/fleet.md`、`quickstart/troubleshoot.md`、`faq.md` 三页旧表述清零且与实现/`reference/model-recommendations.md`/`advanced/fleet-config.md` 逐字一致（优先级 `--role-model` > `-m` > `.nao-fleet/config.yaml roles.models` > 包内 roles.yaml 默认 model > pi 默认；白名单=`NAO_MODEL_WHITELIST` 环境变量可选校验（由 check/ensure 校验 -m/--role-model/配置），不是 roles.yaml；按需互链模型推荐页/配置页；用户视角 `$NAO_SKILLS`）；AC2 `tests/t4/run.sh` 模式 100755（git mode 记录）、`./tests/t4/run.sh --list`/`./tests/t4/run.sh --case 06` 直接执行可用且 `bash tests/t4/run.sh` 不受影响；AC3 门禁全绿 + 归档行随 PR |
| 门禁 | `check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build` / `check:links` rc=0 · `user-view-check` rc=0 · `--case 06` / `--case 62` / `--case 74` PASS；全量归发版前 |
| 红线 | 只改三页文档 + tests/t4/run.sh 文件模式（不改脚本内容/功能/其它文档；不改角色卡/历史任务/发布说明/product.md；不扩范围修其它页）· 台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍**：用户「再迭代两个版本」；**待拍**：无 |
| 设计类 | 不适用：文档清理 + 文件模式 |
| 发布节奏 | PATCH → 随 v0.65.0 |
| 用户确认结论 | **2026-12-28 用户确认「再迭代两个版本」** |

## 派单要点

1. **三页对齐**（全部按实现逐字核对；正确口径）：`--role-model` > `-m` > `.nao-fleet/config.yaml` `roles.models` > 包内 `roles.yaml` 默认 `model` > pi 默认（不传 `--model`）；`NAO_MODEL_WHITELIST` 为可选环境变量，设置后 `check` 校验配置/roles.yaml 中的模型、`ensure` 解析命令行 `-m`/`--role-model` 时校验；未设置不校验；不是写死在 `roles.yaml` 的白名单。页内互链 `reference/model-recommendations.md` 与/或 `advanced/fleet-config.md`（相对链接写法按站点既有）。
   - `apps/document/content/quickstart/fleet.md`（约 L60）：改写模型优先级 + 白名单句；可链接模型推荐页。
   - `apps/document/content/quickstart/troubleshoot.md`（约 L26）：改写「模型不在白名单」条目（白名单来源=`NAO_MODEL_WHITELIST` 环境变量；覆盖方式与优先级；链接配置/推荐页）。
   - `apps/document/content/faq.md`（约 L70）：改写模型优先级（补 config.yaml 一层）+ 白名单口径/链接。
   - 顺手 grep 三页内其它旧「白名单在 roles.yaml」残留；不扩到其它页面（如发现其它页漂移仅记「发现」不修，另立任务）。
2. **`chmod +x tests/t4/run.sh`**：确认 git 记录为 `100755` 并提交模式变更（若脚本 shebang/直接运行有 cwd 依赖问题仅记录，不改脚本内容）；验证 `./tests/t4/run.sh --list` 与 `./tests/t4/run.sh --case 06` 可用、`bash tests/t4/run.sh --case 62` 不回归。
3. 自查门禁：`check` rc=0 · `npm run check:agents` rc=0 · 文档站 `build`/`check:links` rc=0 · `node apps/user-view-check/check.mjs` rc=0 · `bash tests/t4/run.sh --case 06` / `--case 62` / `--case 74` PASS（精确数字；全量勿跑）。
4. 开 Draft PR 到 main（正文含「文档同步」节与 `Closes #574`），回执给 PR 号。
