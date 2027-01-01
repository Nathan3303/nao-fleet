/**
 * 文档站配置。设计唯一基准：docs/designs/2026-11-16-docs-site.md
 * 架构：docs/adr/2026-11-16-docs-site-pipeline.md（独立包 / 编译期注入 / 构建后部署）
 *
 * 约定：
 *   - `base` 保持 '/'：CI 用 `vitepress build --base /nao-fleet/`，dev/preview 不带前缀；
 *   - 首页走 `layout: page` + 自建 PortalHome（默认 home 版式承载不了六段结构）；
 *   - 侧栏「七个角色」组由 `.agents/roles.yaml` 生成（顺序与名称不手写）。
 */
import { defineConfig } from 'vitepress'
import { cardsWatcher, cardRawPlugin } from './markdown/card-raw'
import { REPO_ROOT, readRoles } from './markdown/repo-source'
import { stripThemeResidue } from './vite/strip-theme-residue'

const roleItems = readRoles().map((role) => ({
  text: role.id,
  link: `/roles/${role.id}`,
}))

const sidebar = [
  {
    text: '常规 · 从零到第一次交付',
    items: [
      { text: '第 1 章 认识舰队', link: '/basics/01-fleet' },
      { text: '第 2 章 安装与体检', link: '/basics/02-install' },
      { text: '第 3 章 完成第一次交付', link: '/basics/03-first-delivery' },
      { text: '第 4 章 日常协作规则', link: '/basics/04-collab' },
    ],
  },
  {
    text: '进阶 · 定制、并行与维护',
    items: [
      { text: '第 5 章 任务运行层', link: '/advanced/05-task-runtime' },
      { text: '第 6 章 项目配置与角色扩展', link: '/advanced/06-customization' },
      { text: '第 7 章 恢复、审计与多环境', link: '/advanced/07-recovery' },
      { text: '第 8 章 维护与质量', link: '/advanced/08-maintenance' },
      { text: 'Taste 决策习惯记忆', link: '/advanced/taste' },
      { text: 'DDD 领域建模（按需）', link: '/advanced/ddd' },
      { text: '视觉验收与视觉证据', link: '/advanced/visual-acceptance' },
    ],
  },
  {
    text: '参考手册',
    items: [
      { text: '七个角色', link: '/roles/pm' },
      ...roleItems,
      { text: 'PM 工作台命令', link: '/reference/workbench' },
      { text: '角色与模型推荐搭配', link: '/reference/model-recommendations' },
      { text: '常见问题', link: '/faq' },
      { text: '随包技能', link: '/skills' },
      { text: '术语表', link: '/glossary' },
      { text: '原快速开始专题', link: '/quickstart/fleet' },
      { text: '项目 Overlay 与自定义 workflow', link: '/advanced/overlay' },
    ],
  },
]

// 首页 og 文案与旧门户逐字一致（基线 §八 SEO 条目）；纯静态、无统计
const HOME_OG = {
  title: 'nao-fleet · 一个仓库，一支 AI 开发舰队',
  description: '一个仓库一支舰队：7 个常驻 AI 会话住在 herdr 里，各占一个标签页；PM 接需求、派活、验收，你只跟 PM 说话。纯静态、零外部依赖。',
}

// 角色页「解说区」包裹：设计 §八 要求两区各自用 <section aria-labelledby> 命名。
// 解说正文归 PM，这里只在渲染产物外面加壳（隐藏标签不进视觉，不新增文案）。
function wrapRoleGuide(html: string): string {
  if (!html.includes('card-raw-region') || html.includes('role-guide-label')) return html
  const pattern = /(<h1\b[^>]*>[\s\S]*?<\/h1>)([\s\S]*?)(<section class="card-raw-region")/
  if (!pattern.test(html)) return html
  return html.replace(
    pattern,
    (_match, h1: string, middle: string, region: string) =>
      `${h1}<section class="role-guide" aria-labelledby="role-guide-label">` +
      `<p class="visually-hidden" id="role-guide-label">人话解说</p>` +
      `${middle}</section>${region}`,
  )
}

/**
 * 站点前缀（T590）：VitePress 的静态 `head` 不会替静态资源补 base，所以这里由 `--base` 派生前缀自己拼。
 * CI 用 `vitepress build --base /nao-fleet/`；dev / preview 不带该参数 ⇒ '/'。
 * 之前图标靠 transformHead 注入（那里能读 siteData.base），代价是 dev 的 HTML 里根本没有这一行 ——
 * 现在统一成静态 head 单一来源，dev 与产物都走同一处。
 */
