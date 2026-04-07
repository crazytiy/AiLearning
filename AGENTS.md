# AGENTS.md

## Cursor Cloud specific instructions

### Project Overview

AiLearning is a static documentation site about AI/ML/DL/NLP, powered by [Docsify](https://docsify.js.org/). There is **no build step** — Docsify renders Markdown files client-side in the browser. The repository also contains Python example scripts in `src/`.

### Running the Documentation Site

Serve the repo root with any static HTTP server:

```bash
cd /workspace && python3 -m http.server 8080
```

Then open `http://localhost:8080/` in a browser. Docsify will load `index.html`, fetch `SUMMARY.md` for the sidebar, and render Markdown files on demand.

### Key Caveats

- **No package manager or build tool is needed.** All JS/CSS assets (Docsify, KaTeX, Prism.js) are vendored in `asset/`.
- **No `package.json`, no `node_modules`, no npm/yarn/pnpm.** The README mentions an npm package for distribution, but development doesn't require Node.js.
- **No test suite or linting configuration exists** in this repository. There are no CI/CD workflows.
- **The `old/` directory** contains legacy GitBook configuration (`book.json`, `run_website.sh`, `requirements.txt`) — these are no longer used.
- **Python code examples** in `src/` are standalone scripts, not a package. They depend on `numpy`, `pandas`, `scikit-learn`, `keras`, `tensorflow` (see `old/requirements.txt`), but running them is optional and unrelated to the docs site.
- **The `Dockerfile`** is a simple `FROM httpd:2.4` that copies everything into the Apache htdocs directory — useful for production-like serving but not needed for development.
