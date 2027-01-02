+++
title = "Reviewing changes"

[extra]
description = "See what a change does to the finished site, and find where a text comes from."
search_title = "See what a change does to your site"
+++

## Introduction

A small edit can change more than you expect. One line in a layout is on every page, and a renamed file breaks the links
to it. The `diff` command builds your site before and after a change, and shows the difference as your readers will see
it. That is useful before you publish, and even more so when someone else made the change, or an AI agent.

## Comparing with your last commit

Your site has to be in a Git repository. Change something, and before you commit, run:

```sh
bloodleaf diff
```

This only looks. It doesn't change your files or the site in `public/`.

## Comparing with a branch

To review everything on a branch, name the branch that it will go into. You can also use a tag or a commit:

```sh
bloodleaf diff main
```

## Reading the result

The result starts with a summary. Here, somebody changed one number and removed a page:

```text
Compared with main (0c917ff): 51 changed, 0 added, 1 removed

Look at these first
  /about/ is gone, but 54 pages still link to it: /, /blog/guide-01/, /blog/guide-02/ and 51 more

content/pricing.md:7
  /pricing/
    - The limit is 230 files.
    + The limit is 320 files.
```

**Look at these first** has what is most likely a mistake: pages that are gone, and lost titles and headings. It also
shows when someone removed a [promise](promises.md) or [evidence](evidence.md).

[Since v0.13.0] In a site with [several languages](languages.md), it also names pages that changed while their translation stayed the same, so
that an old price doesn't stay behind:

```text
Look at these first
  changed, but not in Bahasa Indonesia: /menu/
```

This is about changes in the page itself, and only in your main language. When you change a template or correct a
translation, there is nothing to translate.

After that come the changes, each with the file and the line that caused it. The same change on many pages is shown once, with
the number of pages.

> [!NOTE]
> Files in Git LFS always show as changed.

## Finding where a text comes from

[Since v0.2.0] When you see a mistake on a page, it isn't always clear which file to correct. It can be in the page, a
template or `site.toml`. Give `trace` the address of the page and the text:

```sh
bloodleaf trace /blog/hello/ --text "3 March"
```

The first line of the answer is what put the text on the page. The lines below it show where the value came from:

```text
Posted on 3 March
  templates/post.html:9     <p>Posted on {{ page.date.date('j F') }}</p>
  content/blog/hello.md:3   date = 2026-03-03
```

So to correct this date, change line 3 of `content/blog/hello.md`. You can also look for page titles, descriptions, the
text of images and the addresses of links. `trace` can't find what a script adds later.

### Finding the files of a page

Without `--text`, you get every file that the page is made from:

```sh
bloodleaf trace /blog/hello/
```

### Finding the pages of a template

Before you change a template, you may want to know which pages use it:

```sh
bloodleaf trace templates/post.html
```

[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.13.0]: changelog.md#v0.13.0
