+++
title = "Promises"

[extra]
description = "Write rules about the finished site, and the build stops when one is broken."
search_title = "Promises: rules for the finished site"
+++

## Introduction

[Since v0.3.0] Some things on your site must stay as they are: an address that is printed on a poster, or a legal notice
on every page. Write such a rule down as a *promise*. Bloodleaf checks it on every build, and stops when it is broken,
whoever made the change.

## Writing a promise

Promises are in the file `promises.toml`, next to `site.toml`. Each has a name, which you see when it is broken, and at
least one rule. This one keeps three addresses alive:

```toml
[[promise]]
name = "Addresses people have linked to"
must_exist = ["/about/", "/blog/hello/", "/blog/feed.xml"]
```

Add as many promises as you like, each starting with `[[promise]]`.

## When a promise is broken

The build stops, and nothing changes in the finished site. You see the page and the promise:

```text
content/blog/hello.md:12:1: "TODO" is on /blog/hello/, against the promise "No leftovers" [promise-broken]
  fix: change it, or add the page to `except` in promises.toml
```

While you work, `dev` shows the same message and keeps showing the site.

## Available rules {#the-rules}

### Addresses that must exist

`must_exist` lists addresses of pages or files that have to be in the finished site:

```toml
[[promise]]
name = "The menu can be downloaded"
must_exist = ["/downloads/menu.pdf"]
```

### Settings that pages must have

`must_have` lists settings that may not be missing or empty. You can use `title`, `date`, `template`, `tags`, and your own such as
`extra.description`:

```toml
[[promise]]
name = "Every post can be shared"
pages = ["/blog/*"]
must_have = ["date", "extra.description"]
```

### Text that must be there

`must_say` lists texts that readers have to see on the page. Bloodleaf looks in the finished page, so the text can also come from a
template:

```toml
[[promise]]
name = "The legal notice is on every page"
must_say = ["© 2027 Pond Press"]
```

### Text that must not be there

`must_not_say` is the opposite. It also looks in the title of the page, the description and the text of images:

```toml
[[promise]]
name = "No leftovers"
must_not_say = ["Lorem ipsum", "TODO"]
```

> [!NOTE]
> Capital letters count, and line breaks don't. A text is also found inside a longer word. There are no patterns, such
> as "any number".

## Choosing pages {#which-pages}

By default, the rules about settings and text are for all pages. To choose some, use `pages`. The `*` stands for
everything below an address, but not for that address itself:

```toml
[[promise]]
name = "The blog has no leftovers"
pages = ["/blog/", "/blog/*"]
must_not_say = ["TODO"]
```

To leave pages out, use `except`:

```toml
[[promise]]
name = "No leftovers"
must_not_say = ["TODO"]
except = ["/blog/how-i-write/"]
```

If no page is left, the build stops too, because the promise would check nothing.

## Protecting your promises {#when-someone-changes-a-promise}

Whoever breaks a promise can also remove it. So [`diff`](review.md) shows promises that are gone or changed before anything
else:

```text
Look at these first
  a promise is gone: "No leftovers"
```

This makes the change visible, but doesn't prevent it. On GitHub, you can require your own review for `promises.toml`, with a
`CODEOWNERS` file and a rule for the branch.

[Since v0.3.0]: changelog.md#v0.3.0
