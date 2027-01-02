+++
title = "Authors"

[extra]
description = "Show who wrote a post, and give each author a page of their own."
search_title = "Authors and author pages"
+++

## Introduction

When several people write for your site, visitors may want to know who wrote a post. In Bloodleaf, an author is a page, with a name,
a text and a layout of its own. A post says which page that is. So when Ana gets another role, you change one file, and all her posts
show it.

If you only want to show a name, you don't need this page. Use
[a setting of your own](pages.md#your-own-settings), such as `author = "Ana"`.

## Creating an author

Create a page for the author in `content/authors/`. This is `content/authors/ana.md`:

```md
+++
title = "Ana Putri"
template = "author"

[extra]
role = "Baker"
+++

Ana bakes our bread, and writes about it.
```

The title is the name. Under `[extra]`, you can add anything else that you want to show, such as a photo.

## Naming the author of a post

In the post, set `author` to the address of that page:

```toml
title = "Bread without a machine"
date = 2026-12-02
template = "post"

[extra]
author = "/authors/ana/"
```

## Showing the author

The template of the post looks up the page with that address. After that, it can show everything the page has. This is
`templates/post.html`:

```html
@set(author = site.pages.firstWhere('url', page.extra.author ?? ''))
<h1>{{ page.title }}</h1>
@isset(page.extra.author)
  <p>By <a href="{{ author.url }}">{{ author.title }}</a>, {{ author.extra.role }}</p>
@endisset
{{ page.content }}
```

A post without an author shows no line about it. When a post names an author who has no page, the build stops and says which post
it is:

```text

```

So correct the address in `content/blog/rye.md`, or create the page.

## Listing the posts of an author

The page of an author can show everything they wrote, newest first. This is `templates/author.html`:

```html
<h1>{{ page.title }}</h1>
<p>{{ page.extra.role }}</p>
{{ page.content }}
<ul>
  @foreach(site.pages.where('extra.author', page.url) as post)
    <li><a href="{{ post.url }}">{{ post.title }}</a></li>
  @endforeach
</ul>
```

## Listing all authors

For a page with all authors, create `content/authors/index.md`, and choose a template for it. In that template, `page.pages` has
the pages in the folder. This sorts them by name:

```html
@foreach(page.pages.sortBy('title') as author)
  <a href="{{ author.url }}">{{ author.title }}</a>
@endforeach
```
