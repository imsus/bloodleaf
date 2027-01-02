+++
title = "Cloudflare"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = "BLOODLEAF_VERSION=1.0.0"
file = "content/start.md"
has = "BLOODLEAF_VERSION=1.0.0"

[extra]
description = "Publish your site on the network of Cloudflare, again on each push."
search_title = "Publish a static site on Cloudflare"
+++

## Introduction

Cloudflare builds your site each time you push to GitHub or GitLab, and serves it from places all over the world. It has two
products for this: Pages and Workers. Cloudflare
[advises Workers for new sites](https://developers.cloudflare.com/pages/), so this page starts with that. If you already use
Pages, go to [Using Cloudflare Pages](#using-cloudflare-pages).

## 1. Adding the configuration

Cloudflare has to know which folder to publish. Create `wrangler.jsonc` next to `site.toml`:

```json
{
  "name": "pond",
  "compatibility_date": "2026-12-29",
  "assets": {
    "directory": "./public",
    "not_found_handling": "404-page"
  }
}
```

Choose your own `name`, and remember it for the next step. With `404-page`, visitors see your
[page for missing addresses](pages.md#the-page-for-missing-addresses). Commit the file and push it.

## 2. Connecting your repository

In the dashboard of Cloudflare, open **Workers & Pages** and choose **Create application**. Connect GitHub or GitLab, and select your
repository. Use the `name` from `wrangler.jsonc` for the project too, because the build fails when they differ.

As the **Build command**, fill in:

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | BLOODLEAF_VERSION=1.0.0 sh && ~/.local/bin/bloodleaf build
```

Leave the **Deploy command** as it is, and choose **Save and Deploy**.

Fill in the version that `bloodleaf --version` shows, so that your site looks the same on Cloudflare as on your own computer.

## 3. Setting the address

After the first build, Cloudflare shows the address of your site. Put it in `site.toml`, above the first line that starts with `[`,
and push:

```toml
address = "https://pond.me.workers.dev"
```

From now on, each push to your main branch publishes the site. A push to another branch gives a preview with its own address.

## Using your own domain

If your domain is at Cloudflare, add it to `wrangler.jsonc`:

```json
{
  "name": "pond",
  "compatibility_date": "2026-12-29",
  "routes": [{ "pattern": "pond.example", "custom_domain": true }],
  "assets": {
    "directory": "./public",
    "not_found_handling": "404-page"
  }
}
```

Change `address` in `site.toml` to the domain as well, and push both.

## Using Cloudflare Pages

Pages needs no `wrangler.jsonc`. Choose **Workers & Pages**, **Create application**, and continue to Pages to import your repository. Then
fill in these fields:

| Field | Value |
| --- | --- |
| Framework preset | None |
| Build command | The same as [above](#2-connecting-your-repository) |
| Build output directory | `public` |

## When visitors see an old file

By default, browsers ask Cloudflare each time if a file is still the same, so a new version of your site shows at once. This
changes when you tell Cloudflare to keep files, with a `Cache-Control` line in `static/_headers` or with a Cache Rule for your
domain. For images, stylesheets and scripts that your pages link to, that is fine:
[their links change](files.md#replacing-a-file) when you replace them. For example, this lets browsers keep one film for a day:

```text
/film.mp4
  Cache-Control: public, max-age=86400
```

Don't do this for pages, or for [files that only a stylesheet or a script uses](files.md#files-in-a-stylesheet), because their
address stays the same. Visitors would see the old one until that time is over.

If visitors already see an old file, remove the rule and publish again. Then open your domain in the dashboard of Cloudflare, go to
**Caching** and **Configuration**, and purge the address of the file. Browsers that have a copy keep it until its time is over.

## Limits

On the free plan, a site can have 20,000 files of at most 25 MB each. Bloodleaf writes one or two files for each page.
