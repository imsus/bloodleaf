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
| `markdown.unsafe_html` | `true` lets HTML and every kind of link in Markdown through, but scripts and styles still show as text. Without it, all HTML does |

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

## Hidden text

[Since v0.2.0] AI agents read text that people can't see. Someone who sends you a page could hide instructions for
them in it. So the build stops at:

- **Invisible characters**, such as a zero-width space, or characters that change the order of a text. Emoji and
  scripts that need some of them, such as Persian, still work.
- **Table cells outside the table**, which HTML leaves out.
- **Lines such as `[//]: # (a note)`** that nothing on the page uses, when you publish Markdown copies.

`dev` shows the page anyway, with a warning. If you need an invisible character, write it so that people see it in
the source: `&#x200B;` in a page or a template, `"\u200B"` in a setting.

With `unsafe_html = true`, you can write comments in Markdown. They stay out of the page and its copy.

This doesn't find text that is hidden with a style or a script, or that is in `static/`. It also can't tell whether
visible text means harm.

## Markdown copies

[Since v0.2.0] AI agents read Markdown more easily than HTML. With `copies = true` under `[markdown]`, each page is
also published as Markdown, at its address with `index.md` after it: `/blog/hello/index.md`. New sites start
with this on.

A copy starts with the title and the full address, then has the Markdown you wrote, without comments. It doesn't have what a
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
