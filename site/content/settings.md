+++
title = "Configuration"

[extra]
description = "The settings of your whole site, in site.toml."
search_title = "Configuration in site.toml"
+++

## Introduction

The settings of your site are in one file, `site.toml`, next to the folders `content/` and `templates/`. Only `title` is
required, so the smallest configuration is a single line:

```toml
title = "Pond Press"
```

The file is written in [TOML](https://toml.io). When a setting doesn't exist or has a wrong value, Bloodleaf tells you so,
with the line it is on.

## Title and language

The title is the name of your site, and templates can show it as `site.title`. The language tells browsers and screen readers
how to treat your texts. By default it is `en`, for English:

```toml
title = "Pond Press"
language = "nl"
```

## The address

[Since v0.1.1] Once you know where your site will be, set its full address:

```toml
address = "https://pond.example"
```

Bloodleaf needs it for everything that has to work outside your site, such as [feeds](feeds.md).
[Since v0.2.0] With an address, `build` also writes `sitemap.xml`, a list of your pages for search engines.

### Publishing in a folder

Sometimes a site isn't at the top of its address. On GitHub Pages, for example, it is often in a folder with the name of the
repository:

```toml
address = "https://me.github.io/blog"
```

You don't have to change your links. Keep writing them from the top of your site, such as `/about/`, and `build` turns that
into `/blog/about/`. The `preview` command shows the site in its folder too, while `dev` leaves the folder out.

> [!NOTE]
> Bloodleaf doesn't change addresses inside stylesheets and scripts. See
> [Files in stylesheets](files.md#in-stylesheets-and-scripts).

### Telling search engines about the sitemap

Search engines look for the address of your sitemap in `robots.txt`. Create `static/robots.txt` with this line:

```text
Sitemap: https://pond.example/sitemap.xml
```

This file only works at the top of a host. If your site is in a folder, it belongs to the site at the top. To write the
sitemap yourself, put your own `sitemap.xml` in `static/`, and Bloodleaf uses that one.

### Leaving a page out of the sitemap

[Since v1.1.0] Some pages aren't useful in search results, such as a page with all your texts on it or a page that only says
"Thank you". To leave one out of the sitemap, set this at the top of the page:

```toml
sitemap = false
```

The page is still on your site, and a search engine can still find it through a link. To keep it out of the results too, add
`<meta name="robots" content="noindex">` to its `<head>`.

## Your own settings

Anything that is only for your templates goes under `[extra]`. You can choose the names, and use texts, numbers, lists and
tables:

```toml
[extra]
author = "Ann"

[[extra.menu]]
name = "Home"
url = "/"

[[extra.menu]]
name = "Blog"
url = "/blog/"
```

Templates read them as `site.extra`. This is how the menu of a new site works:

```html
@foreach(site.extra.menu as item)
  <a href="{{ item.url }}">{{ item.name }}</a>
@endforeach
```

## Markdown

The settings under `[markdown]` decide what Bloodleaf does with the text of your pages. A new site has the first two turned
on:

```toml
[markdown]
copies = true
highlight = true
unsafe_html = false
```

### Markdown copies

[Since v0.2.0] With `copies`, each page is also published as Markdown, which AI agents read more easily than HTML. The copy
is at the address of the page with `index.md` after it, such as `/blog/hello/index.md`.

A copy has the title, the full address and the Markdown that you wrote. Links to other pages become full addresses when your
site has an `address`. The copy doesn't have what a template adds, such as a list of posts, so a page without text of its own
has none.

So that agents can find the copy, link to it in the `<head>` of your layout. New sites already do:

```html
@isset(page.markdown)<link rel="alternate" type="text/markdown" href="{{ page.markdown }}">@endisset
```

### Colours in code

[Since v0.4.0] With `highlight`, code blocks that name their language are prepared for colours. Bloodleaf marks the parts
of the code, and your stylesheet gives them their colours. [Writing Markdown](markdown.md#code-blocks) shows how.

### Drawing diagrams

[Since v0.12.0] With `diagrams = true`, code blocks in the language `mermaid` become drawings. This is off at first, because your site may
already have a script for them. [Diagrams](markdown.md#diagrams) shows how to write one.

### Allowing HTML

By default, HTML in your Markdown shows up as text. This keeps a site safe when others write for it. If you trust everyone
who writes pages, turn HTML on with `unsafe_html = true`. [HTML in Markdown](markdown.md#html) explains what is allowed then.

## All settings

| Setting | Means |
| --- | --- |
| `title` | The name of the site. Required |
| `language` | The language of the site. `en`, unless you set it |
| `address` | [Since v0.1.1] The full address of the site |
| `[extra]` | Your own settings |
| `[languages]` | [Since v0.13.0] The other languages of the site. See [Languages](languages.md) |
| `[words]` | [Since v0.13.0] Words in your templates that can be translated. See [Translating your templates](languages.md#translating-your-templates) |
| `tags.per_page` | [Since v0.3.0] How many pages the page of a tag lists. See [Splitting the pages of tags](tags.md#splitting-the-pages-of-tags) |
| `markdown.copies` | [Since v0.2.0] `true` also publishes each page as Markdown |
| `markdown.highlight` | [Since v0.4.0] `true` prepares code blocks for colours |
| `markdown.diagrams` | [Since v0.12.0] `true` draws code blocks in the language `mermaid`. See [Diagrams](markdown.md#diagrams) |
| `dates` | [Since v0.13.0] The names of months and days. See [Dates](methods.md#dates) |
| `markdown.notes` | [Since v0.12.0] The words above notes. See [Changing the words](markdown.md#changing-the-words) |
| `markdown.unsafe_html` | `true` allows HTML and every kind of link in Markdown |

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.3.0]: changelog.md#v0.3.0
[Since v0.4.0]: changelog.md#v0.4.0
[Since v0.12.0]: changelog.md#v0.12.0
[Since v0.13.0]: changelog.md#v0.13.0
[Since v1.1.0]: changelog.md#v1.1.0
