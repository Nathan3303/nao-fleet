# T620 · 角色卡行数预算 200 → 300

- Issue [#336](https://github.com/Nathan3303/nao-fleet/issues/336) · PR [#339](https://github.com/Nathan3303/nao-fleet/pull/339) · 合并 `30ef5d3`
- `CARD_MAX_LINES` 200 → 300（`core.sh` 单点）；`cases/06` E1 断言同步；`INSTALL` 与 `ARCHITECTURE` 口径对齐（7 张卡 63–188 行）。
- 动机：`pm` 卡已 198 行（99%），为凑预算被迫压缩内容；用户裁定「不为压缩丢信息」。
