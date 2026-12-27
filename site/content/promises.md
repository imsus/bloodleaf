+++
title = "Promises"

[extra]
description = "Write rules about the finished site, and the build stops when one is broken."
+++

[Since v0.3.0] A promise is a rule about the finished site. Bloodleaf checks it on every build, and stops when it is
broken. Write your promises in `promises.toml`, next to `site.toml`:

```toml
[[promise]]
name = "Addresses people have linked to"
must_exist = ["/about/", "/blog/hello/", "/blog/feed.xml"]

[[promise]]
name = "Every post can be shared"
pages = ["/blog/*"]
must_have = ["date", "extra.description"]

[[promise]]
name = "The legal notice is on every page"
must_say = ["© 2027 Pond Press"]

[[promise]]
name = "No leftovers"
must_not_say = ["Lorem ipsum", "TODO"]
except = ["/blog/how-i-write/"]
```

## The rules

Each promise has a `name` and at least one of these:

| Rule | Checks that |
| --- | --- |
| `must_exist` | These addresses are in the finished site. They can be pages or files |
| `must_have` | These settings are in the file of the page and aren't empty: `title`, `date`, `template`, `tags`, or one of your own, such as `extra.description` |
| `must_say` | Readers see this text on the page |
| `must_not_say` | Readers don't see this text, also not in the page title, the description or the text of an image |

Texts are looked for in the finished page, so a promise also finds what a template adds. Capital letters count, and
line breaks don't. A text is also found inside a longer word. There are no patterns, such as "any number".

## Which pages

The last three rules are about all pages, unless you say which:

- `pages = ["/blog/*"]` is everything below `/blog/`, but not `/blog/` itself. Add `"/blog/"` for that.
- `except = ["/blog/how-i-write/"]` leaves pages out.

A promise that is about no page at all is a mistake, because it would check nothing.

## When one is broken

```text
content/blog/hello.md:12:1: "TODO" is on /blog/hello/, against the promise "No leftovers" [promise-broken]
  fix: change it, or add the page to `except` in promises.toml
```

`bloodleaf dev` shows this too, and keeps showing the site.

## When someone changes a promise

Whoever breaks a promise can also remove it. So [`bloodleaf diff`](commands.md) shows promises that are gone or
changed before anything else:

```text
Look at these first
  a promise is gone: "No leftovers"
```

This makes it visible, but doesn't prevent it. On GitHub, you can make your review required for `promises.toml`
with a `CODEOWNERS` file and a rule for the branch.

[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
