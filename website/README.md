# website/ — Docusaurus docs site

Renders the repo's `docs/` as a site → **GitHub Pages**
(`https://KanmegneTabouguie.github.io/azure-cloud-platform/`). The site **reads `../docs` directly**
(`docs.path: ../docs`), so `docs/` stays the single source of truth — never duplicate content here.

```bash
cd website
npm install
npm start          # dev server at localhost:3000
npm run build      # production build (CI runs this; warns on broken links)
```

**Gotchas**
- `markdown.format: 'detect'` → `.md` files parse as **CommonMark**, so `<placeholder>` tokens don't
  break MDX. Author new docs as `.md` (not `.mdx`) unless you need JSX.
- Mermaid is enabled — use ```mermaid fenced blocks for diagrams.
- The homepage is `docs/00-master-plan.md` (it carries `slug: /`).
- Deploy is automated: `.github/workflows/deploy-docs.yml` on push to `main` touching `docs/**` or
  `website/**`. Enable Pages once: `gh api repos/KanmegneTabouguie/azure-cloud-platform/pages -X POST -f build_type=workflow`.
