+++
title = "Pages and settings"

[[evidence]]
claim = "the newest 20 pages"
file = "../feed.blood"
has = "FEED_LENGTH: u64 = 20"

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
| `date` | Lists show the newest first. It can have [a time](#dates-with-a-time). A page with a date in the future is published too, so use `draft` to hold it back |
| `template` | `post` uses `templates/post.html`. Without it, `templates/page.html` |
| `slug` | Another last part for the address |
| `draft` | `true` leaves the page out, unless you add `--drafts` |
| `tags` | [Since v0.3.0] A list such as `["Garden", "Winter birds"]`. See [Tags](#tags) |
| `aliases` | [Since v0.5.0] Old addresses that send people on to this page. See [Old addresses](#old-addresses) |
| `per_page` | [Since v0.3.0] On an `index.md`: how many pages to list before the list goes on at another address. See [Long lists](#long-lists) |
| `feed` | [Since v0.3.0] On an `index.md`: what its feed is about. See [Feeds](#feeds) |
| `[[evidence]]` | [Since v0.4.0] Where the page has its facts from. See [Evidence](evidence.md) |
| `[extra]` | Anything you like. Templates read it as `page.extra` |

[Since v0.5.0] A page can also end in `.markdown`, with the same address. Links name the file as it is, such as
`[x](other.markdown)`.

[Since v0.1.1] `content/404.md` is what visitors see at an address that leads nowhere. Lists leave it out.

## Settings in YAML

[Since v0.4.0] A page can also have its settings in YAML, between two `---` lines. Many existing sites do:

```md
---
title: Hello
date: 2027-01-31
tags: [Garden, Winter birds]
extra:
  description: My first post.
---

Text in **Markdown**.
```

The settings are the same, and each page can choose. `site.toml` and `promises.toml` are always TOML. YAML has some
surprises:

- **Quotes** are needed around a text with `: ` in it, around a number that is meant as text, such as
  `title: "1984"`, and around a text that starts with a character such as `@`, `[`, `*` or `&`.
- **` #` starts a comment.** `title: Jerry's #1` is only "Jerry's". Put it in quotes, and it is all there.
- **`yes` and `no` are texts.** Write `draft: true`.
- A setting with nothing after it counts as not there.

When you move a site, Bloodleaf reports every setting that it doesn't know, such as `layout` or `author`. Remove those,
or move them under `extra`. It also reports [code that only the old generator understood](#leftover-code).

## Tags

[Since v0.3.0] Tags group pages that belong together:

```toml
tags = ["Garden", "Winter birds"]
```

Add `templates/tag.html`, and each tag gets a page, such as `/tags/winter-birds/`. There, `page.title` is the tag, and
`page.pages` has the pages with it, newest first:

```html
<h1>{{ page.title }}</h1>
@foreach(page.pages as post)
  <a href="{{ post.url }}">{{ post.title }}</a>
@endforeach
```

To show the tags of a page, put this in its template:

```html
@foreach(page.tags as tag)
  <a href="{{ tag.url }}">{{ tag.title }}</a>
@endforeach
```

For a page with all tags, make `content/tags/index.md` with a template that goes through `site.tags`.

Write a tag the same way everywhere: `Garden` and `garden` together stop the build. A tag can have letters, digits,
spaces, `-`, `_` and `.`, so write `cpp` for C++. Drafts don't count.

## Long lists

[Since v0.3.0] An `index.md` lists the pages in its folder. To split a long list, say how many go on one page:

```toml
title = "Blog"
per_page = 10
```

`/blog/` keeps the newest ten, and the list goes on at `/blog/page/2/`, `/blog/page/3/` and so on. In each part,
`page.pages` has only its own pages. Put links to the other parts in the template:

```html
@isset(page.pager)
  @isset(page.pager.previous)<a href="{{ page.pager.previous }}">Newer</a>@endisset
  Page {{ page.pager.number }} of {{ page.pager.count }}
  @isset(page.pager.next)<a href="{{ page.pager.next }}">Older</a>@endisset
@endisset
```

The text of the `index.md` is on every part. Links in it that don't start with `/` mean something else on the other
parts, so start them with `/`, or link to the file of a page.

The parts are made before the template leaves anything out. If it skips pages without a date, a part can show
fewer than ten.

To split the pages of tags as well, add this to `site.toml`:

```toml
[tags]
per_page = 10
```

## Feeds

[Since v0.3.0] With a feed, people can follow your posts in a feed reader. Say what it is about in the `index.md` of
the list:

```toml
title = "Blog"
feed = "What I see at the pond, about once a month."
```

This publishes `/blog/feed.xml` in the RSS format. It has the newest 20 pages of the list that have a date, each
with its whole text. The site needs an [`address`](#the-address).

So that feed readers find it, put its address in the `<head>` of your layout:

```html
<link rel="alternate" type="application/rss+xml" title="Blog" href="/blog/feed.xml">
```

In the template of the `index.md` itself, `page.feed` has this address.

A post whose date has [a time](#dates-with-a-time) counts as published at that moment. Without one, it is midnight GMT,
and readers in America can show the day before.
When a post gets another address, feed readers show it as new.

## Links

[Since v0.1.1] Link to a page by its file, such as `../about.md`. Its address, `/about/`, works too. Write files from `static/` from the
top of the site: `/photo.jpg`.

[Since v0.1.1] A link that leads nowhere stops the build. `dev` shows the page anyway, with a warning, so you can link to a
page before you write it. Links that start with `https://` aren't
checked, also when they lead to your own site.

[Since v0.6.0] The part of a link after `#` is checked too. See [Links to a heading](#links-to-a-heading).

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
| `tags.per_page` | [Since v0.3.0] How many pages the page of a tag lists. See [Long lists](#long-lists) |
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

## Old addresses

[Since v0.5.0] When a page gets another address, links to the old one stop working. List the old addresses, and
Bloodleaf makes a tiny page at each of them that sends people on:

```toml
title = "Deployment"
aliases = ["/docs/deployment-methods/", "/deploy.html"]
```

An old address starts with `/` and ends with `/` or `.html`. When a page or file still uses it, the build stops. A draft
has no old addresses until you publish it.

Lists, the sitemap and [promises](promises.md) leave these tiny pages out. They have two limits:

- The part after `#` gets lost, so `/old/#install` leads to the top of the new page.
- Some programs don't follow them, because only a host can really say that a page has moved. If yours reads a file for
  that, such as `_redirects`, put the file in `static/`.

## Dates with a time

[Since v0.5.0] A date can have a time, which puts posts of the same day in the right order, newest first. A post without
a time comes after those with one.

- **In TOML:** `date = 2027-01-31T10:00:00+07:00`, without quotes
- **In YAML:** `date: 2027-01-31 10:00 +0700`

You can leave out the time zone. The time then counts as GMT.

The day always stays as you wrote it, wherever the site is built. So `page.date` is the day alone, such as `2027-01-31`.
Only the order and [the feed](#feeds) use the time.

## Links to a heading

Each heading has a name made from its text, so `## Installing on a Mac` is at `#installing-on-a-mac`. When the text
changes, the name does too, and links to it lead to the top of the page.

[Since v0.5.0] A heading can have a name of its own, which stays:

```markdown
## Installing on a Mac {#install}
```

Readers don't see it. It comes last in the heading, after a space, and has letters, digits, `-`, `_` and `.`. It also
helps when a heading has no name, because names from the text only keep the letters `a` to `z` and digits. A name that
something else on the page has too stops the build.

[Since v0.6.0] A link such as `start.md#install` stops the build when nothing on that page has the name `install`. An
`id` in a template or in your own HTML counts too, and so does a link inside a page. Capitals matter, as in browsers.
Bloodleaf can't see names that a script adds later, so give such a place an `id` in the template.

To show `{#install}` in a heading, put it between backticks, or write `\{#install}`.

## HTML in a page

Without `unsafe_html = true`, readers see HTML in Markdown as text. [Since v0.5.0] The build stops when a page has a tag
such as `<div>` that would show like that. `dev` shows the page anyway, with a warning. Names that aren't HTML, such as
`<name>`, are fine.

Even with `unsafe_html = true`, some tags always show as text, such as `<script>`, `<style>` and `<iframe>`. So a video
goes in a template. Put its address in the page:

```toml
[extra]
video = "https://www.youtube.com/embed/T1itpPvFWHI"
```

And show it in the template of the page:

```html
@isset(page.extra.video)
  <iframe src="{{ page.extra.video }}" title="Video" allowfullscreen></iframe>
@endisset
```

## Leftover code

[Since v0.5.0] Pages from another site generator can have code that only that generator understands. Readers would see
it, so the build stops, and `dev` shows a warning:

- `{% include … %}` and `{{ site.title }}`, in Jekyll, Hugo and others
- `{: .note }`, and `{.class}` at the end of a heading

Each kind is reported once for a page, with how many there are.

To show such code to readers, put it between backticks or in a code block. Without those, write `\{{` and `\{%`.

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
[Since v0.5.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.6.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
