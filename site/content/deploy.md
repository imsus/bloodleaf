+++
title = "Deployment"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = "BLOODLEAF_VERSION=1.0.0"
file = "content/start.md"
has = "BLOODLEAF_VERSION=1.0.0"

[extra]
description = "Choose where to publish your site, and prepare it."
search_title = "Deploy a static site"
+++

## Introduction

A finished site is a folder with plain files, so any host for static files can serve it. There is no database, and nothing to
install on the host. This page helps you choose one and shows what they have in common. After that, follow the guide for your host.

## Choosing a host

If your site is on GitHub and you have no wishes yet, start with GitHub Pages. All of these publish your site again on each push,
except your own server:

| Host | Good to know |
| --- | --- |
| [GitHub Pages](github.md) | No other account when you already use GitHub |
| [Cloudflare](cloudflare.md) | Previews for branches. Handy when your domain is there |
| [Netlify](netlify.md) | Previews for pull requests. Also works without Git |
| [Vercel](vercel.md) | Previews for branches |
| [GitLab Pages](gitlab.md) | No other account when you already use GitLab |
| [Your own server](server.md) | You decide everything, and keep it up to date yourself |

## Before you publish

### Looking at the finished site

The `build` command writes the site to `public/`, and `preview` shows it in your browser:

```sh
bloodleaf build
bloodleaf preview
```

When something is wrong, `build` stops and changes nothing. The same happens at your host, so a mistake never replaces the site that
people see.

### Setting the address

[Feeds, the sitemap](settings.md#the-address) and links from other sites need the full address of your site. You often only know it after
the first time you publish. Then add it to `site.toml`, and publish again:

```toml
address = "https://pond.example"
```

## Deploying to another host {#another-host}

If your host isn't in the list, look for these settings. Most hosts that build a site from Git have them:

| Setting | Value |
| --- | --- |
| Framework | None, or "Other" |
| Build command | The command below |
| Output or publish folder | `public` |

The build command first installs Bloodleaf, and then builds the site. Name the version that you use yourself:

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | BLOODLEAF_VERSION=1.0.0 sh && ~/.local/bin/bloodleaf build
```

The host has to build on Linux with glibc 2.34 or newer, such as Ubuntu 22.04.

If your host doesn't build sites, build on your own computer and upload everything in `public/`. You can leave out
`public/.bloodleaf`, which is [only for Bloodleaf](commands.md#build).
