# CLAUDE.md

The source for [typesetter.io](https://typesetter.io): a two-page static site built with Vite+ and Tailwind CSS 4, deployed to GitHub Pages. It is the marketing site and the only user documentation for the Typesetter PHP library (`../typesetter`) and its CLI (`../typesetter-cli`).

## Commands

Run every project command through `make`. `make help` lists the targets. A command needed regularly that has no target gets one added to the `Makefile`.

```sh
make install      # vp install --frozen-lockfile
make ci           # lint, then build
make lint         # lint-github and lint-js, changes nothing
make lint-github  # zizmor on .github/workflows/ and .github/dependabot.yml, in Docker
make lint-js      # vp check: Oxfmt format check and Oxlint
make lint-fix     # vp check --fix, rewrites files
make build        # vp build, outputs dist/ (gitignored)
```

Run `make ci` once, when a task is done. `make dev` and `make preview` do not return; the agent never runs them.

`install` and `lint-fix` call `vp` directly. `lint-github` runs zizmor from its image, pinned in `.tools/compose.yaml`, which holds the project's tooling images. The other targets go through `vp run <script>`, so the command each one runs is in `package.json` `scripts`. `vp` and Docker are installed on the machine, not by `make install`.

CI (`.github/workflows/pages.yml`) runs on every push to any branch and on manual dispatch:

- `build` (`contents: read`, `pages: read`): checkout without persisted credentials, zizmor through the same `.tools/compose.yaml` service (findings as annotations), `actions/configure-pages`, `voidzero-dev/setup-vp` (installs `vp`, Node, and the locked dependencies, cached), `vp check`, `vp build`, upload of `dist/` as the Pages artifact.
- `deploy` (`pages: write`, `id-token: write`, environment `github-pages`): needs `build` and runs only on `refs/heads/main`.

A zizmor finding, a formatting failure, or an Oxlint warning stops the deploy. CI passes `GH_TOKEN`, which turns on zizmor's online audits, so it can report findings that an offline `make lint-github` does not. `GH_TOKEN=$(gh auth token) make lint-github` runs the same audits locally. Each ref has its own concurrency group with `cancel-in-progress: false`: a running deploy finishes, and of the runs waiting on the same ref only the newest is kept.

## Conventions

- Node 26.15.1 in `.node-version`. npm is the package manager (`package-lock.json`). `.npmrc` sets a 3-day release cooldown (`min-release-age`), no install scripts, and exact versions for added packages. `vite-plus` is pinned to an exact version and bundles Vite 8, Oxlint, and Oxfmt.
- Oxfmt and Oxlint run on their default rules. The only setting is `lint.options.denyWarnings` in `vite.config.js`, so an Oxlint warning fails `vp check`. The check covers HTML, JS, CSS, Markdown, YAML, and JSON, so hand-written HTML must be Oxfmt-formatted: run `make lint-fix` after editing a page.
- Actions are pinned to commit SHAs with a version comment, and permissions are set per job. `.github/dependabot.yml` updates npm, the actions, and the tooling images weekly, one grouped PR per ecosystem, with a 3-day cooldown on version updates. `default-days` there, `min-release-age` in `.npmrc`, and `days` in `.github/zizmor.yml` hold the same value.
- Styling is Tailwind utility classes in the markup. `main.css` is only `@import "tailwindcss"`, loaded through `@tailwindcss/postcss` in `postcss.config.js`. Tailwind detects classes from the project's files with no config file.

## Structure

- `index.html` (marketing page) and `docs.html` (documentation) are hand-written and are the two entries in `build.rolldownOptions.input` in `vite.config.js`. A new page must be added there.
- Each page loads `/main.js`, which only imports `main.css`.
- The `<head>` (meta tags, analytics script), `<header>`, and `<footer>` are duplicated in both pages. A change to one goes in both.
- Internal links are extensionless (`/docs`), which GitHub Pages resolves to `docs.html`.
- `public/` (`og-image.png`, `favicon.ico`) is copied to `dist/` unchanged, for absolute URLs such as the `og:image` meta tag and the `/favicon.ico` that clients request without reading the page. `favicon.png` in the root is referenced from the pages and fingerprinted by Vite.

`docs.html` sections, in order, as `h2`: `h3` subsections. Every `h2` after the Quick Start Guide has an `id`, and the jump list (`aside`) next to the Quick Start Guide links to each one. A new `h2` section gets an entry there.

- Quick Start Guide (no id)
- `#installation` Installation: Docker
- `#basic-usage` Basic Usage: Initialization, Generation
- `#content` Content: Cover, Markdown Content
- `#cli` Command Line Options
- `#config` Config Options: Config File Format, Creating Config Directly for the Library, Options and Descriptions, Errors
- `#advanced` Advanced: Observers, Chapter, Events, Themes, Fonts

A boxed "Still Have Questions?" `h3` with a contact link closes `main`, outside any `h2` section.

Markup patterns in `docs.html`: inline code is `<code class="text-sm font-bold">`, code blocks are `<pre class="text-xs font-bold">`, and tables are `<table class="border-4 border-double border-stone-500">`, the wide ones inside an `overflow-x-auto` wrapper.

## Cross-repo contract

`docs.html` mirrors behavior defined in the two sibling repos. A behavior change there means updating the matching section here.

| `docs.html` section                                             | Source of truth                                                                                          |
| --------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Installation (PHP version, extensions, Composer packages)       | `../typesetter/composer.json`, `../typesetter-cli/composer.json`                                         |
| Installation, Docker (image, tags, platforms, `/runtime`, user) | `../typesetter-cli/Dockerfile`, `../typesetter-cli/.github/workflows/docker.yml`                         |
| Quick Start Guide, Basic Usage, Command Line Options            | `../typesetter-cli/app/Commands/InitCommand.php`, `GenerateCommand.php`, `../typesetter-cli/stubs/`      |
| Content (cover, file discovery and order)                       | `../typesetter/src/Typesetter.php`                                                                       |
| Config Options (keys, defaults, errors)                         | `../typesetter/src/Config.php`, `../typesetter-cli/stubs/config.php`                                     |
| Observers                                                       | `../typesetter/src/Contracts/Observer.php`, `../typesetter/src/Observers/`                               |
| Chapter                                                         | `../typesetter/src/Contracts/Chapter.php`                                                                |
| Events                                                          | `../typesetter/src/Events/`, `Typesetter::listen()`                                                      |
| Themes, Fonts                                                   | `../typesetter/src/Typesetter.php`, `../typesetter-cli/stubs/theme.html`, the `mpdf` key in `Config.php` |

`index.html` repeats the install commands and the feature list, so a change to package names or distribution channels touches it too.
