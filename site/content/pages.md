+++
title = "Pages"

[extra]
description = "How Markdown files become pages, and the settings each page can have."
search_title = "Markdown pages and their settings"
+++

## Introduction

Every page of your site is a Markdown file in `content/`. The place of the file decides the address of the page, and a few
settings at the top give its title and date, for example. To add a page, you add a file, so there is nothing to register
anywhere.

## Creating pages {#a-page}

A page starts with its settings, between two lines with `+++`. After that comes the text. Only the title is required, so this
is a complete page:

```md
+++
title = "About us"
+++

We are a small press at the edge of a **pond**.
```

Save it as `content/about.md`, and it is at `/about/`. Everything you can do in the text is in
[Writing Markdown](markdown.md).

### Addresses

The address of a page is the path of its file, without `content` and without the ending:

| File | Address |
| --- | --- |
| `content/index.md` | `/` |
| `content/about.md` | `/about/` |
| `content/blog/index.md` | `/blog/` |
| `content/blog/hello.md` | `/blog/hello/` |

To give a page another address than its file, set a `slug`. It replaces the last part, so this page in `content/blog/` is at
`/blog/hello-world/`:

```toml
title = "Hello"
slug = "hello-world"
```

An `index.md` takes its address from its folder, so it can't have a `slug`.

### Pages that list other pages

An `index.md` stands for its folder. Its template can show all pages in that folder, which is how a blog works. With the
templates of a new site, this file is enough to list every post in `content/blog/`:

```md
+++
title = "Blog"
+++
```

[Lists of pages](lists.md) shows what else you can do with such a page.

## Page settings

### Dates {#dates-with-a-time}

Give a post a date, and lists show the newest post first:

```toml
title = "Hello"
date = 2027-01-31
```

> [!NOTE]
> A page with a date in the future is published too. To hold it back, make it a [draft](#drafts).

[Since v0.5.0] When you write more than one post on a day, add a time to put them in the right order. A post without a time
comes after those with one:

```toml
date = 2027-01-31T10:00:00+07:00
```

The last part is your time zone. Without it, the time counts as GMT. The time only decides the order of lists and the time in
[feeds](feeds.md). In a template, `page.date` is always the day as you wrote it, such as `2027-01-31`.

### Drafts

To work on a page without publishing it, mark it as a draft:

```toml
title = "A new plan"
draft = true
```

Bloodleaf now leaves the page out everywhere, also in lists. To see your drafts while you write, add `--drafts`:

```sh
bloodleaf dev --drafts
```

### Choosing a template

By default, a page uses `templates/page.html`. To use another template, give its name without the ending. This page uses
`templates/post.html`:

```toml
title = "Hello"
template = "post"
```

### Your own settings

Anything else that a page needs goes under `[extra]`. For example, give a post a description and an author:

```toml
title = "Hello"

[extra]
description = "My first post."
author = "Ann"
```

Templates read these as `page.extra.description` and `page.extra.author`. A setting that Bloodleaf doesn't know, and that
isn't under `[extra]`, stops the build. So a spelling mistake never goes unnoticed.

### Settings in YAML

[Since v0.4.0] You can also write the settings of a page in YAML, between two lines with `---`. Many other site generators do
this, so [Moving to Bloodleaf](migrate.md#settings-in-yaml) has the details:

```md
---
title: About us
---

We are a small press at the edge of a **pond**.
```

## Moving pages {#old-addresses}

[Since v0.5.0] When you rename or move a page, links to its old address stop working. To send those visitors on, list the old
addresses under `aliases`:

```toml
title = "Deployment"
aliases = ["/docs/deployment-methods/", "/deploy.html"]
```

Bloodleaf makes a tiny page at each of them, which leads to the new address. An old address starts with `/`, and ends with
`/` or `.html`. If another page or file already uses it, the build stops.

These tiny pages work on every host, but have two limits. The part of a link after `#` gets lost, so `/old/#install` leads to
the top of the new page. Some programs also don't follow them, because only a host can officially say that a page has moved.
If your host reads a file for that, such as `_redirects`, put it in `static/`.

## The page for missing addresses

[Since v0.1.1] When someone follows a link to a page that doesn't exist, most hosts show `404.html`. Create
`content/404.md` to decide what it says:

```md
+++
title = "This page isn't here"
+++

It may have moved. Go to [the home page](/).
```

Lists and the sitemap leave this page out.

## All settings

| Setting | Means |
| --- | --- |
| `title` | The title of the page. Required |
| `date` | The day, and if you want the time. See [Dates](#dates-with-a-time) |
| `template` | The template of the page. `page`, unless you set it |
| `slug` | Another last part for the address |
| `draft` | `true` leaves the page out, unless you add `--drafts` |
| `tags` | [Since v0.3.0] A list such as `["Garden", "Winter birds"]`. See [Tags](tags.md) |
| `aliases` | [Since v0.5.0] Old addresses that lead to this page. See [Moving pages](#old-addresses) |
| `per_page` | [Since v0.3.0] On an `index.md`: how many pages to list at a time. See [Splitting a long list](lists.md#long-lists) |
| `feed` | [Since v0.3.0] On an `index.md`: what its feed is about. See [Feeds](feeds.md) |
| `sitemap` | [Since v1.1.0] `false` [leaves the page out of the sitemap](settings.md#leaving-a-page-out-of-the-sitemap) |
| `[[evidence]]` | [Since v0.4.0] Where the page has its facts from. See [Evidence](evidence.md) |
| `[extra]` | Your own settings |

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.3.0]: changelog.md#v0.3.0
[Since v0.4.0]: changelog.md#v0.4.0
[Since v0.5.0]: changelog.md#v0.5.0
[Since v1.1.0]: changelog.md#v1.1.0
