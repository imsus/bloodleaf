+++
title = "Vercel"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = "BLOODLEAF_VERSION=1.0.1"
file = "content/start.md"
has = "BLOODLEAF_VERSION=1.0.1"

[extra]
description = "Publish your site with Vercel, again on each push."
search_title = "Publish a static site on Vercel"
+++

## Introduction

Vercel builds your site each time you push, and gives each branch a preview with its own address. It is known for JavaScript
frameworks, but it also publishes plain files.

## 1. Adding the configuration

Create `vercel.json` next to `site.toml`:

```json
{
  "framework": null,
  "installCommand": "",
  "buildCommand": "curl -fsSL https://bloodleaf.imsus.dev/install.sh | BLOODLEAF_VERSION=1.0.1 sh && ~/.local/bin/bloodleaf build",
  "outputDirectory": "public",
  "trailingSlash": true
}
```

With `framework` and `installCommand` like this, Vercel doesn't look for a JavaScript project. `trailingSlash` makes sure that every
page has one address, which ends with a `/`.

Fill in the version that `bloodleaf --version` shows, so that your site looks the same on Vercel as on your own computer.

Commit the file and push it.

## 2. Importing your repository

In Vercel, choose **New Project** and select your repository. You can leave all settings as they are, because `vercel.json` replaces them.
Choose **Deploy**.

## 3. Setting the address

Vercel shows the address of your site. Put it in `site.toml`, above the first line that starts with `[`, and push:

```toml
address = "https://pond.vercel.app"
```

From now on, each push to your main branch publishes the site.

## Using your own domain

Follow these steps in this order:

1. In your project, open **Settings**, then **Domains**, and add your domain.
2. At the company where you manage the domain, add the record that Vercel shows: an `A` record for `example.com`, or a `CNAME` record for a
   name such as `www.example.com`.
3. In `site.toml`, change `address` to the domain, and push.

## Sending old addresses on

Bloodleaf can do this with [`aliases`](pages.md#old-addresses). Vercel can also do it itself, which search engines understand better. Add
this to `vercel.json`:

```json
{
  "redirects": [
    { "source": "/docs/deployment-methods/", "destination": "/deploy/", "permanent": true }
  ]
}
```
