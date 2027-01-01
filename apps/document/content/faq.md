---
title: 常见问题
---

# 常见问题

## 装之前

<details>
<summary>舰队是一支，还是一个任务一支？</summary>

一支。一个仓库对应一支常驻舰队（7 个角色），任务在队内流转：PM 接需求、派活、验收，角色跨任务复用。不要给每个任务另起一支舰队——那会丢掉角色记忆和调度关系。任务结束只回收派生会话，常驻角色留着。
</details>

<details>
<summary>会改我的代码库吗？</summary>

只会新增三样东西：项目根的 AGENTS.md、`.pi/.gitignore`（把它自己和下面的声明挡在版本控制外），以及 `.pi/nao-fleet.sh` 这个入口软链。版本声明 `.pi/settings.json` 只在你本机、不进仓库。角色卡、清单、[技能](/skills)这些机制文件都在依赖包里，不铺进你的仓库，也不碰你原有文件；仓库里已有 AGENTS.md 时是合并追加，不会覆盖。
</details>

<details>
<summary>除了 pi，能配别的编程 Agent 吗？</summary>

不能。nao 只验证 pi，它是唯一 `supported` 宿主；Claude Code / Codex / OpenCode / Cursor 等一律 `unsupported`——未接入、不承诺兼容，也不会静默回退成 pi。机制里留了宿主适配缝，需要时按「新增宿主」立项。三档定义与证据矩阵见仓库 `docs/T641-test-matrix/support-matrix.md`。
</details>

<details>
<summary>它会在 GitHub 上开 PR 吗？</summary>

会。每个需求一条分支、一个合并请求，草案早开、检查早跑。你确认验收后，由研发角色合并，主干上只留 1 条可读提交。没有远端或没装 gh 时降级为本地分支，流程顺序不变。
</details>

<details>
<summary>跑完的会话要留着吗？</summary>

派生会话验收完就回收，常驻角色留着复用。`nao-fleet.sh status` 会提示哪些是残留，目标在别的项目里也能回收。
</details>

<details>
<summary>为什么需要终端后端？</summary>

舰队要把 7 个角色会话放进终端里，还要能可靠地找回与收掉。后端只有 herdr：每个角色一个 tab，身份靠结构化事实判定。旧的 tmux 后端已经删了，不会悄悄换后端。如果你的环境变量或启动脚本里还设着 `NAO_TERMINAL=tmux`，启动时会直接报错并告诉你改哪儿。把它删掉就行；不设这个变量时默认就是 herdr。
</details>

## 装完之后

<details>
<summary>我可以直接用自然语言让 PM 改 workflow、角色或规则吗？</summary>

可以。对 PM 说清楚想要的 workflow/角色/规则，PM 会加载 `nao-fleet-customize` skill：先识别改哪一层、只问必要缺口、给你看配置草案与 diff，确认后才写入 `.nao-fleet/config.yaml` 或 `.nao-fleet/overlay/`，最后运行 `check`。涉及 `hooks/*.sh`、`$NAO_SKILLS/.agents/scripts/` 等可执行代码时会交 `rd-infra`，不会静默越权。
</details>

<details>
<summary>PM 会自动执行 npm publish 吗？</summary>

不会。`nao-fleet-release` skill 负责版本号、release notes、门禁、tag / GitHub Release 与发布后的 npm 核验；`npm publish` 仍由你在本地明确执行。没有核验结果前，release notes 不会标成「已核验」。
</details>

<details>
<summary>这些操作 skill 会不会让 PM 乱改机制文件？</summary>

不会。`nao-fleet-customize` 只允许写 `.nao-fleet/` 下的声明式配置和文档；`$NAO_SKILLS/.agents/scripts/`、`$NAO_SKILLS/.agents/common/`、宿主协议与 `.github/` 不在可改范围。所有配置变更必须展示草案并获得确认，写完还要通过 `check`。
</details>

<details>
<summary>能换别的模型吗？</summary>

能。包内默认组合就是推荐组合：`qa` → `deepseek-v4.1-flash`、`rd-fe` → `glm-5.3-flash`、`uiux-designer` → `qwen3.8-flash`（三个角色分属不同模型家族，降低共同盲区；QA 偏独立验证与严格指令，RD-FE 偏编码与工具调用，UIUX 偏视觉、多模态与中文设计），其余角色（`pm` / `arch-designer` / `rd-be` / `rd-infra`）继承 pi 默认，全部可以覆盖；但长链路交接（派活 → 回执 → 验收）对模型的纪律遵守很敏感。

