+++
title = "Pages"

[extra]
description = "How Markdown files become pages, and what you can write in them."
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
| `tags` | [Since v0.3.0] A list such as `["Garden", "Winter birds"]`. See [Tags](lists.md#tags) |
| `aliases` | [Since v0.5.0] Old addresses that send people on to this page. See [Old addresses](#old-addresses) |
| `per_page` | [Since v0.3.0] On an `index.md`: how many pages to list before the list goes on at another address. See [Long lists](lists.md#long-lists) |
| `feed` | [Since v0.3.0] On an `index.md`: what its feed is about. See [Feeds](lists.md#feeds) |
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

## Dates with a time

[Since v0.5.0] A date can have a time, which puts posts of the same day in the right order, newest first. A post without
a time comes after those with one.

- **In TOML:** `date = 2027-01-31T10:00:00+07:00`, without quotes
- **In YAML:** `date: 2027-01-31 10:00 +0700`

You can leave out the time zone. The time then counts as GMT.

The day always stays as you wrote it, wherever the site is built. So `page.date` is the day alone, such as `2027-01-31`.
Only the order and [the feed](lists.md#feeds) use the time.

## Links

[Since v0.1.1] Link to a page by its file, such as `../about.md`. Its address, `/about/`, works too. Write files from `static/` from the
top of the site: `/photo.jpg`.

[Since v0.1.1] A link that leads nowhere stops the build. `dev` shows the page anyway, with a warning, so you can link to a
page before you write it. Links that start with `https://` aren't
checked, also when they lead to your own site.

[Since v0.6.0] The part of a link after `#` is checked too. See [Links to a heading](#links-to-a-heading).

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

Without `unsafe_html = true` in [`site.toml`](settings.md), readers see HTML in Markdown as text. [Since v0.5.0] The build stops when a page has a tag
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

## Hidden text

[Since v0.2.0] AI agents read text that people can't see. Someone who sends you a page could hide instructions for
them in it. So the build stops at:

- **Invisible characters**, such as a zero-width space, or characters that change the order of a text. Emoji and
  scripts that need some of them, such as Persian, still work.
- **Table cells outside the table**, which HTML leaves out.
- **Lines such as `[//]: # (a note)`** that nothing on the page uses, when you publish [Markdown copies](settings.md#markdown-copies).

`dev` shows the page anyway, with a warning. If you need an invisible character, write it so that people see it in
the source: `&#x200B;` in a page or a template, `"\u200B"` in a setting.

With [`unsafe_html = true`](settings.md), you can write comments in Markdown. They stay out of the page and its copy.

This doesn't find text that is hidden with a style or a script, or that is in `static/`. It also can't tell whether
visible text means harm.

## Leftover code

[Since v0.5.0] Pages from another site generator can have code that only that generator understands. Readers would see
it, so the build stops, and `dev` shows a warning:

- `{% include … %}` and `{{ site.title }}`, in Jekyll, Hugo and others
- `{: .note }`, and `{.class}` at the end of a heading

Each kind is reported once for a page, with how many there are.

To show such code to readers, put it between backticks or in a code block. Without those, write `\{{` and `\{%`.

[Since v0.1.1]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.2.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.4.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.5.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.6.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
