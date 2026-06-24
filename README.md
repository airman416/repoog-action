# repoog-action

GitHub Action that generates beautiful Open Graph images for your site using [RepoOG](https://repoog.fly.dev). Drop it into any workflow to automatically create and commit a pixel-perfect OG image — no design tools required.

## Quick start

```yaml
name: Generate OG Image
on:
  push:
    branches: [main]

jobs:
  og:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: airman416/repoog-action@v1
        with:
          repo: ${{ github.repository }}
          url: https://mysite.com
          output: public/og-image.png
          gemini_key: ${{ secrets.GEMINI_API_KEY }}

      - uses: stefanzweifel/git-auto-commit-action@v5
        with:
          commit_message: 'chore: update og-image'
          file_pattern: 'public/og-image.png'
```

## Inputs

| Input | Required | Default | Description |
|-------|----------|---------|-------------|
| `repo` | No | `${{ github.repository }}` | GitHub repo (`owner/repo`) to generate the image for |
| `url` | No | — | Site URL — auto-scrapes title and description from the page |
| `template` | No | `auto` | Template to use: `auto`, `immersive`, `boldtype`, `editorial`, `default` |
| `title` | No | — | Override the title (skips auto-scraping) |
| `description` | No | — | Override the description |
| `site` | No | — | Site label shown on the image (e.g. `mysite.com`) |
| `output` | No | `public/og-image.png` | Output path for the PNG file |
| `repoog_url` | No | `https://repoog.fly.dev` | RepoOG service URL (self-host override) |
| `gemini_key` | No | — | Gemini API key for AI-generated hero backgrounds |
| `bust` | No | `false` | Set to `true` to bypass the cache and regenerate |

## Outputs

| Output | Description |
|--------|-------------|
| `image_path` | Path to the generated PNG file |

## Examples

### Next.js site

```yaml
- uses: airman416/repoog-action@v1
  with:
    url: https://myapp.vercel.app
    output: public/og-image.png
    template: boldtype
    gemini_key: ${{ secrets.GEMINI_API_KEY }}
```

Reference the image in `_app.tsx` or your layout:

```html
<meta property="og:image" content="https://myapp.vercel.app/og-image.png" />
```

### Astro site

```yaml
- uses: airman416/repoog-action@v1
  with:
    url: https://mysite.dev
    output: public/og-image.png
    template: editorial
```

In your Astro layout:

```html
<meta property="og:image" content={new URL('/og-image.png', Astro.site)} />
```

### Plain HTML

```yaml
- uses: airman416/repoog-action@v1
  with:
    title: My Project
    description: A tool for doing awesome things
    output: og-image.png
    template: immersive
```

```html
<meta property="og:image" content="https://example.com/og-image.png" />
```

## Templates

- **auto** — picks the best template based on the repo's language, topics, and stars
- **immersive** — full-bleed hero image with overlay text (great with `gemini_key`)
- **boldtype** — large typographic layout with accent bar
- **editorial** — split panel with text on the left and hero image on the right
- **default** — dark card with grid overlay and tech badges
