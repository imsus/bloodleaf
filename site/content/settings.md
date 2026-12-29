+++
title = "Site settings"

[extra]
description = "Everything you can set for the whole site, in site.toml."
+++

## All settings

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
| `tags.per_page` | [Since v0.3.0] How many pages the page of a tag lists. See [Long lists](lists.md#long-lists) |
| `markdown.copies` | [Since v0.2.0] `true` also publishes [each page as Markdown](#markdown-copies) |
| `markdown.highlight` | [Since v0.4.0] `true` prepares code blocks for [colours](#colours-in-code) |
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

## Colours in code

[Since v0.4.0] A code block that names its language can have colours. Turn this on in `site.toml`:

```toml
[markdown]
highlight = true
```

Name the language right after the three backticks that open the block, such as `toml`. Bloodleaf puts the names of
classes on the parts while it builds, so readers need no script. Your CSS gives them their colours. New sites start
with both. For an existing site, add something like this to your CSS:

```text
.code-comment { color: #6b5f5d; }
.code-keyword, .code-removed { color: #a3182b; }
.code-string, .code-added { color: #2f6a2b; }
.code-constant { color: #8a4b00; }
.code-name { color: #2a5a92; }
```

| Class | For |
| --- | --- |
| `code-comment` | Comments |
| `code-keyword` | Words of the language, such as `return`, and the names of HTML tags |
| `code-string` | Texts in quotes |
| `code-constant` | Numbers, `true`, `null`, and `{{ ... }}` in a template |
| `code-name` | Settings, functions, types and attributes |
| `code-added`, `code-removed` | Lines in a diff |

It knows Blood, C, C++, diff, HTML, JavaScript, JSON, Kotlin, Objective-C, Python, Rust, shell, SQL, SVG, Swift, TOML,
TypeScript, XML and YAML. Other blocks, such as CSS, stay without colours. Feeds and Markdown copies have none, because
your CSS isn't there.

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
[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.4.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
