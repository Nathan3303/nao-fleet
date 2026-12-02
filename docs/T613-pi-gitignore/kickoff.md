# 开工确认卡 · T613（机制接管 `.pi/.gitignore`：pin 与入口不进项目历史）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T613（Issue [#321](https://github.com/Nathan3303/nao-fleet/issues/321)） |
| 目标（一句话） | 让 `nao-fleet` 升级**不再产生下游仓提交**：`init`/`migrate` 在 `.pi/.gitignore` **不存在才创建**（忽略 `settings.json` 与 `nao-fleet.sh`），**已存在零写入（内容与 mtime 都不动）**；`check` 报告「pin 仍被 Git 跟踪 / ignore 未覆盖」并给可复制命令；机制不自行改 Git 索引 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer`：判据已由 PM 与用户在需求侧定死，无技术选型；跳过 `uiux-designer`：无界面）<br>1. **`pm`**：把「**不存在才创建 / 已存在零写入**」写成硬 AC（AC1–AC5）+ 真实仓验证（AC8），合并前验收<br>2. **`rd-infra`**：实现 `.pi/.gitignore` 不存在才创建（内容单点构造、dry-run 与真跑同源）+ `check` 三条 warn-only 探针 + 文档口径<br>3. **`qa`**：零写入验证（内容 md5 + mtime 双比）+ 覆盖检测双向 + 只读失败不致命 + `nao-todo` 副本端到端（含升级后 `git status` 干净） |
| AC 指针 | Issue [#321](https://github.com/Nathan3303/nao-fleet/issues/321) 正文「## AC」（AC1–AC8：**不存在时创建 / 已存在即零写入** / check 覆盖检测 / pin 仍 tracked / 失败不致命 / 文档口径 / 真实仓端到端 / 只忽略两个名字） |
| 门禁 | `check` rc=0 · 目标用例（新增 `65`：创建 / 已存在零写入 / 覆盖双向 / 只读不致命 / 非 git 零输出）+ `--case 06`（函数计数随新增同步）· `nao-todo` 副本端到端（AC7）· 发版前 QA 跑全量 |
| 红线 | **既有 `.pi/.gitignore` 一律零写入**（已存在即跳过，内容与 mtime 都不得变，违者 AC2 直接不通过）· 不执行 `git rm --cached` / 不动 Git 索引 · 不改 `.git/info/exclude` 现有行为 · 不改 shim 定位逻辑 · 不为「好写」放宽忽略范围（只忽略 `settings.json` 与 `nao-fleet.sh` 两个名字，不用通配吞掉用户文件） |
| 待澄清 / 待拍 | **已拍（用户 2026-12-02）**：① 要「升级零提交」；② `.pi/.gitignore` **已存在就直接跳过**（用户原话：「或者已经存在的话就直接跳过」—— 连追加也不做，覆盖不齐只由 `check` 报告）；③ 机制不自动动 Git 索引 · **待拍**：无 |
| 设计类 | 不适用（CLI/机制文本，无界面/交互/视觉） |
| 发布节奏 | `0.42.0`（MINOR：新增自动写入 + 两条探针；旧仓不强制迁移，只是多两条 warn 直到处理） |
| 用户确认结论 | **2026-12-02 用户原话「舰队本身能做吗」+「如果用户项目中有 `.pi/.gitignore` 文件，一定是追加而不是替换」** ⇒ 开工闸门已过（要求即授权） |

## 变更记录（字段改动只追加，不改原文）

- 无

## 开工确认（PM 2026-12-02 填）

- **交付物 1 · `.pi/.gitignore`（不存在才创建）**（`bin/nao-skill.js` 的 `init`/`migrate`）：文件**不存在** ⇒ 创建（机制标记块 + `settings.json` + `nao-fleet.sh` 两行，`.pi` 目录不存在则一并创建）；文件**已存在** ⇒ **零写入**（不追加、不替换，`-v` 一行「已存在，跳过」）；`--dry-run` 打印两种情形各自的确切动作（create / skip）。
- **交付物 2 · `check` 三条 warn-only 探针**（`fleet/lib/check.sh`）：① `.pi/.gitignore` 缺失 ⇒ 提示跑 `init`；② 存在但未覆盖 `settings.json`/`nao-fleet.sh` ⇒ 提示手工加两行或删文件后重跑 `init`（**不代改**）；③ `git ls-files --error-unmatch .pi/settings.json` 成功 ⇒ 一条 warn + 原文命令 `git rm --cached .pi/settings.json`。均不改 rc；非 git 仓 ⇒ 零输出。
- **交付物 3 · 文档口径**：`AGENTS.md`「入库面」改为「入库：无舰队文件（pin 与入口均本机声明）」；`docs/INSTALL.md` 增「pin 是本机声明」段 + 首次使用命令（版本用 `@<版本>` 占位，避免文档自身要 bump）；`README.md` 首次使用一行。
- **交付物 4 · 用例**：新增 `tests/t4/cases/65-pi-gitignore.sh`（创建 / **已存在零写入（内容+`mtime` 双比）** / 覆盖检测双向 / 只读失败不致命 / 探针三态）；`cases/06` 的 `files=` 与函数计数随新增同步。
- **不做**：`git rm --cached` 自动化（含 `--untrack-pin` 开关）· 通配忽略 · 改动 `.git/info/exclude` 既有行为 · 强制旧仓迁移 · Windows 真机。
- **验收方式**：QA 逐条勾 AC1–AC8；AC1 必须给「既有内容 `git diff` 只有新增行」的字节级证据；AC8 在 `nao-todo` **副本**上做端到端（含升级一次后 `git status` 干净）。