换模型后如果回执质量下降、闸门被跳过，多半是模型的问题，不是机制的问题。项目里可以在拉起时用 `ensure -m <模型>` 指定全局模型，或用 `ensure --role-model qa=<模型>` 按角色覆盖，也可以写进 `.nao-fleet/config.yaml` 的 `roles.models`；优先级是 `--role-model` > `-m` > `.nao-fleet/config.yaml` 的 `roles.models` > 包内 `roles.yaml` 默认 `model` > pi 默认模型。可选设置环境变量 `NAO_MODEL_WHITELIST` 校验模型取值，不设置不校验。选型建议见[角色与模型推荐搭配](/reference/model-recommendations)，配置写法见[项目运行配置](/advanced/fleet-config)。
</details>

<details>
<summary>它会自己上网吗？</summary>

会，但分工明确：PM 查同类功能的产品形态，架构师对照业界成熟方案。

抓来的内容要落成任务目录里的 `research.md`（`.nao-fleet/tasks/<任务号>-<slug>/research.md`），不能只留在聊天里。技术选型仍只由架构师定。
</details>

<details>
<summary>没有 GitHub 也能用吗？</summary>

能跑，但要降级：分支、合并请求、发版改成手动或本地操作，流程顺序不变。

代价是「一条提交对应一个需求」这种可回滚性要你自己维护。
</details>

<details>
<summary>会话聊久了会不会丢事？</summary>

不会。状态都落在文件里：任务产物（`kickoff.md`、`prd.md`、`qa-verify.md` 等）都在 `.nao-fleet/tasks/<任务号>-<slug>/`，任务状态与接续快照在 `.nao-fleet/task-idx.md`，已完成任务在 `.nao-fleet/task-archive.md`，产品基线在 `.nao-fleet/product.md`。旧仓还没迁移时仍兼容 legacy 的 `docs/tasks-state.md`，迁移说明见[任务目录 `.nao-fleet`](/advanced/nao-fleet)。

重开会话后 PM 先读 `.nao-fleet/task-idx.md` 的接续快照再干活。
</details>

<details>
<summary>视觉验收需要我每次在场吗？</summary>

不需要每次。界面类任务会先留下多角色证据：截图矩阵、独立视觉评审、QA 检查与 PM 证据门，你按验收清单异步抽检关键屏即可。高风险的新视觉方向，或环境不支持截图、只能降级标「未核」时，仍可能需要你确认。完整说明见[视觉验收与视觉证据](/advanced/visual-acceptance)。
</details>

<details>
<summary>DDD 是什么？默认会启用吗？</summary>

DDD（领域驱动设计）是一套把业务语言、边界和规则讲清楚的方法，适合业务规则复杂、多个模块对同一个词含义不同、还要长期演进的系统。默认不启用，也不会新增强制检查、命令或角色；简单增删改查、小脚本、纯界面微调不需要。

需要时在需求沟通或任务开工时告诉 PM「这个任务需要按 DDD 梳理领域」，由 PM 在开工卡 / 需求文档里记录，再由架构师主持你确认术语、边界和规则。详见[DDD 领域建模（按需）](/advanced/ddd)。
</details>

<details>
<summary>`in-your-own-words` 和 `show-me-your-work` 会自动调用吗？</summary>

不会自动调用，也不设门禁，只有你明确说的时候才用：

- 想让 PM 复述确认理解：说「复述一下」「确认你理解」或直接说 `in-your-own-words`。PM 会用自己的话复述目标、问题、约束和不确定点，只请你确认「对 / 不对 / 哪里偏」；你确认前不派单、不写定稿。
- 想看进展、关键决策和证据：说「汇报一下」「查进展」或直接说 `show-me-your-work`。任何角色都能只读汇报，默认只看上次你确认之后的变更；输出一句话结论、关键决策、证据、阻塞 / 未核与下一步（角色自报 5–12 行，PM 汇总 60–80 行）。v1 只读现有记录，不会通过 intercom 主动请求在线角色汇报，证据不足会标「未记录 / 未核」。

两者都不会在收尾或每轮对话里自动触发，也不新增自动检查；完整说明见[随包技能一览](/skills)。
</details>

<details>
<summary>成本大概什么量级？</summary>

取决于需求和模型。可预期的部分：一次常规需求约 4–6 个角色参与，每个角色跑几轮；纯咨询类（不写码）消耗很低。

想压成本，先只装 PM 加一个研发角色。
</details>

<details>
<summary>我不想要某个角色怎么办？</summary>

删掉对应文件即可，或者干脆不 `ensure` 它。

只留 PM 加一个研发角色也能跑，只是设计与测试这两道闸门要你自己补。
</details>

<details>
<summary>怎么卸载？</summary>

1. 打开 `.pi/settings.json`，把关于 nao 的那一条删掉。
2. 删掉 `.pi/nao-fleet.sh` 入口与 `.pi/.gitignore` 里的机制块（整个文件删掉也可以，若你没往里写过别的东西）。
3. 把 AGENTS.md 里跟 nao 有关的段落清掉（不清也不影响使用）。

源码一行都不会被改。

</details>

还有不认识的名词：[术语表](/glossary)。
