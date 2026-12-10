# PRD · 支持级别与测试矩阵（P5 · pi-only）

- 任务：T641（Issue [#403](https://github.com/Nathan3303/nao-fleet/issues/403)）· 分支 `feat/641-support-matrix` · 类型：feat
- 状态：已定稿 · 更新：2026-12-10 · Owner：PM

## TL;DR

- **做什么**：把「支持」写成三档（`supported` / `experimental` / `unsupported`），给 pi 一张可跑的证据矩阵，并用契约测试钉住「未支持宿主显式拒绝」。
- **给谁**：用户（知道什么能承诺）、维护者（知道改哪里）、未来的宿主适配者（知道升级路径）。
- **成功标准**：矩阵每行有级别与证据用例；证据用例存在且已登记；非 pi 不得标 `supported`；未知宿主 fail loud。
- **不做什么**：不接第二个宿主；不把 pi 的 `experimental` 能力说成 supported；不改运行时行为。

## 一、问题证据

- 现状：支持级别只散在 README / roadmap 的散文里；没有一张「能力 → 级别 → 证据」的矩阵。
- 具体反例：`host_caps codex` 已 fail loud，但没有用例钉住；改坏了不会被发现。
- 一条反证：P0–P4 的用例已覆盖大多数能力，本批不是补功能，而是把证据组织成可承诺的矩阵。

## 二、目标指标

- 三档定义：`docs/T641-test-matrix/support-matrix.md` 一处定义；README / INSTALL 双轨指向。
- 矩阵：≥10 行能力；每行有 pi 级别、证据用例、其他宿主级别；`resume` 如实标 `experimental`。
- 契约测试：`cases/76` 校验矩阵完整性、pi 契约冒烟与未知宿主拒绝。
- 双轨：README / INSTALL 同批出现三档与 `docs/T641-test-matrix/support-matrix.md`。

## 三、范围 / 非范围

- **范围内**：`docs/T641-test-matrix/support-matrix.md`；`cases/76`；README / INSTALL 支持级别段；T641 文档。
- **非范围**：真实接入非 pi 宿主 —— 理由：P2 观察项，未验证。
- **非范围**：给 `resume` 加命令 —— 理由：`待立项-A`，本批只如实标 `experimental`。
- **非范围**：改 `hosts.yaml` 字段 —— 理由：能力位已够，矩阵是承诺层而非运行时事实。

## 四、用户场景

- **用户**：想知道「能不能用 codex」→ 看矩阵与三档定义，得到明确 `unsupported`。
- **维护者**：改了适配器 → 先跑 `cases/76`，矩阵与证据指针必须仍然成立。
- **未来的适配者**：按 `experimental → supported` 的升级路径接入，不直接承诺。
- **QA**：跑证据用例集合即可复现矩阵。

## 五、业务规则

- **三档唯一**：`supported` / `experimental` / `unsupported`；不得自造「部分支持」等模糊档。
- **证据可跑**：每行 `supported` 必须列 ≥1 个已登记用例；`experimental` 可留 `—`，但必须说明缺什么。
- **非 pi 不承诺**：矩阵「其他宿主」列不得出现 `supported`；接入前一律 `unsupported`。
- **显式拒绝**：未知宿主调 `host_caps` / `host_spawn_cmd` / `host_probe` 必须非 0 并点名。
- **版本节奏**：级别变更随 MINOR；移除宿主跨两个 MINOR；PATCH 不改级别。

## 六、NFRs

- **零依赖**：矩阵与用例只用 bash + 现有适配层；不联网。
- **零行为变化**：不改 `ensure` / 注入 / 回执。
- **可回滚**：删 `SUPPORT.md` 与用例 76、回退 README/INSTALL 即可。
- **诚实**：`resume` 未暴露命令就标 `experimental`，不写成 supported。

## 七、AC

### 主路径

- **AC1**：Given `docs/T641-test-matrix/support-matrix.md`，When 读取，Then 三档定义齐全且含矩阵。
- **AC2**：Given 矩阵，When 逐行解析，Then 每行级别合法、证据用例存在且已登记。
- **AC3**：Given pi，When `host_caps`，Then 9 项能力齐全且核心能力为 `native`。

### 负向闭环

- **AC4**：Given `codex`，When `host_caps` / `host_spawn_cmd`，Then rc≠0 且报「未知宿主 / 适配缺失」。
- **AC5**：Given 非 pi 行，When 标 `supported`，Then 用例 76 必红。
- **AC6**：Given 证据用例不存在或未登记，When 用例 76，Then 必红。

### 异常

- **AC7**：Given 矩阵级别拼错，When 用例 76，Then 必红。
- **AC8**：Given README / INSTALL 缺三档或指针，When 用例 76，Then 必红。

### 边界

- **AC9**：Given `resume`，When 看矩阵，Then 标 `experimental` 且说明未暴露命令。
- **AC10**：Given pi 核心能力，When 看矩阵，Then 全部 `supported`。

### 设计一致性

- **AC11**：Given `check`，When 跑，Then rc=0 且 `.agents` 文件数不变（107）。
- **AC12**：Given 全量 t4，When QA 跑，Then 用例 76 不引入真 pi / 真 herdr 依赖。

## 八、上线闭环

- **发布节奏**：MINOR（新增支持级别承诺层）。
- **回滚**：删除矩阵/用例并回退文档；无数据迁移。
- **台账 / 索引**：本目录 + `docs/README.md` + `docs/tasks-state.md`。

## 九、变更治理

- **谁定**：PM 定级别与矩阵；RD 实现；QA 复核证据可跑。
- **怎么改**：新增能力/宿主须同批改 `SUPPORT.md`、README、INSTALL、用例 76；不得把未验证写成 supported。
- **ADR**：不需要 —— 分层与支持级别已在 T636 ADR 与 roadmap 定界。
