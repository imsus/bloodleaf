+++
title = "Templates"

[extra]
description = "The template language: showing values, conditions, loops and including other templates."
+++

## Introduction

Templates decide how your pages look. They are HTML files with a few additions: `{{ … }}` shows a value, and words that start
with `@` make choices and repeat things. If you know Laravel's Blade, you know most of it already, but there is no PHP.

Templates are in the folder `templates/` and end in `.html`. This is a complete one:

```html
<!doctype html>
<html lang="{{ site.language }}">
<head>
  <title>{{ page.title }}</title>
</head>
<body>
  <h1>{{ page.title }}</h1>
  {{ page.content }}
</body>
</html>
```

Save it as `templates/page.html`, and every page uses it, unless the page [chooses another](pages.md#choosing-a-template).
When you have more than one template, [a layout](layouts.md) keeps the parts that they share in one place.

## Displaying values

To show a value, put it between two curly braces. `page` is the page that is being made, and `site` is your whole site:

```html
<h1>{{ page.title }}</h1>
<p>From {{ site.title }}</p>
```

A dot goes deeper, so `page.extra.author` is the setting `author` under `[extra]` in the page. All names are in
[Template data](data.md). A name that doesn't exist stops the build, so a spelling mistake never becomes an empty space on
your site.

### Values that may be missing

Some values aren't on every page, such as a subtitle that you chose yourself. Say with `??` what to show instead:

```html
<p>{{ page.extra.subtitle ?? 'No subtitle' }}</p>
```

### Choosing between two values

For a small choice, write a condition, a `?`, and the two values with a `:` between them:

```html
<p>{{ page.draft ? 'Draft' : 'Published' }}</p>
```

### Changing a value

Values have methods that change them, which you write after a dot. For example, this shows a date in a way that people like
to read. The page needs a date for it, so [check that first](#checking-whether-a-value-exists):

```html
{{ page.date.date('j F Y') }}
{{-- 31 January 2027 --}}
```

There are more than forty for text, lists and dates, all with an example in [Methods](methods.md). `+` adds two numbers, and
puts two texts together:

```html
<title>{{ page.title + ' - ' + site.title }}</title>
```

### Displaying HTML

Bloodleaf makes every value safe to show. When a title has a `<` in it, readers see that character, and it can't break your
page. `page.content` is already HTML, so it shows up as it should.

To show HTML from one of your own settings, use `{!! … !!}`:

```html
@isset(page.extra.embed){!! page.extra.embed !!}@endisset
```

> **Warning:** Only do this with HTML that you trust, because Bloodleaf no longer makes it safe.

## Conditions

### If

Use `@if` to show something only when a condition is true. `@elseif` and `@else` are optional:

```html
@if(page.draft)
  <p>This is a draft.</p>
@elseif(page.url == '/')
  <p>Welcome!</p>
@else
  <p>Thanks for reading.</p>
@endif
```

You can compare with `==`, `!=`, `<`, `<=`, `>` and `>=`, and combine conditions with `&&`, `||` and `!`. An empty text and
an empty list count as false.

`@unless` is the opposite of `@if`:

```html
@unless(page.url == '/')
  <a href="/">Home</a>
@endunless
```

### Checking whether a value exists

Use `@isset` for something that not every page has, such as a date. Without a date, this shows nothing:

```html
@isset(page.date)
  <time datetime="{{ page.date }}">{{ page.date.date('j F Y') }}</time>
@endisset
```

`@empty` does the opposite. It shows its content when a value is missing or has nothing in it:

```html
@empty(page.tags)
  <p>This post has no tags.</p>
@endempty
```

## Loops

To repeat something for each item in a list, use `@foreach`:

```html
<ul>
  @foreach(page.pages as post)
  <li><a href="{{ post.url }}">{{ post.title }}</a></li>
  @endforeach
</ul>
```

If the list can be empty, use `@forelse` and say what to show then:

```html
@forelse(page.pages as post)
  <p>{{ post.title }}</p>
@empty
  <p>There are no posts yet.</p>
@endforelse
```

### The loop variable

Inside a loop, `loop` tells you where you are. This puts a comma between tags, but not after the last one:

```html
@foreach(page.tags as tag){{ tag.title }}@if(!loop.last), @endif@endforeach
```

| Name | Holds |
| --- | --- |
| `loop.index` | The number of this round, starting at 0 |
| `loop.iteration` | The number of this round, starting at 1 |
| `loop.count` | How many items there are |
| `loop.first`, `loop.last` | Whether this is the first or the last round |

### Skipping items

`@continue` goes on with the next item, and `@break` ends the loop. Both can have a condition. For example, this leaves out
pages without a date:

```html
@foreach(page.pages as post)
  @continue(!post.date)
  <p>{{ post.title }}</p>
@endforeach
```

## Naming a value {#names-of-your-own}

[Since v0.8.0] When you need a value more than once, give it a name with `@set`:

```html
@set(posts = page.pages
    .where('draft', false)
    .sortBy('title'))
<p>{{ posts.count() }} posts</p>
```

As you can see, a long chain of methods can go on in the next line, when that line starts with the dot.

A name lasts until the end of the block it is in, such as an `@if` or a loop. To choose a value inside an `@if`, give it a
name before the `@if` too. The `@set` inside then changes it:

```html
@set(label = 'Read more')
@if(page.url == '/')
  @set(label = 'Start here')
@endif
<p>{{ label }}</p>
```

You can also keep a piece of HTML, with `@endset` at its end:

```html
@set(badge)
  <b>New</b>
@endset
<p>{{ badge }} {{ page.title }}</p>
```

Layouts, components and the templates around an `@include` don't see these names.

## Including a template

To use the same piece of HTML in several templates, put it in a file of its own. This includes `templates/nav.html`:

```html
@include('nav')
```

The other template sees the same values as this one. You can give it more:

```html
@include('nav', ['here' => 'blog'])
```

A dot in the name of a template stands for a folder, so `@include('blog.card')` is `templates/blog/card.html`. For pieces
such as buttons and cards, [components](layouts.md#components) are usually nicer.

## Comments

A comment in a template isn't published, so your readers can't find it in the source of the page:

```html
{{-- Ask Ann about the colours. --}}
```

## Table of contents

[Since v0.12.0] On a long page, a list of its headings helps people find their part. `<x-contents>` makes one with links:

```html
<x-contents :page="page" />
```

It has the headings with `##` and `###`. A page without any gets nothing. To choose other levels, pass numbers, so with a `:`:

```html
<x-contents :page="page" :from="2" :to="4" label="In this recipe" class="contents" />
```

The result is a `<nav>` with one list, without a style. Screen readers read the `label`, which is "On this page" if you don't
give one. To move the smaller headings to the right, use the level in your CSS:

```css
[data-level="3"] { margin-left: 1rem; }
```

### Making the list yourself

[Since v0.8.0] `page.headings` has all headings of the page. Each has a `title`, a `level` and a `url`, where the level of
`## Install` is 2. This puts the larger headings in one line:

```html
<nav>
  @foreach(page.headings.where('level', '<=', 3) as heading)
    <a href="{{ heading.url }}">{{ heading.title }}</a>
  @endforeach
</nav>
```

A heading without any letter from `a` to `z` or digit, such as `## 日本語`, has no `url` until you
[give it a name](markdown.md#naming-a-heading-yourself).

## Previous and next

[Since v0.6.0] To help people read on, link to the posts around this one. In a blog the newest post comes first, so
`page.previous` is the newer one and `page.next` the older one:

```html
@isset(page.previous)
  <a href="{{ page.previous.url }}">Newer: {{ page.previous.title }}</a>
@endisset
@isset(page.next)
  <a href="{{ page.next.url }}">Older: {{ page.next.title }}</a>
@endisset
```

Pages without a date are in the order of their file names, which suits chapters such as `01-start.md`. Only pages in the same
list count, so a post in `blog/` never leads to `about.md`.

### Following your own order

Documentation often follows the order of a menu. Put that order in `site.toml`:

```toml
[extra]
guide = ["/start/", "/pages/", "/deploy/"]
```

Then find this page in the list, and link to the ones beside it:

```html
@foreach(site.extra.guide as url)
  @if(url == page.url && !loop.first)
    <a href="{{ site.extra.guide.take(loop.index).last() }}">Back</a>
  @endif
  @if(url == page.url && !loop.last)
    <a href="{{ site.extra.guide.take(loop.index + 2).last() }}">Next</a>
  @endif
@endforeach
```

## Scripts and styles

A value is safe in text and in an attribute with quotes. In some other places nothing can make it safe, so Bloodleaf refuses
it there and tells you what to do instead.

To use a value in a script, write it with `@json`, without quotes around it:

```html
<script>
  let title = @json(page.title);
</script>
```

These are the other places:

| Place | Do this instead |
| --- | --- |
| `onclick`, `style`, and attributes of Alpine, Vue and htmx that hold code | Put the value in a `data-…` attribute |
| `<a href={{ page.url }}>` | Add quotes |
| A link such as `javascript:…` | Use `http`, `https`, `mailto`, `tel` or a link inside your site |
| `<style>` | Use a class |
| `<!-- … -->` | Use `{{-- … --}}` |

### Displaying curly braces

Some scripts use curly braces themselves. To leave a single one alone, put an `@` before it. This also works for words such as
`@if`:

```html
Hello @{{ name }}, write @@if here.
```

For a larger piece, use `@verbatim`:

```html
@verbatim
  <p>Hello {{ name }}</p>
@endverbatim
```

## Coming from Blade

Most of what you know works the same. These are the differences:

- Names have no `$`, and a dot replaces the arrow. So `$page->title` is `page.title`.
- `@foreach(posts as post)` has no `$` either.
- `@php`, `@for`, `@while`, `@switch`, `@push`, `@stack` and `@once` don't exist. The error says what to use instead.

[Since v0.6.0]: changelog.md#v0.6.0
[Since v0.8.0]: changelog.md#v0.8.0
[Since v0.12.0]: changelog.md#v0.12.0
