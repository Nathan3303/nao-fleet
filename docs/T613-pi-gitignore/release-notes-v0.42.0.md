# v0.42.0 — 升级不再产生提交，桌面版与 TUI 都能直接用

> 状态：**已核验**（2026-12-02 · `dist-tags.latest = 0.42.0` · `dist.integrity` 与本地 `git archive v0.42.0` + `npm pack` **逐字节一致**：`sha512-dKof8m1kgEPxYbCF59lH5PSRyuEO3ks6fDjsr+CWh14NH6g/mMVWbDu2I4NuuudorV4CFVqtGiVSEWdKNxtukA==` · 333,424 B）

日期：2026-12-02 · 归属任务：**T613**（本版另含 T615 修复与 T616 口径批）· 类型：**MINOR**

## 一句话

以前每次舰队升级，你的仓库里都会多出一次"改了一行版本号"的提交；现在升级只动本机文件，**仓库不再产生提交**。同时修好了 herdr TUI 默认会话下 `ensure` 直接报错的问题。

## 本次更新

- **升级不再进 Git。** 初始化时会为你建一个 `.pi/.gitignore`，把机制包声明与入口软链挡在版本控制之外。**已存在就不动它**，哪怕内容不全也只在体检里提示，绝不改写你写的文件。
- **体检不再指错路。** 以前「忽略规则已写好、但那份配置还在 Git 里」时会同时抱怨"忽略文件没覆盖"，现在只提示该做的那一步。
- **herdr TUI 默认会话能用了。** 以前在 TUI 的默认会话里 `ensure` 会报「会话名不可用」—— 那是默认会话的正常样子（它本来就不导出会话名）。现在命令自己认得这种情况。
- **体检文案说清你在哪种终端。** 命名会话 / 默认会话 / 不在 herdr 里，三种状态分开说，不再把"在默认会话"误报成"不在 pane 内"。
- **工程口径与团队规则同步**：前端与后端共用一份工程默认口径（先有预算再谈性能；同一判据重复三处就抽表）；基础设施角色补两条守卫原则（默认拒绝；告警只写口径，基线值进注释）。

## 请留意

**想让"升级不产生提交"生效，每个仓库要做一次两步迁移**（之后的升级就再也不用管了）：

```
npx nao-fleet init                       # 若还没有 .pi/.gitignore，会创建（已存在则跳过）
git rm --cached .pi/settings.json        # 只移出 Git 索引，文件仍在本地
```

做完后 `check` 里的 `.pi` 相关提示会消失；再升级版本时 `git status` 保持干净。

其余变化不需要你动手：
- herdr TUI 用户重开一个 pane 即可（命令自己判断介质与是否在默认会话）
- 桌面 app 用户行为不变

## 技术细节（可略过）

- 入口：`init`/`migrate` 在 `<proj>/.pi/.gitignore` 不存在时创建（标记块 + `settings.json` + `nao-fleet.sh` 两行，无通配）；**已存在则零写入**（内容与 mtime 都不动）；`--dry-run` 打印两种情形的确切动作。
- 体检：`check` 增三条 warn-only 探针 —— 忽略文件缺失 / 未覆盖两个名字 / 配置仍被 Git 跟踪（后者正文给可复制命令）；覆盖判定改用 `git check-ignore --no-index`，因此「已跟踪」不再被误判为「未覆盖」，两条提示互不污染。
- herdr：`HERDR_SESSION` 缺省归一化为 `default`（实测 `herdr --session default …` 正常）；socket 判据分两态（默认会话认 `<root>/herdr.sock`，命名会话认 `<root>/sessions/<名>/*`）；`HERDR_ENV`≠1、非法会话名、socket 越界三条负控**未放松**；体检文案三态化。
- 门禁（发布前实测 @ 发布分支 HEAD）：`check` rc=0 · roles=7 · files=76 · 零 warn · 默认档全量 **55 例 55 PASS / 0 FAIL**（SKIP=1 为 app 形态环境面、NOTE=18 白名单、断言行 3434）；`test:t4:full` **0 FAIL**，rc=1 仅因 `T4_REQUIRE_FULL=1` 撞 `cases/32` 的 `form=app` 环境 SKIP（与前几版同口径）。新增 `cases/66`（herdr 六态）与 `cases/65`（忽略文件四态精确条数）。
- 决策与评审记录：`docs/T613-pi-gitignore/`（忽略文件）、`docs/T615-tui-default-session/`（TUI 修复，含 QA 报告）、`docs/T324-*` 见台账；工程口径落 `common/engineering-defaults.md`。
- 角色卡版本：`pm` v47（新增"回答 / 汇报"两种模式）· `rd-fe` v18 · `rd-be` v17 · `rd-infra` v11。
