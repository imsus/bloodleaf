+++
title = "Bloodleaf"
template = "home"
+++

## A site in four commands

[Install Bloodleaf](start.md#install) and make a site with a few pages and a blog. While `dev` runs, the page in your
browser reloads when you save a file:

```sh
curl -fsSL https://imsus.github.io/bloodleaf/install.sh | sh
bloodleaf new my-site
cd my-site
bloodleaf dev
```

## Mistakes stop the build

A misspelled name in a template or a link to a missing page never becomes an empty space on your site. You get the
file, the line and often the fix:

```text
$ bloodleaf build
templates/page.html:5:13: there is no `titel` in this (on the page content/about.md and 3 more) [template-name]
  fix: did you mean `title`?
```

## More reasons

- **Large edits stay readable.** The same edit on 400 pages is one entry in `diff`. Lost pages, titles and headings
  come first. [Reviewing changes](review.md) shows how.
- **A failed build changes nothing.** The new site is written beside the old one first, and only then takes its place.
- **Made for people and [AI agents](agents.md).** Every problem has a [code that never changes](errors.md), and `check`, `diff` and
  `build` can print JSON.
- **Nothing strange to learn.** Pages are Markdown, [templates](templates.md) work like Laravel's Blade, and the result
  goes on any host for static files.

Bloodleaf is young, so things can still change. The
[roadmap](https://github.com/imsus/bloodleaf/blob/main/ROADMAP.md) says what comes when.
