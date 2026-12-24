<!-- 本仓库自用的 PR 模板。规范源：.agents/templates/github/pull_request_template.md.example（装到用户项目的那份）
     改动本文件时请同步规范源，避免漂移。流程见 .agents/skills/github-flow.md -->
## 需求

- Issue：Closes #<id>（有 Issue 时必填，合并自动关单；降级无 Issue 写「降级：无 Issue」）
- 设计与决策：`docs/ARCHITECTURE.md#<section>` / `docs/prds/<file>.md#<section>`
- 验收标准：AC1 / AC2 / …

## 用户可见变化

<!-- 一句话，用户可读；将作为 squash 提交的标题主体 -->

## 变更点

- <行为变化 1>
- <行为变化 2>

## 门禁（全量精确数字）

- `bash .pi/nao-fleet.sh check` → exit=<n> · roles=<n> · files=<n>
- <其他门禁命令> → exit=<n> · 文件数/例数/红数：<n>/<n>/<n>

## 调用点清单（G-C · 变更类任务必填）

<!-- 判据：`.agents/checklists/deliverable-docs.md` §十二 G-C。变更类任务先跑 grep 定「调用点」，
     该动 / 该留两数必须给数并逐个说明「该留」的理由；缺失时 `check` 的 G-C 探针会提示（不拦）。 -->

- grep 命令：`grep -rn '<符号>' <源头目录>`
- 该动（调用点）：<n> 处 —— <逐个列出>
- 该留（调用点）：<n> 处 —— <为什么不动>

## 验收 / 预览

- 预览环境：<URL 或「无」>
- PM 验收：<待验收 / 通过（日期）>

## 风险 / 回滚

- <风险 + 应对；无则写「无」>
