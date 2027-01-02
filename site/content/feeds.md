+++
title = "Feeds"

[[evidence]]
claim = "the newest 20 pages"
file = "../src/render/feed.blood"
has = "FEED_LENGTH: u64 = 20"

[extra]
description = "Let people follow your posts in a feed reader."
search_title = "RSS feeds for a static site"
+++

## Introduction

[Since v0.3.0] With a feed, people can follow your posts in a feed reader, and see new ones without visiting your site.
Bloodleaf makes feeds in the RSS format, which every feed reader knows.

## Creating a feed

A feed belongs to a [list of pages](lists.md), such as a blog. Your site needs an [address](settings.md#the-address) first.
Then say in the `index.md` of the list what the feed is about:

```toml
title = "Blog"
feed = "What I see at the pond, about once a month."
```

The feed is at `/blog/feed.xml`. It has the newest 20 pages of the list that have a date, each with its whole
text.

## Helping people find the feed

Feed readers look for a feed in the `<head>` of your pages. On the list itself, `page.feed` has the address of the feed,
and the layout of a new site already uses it. To announce your feed on every page, write the address in your layout:

```html
<link rel="alternate" type="application/rss+xml" title="Blog" href="/blog/feed.xml">
```

## Setting the time of a post

A post with a [time](pages.md#dates-with-a-time) counts as published at that moment. Without one, it is midnight GMT, so
readers in America can see the day before.

> [!NOTE]
> When a post gets another address, feed readers show it as a new post.

[Since v0.3.0]: changelog.md#v0.3.0
