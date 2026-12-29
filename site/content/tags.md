+++
title = "Tags"

[extra]
description = "Group pages by subject, and give each subject a page of its own."
+++

## Introduction

[Since v0.3.0] Tags group pages that belong together, also when they are in different folders. Each tag can have a page of its
own, where visitors find everything about that subject.

## Adding tags

Add tags to the settings of a page:

```toml
title = "Snow on the pond"
tags = ["Garden", "Winter birds"]
```

A tag can have letters, digits, spaces, `-`, `_` and `.`, so write `cpp` for C++. Use the same spelling everywhere. The build
stops when one page says `Garden` and another says `garden`.

## Creating the pages of tags

Each tag can have a page that lists everything with that tag. Create the template `templates/tag.html`, and Bloodleaf makes
them all, such as `/tags/winter-birds/`. In this template, `page.title` is the tag, and `page.pages` has its pages:

```html
<h1>{{ page.title }}</h1>
@foreach(page.pages as post)
  <a href="{{ post.url }}">{{ post.title }}</a>
@endforeach
```

## Showing the tags of a page

To show the tags below a post, go through `page.tags` in its template. Each tag has a `title` and a `url`:

```html
@foreach(page.tags as tag)
  <a href="{{ tag.url }}">{{ tag.title }}</a>
@endforeach
```

## Listing all tags

For a page with all tags, create `content/tags/index.md`, and choose a template for it. That template finds the tags in
`site.tags`, in alphabetical order. This one also shows how many pages each tag has:

```html
@foreach(site.tags as tag)
  <a href="{{ tag.url }}">{{ tag.title }} ({{ tag.pages.count() }})</a>
@endforeach
```

## Splitting the pages of tags

The pages of tags have no file of their own, so you split them in `site.toml`:

```toml
[tags]
per_page = 10
```

This works like [splitting a long list](lists.md#long-lists), with the same links in the template.

[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
