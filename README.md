# fberdoz.github.io

Personal website of Frédéric Berdoz, built with [Hugo](https://gohugo.io/).

## Structure

```
assets/css/          Stylesheet (processed by Hugo's asset pipeline)
content/             Markdown pages
  blog/                Blog posts (manually authored)
  news/                News items (manually authored)
  cv/                  CV page (driven by data/cv.yaml)
  publications/        Publications page (driven by data/publications.yaml)
  teaching/            Teaching landing page; guides CI-copied from KB
  projects/            Project pages (CI-generated from KB)
data/                YAML data files (cv, publications, teaching), copied from KB by CI, not tracked
layouts/             Hugo templates
static/img/          Profile pic, favicon (served as-is)
static/papers/       PDFs (papers, slides, posters)
```

## How deployment works

1. **Push to `master`** → GitHub Actions builds Hugo and deploys to GitHub Pages.
2. **Push to `knowledge-base` (`cv/` or `projects/`)** → triggers a website rebuild via `repository_dispatch`.

During CI, the workflow:
- Sparse-checks out `cv/`, `projects/`, and `notes/guides/` from the knowledge-base repo.
- Copies `cv.yaml`, `publications.yaml`, and `teaching.yaml` into `data/`.
- Inits the project submodules that have a publication entry (shallow), then for each one copies `page.md`/`page.html` into `content/projects/<slug>.md` (with injected frontmatter) and any `assets/` into `static/projects/<slug>/assets/`.
- Copies teaching guides (`notes/guides/*-guide.md`) verbatim into `content/teaching/`.

**CI-generated content** (`data/*.yaml`, `content/projects/`, `content/teaching/*-guide.md`, `static/papers/cv*.pdf`) is gitignored and rebuilt on every deploy. This repo is public and the CI log is public too. Keep private data in the KB and never print unpublished project names from the scripts.

## Local development

The site needs the data files from the KB. With this repo checked out as the KB's `website/` submodule:

```bash
cp ../cv/{cv,publications,teaching}.yaml data/
hugo server -D
```

Project pages and teaching guides only appear after the CI copy steps (`scripts/prepare-content.sh`, which needs GNU grep/sed).

## Adding content

- **Blog post**: add a `.md` file in `content/blog/`.
- **News item**: add a `.md` file in `content/news/`.
- **Teaching guide**: add a `<name>-guide.md` file in the KB at `notes/guides/` (with Hugo frontmatter) — CI syncs it.
- **Static files** (images, PDFs): put them in `static/`.
- **Projects**: add a `page.md` (or `page.html`) to the project submodule in the knowledge-base repo.
