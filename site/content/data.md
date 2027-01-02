+++
title = "Template data"

[extra]
description = "Everything a template can show about the page and the site."
search_title = "Page and site data in templates"
+++

## Introduction

Every template can use two names: `page`, the page that is being made, and `site`, your whole site. This page lists what is in
them. [Displaying values](templates.md#displaying-values) explains how to use them.

## The page

### Title, content and date

These are what most templates need. `page.title` is always there, but a page can be without a date, so check for that first:

```html
<h1>{{ page.title }}</h1>
@isset(page.date)<p>{{ page.date.date('j F Y') }}</p>@endisset
{{ page.content }}
```

| Name | Holds |
| --- | --- |
| `page.title` | The title |
| `page.content` | The text of the page, as HTML |
| `page.date` | The day, such as `2027-01-31`, or nothing |
| `page.draft` | Whether it is a draft |
| `page.extra` | What is under `[extra]` in the page |
| `page.headings` | [Since v0.8.0] The headings, each with `title`, `level` and `url`. See [Table of contents](components.md#contents) |
| `page.tags` | [Since v0.3.0] The [tags](tags.md), each with `title` and `url` |

### Addresses

Use `page.url` for links inside your site. Search engines and other sites need the full address:

```html
@isset(page.address)<link rel="canonical" href="{{ page.address }}">@endisset
```

| Name | Holds |
| --- | --- |
| `page.url` | The address inside the site, such as `/blog/hello/` |
| `page.address` | [Since v0.1.1] The full address, such as `https://pond.example/blog/hello/`, when the site has an [address](settings.md#the-address) |
| `page.path` | The file of the page |
| `page.markdown` | [Since v0.2.0] The address of the [Markdown copy](settings.md#markdown-copies), when there is one |
| `page.feed` | [Since v0.3.0] The address of the [feed](feeds.md), when the page has one |

Always write links from the top of the site, such as `/style.css`. When your site is published in a folder, `build` puts that
folder before them.

### Other pages

An `index.md` can show [the pages in its folder](lists.md#listing-pages), and a post can link to the posts around it:

| Name | Holds |
| --- | --- |
| `page.pages` | On an `index.md`: the pages in its folder and below, newest first, without other index pages |
| `page.pager` | [Since v0.3.0] On a [split list](lists.md#long-lists): `number`, `count`, `previous`, `next`, and `pages` with the `number` and `url` of each part |
| `page.previous`, `page.next` | [Since v0.6.0] The [pages before and after](templates.md#previous-and-next) this one, each with `title`, `url` and `date`, or nothing |
| `page.translations` | [Since v0.13.0] The page in each language that has it, with `language`, `name`, `title`, `url` and `address`. Empty when there is only one |

An `index.md`, the page of a tag and `404.md` have no previous or next page.

## The site

`site` is the same on every page, also in components. This shows the three newest pages of your whole site:

```html
@foreach(site.pages.whereNotNull('date').take(3) as post)
  <a href="{{ post.url }}">{{ post.title }}</a>
@endforeach
```

| Name | Holds |
| --- | --- |
| `site.title`, `site.language` | From [`site.toml`](settings.md) |
| `site.url` | [Since v0.13.0] The home page, such as `/`, or `/id/` in another language |
| `site.address` | [Since v0.1.1] The full address of the site, or nothing |
| `site.extra` | [Your own settings](settings.md#your-own-settings) |
| `site.words` | [Since v0.13.0] The words from `[words]` in `site.toml`, in the language of the page |
| `site.pages` | All pages, newest first |
| `site.tags` | [Since v0.3.0] All tags in alphabetical order, each with `title`, `url` and `pages` |

> [!NOTE]
> On a site with thousands of pages, don't sort `site.pages` in a layout. That sorts all of them again for every
> page.

## The page of a tag

The template `templates/tag.html` has the same names. `page.title` is the tag, and `page.pages` has the pages with that tag.
`page.content` and `page.extra` are empty, because there is no file behind it.

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.3.0]: changelog.md#v0.3.0
[Since v0.6.0]: changelog.md#v0.6.0
[Since v0.8.0]: changelog.md#v0.8.0
[Since v0.13.0]: changelog.md#v0.13.0
