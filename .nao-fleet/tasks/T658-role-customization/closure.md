# T658 关闭记录

- 结论：现有 \`.nao-fleet/config.yaml\` 已覆盖角色子集/别名/模型/start；下游自定义角色卡由 \`ensure --card\` 支持；机制模板/角色卡 overlay 另开需求再做，不在本轮重复实现。
- 证据：config.yaml \`roles.enabled/aliases/models/layout.start\`（case 78）；\`ensure --card\`（case 20/21）。
- 后续：若需模板 overlay，另立 D/E 讨论。
