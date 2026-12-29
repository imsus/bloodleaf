+++
title = "Lists of pages"

[extra]
description = "Show the posts of a blog or the pages of a folder, and split long lists."
+++

## Introduction

When your site has more than a few pages, visitors need a way to find them. A list shows all pages in a folder, such as the
posts of a blog. It updates itself: when you add a page, it is in the list after the next build.

To group pages from different folders, use [tags](tags.md). To tell people about new posts, add a [feed](feeds.md).

## Listing pages

An `index.md` can list all pages in its folder. Create `content/blog/index.md` with only a title:

```md
+++
title = "Blog"
+++
```

The template of this page finds the posts in `page.pages`, with the newest first. The template of a new site already shows
them. This is the smallest version:

```html
<ul>
  @foreach(page.pages as post)
  <li><a href="{{ post.url }}">{{ post.title }}</a></li>
  @endforeach
</ul>
```

Pages in folders below it are in the list too. To show only some of them, or in another order, use
[the methods for lists](methods.md#lists).

### Splitting a long list {#long-lists}

[Since v0.3.0] By default, a list has all pages. To show ten at a time, set `per_page` in the `index.md`:

```toml
title = "Blog"
per_page = 10
```

The newest ten stay at `/blog/`. The rest is at `/blog/page/2/`, `/blog/page/3/` and so on, and each part has only its own
pages in `page.pages`.

Visitors now need links between the parts. The template finds them in `page.pager`, which only exists when a list is split:

```html
@isset(page.pager)
  @isset(page.pager.previous)<a href="{{ page.pager.previous }}">Newer</a>@endisset
  Page {{ page.pager.number }} of {{ page.pager.count }}
  @isset(page.pager.next)<a href="{{ page.pager.next }}">Older</a>@endisset
@endisset
```

The text of the `index.md` is on every part. Links in it that don't start with `/` mean something else there, so start them
with `/`, or link to the file of a page.

> **Note:** The parts are made before the template leaves anything out. If your template skips pages without a date, a part can
> show fewer than ten.

[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
