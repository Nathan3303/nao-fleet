# v0.40.0 — 入口变短了，仓库也变干净了

> 状态：**已核验**（2026-12-01 · `dist-tags.latest = 0.40.0` · `dist.integrity` 与本地 `git archive v0.40.0` + `npm pack` **逐字节一致**：`sha512-u4R6/8QgUM7y92lDbllFyV5ebV20rTRR87vvevbbWwdY3O8bkDNL1J+sy9e58k41WnjV5LjenLBEtS50kAW3tA==` · 326,291 B · `dist.shasum e069c61e…`）

日期：2026-12-01 · 归属任务：**T609** · 类型：**MINOR（入口路径变更 + 一次性迁移）**

## 一句话

以前每个下游仓都要在自己的 `.agents/scripts/` 里放一份舰队脚本（还得随包升级手动刷新）；现在入口改成 `.pi/nao-fleet.sh`，直接指向安装好的机制包 —— **命令更短、仓库更干净、升级不用再动入口**。

## 本次更新

- **入口变短。** 以后在仓库里跑 `./.pi/nao-fleet.sh check`（以前是 `bash .agents/scripts/nao-fleet.sh check`）。软链指向 `.pi/npm` 里安装好的机制包；Windows 上若无权建软链，会自动改成同样用法的短脚本。
- **仓库只剩一个文件。** 迁移后与舰队有关的只剩 `.pi/settings.json`；`.agents/scripts/nao-fleet.sh` 与 `.agents/.nao-version` 会被删掉。**你自己放在 `.agents/skills/` 里的项目技能不会被删。**
- **升级不再需要刷新入口。** 以前升级机制包后要记得跑一次 `init` 把仓库里的那份脚本同步过来，忘了就会和新版对不上。现在入口指向的路径不带版本号：`pi update --extensions` 之后它就是新的。
- **入口自动铺好。** 开一次 pi 会话就会检查并铺好入口（幂等，已正确时零写入）；CI 或离线环境用 `npx nao-fleet init` 一条命令补。
- **体检能说出入口状态。** `check` 会多一行 `入口形态 .pi/nao-fleet.sh：symlink→…/wrapper/missing/dangling`；活文档里若还写着旧路径，会给一条提示（不拦）。

## 请留意（重要）

- **升级后要跑一次迁移**。老仓库必须执行：

  ```
  npx nao-fleet@0.40.0 migrate --dry-run   # 先看清单，不写盘
  npx nao-fleet@0.40.0 migrate             # 建入口 + 删旧入口与版本戳
  ./.pi/nao-fleet.sh check                 # 应为 rc=0
  ```

  迁移只删两份机制文件（旧入口、`.nao-version`），`.agents/skills/` 原样保留；`--dry-run` 能先看清楚要动什么。
- **旧命令会失效**。迁移后 `bash .agents/scripts/nao-fleet.sh …` 不再存在，照抄旧文档会报“没有那个文件”。你仓里的 README / AGENTS.md 若写死了旧路径，顺手改成新入口。
- **删掉机制包时软链入口会直接报“没有那个文件”**（bash 在解析链接阶段就失败了，脚本没法给提示）。恢复办法：重新打开 pi 让它自动装回，或 `npx nao-fleet init`。若你希望“包缺失时能看到恢复提示”，设 `NAO_ENTRY_SYMLINK=off` 让入口改成短脚本形态。
- **想回退**：装回 `nao-fleet@0.39.0` 再跑 `npx nao-fleet@0.39.0 init`，旧布局（`.agents/scripts/` + 版本戳）会重新生成；或直接删掉 `.pi/nao-fleet.sh` 回到“无入口”。

## 技术细节（可略过）

- shim 项目根不再由“自身位置上推两级”得到，改为「调用路径形状（`.pi/x` ⇒ 上一级 / `.agents/scripts/x` ⇒ 上两级）+ `git rev-parse --show-toplevel` + `$PWD`」，取第一个含 `.pi/settings.json` 的候选；包根新增「真实路径上溯两级（须含 `.agents/roles.yaml`）」候选，真实路径用 node `fs.realpathSync`（跨平台，不依赖 `readlink -f`）。
- 保留不变：pin==物化版本校验、`NAO_SHIM_ENTERED` 防重入、`DEGRADED` 单行恢复提示、`NAO_FLEET`/`NAO_SKILLS` 解析序、全部命令行为与退出码语义；机制本体（`nao-fleet.sh` 305 行 + `fleet/lib/*.sh`）逻辑零改动。
- 新增扩展 `.agents/extensions/nao-entry.mjs`：工厂期执行、幂等、失败仅一行 warn 绝不 throw、`NAO_ENTRY=off` / `NAO_ENTRY_SYMLINK=off` 逃生；忽略规则写 `.git/info/exclude`（本地，不改仓库 `.gitignore`）。
- 探针落 shim 转发前（守机制本体零改动红线）：仅 `check` 首参数触发，扫描面限活文档，`tests/`、`docs/T*`、归档目录不计数；`NAO_ENTRY_PROBE=off` 可关。
- 门禁：`check` rc=0 · roles=7 · files=75（新增扩展）；`npm test` 52 例 **52 PASS / 0 FAIL**（SKIP=1 环境 · NOTE=18 白名单 · 断言行 3332）；`test:t4:full` 0 FAIL，rc=1 仅因 `T4_REQUIRE_FULL=1` 撞 `cases/32` 的 `form=app` 环境 SKIP（无 herdr TUI 生产端点）。
- 迁移口径：删 `.agents/scripts/nao-fleet.sh` 与 `.agents/.nao-version`，保留 `.agents/skills/`；机制副本（`.agents/{prompts,common,checklists,templates}`、`roles.yaml`）仍按旧规则备份到 `.agents/.nao-obsolete/<时间戳>/`。
- 裁定入档（`docs/T609-pi-entry/prd.md` 文末）：R1 软链形态缺包 ENOENT 为已知局限 · R2 探针落 shim 但限活文档 · R3 引用替换口径按“推荐用法零残留” · R4 子目录调用允许 2 行上下文差异。
