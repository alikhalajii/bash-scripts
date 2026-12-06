# Execution prompt: personal website and portfolio

Paste everything below the line into a new Claude Code session. Fill in the
three values in "Decisions" first. The plan behind it, in Persian, is
`PLAN.fa.md` next to this file.

---

You are building my personal website and portfolio from scratch. Work through
the phases below in order. After each phase: run the checks, commit with a clear
message, push, and give me a short summary of what changed and what I must do
by hand (if anything). Stop and ask only for decisions marked **ASK** or for
things only I can do (accounts, secrets, DNS, legal text).

## Who I am and what the site is for

- Software developer working on AI agents, DevOps, Azure administration and
  related tooling. GitHub: `alikhalajii`.
- The site is for: (1) long-form pages about the tools I publish on GitHub
  (what problem each solves, install, usage examples, benefits, limits);
  (2) articles and news, including topics outside my field; (3) a portfolio I
  can send to employers and freelance clients.
- I publish something new every few weeks. Adding a post or a tool must be a
  one-command, one-PR routine.

## Decisions

- Primary domain: `khalaji.com` (redirect `khalaji.de` and any later TLDs to it
  with 301s). **ASK** me to confirm before configuring DNS.
- Site repository: `alikhalajii/website` (create it private if it does not
  exist, after asking me; make it public at launch).
- Site language: English; set up Astro i18n routing so `de` and `fa` (RTL) can
  be added later without restructuring.

## Stack (do not substitute without asking)

- Astro (latest stable), TypeScript strict, MDX, Tailwind CSS v4 with design
  tokens as CSS custom properties, Shiki for code highlighting.
- Content Collections with Zod schemas: `tools`, `writing`, `notes`.
- Pagefind for search, `@astrojs/sitemap`, `@astrojs/rss`, OG images generated
  at build time (satori or similar).
- Hosting: Azure Static Web Apps (Free plan), deployed by GitHub Actions on
  push to `main`, with PR preview environments.
- Self-hosted fonts: Inter and JetBrains Mono (no Google Fonts CDN).
- No cookies, no third-party trackers. Optional cookieless analytics (Umami or
  Plausible) behind a config flag, off by default.
- Node LTS pinned in `.nvmrc` and `engines`; dependencies pinned via lockfile;
  Renovate or Dependabot for updates.

## Design

Style: modern, elegant and serious; lots of whitespace, strong typography,
subtle engineering/terminal touches (monospace numbers, clean code blocks, a
`ak_` prompt-style monogram). No busy animation; respect
`prefers-reduced-motion`.

Tokens (dark default, light theme follows system with a manual toggle, no
flash of wrong theme):

| Token        | Dark      | Light     |
| ------------ | --------- | --------- |
| bg           | `#0B0F14` | `#FAFAF7` |
| surface      | `#121821` | `#FFFFFF` |
| border       | `#1F2833` | `#E5E7EB` |
| text         | `#E6EDF3` | `#0B0F14` |
| muted        | `#8B98A5` | `#4B5563` |
| accent       | `#2DD4BF` | `#0F766E` |
| accent-hover | `#5EEAD4` | `#115E59` |
| highlight    | `#F5B544` | `#B45309` |

Verify every text/background pair meets WCAG AA; adjust the value and tell me
if one fails. Produce an SVG monogram, favicon set and a default OG image.

## Pages

`/`, `/tools`, `/tools/[slug]`, `/writing`, `/writing/[slug]`, `/tags/[tag]`,
`/notes`, `/about` (with CV PDF download), `/work-with-me`, `/uses`,
`/impressum`, `/privacy`, `/404`, `/rss.xml`, sitemap, `robots.txt`.

- Tool pages: sections Problem, Install, Usage examples, Benefits, Limitations,
  Changelog link; header shows repo link, stars, latest release and licence,
  fetched from the GitHub REST API at build time (cached, and the build must
  still succeed if the API fails or rate-limits).
- Articles: reading time, table of contents, tags, published/updated dates,
  "edit on GitHub" link, previous/next, copy button on code blocks.
- JSON-LD: `Person` on home/about, `Article` on posts, `SoftwareSourceCode` on
  tools. Canonical URLs on every page.
- Impressum and privacy pages: create clear templates with placeholders for my
  details and mark them **needs my review**; never invent legal facts.

## First real content

- Tool page for `ubuntu-maintain` from `alikhalajii/bash-scripts` (read its
  README, `bin/ubuntu-maintain` and `docs/` to write it accurately; do not
  invent features).
- One article draft: "Why I built ubuntu-maintain" (mark as `draft: true`; I
  will edit it).
- About page and home intro with placeholder text clearly marked `TODO(ali)`.

## Publishing tooling

- `npm run new:post -- "Title"` creates `src/content/writing/<slug>.mdx` with
  full frontmatter and `draft: true`.
- `npm run new:tool -- <repo>` reads the repo metadata from GitHub and creates
  `src/content/tools/<repo>.mdx` prefilled with the section skeleton.
- `npm run new:note -- "Title"`.
- Drafts are visible in `npm run dev`, excluded from production builds.
- `docs/PUBLISHING.md`: step-by-step routine for a new post and a new tool,
  including the PR preview step.

## Quality gates (CI on every PR; all must pass)

- Prettier, ESLint, `astro check`, build, internal and external link check.
- Playwright: smoke tests on Chromium, Firefox, WebKit, plus Pixel 7 and iPhone
  15 emulation; axe accessibility scan with zero serious/critical issues; check
  no horizontal scroll at 320px.
- Lighthouse CI on home, a tool page and an article: >= 95 in all four
  categories on mobile; budget: < 50 KB JS per page, CLS < 0.05.
- Weekly scheduled build (Monday) to refresh GitHub stats.

## Deployment

1. Write the GitHub Actions workflow and `staticwebapp.config.json` (security
   headers: strict CSP, HSTS, `X-Content-Type-Options`, `Referrer-Policy`,
   `Permissions-Policy`; long cache for hashed assets; custom 404; `www` to
   apex redirect).
2. Give me exact click-by-click steps (or `az` CLI commands) to create the
   Static Web App and add `AZURE_STATIC_WEB_APPS_API_TOKEN` to the repo
   secrets. Do not ask me to paste secrets into chat.
3. After I confirm, verify a deploy succeeds and a PR preview URL appears.
4. Domain: give me the exact DNS records for the apex, `www` and the
   `khalaji.de` redirect, then verify HTTPS on each once I have added them.

## Launch checklist (produce as `docs/LAUNCH.md`, tick what you verified)

Search Console and Bing Webmaster submission, sitemap submitted, OG preview
checked, RSS validated, Lighthouse scores recorded, legal pages reviewed by
me, repo made public, site link added to GitHub profile, LinkedIn and tool
READMEs.

## Working rules

- Small commits, one phase per PR; draft PRs; never force-push `main`.
- Never commit secrets or personal data I have not provided.
- If something in this prompt conflicts with what you find, stop and tell me
  rather than guessing.
