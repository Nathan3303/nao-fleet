# 开工确认卡 · T742

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T742（Issue [#601](https://github.com/Nathan3303/nao-fleet/issues/601)） |
| 目标（一句话） | 在包内 `.agents/roles.yaml` 为 `qa` / `rd-fe` / `uiux-designer` 提供中低端默认模型（OpenCode Go 档），并同步文档站/测试口径；不使用项目级 `.nao-fleet/config.yaml`。 |
| 角色链 | `pm` → `rd-infra` → `qa`<br>1. **`pm`**：口径/派单/验收/归档<br>2. **`rd-infra`**：包内默认 + 文档站/测试/PR<br>3. **`qa`**：独立核对 AC1–AC5 与门禁 |
| AC 指针 | AC1 包内 `.agents/roles.yaml` 为 `uiux-designer`→`qwen3.8-flash`、`rd-fe`→`glm-5.3-flash`、`qa`→`deepseek-v4.1-flash` 写 `model:`；其余角色不写（继承 pi 默认）；顶部注释同步说明。AC2 删除项目级 `.nao-fleet/config.yaml`，下游与本仓都走包内默认。AC3 文档站同步：`model-recommendations.md` 更新默认策略/覆盖方式/优先级且无“不自带默认/不硬编码”矛盾；`fleet-config.md` 的 `roles.models` 说明补“覆盖包内默认”；README/INSTALL/FAQ 等相关口径同步。AC4 `tests/t4/cases/74-role-models.sh` 改夹具（不再给 qa 追加重复 model；用无默认角色 pm 注入）并补包内默认、其它角色不传 `--model`、config/CLI 覆盖优先级断言；其它测试/静态断言无“无默认模型”冲突。AC5 `check` rc=0（files=139）· `check:agents` rc=0 · 配置/模型解析验证 · `--case 74/78/06/62` PASS · docs build/check:links rc=0 · user-view-check rc=0（40 文件）· 无功能代码/脚本/CLI/角色卡/workflow/product.md/package.json/台账改动；不发布。 |
| 门禁 | `check` rc=0 · `check:agents` rc=0 · `--case 74`/`--case 78`/`--case 06`/`--case 62` PASS · 文档站 build/check:links rc=0 · user-view-check rc=0；全量归发版前 |
| 红线 | 不改功能代码/脚本/CLI/角色卡 prompts/workflow 定义/历史任务/讨论/product.md/package.json；不写项目级 `.nao-fleet/config.yaml` 作为默认分发；不发布；台账/归档行 PM 合前提交 |
| 待澄清 / 待拍 | **已拍（最终口径）**：用户 2026-12-30 确认模型组合作为包内默认下发给下游——`uiux-designer`=`qwen3.8-flash`、`qa`=`deepseek-v4.1-flash`、`rd-fe`=`glm-5.3-flash`；版本号与发布留给后续 T743。 |
| 设计类 | 不适用：配置/文档/测试同步 |
| 发布节奏 | 本轮不发布（版本号/发布说明/发布动作归 T743） |
| 用户确认结论 | **2026-12-30 用户确认最终组合并改为包内默认 + 更新文档站** |

## 派单要点

1. `.agents/roles.yaml`：给 `uiux-designer` / `rd-fe` / `qa` 加上述 `model:`；顶部注释说明不写=宿主默认、3 个角色有默认且可被 config/CLI 覆盖、白名单校验照旧。
2. 删除 `.nao-fleet/config.yaml`（撤销项目级配置；本仓与下游都走包内默认）。
3. 文档站/文档同步：`model-recommendations.md` 更新默认策略与所有矛盾句；`fleet-config.md` 的 `roles.models` 说明补“覆盖包内默认”；README / INSTALL / FAQ 等相关措辞同步。
4. 测试同步：`case 74` 用无默认角色 pm 注入通用默认夹具，补包内 3 角色默认、其它角色不传 `--model`、config 覆盖与 CLI 优先级断言；确保 `case 78/06/62` 不受影响。
5. 验证并更新 PR #602 标题/正文（说明包内默认模型 + 文档站同步 + 移除项目 config；`Closes #601`）；只做路径级提交，不发布。
