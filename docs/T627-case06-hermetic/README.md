# T627 · `cases/06` 去宿主 stash 依赖（hermetic 副本）

- Issue [#351](https://github.com/Nathan3303/nao-fleet/issues/351) · PR [#352](https://github.com/Nathan3303/nao-fleet/pull/352) · 合并 `91cf5bc`
- **缺陷**：`cases/06` 的 E2-2④ 让 stash 探针回落到真实仓 ⇒ 宿主有 stash 时 baseline warn=1、变异仍 1 ⇒ `期望=2 实际=1` 必红。**与 BR5 直接冲突**（BR5 要求发布后事实压 stash），已导致 27.7 min 全量白跑一次。
- **修法**：E2-2 组改在 hermetic 副本（复制 `.agents` + 新 `git init`，不带 stash refs）上跑，baseline/注入/变异三组全部显式 `NAO_STASH_ROOT`。
- **判据未稀释**：仍是 `t4_assert_eq 基线+1 变异后` 的精确差分（要求恰 +1）。
- **QA 实测**：AC1 宿主有 1 条 stash ⇒ PASS（`0 ⇒ 1`）· AC2 无 stash 的 clone ⇒ PASS（非恒真）· AC3 清空副本 stash ⇒ 4 项 FAIL（`0 ⇒ 0`）· AC4 `.agents/` 零改动 · AC5 `check` rc=0 files=99、`--case 35` PASS。