function resolveBasePrefix(): string {
  const argv = process.argv
  const flag = argv.find((arg) => arg === '--base' || arg.startsWith('--base='))
  const raw =
    flag === undefined
      ? ''
      : flag.startsWith('--base=')
        ? flag.slice('--base='.length)
        : (argv[argv.indexOf(flag) + 1] ?? '')
  if (!raw || raw === '/') return '/'
  return raw.endsWith('/') ? raw : `${raw}/`
}

const BASE_PREFIX = resolveBasePrefix()

export default defineConfig({
  lang: 'zh-CN',
  title: 'nao-fleet',
  titleTemplate: ':title · nao-fleet',
  description: '一个仓库一支舰队：7 个常驻 AI 会话住在 herdr 里，PM 接需求、派活、验收，你只跟 PM 说话。',
  appearance: 'force-auto',
  cleanUrls: true,
  srcDir: 'content',
  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: `${BASE_PREFIX}favicon.svg` }],
    ['link', { rel: 'apple-touch-icon', sizes: '180x180', href: `${BASE_PREFIX}apple-touch-icon.png` }],
    ['meta', { name: 'color-scheme', content: 'light dark' }],
    ['meta', { name: 'theme-color', content: '#FFFFFF', media: '(prefers-color-scheme: light)' }],
    ['meta', { name: 'theme-color', content: '#0B0F14', media: '(prefers-color-scheme: dark)' }],
  ],
  // 图标不在这里注入：见 head 的静态两条（T590：dev 的 HTML 也要有 icon，单一来源）
  transformHead({ pageData, title, description }) {
    const isHome = pageData.relativePath === 'index.md'
    return [
      ['meta', { property: 'og:type', content: 'website' }],
      ['meta', { property: 'og:locale', content: 'zh_CN' }],
      ['meta', { property: 'og:title', content: isHome ? HOME_OG.title : title }],
      ['meta', { property: 'og:description', content: isHome ? HOME_OG.description : description }],
    ]
  },
  // 角色页解说区包裹（两区各自命名，设计 §八）
  transformHtml(html, _id, ctx) {
    if (!ctx.pageData.relativePath?.startsWith('roles/')) return html
    return wrapRoleGuide(html)
  },
  markdown: {
    // 代码块复制按钮与首页同文案（视觉统一在 theme/styles/content.css）
    codeCopyButtonTitle: '复制',
    config: (md) => {
      // VitePress 自带 markdown-it 类型与 @types/markdown-it 存在版本分叉：只在这一处边界放宽，
      // 插件内部仍然按 markdown-it 的真实签名实现（ADR D3：无自研构建层）。
      md.use(cardRawPlugin as unknown as Parameters<typeof md.use>[0])
    },
  },
  vite: {
    plugins: [cardsWatcher(), stripThemeResidue()],
    server: {
      // 卡源与 roles.yaml 在 apps/document 之外，dev 需要读仓库根
      fs: { allow: [REPO_ROOT] },
    },
  },
  themeConfig: {
    // 品牌左、GitHub 右；四个入口不给搜索（本批不启用搜索）
    nav: [
      { text: '常规', link: '/basics/01-fleet', activeMatch: '^/basics/' },
      { text: '进阶', link: '/advanced/05-task-runtime', activeMatch: '^/advanced/' },
      { text: '角色', link: '/roles/pm', activeMatch: '^/roles/' },
      { text: '插件', link: '/plugins', activeMatch: '^/plugins' },
      {
        text: 'GitHub',
        link: 'https://github.com/Nathan3303/nao-fleet',
        target: '_blank',
        rel: 'noopener',
      },
    ],
    sidebar,
    outline: { level: [2, 3], label: '本页目录' },
    docFooter: { prev: '上一篇', next: '下一篇' },
    editLink: undefined,
    socialLinks: [],
    skipToContentLabel: '跳到主内容',
    returnToTopLabel: '回到顶部',
    sidebarMenuLabel: '菜单',
    darkModeSwitchLabel: '外观',
    externalLinkIcon: true,
    notFound: {
      title: '页面不存在',
      quote: '这一页还没写，或者链接写错了。回首页，或用侧栏目录继续找。',
      linkLabel: '回首页',
      linkText: '回首页',
    },
  },
})
