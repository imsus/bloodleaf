+++
title = "Netlify"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = 'BLOODLEAF_VERSION = "1.0.0"'
file = "content/start.md"
has = "BLOODLEAF_VERSION=1.0.0"

[extra]
description = "Publish your site with Netlify, on each push or by dropping a folder."
search_title = "Publish a static site on Netlify"
+++

## Introduction

Netlify builds your site each time you push, and shows a preview for each pull request. You can also use it without Git: drop the
finished folder in your browser, and the site is online.

## Trying it without Git

This is the fastest way to show a site to someone. Build it first:

```sh
bloodleaf build
```

Then open [app.netlify.com/drop](https://app.netlify.com/drop), and drop the folder `public/` there. To publish each change by itself,
connect your repository with the steps below.

## 1. Adding the configuration

Create `netlify.toml` next to `site.toml`. It tells Netlify how to build your site, and which folder to publish:

```toml
[build]
command = "curl -fsSL https://bloodleaf.imsus.dev/install.sh | sh && ~/.local/bin/bloodleaf build"
publish = "public"

[build.environment]
BLOODLEAF_VERSION = "1.0.0"
```

Fill in the version that `bloodleaf --version` shows, so that your site looks the same on Netlify as on your own computer.

Commit the file and push it.

## 2. Importing your repository

In Netlify, choose **Add new project**, then **Import a Git repository**. Select your repository, and publish. You don't have to fill in how
to build it, because `netlify.toml` already says so.

## 3. Setting the address

Netlify gives your site a name, which you can change in its settings. Put the address in `site.toml`, above the first line that starts
with `[`, and push:

```toml
address = "https://pond.netlify.app"
```

From now on, each push to your main branch publishes the site.

## Using your own domain

Follow these steps in this order:

1. In your project, open **Domain management**, choose **Add a domain**, and fill it in.
2. At the company where you manage the domain, add the records that Netlify shows. For a name such as `www.example.com`, that is a
   `CNAME` record to `pond.netlify.app`.
3. In `site.toml`, change `address` to the domain, and push.

## Sending old addresses on

Bloodleaf can do this with [`aliases`](pages.md#old-addresses). Netlify can also do it itself, which search engines understand better.
Create `static/_redirects`, with an old and a new address on each line:

```text
/docs/deployment-methods/  /deploy/
```
