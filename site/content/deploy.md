+++
title = "Deployment"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = "BLOODLEAF: 0.10.0"
file = "content/start.md"
has = "BLOODLEAF_VERSION=0.10.0"

[extra]
description = "Put your site online, and publish each change with a push."
+++

## Introduction

A finished site is a folder with plain files, so it can go on any host for static files. This page shows how to publish it
with GitHub Pages, which builds your site again each time you push. If you use another host, go to
[Deploying to another host](#another-host).

## Building the site

Before you publish, look at the finished site on your own computer. The `build` command writes it to `public/`, and
`preview` shows it in your browser:

```sh
bloodleaf build
bloodleaf preview
```

When something is wrong, `build` stops and changes nothing. The same happens on GitHub, so a mistake never replaces the site
that people see.

## Deploying to GitHub Pages {#github-pages}

With GitHub Pages, your repository only has the source of your site. GitHub makes the finished pages itself, so `public/`
stays out of it. New sites already have a `.gitignore` for that.

The steps below are for a repository with `site.toml` at its top.

### 1. Setting the address

The address of your site follows from the names of your account and your repository. For the repository `me/blog`, add this to
`site.toml`, above the first line that starts with `[`:

```toml
address = "https://me.github.io/blog"
```

If your repository is named `me.github.io`, the site is at the top of the address, so leave out the folder:

```toml
address = "https://me.github.io"
```

### 2. Turning on GitHub Pages

On GitHub, open **Settings** in your repository, then **Pages**. Under **Build and deployment**, set **Source** to
**GitHub Actions**. Do this before your first push, because GitHub refuses to publish until then.

> **Warning:** The site is public, even when its repository is private.

Whether you can use a private repository depends on your GitHub plan.

### 3. Adding the workflow

A workflow tells GitHub what to do after each push. Save this one as `.github/workflows/deploy.yml`:

```yaml
name: Deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

concurrency: deploy

env:
  BLOODLEAF: 0.10.0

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

Set `BLOODLEAF` to the version that you use yourself, which `bloodleaf --version` shows. Your site then looks the same on
GitHub as on your computer. If your main branch isn't called `main`, change that name too.

### 4. Pushing your changes

Commit both files and push them. The **Actions** tab of your repository shows the progress, and links to your site when it is
done. From now on, each push to `main` publishes the site.

To publish again without a change, choose **Deploy** in the **Actions** tab, then **Run workflow**.

## Using your own domain

By default, your site is at `github.io`. To use a domain of your own, follow these steps in this order:

1. On GitHub, open **Settings**, then **Pages**. Fill in your domain under **Custom domain** and save it.
2. At the company where you manage the domain, add a `CNAME` record that points to `me.github.io`. Leave out the name of the
   repository.
3. In `site.toml`, change `address` to the domain, such as `https://www.example.com`, and push.
4. Back in the settings on GitHub, turn on **Enforce HTTPS**. It can take a day before GitHub lets you.

> **Warning:** Always start with the settings on GitHub. If you add the record first, someone else can claim your domain for
> their own site.

A `CNAME` record works for a name such as `www.example.com` or `blog.example.com`. For `example.com` itself, you need
other records, which [GitHub
lists](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site).
You don't need a file named `CNAME` in your repository.

## When something goes wrong

### The page has no styles

When styles are missing or links lead nowhere, the `address` in `site.toml` is usually wrong. Compare it with the address in
your browser, [correct it](#1-setting-the-address) and push.

### The workflow fails

Open the failed run in the **Actions** tab. If `bloodleaf build` failed, it names the file and the line, and `bloodleaf check`
shows the same on your own computer. If `deploy-pages` failed on your first push, GitHub Pages wasn't
[turned on](#2-turning-on-github-pages) yet. Turn it on, then run the workflow again.

### The old page is still there

GitHub lets browsers keep a page for 10 minutes. Wait a little, then reload.

### A file with a dot is missing

GitHub leaves out files and folders whose names start with a dot, such as `.well-known`. To publish them, add a line under
`path: public` in the workflow:

```yaml
        with:
          path: public
          include-hidden-files: true
```

## Deploying to another host {#another-host}

Any host for static files works, such as Netlify or Cloudflare Pages. [Set the address](settings.md#the-address) of your site
first, then build it:

```sh
bloodleaf build
```

Upload everything in `public/`. You can leave out `public/.bloodleaf`, which is a list of the files that Bloodleaf wrote. It
only uses that list on your own computer, [to clean up after itself](commands.md#build).
