---
layout: page
sidebar: false
pageClass: page-home
title: 一个仓库，一支 AI 开发舰队
description: 一个仓库一支 AI 开发舰队：PM 调度与验收、7 个角色契约交付、.nao-fleet 持久任务、worktree 隔离与可配置 overlay。
home:
  kicker: 一个仓库 · 一支舰队 · 7 个常驻会话
  title:
    - 一个仓库
    - 一支 AI 开发舰队
  lead:
    - 一个仓库一支舰队：7 个常驻角色各占 herdr 一个标签页，PM 是唯一调度与验收入口。
    - 核心不只是多开几个 Agent：任务台账、回执验收、worktree 隔离、可恢复与可配置。
  command: pi install --local npm:nao-fleet
  commandNote: 项目内版本 pin 见
  commandNoteHref: https://github.com/Nathan3303/nao-fleet/blob/main/README.md
  commandNoteLinkText: README 安装段
  cta:
    - text: 快速开始
      href: /quickstart/prereq
      style: ghost
    - text: GitHub
      href: https://github.com/Nathan3303/nao-fleet
      external: true
      style: text
    - text: npm 最新版 ↗
      href: https://www.npmjs.com/package/nao-fleet
      external: true
      style: text
  trust: MIT 开源 · Node ≥18 · pi 唯一宿主 · herdr 唯一终端后端
  terminal:
    - kind: cmd
      text: nao-fleet.sh check
    - kind: ok
      text: ✓ 体检通过 · 7 个角色可开工
    - kind: cmd
      text: nao-fleet.sh ensure pm arch rd-fe
      gap: true
    - kind: ok
      text: ✓ 已拉起 3 个会话
    - kind: muted
      text: → pm 接单 · 已派给 arch / rd-fe
      more: true
    - kind: muted
      text: 'pi> 想加一个登录页'
      more: true
      gap: true
  banner:
    fallback: 这段录屏没能加载出来 · 刷新可重试
  jumpNav:
    - text: 核心功能
      href: '#why'
    - text: 舰队形态
      href: '#form'
    - text: 七个角色
      href: '#roles'
    - text: 怎么用
      href: '#flow'
    - text: 三步装好
      href: '#install'
    - text: 常见问题
      href: '#faq'
  fleetForm:
    kicker: 舰队形态
    title: 一个仓库，一支舰队
    lead: 舰队不是一堆窗口，也不是一个更大的模型。它是同一仓库里 7 个有名字、有职责、能互相发消息的常驻会话；PM 是唯一调度者，你只跟 PM 说话。
    repo:
      label: 你的项目（一个仓库 = 一支舰队）
      items:
        - 入口 .pi/nao-fleet.sh：拉会话、看状态、回收
        - 角色卡、清单、技能随 npm 包走，不铺进仓库
        - 产物落在 git：分支、PR、提交、验收记录
    space:
      label: herdr 会话空间
      note: 一仓一个空间；TUI 与 desktop app 不共享会话
      pm:
        id: pm
        tag: 调度中枢
        duty: 接你的需求，拆单、派活、验收
      members:
        - id: arch-designer
          tag: 常驻
          duty: 方案与契约
        - id: uiux-designer
          tag: 常驻
          duty: 界面与交互
        - id: rd-fe
          tag: 常驻
          duty: 前端实现
        - id: rd-be
          tag: 常驻
          duty: 后端实现
        - id: qa
          tag: 常驻
          duty: 独立验收
        - id: rd-infra
          tag: 常驻
          duty: 构建、发布、仓库治理
    flows:
      - from: 你
        to: pm
        label: 说需求
      - from: pm
        to: 角色
        label: 派活（带单号）
      - from: 角色
        to: pm
        label: 回执（结论单）
      - from: 角色
        to: 仓库
        label: 分支 / 提交 / PR
    notes:
      - 一个角色 = 一个会话 = 一个标签页；会话之间上下文不共享。
      - 交接靠单号、契约与回执，不靠复制聊天记录。
      - 常驻角色跨任务复用；派生会话验收完回收。
      - PM 还是自然语言入口：说需求、查任务、改配置、准备发版都找 PM。
  flow:
    kicker: 怎么用
    title: 一句需求，七步走完
    lead: 七个角色不是各干各的。一句需求进来，按这七步流到主干；拆单、契约、回执 —— 那三个毛病就治在这三处。你只在第 1 步和第 7 步出现；方案与界面按需，小改动直接进研发。
    steps:
      - num: '01'
        title: 你说一句话
        body: '「做个登录页，邮箱加密码，错了给提示。」不用写规格，不用拆任务。'
        yours: true
        you: 你在这里
      - num: '02'
        title: pm 拆单派活
        body: 拆成方案、界面、前端、后端、测试五单，按依赖顺序发出去。
      - num: '03'
        title: arch 定方案
        body: 会话存哪儿、错误码怎么定、接口分几个端点，先写清契约再动工。
        optional: true
        optionalNote: 按需
      - num: '04'
        title: uiux 出界面
        body: 两屏稿子、四种状态：默认、错误、加载、禁用，都定死。
        optional: true
        optionalNote: 按需
      - num: '05'
        title: 研发并行干
        body: 前端照稿实现，后端照契约实现，两边互不阻塞。
      - num: '06'
        title: QA 逐条验
        body: 过了的回一条放行；不过的当场打回，附复现步骤，改完再看。
      - num: '07'
        title: 合并到主干
        body: 全部放行后由研发合并，主干上留一条可读提交，一个需求一条。
        yours: true
        you: 你点确认
    messagesTitle: 中间实际发生的事（就是会话之间发的消息）
    messagesNote: 从 09:30 到 11:55 —— 一个小需求走完一轮。
    messagesDisclaimer: 时间只是示意：快慢取决于所用模型的能力与速率、机器负载，以及需求本身的复杂度。不保证每个需求都在这个时间内完成。
    messages:
      - time: '09:30'
        from: pm
        to: arch-designer
        tag: T1
        text: 定登录方案 · 会话存哪儿 · 401 错误码 · 分几个端点
      - time: '09:41'
        from: arch-designer
        to: pm
        text: 契约 3 个端点 · 会话走 httpOnly cookie · 错误码 401 / 423
      - time: '09:45'
        from: pm
        to: uiux-designer
        tag: T2
        text: 登录页两屏 · 四态：默认 / 错误 / 加载 / 禁用
      - time: '10:05'
        from: uiux-designer
        to: pm
        text: 稿子两屏四态齐 · 错误提示放输入框下方 · 禁用态置灰
      - time: '10:08'
        from: pm
        to: rd-fe
        tag: T3
        text: 照 uiux-designer 的稿实现 · 接口按 arch-designer 的契约接
      - time: '10:08'
        from: pm
        to: rd-be
        tag: T4
        text: 照 arch-designer 的契约实现 POST /api/login · 密码不落明文
      - time: '11:05'
        from: rd-be
        to: pm
        text: done · 3 个文件 · 200 / 401 / 423 都验过
      - time: '11:08'
        from: pm
        to: qa
        tag: T5
        text: 验收 T2 / T3 / T4 · 重点看错误提示和重复提交
      - time: '11:42'
        from: qa
        to: pm
        text: 打回 1 条 · 连点提交会叠出三条提示（附复现步骤）
      - time: '11:52'
        from: rd-fe
        to: pm
        text: 已修 · 300 毫秒防抖，只留一条提示
      - time: '11:55'
        from: pm
        to: 你
        text: 都过了，合并？
  compareKicker: 和直接开几个窗口的区别
  compareTitle: 这不是多开几个窗口
  compareLead: 自己开三个 pi，也能让它们干活。差别在这四件上。
  compare:
    - title: 角色带规矩
      body: 每个角色有自己的职责边界和检查清单，不是一句「你是前端」。
    - title: 状态一眼看到
      body: 一个仓一个空间、一个角色一个标签，谁在忙、谁空着，不用问。
    - title: 交接有凭证
      body: 派活带单号，干完回执写清改了什么、怎么验的，不用回头翻聊天。
    - title: 干完能收回去
      body: 会话用完即收，不会留下一排忘关的窗口占着名字。
  resultKicker: 产物
  resultTitle: 跑完之后，你收到这两样
  resultLead: 一条能读的提交，一份能复查的验收记录 —— 都不是聊天记录。
  result:
    - label: 主干上的一条提交
      head: 'feat(login): 邮箱密码登录 —— 会话走 httpOnly cookie，错误码 401 / 423'
      lines:
        - kind: body
          text: '- 登录页两屏四态，错误提示放在输入框下方'
        - kind: body
          text: '- POST /api/login 校验入参，401 与 423 分得清'
        - kind: body
          text: '- 用例 6 条，含重复提交防抖'
    - label: QA 的验收回执
      head: '[T5] 验收 T2 / T3 / T4'
      lines:
        - kind: ok
          text: '✓ 通过 12 项'
        - kind: warn
          text: '! 打回 1 项 · 连点提交叠 3 条提示'
        - kind: ok
          text: '↻ 复验通过 · 11:52'
        - kind: gap
          text: ''
        - kind: body
          text: '结论：放行，可合并'
  problemsKicker: 核心功能
  problemsTitle: NaoFleet 的核心是什么
  problemsLead: 不是「多开几个 AI 窗口」，而是把多角色协作做成可审计、可恢复、可配置的工程交付流程。
  problems:
    - index: '01'
      title: PM 唯一调度与验收
      body: '你只跟 PM 说话。PM 拆需求、写 PRD/开工卡、派活、收齐回执并逐条验收；角色之间不共享聊天上下文。'
    - index: '02'
      title: 七个角色契约交付
      body: '每个角色有独立职责与边界，交接靠单号、文件邮箱与回执，不靠复制聊天记录。'
    - index: '03'
      title: 持久任务运行层
      body: '`.nao-fleet` 保存 T/E/D 任务、brief、依赖、记忆与合并队列；会话丢了，任务现场还在。'
    - index: '04'
      title: 任务隔离与恢复
      body: '一个任务一个 worktree 工作区；`logs --audit` 与 `ensure --resume` 能找回上下文和最近会话。'
    - index: '05'
      title: 项目级 Overlay 自定义
      body: '直接用自然语言跟 PM 说要什么 workflow/角色/规则或任务操作；PM 生成草案、你确认后落盘并 check。四个操作 skill 覆盖配置、流程、运行与发布。'
    - index: '06'
      title: 可校验的交付质量
      body: 'check 静态/语义体检、QA 独立复核、回执闸门与 Fleet outcome eval，让「完成了」有证据而不只是口头。'
  rolesKicker: 分工
  rolesTitle: 七个角色，各管一段
  rolesLead: 不想要哪个角色，删掉对应文件即可；只留 PM + 一个研发角色也能跑。
  roles:
    - id: pm
      name: 产品经理
      duty: 拆需求、写 PRD、派活、验收，唯一的调度者
    - id: arch-designer
      name: 架构师
      duty: 技术选型与方案评审，出 ADR，评影响面
    - id: uiux-designer
      name: UI/UX 设计师
      duty: 信息架构、交互流程、视觉令牌与断点
    - id: rd-fe
      name: 前端研发
      duty: 实现界面与交互，自测通过后回执
    - id: rd-be
      name: 后端研发
      duty: 实现服务与数据，自测通过后回执
    - id: qa
      name: 测试工程师
      duty: 按验收标准出用例、跑全量检查、报缺陷
    - id: rd-infra
      name: 工程基座
      duty: CI、发布、脚本守卫与仓库治理
  stepsKicker: 三步装好
  stepsTitle: 从零到能派活，只要三步
  steps:
    - num: '01'
      title: 装前置
      body: pi ≥1.4.0、herdr ≥0.9.1（唯一终端后端）、Node ≥18、git 都齐了才装得起来。一条命令自检：
      code:
        - pi --version && node -v && git --version && herdr --version
    - num: '02'
      title: 把机制装进你的项目
      body: 项目级安装：版本声明写在本机 `.pi/settings.json`，不提交进仓库；团队每人装同一版即可。
      code:
        - cd 你的项目
        - pi install --local npm:nao-fleet
        - npx nao-fleet init
    - num: '03'
      title: 准备宿主能力，拉队开工
      body: 舰队只要求能力：结构化回执、审批、联网、代码索引、子代理。当前唯一支持的 pi 在「pi 插件」页补齐；其他宿主按各自方式，见「宿主与能力」。体检 exit 0 后拉起 7 个常驻会话。
      code:
        - .pi/nao-fleet.sh check
        - .pi/nao-fleet.sh ensure pm arch rd-fe rd-be qa rd-infra uiux
  faqKicker: 常见问题
  faqTitle: 装之前你大概会问这几句
  faq:
    - q: 会改我的代码库吗？
      a: 只会新增三样东西：项目根的 AGENTS.md、`.pi/.gitignore`（把本机声明挡在版本控制外），以及入口 `.pi/nao-fleet.sh`；版本声明 `.pi/settings.json` 只在你本机。角色卡、清单、技能这些机制文件都在依赖包里，不铺进你的仓库，也不碰你原有文件；仓库里已有 AGENTS.md 时是合并追加，不会覆盖。
    - q: 要花钱吗？
      a: 机制本身是 MIT，不花钱。真正跑起来用的是你自己的 pi 和模型额度 —— 七个角色同时干活，token 消耗比一个人用多得多。可以先只开 PM 加一个研发角色试水，觉得顺手再补人。
    - q: 除了 pi，能配别的编程 Agent 吗？
      a: 不能。nao 的多会话派活、回执、回收整套机制都建立在 pi 之上，只支持 pi，不为其他编程 Agent 做适配，也不承诺可互换。
    - q: 它会在 GitHub 上开 PR 吗？
      a: 会。每个需求一条分支、一个合并请求，草案早开、检查早跑。你确认验收后，由研发角色合并，主干上只留 1 条可读提交。没有远端或没装 gh 时降级为本地分支，流程顺序不变。
    - q: 跑完的会话要留着吗？
      a: 派生会话验收完就回收，常驻角色留着复用。`nao-fleet.sh status` 会提示哪些是残留，目标在别的项目里也能回收。
    - q: 为什么需要终端后端？
      a: 舰队要把 7 个角色会话放进终端里，还要能可靠地找回与收掉。后端只有 herdr：每个角色一个 tab，身份靠结构化事实判定。旧的 tmux 后端已经删了，不会悄悄换后端。如果你的环境变量或启动脚本里还设着 `NAO_TERMINAL=tmux`，启动时会直接报错并告诉你改哪儿。把它删掉就行；不设这个变量时默认就是 herdr。
  footer:
    title: 现在就把小队拉起来
    lead: 装完只要一句话：在 PM 会话里说需求，剩下的它自己流转。
    cta:
      - text: GitHub
        href: https://github.com/Nathan3303/nao-fleet
        external: true
        style: ghost
      - text: 读 README ↗
        href: https://github.com/Nathan3303/nao-fleet/blob/main/README.md
        external: true
        style: text
      - text: npm 最新版 ↗
        href: https://www.npmjs.com/package/nao-fleet
        external: true
        style: text
    legal: MIT © 2026 Nathan Lee · 仅支持 pi ≥1.4.0 · 零外部依赖：不加载 CDN、不引外链字体、不做统计
---

<PortalHome />
