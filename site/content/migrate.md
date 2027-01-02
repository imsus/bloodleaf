+++
title = "Moving to Bloodleaf"

[extra]
description = "Bring a site from Jekyll, Hugo or another generator, and keep its addresses."
search_title = "Move a site from Jekyll or Hugo"
+++

## Introduction

If your site already has its pages in Markdown, you can keep most of them as they are. You copy them, and Bloodleaf tells you
file by file what it doesn't understand. The templates are what you write again.

For Jekyll and Hugo, there are scripts that do most of the work. See [Moving from Jekyll](jekyll.md) and
[Moving from Hugo](hugo.md).

## Copying your pages

[Make a new site](start.md#make-a-site), and copy your Markdown files into `content/`. Images and other files go in `static/`.
Then let Bloodleaf look for problems:

```sh
bloodleaf check
```

You get all of them at once, each with a file and a line. [Since v0.5.0] Files that end in `.markdown` work too, and get the
same address as files that end in `.md`.

## Settings in YAML

[Since v0.4.0] Your pages can keep their settings in YAML, between two lines with `---`. Some names may be different, and
settings of your own go under `extra`:

```md
---
title: Hello
date: 2027-01-31 10:00 +0700
tags: [Garden, Winter birds]
extra:
  description: My first post.
---

Text in **Markdown**.
```

The settings are the same as in TOML. However, YAML has a few surprises:

- **Some texts need quotes**: a text with `: ` in it, a number that you mean as text, such as `title: "1984"`, and a text that
  starts with a character such as `@`, `[`, `*` or `&`.
- **` #` starts a comment.** Without quotes, `title: Jerry's #1` is only "Jerry's".
- **`yes` and `no` are texts.** Write `draft: true`.
- **A setting without a value** counts as not there.

The files `site.toml` and `promises.toml` are always TOML.

Settings that Bloodleaf doesn't know, such as `layout` or `author`, are reported. Remove them, or move them under `extra`.
[All settings](pages.md#all-settings) lists the ones it does know.

## Replacing old code

[Since v0.5.0] Your pages may have code that only your old generator understood, such as `{% include video.html %}`,
`{{ site.title }}`, `{: .note }`, or `{.class}` at the end of a heading. Readers would see it as text, so the build stops and
shows you where it is.

Remove it, or do the same in another way:

- For a video, use [a setting and a template](markdown.md#embedding-a-video).
- For a note or a special block, [allow HTML](markdown.md#html) in your Markdown.
- For something that is on every page, use [a template](templates.md).

## Keeping your addresses

[Since v0.5.0] The address of a page [follows from its file](pages.md#addresses), which can differ from what your old site
did. To keep old links working, list the old address in the page:

```yaml
---
title: Hello
aliases: [/2026/05/hello.html]
---
```

Visitors who go to the old address are sent on. [Moving pages](pages.md#old-addresses) explains the limits.

To make sure that no address gets lost, write the important ones down as a [promise](promises.md). The build then stops
when one of them is missing.

[Since v0.4.0]: changelog.md#v0.4.0
[Since v0.5.0]: changelog.md#v0.5.0
