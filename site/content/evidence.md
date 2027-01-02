+++
title = "Evidence"

[[evidence]]
claim = "the newest 20 pages"
file = "../src/render/feed.blood"
has = "FEED_LENGTH: u64 = 20"

[extra]
description = "Say where a page has its facts from, and find out when they change."
search_title = "Evidence: find facts that are out of date"
+++

## Introduction

[Since v0.4.0] Pages often repeat something from another file, such as a price list or the default setting of a program.
When that file changes, nobody thinks of the page. With *evidence*, you say where a fact comes from. When its source
changes, the build stops and names the sentence that may be wrong now.

This is most useful for documentation that is next to the code it describes.

## Adding evidence

This documentation says that a [feed](feeds.md) has the newest 20 pages. That number comes from a line in the source of
Bloodleaf, so the settings of that page have this:

```toml
[[evidence]]
claim = "the newest 20 pages"
file = "../src/render/feed.blood"
has = "FEED_LENGTH: u64 = 20"
```

- `claim` has words from your page, as readers see them.
- `file` is where the fact comes from. The path starts from the folder of your site, and can lead out of it.
- `has` is what that file must say for your claim to be true.

Add another `[[evidence]]` for each fact. If your page has its settings in YAML, write it like this:

```yaml
evidence:
  - claim: the newest 20 pages
    file: ../src/render/feed.blood
    has: "FEED_LENGTH: u64 = 20"
```

## When a fact changes

When the file no longer has the text, the build stops:

```text
content/feeds.md:7:7: `FEED_LENGTH: u64 = 20` isn't in ../src/render/feed.blood any more, so "the newest 20 pages" may be wrong [evidence-stale]
  fix: look at the file, then correct the page and its evidence
```

The build also stops when the claim is no longer on your page. This way, no evidence stays behind when you remove a sentence.

While you work, `dev` shows these messages and keeps showing the site. It checks again when you change your site, but not
when only the other file changes.

## Choosing what to look for

Evidence only looks for the text in `has`. It doesn't notice other changes in the file, so choose the part that decides
whether your claim is true. Capital letters count, while line breaks and extra spaces don't. Numbers have to match as a
whole, so `4000` isn't found in `40000`.

> [!NOTE]
> Evidence shows that the source still says the same. It can't tell whether your sentence is true.

The file has to be there when the site is built. If it is in another repository, your build server has to fetch both. A
web page can't be evidence, because the same site could then build today and fail tomorrow.

## Reviewing evidence

Whoever breaks evidence can also remove it. So [`diff`](review.md) shows evidence that is gone or changed before anything
else.

[Since v0.4.0]: changelog.md#v0.4.0
