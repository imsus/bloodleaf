+++
title = "Templates"

[extra]
description = "The template language: values, conditions, loops, layouts and components."
+++

Bloodleaf's template language works like Laravel's Blade, without PHP. Templates are `.html` files
in `templates/`. A dot in a name stands for a folder: `layouts.post` is `templates/layouts/post.html`.

## Values

```html
{{ page.title }}                      escaped
{{ page.subtitle ?? 'No subtitle' }}  with a default
{{ page.draft ? 'Draft' : 'Live' }}
{!! page.embed !!}                    not escaped: only for HTML you trust
{{-- a comment, not published --}}
```

- Names have no `$`, and members use a dot: `page.title`, not `$page->title`.
- A name that doesn't exist is an error, not an empty space.
- `+` adds numbers and joins text. Lists are `['a', 'b']`, dicts are `['key' => value]`.
- Write `@@if` or `@{{ x }}` to print these as they are, or `@verbatim` … `@endverbatim`.

| On | Methods |
| --- | --- |
| Text | `upper()` `lower()` `limit(20)` `count()` `contains('x')` `date('j F Y')`, and [more](#text) |
| Lists | `count()` `first()` `last()` `take(5)` `reverse()` `join(', ')` `contains(x)`, and [more](#lists) |
| Dicts | `count()` `contains('key')` |

[Since v0.8.0] A chain can go on in the next line, when that line starts with the dot.

## Names of your own

[Since v0.8.0] `@set` gives a value a name, so you can use it more than once:

```html
@set(posts = page.pages
    .where('draft', false)
    .sortBy('title'))
<p>{{ posts.count() }} posts</p>
```

- A new name lasts until the end of its block, such as an `@if`, a loop or a section. To choose a value in an `@if`,
  use `@set` before it too. Inside, `@set` then changes that name.
- Layouts, components and the templates around an `@include` don't see it.
- Without a value, it keeps a block of HTML: `@set(badge) <b>New</b> @endset`, and later `{{ badge }}`.

## Lists

[Since v0.8.0] These work on every list, and have the names of Laravel's collections. The name in quotes is what to look
at in each item. A dot goes deeper, as in `'extra.author'`.

| Method | Gives |
| --- | --- |
| `where('draft', false)` | The items with that value. Compares too: `where('extra.price', '<', 20)` |
| `whereIn('extra.kind', ['a', 'b'])` | The items with one of these values |
| `whereNotNull('date')` | The items that have a value |
| `firstWhere('url', '/about/')` | The first item with that value, or nothing |
| `skip(5)` | All but the first five |
| `unique()`, `unique('extra.author')` | Each value once |
| `sort()`, `sortBy('title')`, `sortByDesc('title')` | In order. Capitals don't count, and items without a value come last |
| `groupBy('extra.kind')`, `groupBy('date', 'Y')` | A dict with a list for each value. For dates, say [which part](#values) counts |
| `chunk(3)` | Lists of three |
| `pluck('title')` | Only that value of each item, for the items that have it |
| `sum('extra.price')` | The numbers added up |
| `isEmpty()`, `isNotEmpty()` | True or false. For text and dicts too |

An archive by year:

```html
@foreach(page.pages.groupBy('date', 'Y') as year => posts)
  <h2>{{ year }}</h2>
  @foreach(posts as post)<a href="{{ post.url }}">{{ post.title }}</a>@endforeach
@endforeach
```

A name that no item has is an error, so a typing mistake never gives an empty list. What is under `extra` may be missing.

With thousands of pages, don't sort `site.pages` in a layout: that sorts all of them again for every page.

## Text

[Since v0.8.0] These work on every text, and have the names of Laravel's strings. Only `readingTime` is our own.

| Method | Gives |
| --- | --- |
| `replace('a', 'b')` | Every `a` changed into `b` |
| `before('/')`, `after('/')` | What comes before or after the first `/`. Without a `/`, the whole text |
| `startsWith('/blog/')`, `endsWith('.pdf')` | True or false |
| `explode(',')` | A list of the parts between the commas |
| `trim()`, `squish()` | Without spaces around it. `squish` also makes one space of several |
| `title()`, `ucfirst()` | A capital for each word and small letters for the rest, or only a capital for the first letter |
| `slug()` | `My first post!` as `my-first-post`, for an `id` or a class. `é` stays `é` |
| `words(30)` | The first 30 words, with `…` when there are more |
| `wordCount()`, `readingTime()` | How many words, and how many minutes they take: 200 words a minute, rounded up |
| `stripTags()` | Only the text of some HTML, on one line |
| `markdown()` | HTML, made from Markdown |

`page.content` is HTML. `stripTags`, `wordCount` and `readingTime` work on it directly. For the others, take the text out
first:

```html
<meta name="description" content="{{ page.extra.description ?? (page.content ? page.content.stripTags().words(30) : site.title) }}">
<p>{{ page.content.readingTime() }} min read</p>
```

- `??` only helps when there is no value. A page without text, such as a list, has an empty `page.content`, so ask for
  that with `?` and `:` as above.
- `markdown()` is for text in your settings, such as `{{ site.extra.about.markdown() }}`. It gives whole paragraphs, so
  put it in a `<div>` and not in a `<p>`. Write its links from the top, such as `/about/`, not `about.md`.
- Chinese, Japanese and Thai have no spaces between words, so `words`, `wordCount` and `readingTime` don't suit them.
- The address of a tag's page can differ from `slug()`. Use the `url` in `page.tags`.

## Table of contents

[Since v0.8.0] `page.headings` lists the headings in `page.content`, each with `title`, `level` and `url`. `level` is 2 for
`## Install`, and `url` is a link such as `#install`:

```html
<nav>
  @foreach(page.headings.where('level', '<=', 3) as heading)
    <a class="level-{{ heading.level }}" href="{{ heading.url }}">{{ heading.title }}</a>
  @endforeach
</nav>
```

A heading without any letter from `a` to `z` or digit, such as `## 日本語`, has no `url` until you
[give it a name](pages.md#links-to-a-heading): `## 日本語 {#japanese}`.

## What a template can see

A page uses `templates/page.html`, unless it says `template = "post"` for `templates/post.html`.

| Name | Holds |
| --- | --- |
| `page.title`, `page.url`, `page.path`, `page.draft` | From the page and its file |
| `page.address` | [Since v0.1.1] The full address, such as `https://example.com/blog/`, when `site.toml` has an `address` |
| `page.markdown` | [Since v0.2.0] The address of the [Markdown copy](settings.md#markdown-copies), when there is one |
| `page.date` | Text such as `2027-01-31`, or nothing |
| `page.tags` | [Since v0.3.0] The page's [tags](lists.md#tags), each with `title` and `url` |
| `page.content` | The page's Markdown as HTML |
| `page.headings` | [Since v0.8.0] The headings in it, for a [table of contents](#table-of-contents) |
| `page.extra` | What is under `[extra]` in the page |
| `page.pages` | On an `index.md`: the pages in its folder and below, newest first, without other index pages |
| `page.pager` | [Since v0.3.0] For a [split list](lists.md#long-lists): `number`, `count`, `previous`, `next`, and `pages` with the `number` and `url` of each part |
| `page.previous`, `page.next` | [Since v0.6.0] The pages [before and after](#previous-and-next) this one in its list, each with `title`, `url` and `date`, or nothing |
| `page.feed` | [Since v0.3.0] The address of the page's [feed](lists.md#feeds), when it has one |
| `site.title`, `site.language`, `site.extra` | From `site.toml` |
| `site.address` | [Since v0.1.1] From `site.toml`, or nothing |
| `site.pages` | All pages, newest first |
| `site.tags` | [Since v0.3.0] All tags by name, each with `title`, `url` and `pages` |

Write addresses inside the site from its top, such as `/style.css` and `{{ page.url }}`. When the site is
published in a folder, `build` puts that folder before them.

The page of a [tag](lists.md#tags) has the same names. Its `page.content` and `page.extra` are empty, and its
`page.pages` has the pages with that tag.

## Previous and next

[Since v0.6.0] `page.previous` and `page.next` are the pages before and after this one, in the order of `page.pages`.
In a blog the newest post comes first, so `previous` is newer and `next` is older:

```html
@isset(page.previous)<a href="{{ page.previous.url }}">Newer: {{ page.previous.title }}</a>@endisset
@isset(page.next)<a href="{{ page.next.url }}">Older: {{ page.next.title }}</a>@endisset
```

Pages without a date are in the order of their file names, which suits chapters such as `01-start.md`. Only pages with
the same nearest `index.md` count, so a post in `blog/` never leads to `about.md`. An `index.md`, the page of a tag and
`404.md` have neither.

To follow a menu of your own instead, such as `guide = ["/start/", "/pages/"]` under `[extra]` in `site.toml`:

```html
@foreach(site.extra.guide as url)
  @if(url == page.url && !loop.first)<a href="{{ site.extra.guide.take(loop.index).last() }}">Back</a>@endif
  @if(url == page.url && !loop.last)<a href="{{ site.extra.guide.take(loop.index + 2).last() }}">Next</a>@endif
@endforeach
```

## Conditions and loops

```html
@if(page.draft) … @elseif(page.content) … @else … @endif
@unless(page.draft) … @endunless
@isset(page.date) … @endisset
@empty(page.tags) … @endempty

@foreach(posts as post)
  {{ loop.iteration }} of {{ loop.count }}: {{ post.title }}
@endforeach

@forelse(posts as post) … @empty Nothing yet. @endforelse
```

`loop` has `index`, `iteration`, `count`, `first` and `last`. `@break` and `@continue` can take a
condition: `@continue(post.draft)`.

## Layouts with sections

```html
{{-- templates/layouts/base.html --}}
<title>@yield('title', 'My site')</title>
<main>@yield('body')</main>
@section('footer')<p>© Me</p>@show
```

```html
{{-- templates/post.html --}}
@extends('layouts.base')
@section('title', page.title)
@section('body')
  <h1>{{ page.title }}</h1>
@endsection
@section('footer')
  @parent
  <p>Thanks for reading.</p>
@endsection
```

`@include('nav', ['here' => 'blog'])` puts in another template, which sees the same values.

## Components

```html
{{-- templates/components/card.html --}}
@props(['title', 'kind' => 'info'])
<div {{ attributes.merge(['class' => 'card']) }}>
  <h2 @class(['big' => kind == 'hero'])>{{ title }}</h2>
  {{ slot }}
  @isset(footer)<footer>{{ footer }}</footer>@endisset
</div>
```

```html
<x-card :title="page.title" class="wide">
  Any HTML.
  <x-slot:footer>Bye</x-slot:footer>
</x-card>
```

- `:title="page.title"` gives a value, and `title="Hi {{ page.author }}"` gives text.
- A component sees only its props, its slots and what every template sees. It doesn't see `page`
  unless you pass it.
- What isn't in `@props` ends up in `attributes`. `merge` adds classes up, and
  `attributes.only(['href'])` leaves out all but the ones you name.

## What is refused, and why

Escaping makes a value safe in text and in quoted attributes. Elsewhere it is an error:

| Place | Do this |
| --- | --- |
| `<script>` | `let title = @json(page.title);` without quotes around it |
| `onclick`, `style`, and attributes of Alpine, Vue and htmx that hold code | Put it in `data-…` |
| `<a href={{ x }}>` | Add quotes |
| A link such as `javascript:…` | Use `http`, `https`, `mailto`, `tel` or a relative link |
| `<style>` and HTML comments | Use a class, or `{{-- --}}` |

## Not in the language

`@php`, `@for`, `@while`, `@switch`, `@push`, `@stack` and `@once`. The error says what to use instead.

[Since v0.1.1]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.2.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.3.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.6.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.8.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
