+++
title = "Layouts and components"

[extra]
description = "Share a design between pages, and make your own HTML tags."
+++

## Introduction

Most pages of a site share the same frame: a header, a menu and a footer. With a layout, you write that frame once. Components
are for the smaller parts that come back in many places, such as a card or a button. Both are normal
[templates](templates.md).

## Layouts {#layouts-with-sections}

### Defining a layout

A layout is a complete page with holes in it. Each `@yield` is a hole that a page can fill. Save this one as
`templates/layouts/base.html`:

```html
<!doctype html>
<html lang="{{ site.language }}">
<head>
  <title>@yield('title', site.title)</title>
</head>
<body>
  <main>@yield('body')</main>
</body>
</html>
```

The second value of a `@yield` is its default. Here, a page that doesn't give a title gets the title of the site.

### Using a layout

A template names its layout with `@extends`, and fills each hole with a `@section`. This is `templates/post.html`:

```html
@extends('layouts.base')

@section('title', page.title)

@section('body')
  <h1>{{ page.title }}</h1>
  {{ page.content }}
@endsection
```

In `layouts.base`, the dot stands for a folder. A short value such as the title fits on one line. For anything longer, close
the section with `@endsection`.

### Adding to a section

Sometimes a page should add something to the layout instead of replacing it. In the layout, write a section that ends with
`@show`:

```html
@section('footer')
  <p>© Pond Press</p>
@show
```

A template that says nothing about `footer` gets this text. To keep it and add a line, use `@parent`:

```html
@section('footer')
  @parent
  <p>Thanks for reading.</p>
@endsection
```

## Components

A component is a piece of HTML with its own name, which you use like a tag. Save this one as
`templates/components/card.html`:

```html
<div class="card">
  {{ slot }}
</div>
```

The name of the tag is `x-` and the name of the file. Everything you put inside the tag ends up in `slot`:

```html
<x-card>
  <p>We open at nine.</p>
</x-card>
```

### Passing values

A component can ask for values, which are called *props*. List them at the top with `@props`. This card needs a title, and
has a default for its kind:

```html
@props(['title', 'kind' => 'info'])
<div class="card">
  <h2>{{ title }} ({{ kind }})</h2>
  {{ slot }}
</div>
```

To give a text, write it like any other attribute. To give a value, put a `:` before the name:

```html
<x-card title="Opening hours">We open at nine.</x-card>
<x-card :title="page.title" kind="big">We open at nine.</x-card>
```

> **Note:** A component doesn't see `page`. This way, it does the same everywhere. If it needs the page, pass it with
> `:page="page"`, and add `page` to its `@props`.

### Passing more than one piece of HTML

For a second place to put HTML, give it a name with `<x-slot:name>`. This fills a footer:

```html
<x-card title="Opening hours">
  We open at nine.
  <x-slot:footer>Closed on Mondays</x-slot:footer>
</x-card>
```

The component shows it by that name. With `@isset`, cards without a footer work too:

```html
@props(['title'])
<div class="card">
  <h2>{{ title }}</h2>
  {{ slot }}
  @isset(footer)<footer>{{ footer }}</footer>@endisset
</div>
```

### Passing attributes

You may want to give one card an extra class or an `id`. Everything that isn't in `@props` is in `attributes`, so print
that in the tag. With `merge`, the card also keeps its own class:

```html
@props(['title'])
<div {{ attributes.merge(['class' => 'card']) }}>
  <h2>{{ title }}</h2>
</div>
```

Now `<x-card title="Hello" class="wide" id="top" />` gives this:

```html
<div class="card wide" id="top">
  <h2>Hello</h2>
</div>
```

To print only some of them, name those: `{{ attributes.only(['id']) }}`.

### Choosing classes

Use `@class` to add a class only when something is true. Here, the heading gets the class `big` when `kind` is `hero`:

```html
@props(['title', 'kind' => 'info'])
<h2 @class(['big' => kind == 'hero'])>{{ title }}</h2>
```

## The built-in head

[Since v0.12.0] Search engines, and apps that show a preview of a link, read the `<head>` of a page. `<x-head>` writes those
lines for you. You don't have to make a file for it. Put it in the `<head>` of your layout, and pass it the page:

```html
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <x-head :page="page" />
  <link rel="stylesheet" href="/style.css">
</head>
```

It writes the title, the description, the links to the Markdown copy and the feed, and the lines for previews. If your site has
[an address](settings.md), it also writes the full address of the page.

### Adding a description and an image

Set them for the whole site in `site.toml`. A page can have its own under `[extra]`, which then wins:

```toml
[extra]
description = "Fresh bread, every morning."
image = "/shop.jpg"
```

The image is only for previews of a link. It needs the address of your site, because apps want to know the full address of an
image.

### Changing what it writes

To choose the title yourself, pass it. `description` and `image` work the same way:

```html
<x-head :page="page" title="Fresh bread in Bandung" />
```

For anything else, make your own `templates/components/head.html`. Bloodleaf then uses that one instead.

[Since v0.12.0]: changelog.md#v0.12.0
