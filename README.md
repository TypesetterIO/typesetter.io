<p align="center">
    <a href="https://typesetter.io"><img src=".github/assets/logo.png" alt="Typesetter"></a>
    <br>
    <br>
    <a href="https://typesetter.io">typesetter.io</a>
</p>
<br>
<br>
<p align="center">
    <img src="https://github.com/TypesetterIO/typesetter.io/actions/workflows/pages.yml/badge.svg" alt="status">
</p>

The source for [typesetter.io](https://typesetter.io).

## Requirements

- `make`
- [Vite+](https://viteplus.dev) (`vp`)
- Docker, for `make lint-github`, `make lint`, and `make ci`, which run [zizmor](https://docs.zizmor.sh) from `.tools/compose.yaml`

## Development

```sh
make install   # install dependencies
make dev       # dev server with live reload, prints its URL
make lint-fix  # format and lint, fixing files
make ci        # zizmor, format and lint check, build
make build     # production build in dist/
make preview   # serve dist/
```

`make help` lists every target.

## Adding a page

List the new HTML file in `build.rolldownOptions.input` in `vite.config.js`. Tailwind CSS 4 finds the classes in it without configuration.

## Deployment

Every push to any branch runs zizmor and `vp check`, then builds the site, through `.github/workflows/pages.yml`. A push to `main` also deploys it to GitHub Pages. A zizmor finding or a formatting or lint failure stops the deploy.
