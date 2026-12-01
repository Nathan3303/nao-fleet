# v0.39.0 — 每个命令终于有一篇属于自己的帮助

> 状态：**已核验**（2026-12-01 · `dist-tags.latest = 0.39.0` · `dist.integrity` 与本地 `git archive v0.39.0` + `npm pack` **逐字节一致**：
> `sha512-Lji+4uKN9bvi0HSxx98qdXiaSK7aVAPU5L9SrIdFvQ6NjFPhOoyh/ebwb0KOF0siYeYDxmu8tnwYkhjgYBKSTw==` · 319,976 B / 79 文件）

日期：2026-12-01 · 归属任务：**T605**（本版另含 T606 文档批）· 类型：**MINOR（人读输出新增能力）**

## 一句话

以前 `-h` 一次倒出全部内容、每个命令看到的都一样；现在顶层只告诉你**有哪些命令**，想细看哪个就在它后面加 `-h`。

## 本次更新

- **`-h` 变成两级。** 直接跑 `nao-fleet.sh -h` 得到 23 行：七个命令各一行说明、五行常用示例、四个退出码；完整作文题式的长清单不再糊在同一屏里。
- **每个命令都有自己的一篇帮助。** `nao-fleet.sh ensure -h` / `check -h` / `status -h` / `close -h` / `logs -h` / `cleanup -h` / `session-start -h`，各是一篇：一句话描述 + 用法 + 两三条可直接粘贴的示例 + 该命令特有的注意点。原来这些命令的帮助和顶层逐字相同，等于没有。
- **示例是能直接粘贴的。** 用 `<别名>` / `<编号>` / `<名>` 这类占位符标出要替换的部分，不再给看不懂的语法串。
- **「加一个命令忘了写帮助」会被机制挡住。** 命令清单现在只有一处定义，顶层表格、参数识别、帮助完整性检查都读同一份 —— 以后新增命令漏写帮助，体检就会红。

## 请留意

- **顶层不再列长选项。** 以往在顶层就能看到的 `--json`、`--card`、`--task`、`--purge` 这类选项，现在移到各自命令的帮助里（`nao-fleet.sh <命令> -h` 能看到完整列表）。如果你有习惯从顶层输出里抄长选项，照 `命令 -h` 抄。
- **命令行为零变化。** 这版只改人读的说明文字：参数、退出码语义、会话的拉取与回收行为都照旧；帮助本身不写盘、不改任何状态。
- **退出码 `4` 不再出现在帮助里。** 它现在的语义仍保留在代码中，但没有任何命令会用到，帮助只列 `0/1/2/3`。

## 技术细节（可略过）

- 归属 **T605**（PR [#308](https://github.com/Nathan3303/nao-fleet/pull/308) · Issue [#307](https://github.com/Nathan3303/nao-fleet/issues/307) · 合并 `9c4c505`）：新增 `fleet/lib/help.sh`，`FLEET_COMMANDS` 全仓仅此一处定义；顶层表由它循环生成，入口参数解析按它成员判定；用例读同一数组。
- 附带 **T606**（PR [#310](https://github.com/Nathan3303/nao-fleet/pull/310) · Issue [#309](https://github.com/Nathan3303/nao-fleet/issues/309) · 合并 `dd4b218` · docs-only）：`qa.md` 新增第 5 项「判据类用例须带位置/形态正控」，`rd-infra.md` 只留一行指针。
- 8 篇帮助与 PM 文案源 `docs/T605-help-tiered/help-copy.md` 逐字节一致；渲染行数 23 / 14 / 14 / 19 / 17 / 17 / 12 / 13（顶层与七篇各自上限内）。
- 门禁：`check` rc=0 · `files=74`；`npm test` 51 例 · 3272 PASS · 0 FAIL · SKIP=1（`cases/27` 环境面，基线同款）· NOTE=17 全白名单（数字引用 T605 QA 报告 `docs/reports/T605-qa.md`，本版未重跑；`test:t4:full` 在 `form=app` 下因同两条环境 SKIP 判非零，来源与基线一致）。
