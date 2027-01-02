+++
title = "Moving from Jekyll"

[extra]
description = "Copy your posts from Jekyll with a script, rewrite the templates, and keep every address."
search_title = "Move a Jekyll blog to Bloodleaf"
+++

## Introduction

A Jekyll site has three parts that move in different ways. A script copies your posts and pages. Images move as they are. The
templates are what you write again, because Bloodleaf doesn't run Liquid or plugins.

We tried the script on two real blogs, and moved one of them completely. If your site uses another generator, read [Moving to Bloodleaf](migrate.md) instead.

## Copying your posts

[Make a new site](start.md#make-a-site) next to the old one, and remove its two example pages. The script needs Python 3, and only
reads your old site. Here that is in the folder `old-blog`:

```sh
bloodleaf new my-blog
rm my-blog/content/about.md my-blog/content/blog/hello.md
curl -fsSLO https://bloodleaf.imsus.dev/jekyll.py
python3 jekyll.py old-blog my-blog/content
```

It never replaces a file, and tells you when it leaves one out. For each post and page, the script:

- takes the date from the name of the file, if the post has none
- makes lists of `tags` and `categories`, and puts your own settings under `extra`
- turns `published: false` and the folder `_drafts` into `draft: true`
- replaces `highlight`, `post_url`, `relative_url` and `site.baseurl` with plain Markdown

### Where your posts go

The address of a page [follows from its file](pages.md#addresses). So when an old address ends in `/`, the script puts the file where
the address stays the same. For example, a post with `permalink: /kitchen/` becomes `content/kitchen.md`.

An address that ends in `.html` can't stay. Such a post goes in `content/blog/`, and its old address becomes an
[alias](pages.md#old-addresses), which sends visitors on:

```yaml
---
title: Hello
date: 2026-05-31
template: post
aliases: ["/2026/05/31/hello.html"]
---
```

## Copying images

Folders with images and other files go in `static/`, under the same name. Links such as `/assets/pond.jpg` then keep working:

```sh
cp -R old-blog/assets my-blog/static/
```

## Fixing what is left

Now let Bloodleaf look at everything:

```sh
cd my-blog
bloodleaf check
```

You see each problem with its file and line. These are the most common ones after a move:

- **`html-blocked`**: there is HTML in a post. If you trust everyone who writes for your site, [allow HTML](markdown.md#html).
- **`html-blocked` for `<iframe>` or `<script>`**: these never work in a post. Put a video or a Gist in
  [a setting and a template](markdown.md#embedding-a-video).
- **`leftover-code`**: a post has Liquid that the script doesn't know, such as `{% include video.html %}`. Write what it stands for.
- **`footnote-unsupported`**: a [footnote](markdown.md#footnotes) has more than one paragraph, or is in a list. Other footnotes work as they are.
- **`link-missing` for `/about/`**: the menu of the new site still has its example pages. Change it under `[[extra.menu]]` in `site.toml`.
- **`link-missing`**: a page or an image isn't there. It may have been missing on your old site too.

## Rewriting the templates

Your new site already has templates that work, so you can change those step by step. `_layouts/` becomes `templates/layouts/`, and
`_includes/` becomes `templates/components/`. For example, this is a list of posts in Jekyll:

```liquid
{% for post in site.posts %}
  <a href="{{ post.url | relative_url }}">{{ post.title }}</a> {{ post.date | date: "%-d %B %Y" }}
{% endfor %}
```

And this is the same list in Bloodleaf:

```html
@foreach(site.pages.whereNotNull('date') as post)
  <a href="{{ post.url }}">{{ post.title }}</a> {{ post.date.date('j F Y') }}
@endforeach
```

This list has every page with a date, in any folder. That matters when your posts aren't in `content/blog/`, because the list on
`/blog/` only has the pages in that folder.

| Jekyll | Bloodleaf |
| --- | --- |
| `{{ content }}` in a layout | [`@yield('main')`](layouts.md) |
| `layout: default` in a layout | [`@extends('layouts.base')`](layouts.md) |
| `{% include card.html %}` | [`<x-card />`](layouts.md#components) |
| `{% if page.image %}` | `@isset(page.extra.image)` |
| `{{ page.author }}` | `{{ page.extra.author }}` |
| `{{ site.description }}` | `{{ site.extra.description }}` |
| `{% seo %}` | [`<x-head :page="page" />`](components.md#head) |

### Compiling Sass

Bloodleaf copies stylesheets as they are. If your theme uses Sass, compile it once and keep the CSS. First remove the two lines with
`---` at the top of the main file:

```sh
npx sass@1.77.8 --load-path=old-blog/_sass old-blog/css/main.scss my-blog/static/main.css
```

Older themes divide with `/`, as in `$spacing-unit / 2`. The newest Sass no longer does that and leaves `30px / 2` in the CSS, which
browsers ignore. That is why this command names an older version.

## Keeping your feed

With the plugin `jekyll-feed`, your feed was at `/feed.xml`. To keep it there, set what it is about in `content/index.md`, and your
[address](settings.md#the-address) in `site.toml`:

```toml
title = "Home"
feed = "What I see at the pond, about once a month."
```

## Checking your addresses

Before you publish, compare the new site with the sitemap of the old one. This lists every address that would be lost:

```sh
bloodleaf build
curl -fsS https://pond.example/sitemap.xml | grep -o '<loc>[^<]*' | sed 's|<loc>https*://[^/]*||' |
  while read -r page; do [ -e "public$page" ] || echo "missing: $page"; done
```

Add a missing address to the `aliases` of the page that replaces it. Then [put your site online](deploy.md).
