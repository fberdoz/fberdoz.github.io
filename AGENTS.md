# Website — Agent Instructions

Personal website of Frédéric Berdoz, built with [Hugo](https://gohugo.io/) and deployed to GitHub Pages at `https://fberdoz.github.io/`.

## Directory structure

```
website/
  .github/workflows/deploy.yml   CI/CD pipeline (build + deploy)
  assets/css/main.css             Stylesheet (processed by Hugo asset pipeline)
  content/                        Markdown pages
    blog/                           Blog posts (manually authored)
    news/                           News items (manually authored)
    cv/                             CV page (driven by data/cv.yaml)
    publications/                   Publications page (driven by data/publications.yaml)
    teaching/                       Teaching page (_index.md); guides CI-copied from KB
    projects/                       Project pages (CI-generated — do not commit)
  data/                           YAML data files (CI-generated from KB cv/, gitignored)
    cv.yaml                         CV data
    publications.yaml               Publications metadata
    teaching.yaml                   Teaching data
  layouts/                        Hugo templates
    _default/                       Base templates (baseof, single, list, cv, teaching)
    partials/                       Reusable components (head, nav, footer, social-icons, news)
    projects/                       Project list + single page templates
    publications/                   Publications list template
  static/
    img/                            Profile pic, favicon
    papers/                         PDFs (papers, slides, posters, CV)
  hugo.toml                       Hugo configuration
```

## Content flow from knowledge-base

The knowledge-base repo is the source of truth for several content types. During CI, the deploy workflow:

1. **Sparse-checks out** `cv/`, `projects/`, and `notes/guides/` from the knowledge-base repo, then shallow-inits only the project submodules that have a `project:` entry in `cv/publications.yaml`.
2. **Copies data files**: `cv/cv.yaml`, `cv/publications.yaml`, `cv/teaching.yaml` → `data/`.
3. **Generates project pages**: for each project submodule with a `page.md` or `page.html`, injects minimal frontmatter and copies to `content/projects/<slug>.md`. Assets go to `static/projects/<slug>/assets/`.
4. **Copies teaching guides**: `notes/guides/*-guide.md` → `content/teaching/`, verbatim. The KB versions are canonical and carry their own Hugo frontmatter.

### What NOT to edit

- `content/projects/*.md` — CI-generated from project submodules.
- `content/teaching/*-guide.md` — CI-copied from KB `notes/guides/`. Edit them in the KB.
- `data/*.yaml` — CI-generated from `cv/` and gitignored (`cv.yaml` holds private contact fields). Update them in the KB, not here.

### What to edit here

- `content/blog/` — Blog posts.
- `content/news/` — News items.
- `content/teaching/_index.md` — the teaching landing page (guides themselves live in the KB).
- `layouts/` — Hugo templates.
- `assets/css/main.css` — Stylesheet.
- `static/papers/` — PDF files.
- `hugo.toml` — Hugo configuration.

## Deployment

- **Push to `master`** → GitHub Actions builds and deploys to GitHub Pages.
- **Push to knowledge-base** (any change in `cv/` or `projects/`) → triggers a `repository_dispatch` event that rebuilds the website.

## Local development

```bash
cp ../cv/{cv,publications,teaching}.yaml data/   # data files are not tracked
hugo server -D
```

Project pages will not appear locally unless you manually copy the KB data (CI handles this in production).

## Agent behavior

- Do **not** modify or commit CI-generated files (`data/*.yaml`, `content/projects/`, `content/teaching/*-guide.md`).
- **This repo is public, and so are its CI logs.** Never commit private data (phone, private email, drafts, personal pages) and never make the scripts print names of unpublished KB projects.
- When editing templates, verify the site still builds with `hugo --minify`.
- Keep `static/papers/` limited to actual papers, slides, and posters (the CV PDFs are copied in by CI).
- The canonical teaching guides live in the KB at `notes/guides/` — edit there, never here.
