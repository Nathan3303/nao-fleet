<!--
  段二：舰队形态（一仓一支队 / 7 个常驻会话 / 你只跟 PM 说话）。
  文案全部来自 content/index.md 的 frontmatter.home.fleetForm（AC2 单一源）。
-->
<script setup lang="ts">
import type { HomeFleetForm } from './types'

defineProps<{ form: HomeFleetForm }>()
</script>

<template>
  <section id="form" class="section" aria-labelledby="form-title">
    <div class="wrap">
      <p class="kicker">{{ form.kicker }}</p>
      <h2 id="form-title">{{ form.title }}</h2>
      <p class="lead">{{ form.lead }}</p>

      <div class="fleet">
        <div class="fleet-repo">
          <p class="fleet-label">{{ form.repo.label }}</p>
          <ul class="fleet-items">
            <li v-for="item in form.repo.items" :key="item">{{ item }}</li>
          </ul>
        </div>

        <div class="fleet-space">
          <div class="fleet-space-head">
            <p class="fleet-label">{{ form.space.label }}</p>
            <p class="fleet-note">{{ form.space.note }}</p>
          </div>
          <div class="fleet-tabs">
            <div class="fleet-tab is-pm">
              <span class="fleet-tab-id">{{ form.space.pm.id }}</span>
              <span class="fleet-tab-tag">{{ form.space.pm.tag }}</span>
              <span class="fleet-tab-duty">{{ form.space.pm.duty }}</span>
            </div>
            <div v-for="member in form.space.members" :key="member.id" class="fleet-tab">
              <span class="fleet-tab-id">{{ member.id }}</span>
              <span class="fleet-tab-tag">{{ member.tag }}</span>
              <span class="fleet-tab-duty">{{ member.duty }}</span>
            </div>
          </div>
        </div>
      </div>

      <ul class="fleet-flows">
        <li v-for="flow in form.flows" :key="flow.label">
          <span class="fleet-flow-node">{{ flow.from }}</span>
          <span class="fleet-arrow" aria-hidden="true">→</span>
          <span class="fleet-flow-node">{{ flow.to }}</span>
          <span class="fleet-flow-label">{{ flow.label }}</span>
        </li>
      </ul>

      <ul class="fleet-notes">
        <li v-for="note in form.notes" :key="note">{{ note }}</li>
      </ul>
    </div>
  </section>
</template>
