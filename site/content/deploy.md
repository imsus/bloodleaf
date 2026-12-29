+++
title = "Deploy"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = "BLOODLEAF: 0.9.0"
file = "content/start.md"
has = "version=0.9.0"

[extra]
description = "Put your site on the web, and publish each change with a push."
+++

## Before you start

Look at the finished site on your own computer first:

```sh
bloodleaf build
bloodleaf preview
```

`build` stops when something is wrong, and then writes nothing. The same happens on GitHub, so a mistake never replaces
the site that people see.

## GitHub Pages

GitHub builds the site each time you push, so `public/` doesn't go in your repository. A new site already has a
`.gitignore` that leaves it out. This guide is for a repository with `site.toml` at its top.

### 1. Set the address

It follows from the name of your repository. Put it in `site.toml`, above the first line with `[`:

```toml
address = "https://me.github.io/blog"
```

| Repository | Address |
| --- | --- |
| `me/blog` | `https://me.github.io/blog` |
| `me/me.github.io` | `https://me.github.io` |

Without the right address, links and styles lead to the wrong place. [More about the address](settings.md#the-address)

### 2. Turn it on

On GitHub, open **Settings** in your repository, then **Pages**. Under **Build and deployment**, set **Source** to
**GitHub Actions**. Do this before the first push, or that one can't be published.

The site is public, also when the repository is private. Whether a private repository can have a site depends on your
GitHub plan.

### 3. Add the workflow

Save this as `.github/workflows/deploy.yml`. For `BLOODLEAF`, write the version you use yourself, which
`bloodleaf --version` shows. If your main branch has another name than `main`, change that too.

```yaml
name: Deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

concurrency: deploy

env:
  BLOODLEAF: 0.9.0

jobs:
  deploy:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.deploy.outputs.page_url }}
    steps:
      - uses: actions/checkout@v7
      - name: Install Bloodleaf
        run: |
          curl -fL "https://github.com/imsus/bloodleaf/releases/download/v$BLOODLEAF/bloodleaf-$BLOODLEAF-linux-x86_64.tar.gz" | tar -xz -C "$RUNNER_TEMP"
          echo "$RUNNER_TEMP/bloodleaf-$BLOODLEAF-linux-x86_64" >> "$GITHUB_PATH"
      - run: bloodleaf build
      - uses: actions/upload-pages-artifact@v5
        with:
          path: public
      - id: deploy
        uses: actions/deploy-pages@v5
```

### 4. Push

Commit both files and push them. The **Actions** tab shows how it goes, and the link to your site when it is done. From now on,
each push to `main` publishes the site. To publish again without a change, choose **Deploy** in that tab, then **Run
workflow**.

### Use your own domain

1. In **Settings**, then **Pages**, fill in your domain under **Custom domain** and save it. Do this before the next step, so
   that nobody else can claim it on GitHub.
2. Where you manage the domain, add a record. For `www.example.com` or `blog.example.com`, that is a `CNAME` to
   `me.github.io`, without the name of the repository. For `example.com` itself, follow
   [GitHub's list](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site).
3. Change `address` in `site.toml` to the domain, such as `https://www.example.com`, and push.
4. Back on the settings page, turn on **Enforce HTTPS**. It can take a day before GitHub lets you.

You don't need a file named `CNAME`.

### When something is wrong

| You see | Do this |
| --- | --- |
| The page has no styles, or its links lead nowhere | Correct [the address](#1-set-the-address) and push |
| `build` fails in the **Actions** tab | It names the file and the line. `bloodleaf check` shows the same on your computer |
| `deploy-pages` fails the first time | [Turn it on](#2-turn-it-on), then run the workflow again |
| The old page is still there | Wait 10 minutes. GitHub lets browsers keep a page that long |
| A file whose name starts with a dot is missing, such as `.well-known` | Add `include-hidden-files: true` under `path: public` |

## Another host

`public/` has the whole site as plain files, so any host for static files can show it, such as Netlify or Cloudflare
Pages. Set [the address](settings.md#the-address), build, and upload what is in `public/`. You can leave out
`public/.bloodleaf`, which is [only for Bloodleaf](start.md#publish).
