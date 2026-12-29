+++
title = "Lists, tags and feeds"

[[evidence]]
claim = "the newest 20 pages"
file = "../feed.blood"
has = "FEED_LENGTH: u64 = 20"

[extra]
description = "Split long lists, group pages with tags, and let people follow your posts."
+++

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

## Feeds

[Since v0.3.0] With a feed, people can follow your posts in a feed reader. Say what it is about in the `index.md` of
the list:

```toml
title = "Blog"
feed = "What I see at the pond, about once a month."
```

This publishes `/blog/feed.xml` in the RSS format. It has the newest 20 pages of the list that have a date, each
with its whole text. The site needs an [`address`](settings.md#the-address).

So that feed readers find it, put its address in the `<head>` of your layout:

```html
<link rel="alternate" type="application/rss+xml" title="Blog" href="/blog/feed.xml">
```

In the template of the `index.md` itself, `page.feed` has this address.

A post whose date has [a time](pages.md#dates-with-a-time) counts as published at that moment. Without one, it is midnight GMT,
and readers in America can show the day before.
When a post gets another address, feed readers show it as new.

[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
