+++
title = "Bloodleaf and Hugo"

[extra]
description = "What Bloodleaf and Hugo do with the same mistakes, which one is faster, and when Hugo is the better choice."
search_title = "Bloodleaf vs Hugo: which one fits your site"
+++

## Introduction

Bloodleaf and Hugo both turn Markdown into plain HTML, and both are one program without other things to install. Hugo does much more.
Bloodleaf does less, and checks more of it: it stops at mistakes that Hugo publishes, and shows what an edit changes on your site.

We make Bloodleaf, so we tested both instead of asking you to believe us. The tests are from January 2, 2027, with Hugo 0.174.0 and its
default settings.

## When Hugo is the better choice

Choose Hugo if you need one of these, because Bloodleaf doesn't have them:

- **A ready-made theme.** Hugo has hundreds. In Bloodleaf, you start from one plain site and write your own templates.
- **Windows, or a Mac with an Intel processor.** Bloodleaf runs on Linux, and on a Mac with Apple silicon.
- **Changing images, Sass, Tailwind or TypeScript** while your site is built. Bloodleaf copies files as they are.
- **Footnotes or math** in Markdown.
- **Pages made from data**, such as one page for each line in a CSV file.
- **A tool with a long history.** Hugo has over 90,000 stars on GitHub, and many people who can answer your question. Bloodleaf is
  new, and few people use it.

## When Bloodleaf is the better choice

Bloodleaf fits a blog, documentation or a small website, when:

- you edit it with [AI agents](agents.md), and want to see what they did before it is online
- you want a broken link or a typo to stop the build, without setting that up
- you like to write your own HTML, and want [templates](templates.md) that are close to it

## The same mistakes in both

We made ten mistakes, one at a time, in the same small site. This is what you find out when you build it:

| Mistake | Hugo | Bloodleaf |
| --- | --- | --- |
| A link to a page that isn't there | Published | Stops |
| A link to a heading that isn't there | Published | Stops |
| An image that isn't there | Published | Stops |
| A broken link in a template | Published | Stops |
| A typo in a setting of a page, such as `drfat: true` | Published | Stops |
| A typo in the name of your own setting, in a template | Published, with nothing in that place | Stops |
| HTML in Markdown, when it isn't allowed | Published without the tags, with a warning | Stops |
| `<script>` in Markdown, when it isn't allowed | Published without the script, with a warning | Stops |
| A typo in a built-in name, such as `.Titel` | Stops | Stops |
| A broken link with `relref`, which only Hugo has | Stops | - |

For example, this is what Bloodleaf says about that typo in a template:

```text
templates/page.html:2:18: there is no `descripton` in this (on the page content/about.md and 1 more) [template-name]
  fix: did you mean `description`?
```

Hugo can be stricter than this. If you write your links with `relref`, it stops when a page is missing. You can also write a
[link render hook](https://gohugo.io/render-hooks/links/) that checks each link, or run a separate link checker on the finished site.
In Bloodleaf, you don't have to set anything up.

## Seeing what an edit changes

A change to one template can change every page. To see what your work does to the finished site, run `bloodleaf diff`. It compares
the pages with those of your last commit, and names the file behind each change. [Reviewing changes](review.md) has examples.

Hugo has no command for this. You can build the site twice and compare the two folders yourself.

## Speed

Both are fast. With 1,000 posts, we measured these times in seconds, with Hugo 0.173.2 on a Mac with an M2:

| | Bloodleaf | Hugo |
| --- | --- | --- |
| A new site | 0.18 | 0.20 |
| After one edit | 0.11 | 0.17 |

You won't notice this difference, so don't choose by speed. [The whole benchmark](https://github.com/imsus/bloodleaf/blob/main/docs/BENCHMARK.md)
has the limits of this test, and a script to do it again.

## Moving from Hugo

Most of your Markdown can stay as it is, with settings in TOML or YAML. The templates are what you write again, because Bloodleaf
doesn't read those of Hugo. Shortcodes such as `{{< figure >}}` need another way too, and `bloodleaf check` shows where they are.

Start with [Moving to Bloodleaf](migrate.md). If something on this page is wrong or out of date,
[tell us](https://github.com/imsus/bloodleaf/issues), and we will correct it.
