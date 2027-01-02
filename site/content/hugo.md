+++
title = "Moving from Hugo"

[extra]
description = "Copy your pages from Hugo with a script, rewrite the templates, and keep every address."
search_title = "Move a Hugo site to Bloodleaf"
+++

## Introduction

A Hugo site has three parts that move in different ways. A script copies your pages, with the images next to them. Files in `static/`
move as they are. The templates are what you write again, because Bloodleaf can't use those of Hugo, and has no themes.

We tried the script on three real sites, and compared the addresses with those that Hugo makes. The largest has 2,010 pages, and all of
them kept their address. If you are still choosing, read [Bloodleaf and Hugo](https://bloodleaf.imsus.dev/bloodleaf-vs-hugo/) first.

## Copying your pages

[Make a new site](start.md#make-a-site) next to the old one, and remove its example pages. The script needs Python 3, and the `hugo` that
builds your old site, because it asks Hugo for the address of each page. Here the old site is in the folder `old-site`:

```sh
bloodleaf new my-site
rm -r my-site/content/*
curl -fsSLO https://bloodleaf.imsus.dev/hugo.py
python3 hugo.py old-site my-site
```

It only reads your old site. It never replaces a file, and tells you when it leaves one out. For each page, the script:

- puts the file where its address stays the same, also with `permalinks`, `slug` or `url`
- turns settings in TOML, YAML or JSON into YAML, and puts your own under `extra`
- makes a draft of a page that Hugo wouldn't publish today, because its date is in the future or it has expired
- replaces `ref`, `relref`, `figure` and `highlight` with plain Markdown
- copies the images of a page bundle to the same address in `static/`

For example, with `permalinks` that have the year and the month, a page ends up in `content/2026/05/hello.md`. An address that ends in
`.html` can't stay, so it becomes an [alias](pages.md#old-addresses), which sends visitors on.

### Copying other files

Everything in `static/` keeps its place:

```sh
cp -R old-site/static/ my-site/static/
```

Files in `assets/` are different, because Hugo changes those while it builds. Put the finished files in `static/`. You find them in the
`public/` of your old site.

## Fixing what is left

Now let Bloodleaf look at everything:

```sh
cd my-site
bloodleaf check
```

You see each problem with its file and line. These are the most common ones after a move:

- **`leftover-code`**: a page has a shortcode that the script doesn't know, such as `{{< youtube >}}`. Put a video in
  [a setting and a template](markdown.md#embedding-a-video), and write the others in Markdown.
- **`html-blocked`**: there is HTML in a page. If you trust everyone who writes for your site, [allow HTML](markdown.md#html). Tags such as
  `<iframe>` and `<script>` never work in Markdown, so they belong in a template.
- **`link-missing` for `/about/`**: the menu of the new site still has its example pages. Change it under `[[extra.menu]]` in `site.toml`.
- **`link-missing`**: a page or an image isn't there. Hugo doesn't report this by itself, so the link may have been broken for years.
- **`link-no-heading`**: the page is there, and the heading isn't. Hugo and Bloodleaf don't always give a heading the same name. You can
  [name it yourself](markdown.md#naming-a-heading-yourself).

## Rewriting the templates

Your new site already has templates that work, so you can change those step by step. For example, this is a list of posts in Hugo:

```go-html-template
{{ range where .Site.RegularPages "Section" "blog" }}
  <a href="{{ .RelPermalink }}">{{ .Title }}</a> {{ .Date.Format "2 January 2006" }}
{{ end }}
```

And this is a list of every page with a date in Bloodleaf, in any folder:

```html
@foreach(site.pages.whereNotNull('date') as post)
  <a href="{{ post.url }}">{{ post.title }}</a> {{ post.date.date('j F Y') }}
@endforeach
```

| Hugo | Bloodleaf |
| --- | --- |
| `{{ block "main" . }}` | [`@yield('main')`](layouts.md) |
| `{{ define "main" }}` | [`@section('main')`](layouts.md) |
| `{{ partial "card.html" . }}` | [`<x-card />`](layouts.md#components) |
| `{{ with .Params.image }}` | `@isset(page.extra.image)` |
| `{{ .Content }}` | `{{ page.content }}` |
| `{{ .Params.author }}` | `{{ page.extra.author }}` |
| `{{ .Site.Params.description }}` | `{{ site.extra.description }}` |
| `.TableOfContents` | [`<x-contents :page="page" />`](components.md#contents) |
| `i18n "more"` | [Words in a template](languages.md) |

The list of a folder is its `index.md`, and not `_index.md`. The script renames those.

## Keeping your feed

Hugo's feed for the whole site is at `/index.xml`, and a feed in Bloodleaf is at `/feed.xml`. So readers of your old feed need a redirect
from one to the other, [at your host](deploy.md). To make the new feed, say what it is about in `content/index.md`:

```yaml
feed: What I see at the pond, about once a month.
```

## Checking your addresses

Before you publish, compare the new site with the sitemap of the old one. This lists every address that would be lost:

```sh
bloodleaf build
curl -fsS https://pond.example/sitemap.xml | grep -o '<loc>[^<]*' | sed 's|<loc>https*://[^/]*||' |
  while read -r page; do [ -e "public$page" ] || echo "missing: $page"; done
```

Pages such as `/categories/` may be in this list, because Bloodleaf only makes pages for [tags](tags.md). Add another missing address to the
`aliases` of the page that replaces it. Then [put your site online](deploy.md).
