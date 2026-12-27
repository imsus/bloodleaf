+++
title = "Pages and settings"

[extra]
description = "How Markdown files become pages, and everything you can set."
+++

## A page

`content/blog/hello.md` becomes `/blog/hello/`, and `content/blog/index.md` becomes `/blog/`:

```md
+++
title = "Hello"
date = 2027-01-31
template = "post"

[extra]
description = "My first post."
+++

Text in **Markdown**, with a [link](../about.md).
```

| Setting | Means |
| --- | --- |
| `title` | Required |
| `date` | Lists show the newest first |
| `template` | `post` uses `templates/post.html`. Without it, `templates/page.html` |
| `slug` | Another last part for the address |
| `draft` | `true` leaves the page out, unless you add `--drafts` |
| `[extra]` | Anything you like. Templates read it as `page.extra` |

`content/404.md` is what visitors see at an address that leads nowhere. Lists leave it out.

## Links

Link to a page by its file, `../about.md`, or by its address, `/about/`. Write files from `static/` from the
top of the site: `/photo.jpg`.

A link that leads nowhere stops the build. `dev` shows the page anyway, with a warning, so you can link to a
page before you write it. The part of a link after `#` isn't checked, and neither are links to other sites.

## The site

`site.toml` holds the settings of the whole site:

```toml
title = "My site"
language = "en"
address = "https://me.github.io/blog"

[extra]
author = "Me"

[markdown]
unsafe_html = true
```

| Setting | Means |
| --- | --- |
| `title` | Required |
| `language` | `en`, unless you set it |
| `address` | Where the site will be |
| `[extra]` | Anything you like. Templates read it as `site.extra` |
| `markdown.unsafe_html` | `true` lets HTML and every kind of link in Markdown through. Without it, readers see HTML as text |

## The address

Keep writing links from the top of your site, such as `/about/`. With the address above, `build` makes that
`/blog/about/` in the finished pages, and `preview` serves them there too. `dev` leaves the folder out.

Addresses in stylesheets and scripts aren't changed. Write those without the first `/`, such as
`url(photo.jpg)`.

*From 0.2:* with an address, `build` also writes `sitemap.xml`, the list of your pages for search engines. If
you put your own in `static/`, that one is used. To tell search engines about it, add this line to
`robots.txt` at the top of your host:

```text
Sitemap: https://example.com/sitemap.xml
```
