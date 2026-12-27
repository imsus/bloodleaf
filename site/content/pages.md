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

[Since v0.1.1] `content/404.md` is what visitors see at an address that leads nowhere. Lists leave it out.

## Links

[Since v0.1.1] Link to a page by its file, such as `../about.md`. Its address, `/about/`, works too. Write files from `static/` from the
top of the site: `/photo.jpg`.

[Since v0.1.1] A link that leads nowhere stops the build. `dev` shows the page anyway, with a warning, so you can link to a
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
copies = true
unsafe_html = true
```

| Setting | Means |
| --- | --- |
| `title` | Required |
| `language` | `en`, unless you set it |
| `address` | [Since v0.1.1] Where the site will be |
| `[extra]` | Anything you like. Templates read it as `site.extra` |
| `markdown.copies` | [Since v0.2.0] `true` also publishes [each page as Markdown](#markdown-copies) |
| `markdown.unsafe_html` | `true` lets HTML and every kind of link in Markdown through. Without it, readers see HTML as text |

## The address

[Since v0.1.1] Keep writing links from the top of your site, such as `/about/`. With the address above, `build` makes that
`/blog/about/` in the finished pages, and `preview` serves them there too. `dev` leaves the folder out.

Addresses in stylesheets and scripts aren't changed. Write those without the first `/`, such as
`url(photo.jpg)`.

[Since v0.2.0] With an address, `build` also writes `sitemap.xml`, the list of your pages for search engines. If
you put your own in `static/`, that one is used. To tell search engines about it, add this line to
`robots.txt` at the top of your host:

```text
Sitemap: https://example.com/sitemap.xml
```

## Markdown copies

[Since v0.2.0] AI agents read Markdown more easily than HTML. With `copies = true` under `[markdown]`, each page is
also published as Markdown, at its address with `index.md` after it: `/blog/hello/index.md`. New sites start
with this on.

A copy starts with the title and the full address, then has the Markdown you wrote. It doesn't have what a
template adds, such as a list of posts, and a page without text of its own has no copy. Links to other pages
become full addresses when the site has an `address`. Links in HTML tags stay as you wrote them.

So that agents can find the copy, put this in the `<head>` of your layout:

```html
@isset(page.markdown)<link rel="alternate" type="text/markdown" href="{{ page.markdown }}">@endisset
```

Some agents ask for Markdown at the page's own address, with `Accept: text/markdown`. Only your host can answer
that. GitHub Pages can't.

[Since v0.1.1]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.2.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
