+++
title = "Built-in components"

[extra]
description = "Components for the head of a page, page links and a table of contents, and the CSS that goes with them."
search_title = "Built-in template components"
+++

## Introduction

[Since v0.12.0] Some parts of a page are the same on almost every site, and are easy to get slightly wrong. Bloodleaf brings a component for
some of them. You use them like [your own components](layouts.md#components), without making a file first:

| Component | Makes |
| --- | --- |
| [`<x-head>`](#head) | The title, the description and the preview of a link |
| [`<x-pagination>`](#pagination) | Links between the parts of a long list |
| [`<x-contents>`](#contents) | A list of the headings on a page |
| [`<x-languages>`](languages.md#linking-the-languages) | [Since v0.13.0] A menu with the translations of a page |

They bring the right HTML and no style, so they look like the rest of your site.

## Filling the head {#head}

Search engines, and apps that show a preview of a link, read the `<head>` of a page. `<x-head>` writes those
lines for you. Put it in the `<head>` of your layout, and pass it the page:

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

### Describing the image

[Since v1.1.0] Some apps read a description of the image to people who can't see it. Apps can also show a preview sooner when they
know the size of the image. To give them both, add these next to `image`, with the size in pixels:

```toml
[extra]
image = "/shop.jpg"
image_alt = "A shelf with fresh bread"
image_width = 1200
image_height = 630
```

They belong to the `image` in the same place. So a page with its own image also needs its own description and size.

### Changing what it writes

To choose the title yourself, pass it. `description` and `image` work the same way, and an image can have `alt`, `:width` and `:height`:

```html
<x-head :page="page" title="Fresh bread in Bandung" />
```

For anything else, make your own `templates/components/head.html`. Bloodleaf then uses that one instead.

## Linking the parts of a list {#pagination}

When you [split a long list](lists.md#long-lists), your visitors need links from one part to the next. Put this below the list:

```html
<x-pagination :page="page" />
```

On a list that isn't split, it makes nothing. [Linking the parts](lists.md#linking-the-parts) shows how to choose other words.

## Table of contents {#contents}

On a long page, a list of its headings helps people find their part. `<x-contents>` makes one with links:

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

## Giving them a style

A new site already has CSS for these components. For a site that you have, this is a start. Pass the classes along, as in
`<x-pagination :page="page" class="pages" />`:

```css
.pages ul, .contents ul { padding: 0; list-style: none; }
.pages ul { display: flex; flex-wrap: wrap; gap: 1rem; }
.pages [aria-current] { font-weight: 700; text-decoration: none; }
```

## Using your own instead

To change what a component makes, write your own with the same name. For example, Bloodleaf uses your `templates/components/pagination.html`
instead of the built-in one. This also means that a new version of Bloodleaf never replaces a component that you made.

## Parts for your text

Components only work in templates. For the text of a page, Markdown has parts of its own:

- [Notes](markdown.md#notes) make a tip or a warning stand out.
- [Toggles](markdown.md#toggles) hide a long text until someone asks for it.
- [Diagrams](markdown.md#diagrams) are drawn from a few lines of text.
- [Captions](files.md#adding-a-caption) show a text below an image.

[Since v0.8.0]: changelog.md#v0.8.0
[Since v0.12.0]: changelog.md#v0.12.0
[Since v0.13.0]: changelog.md#v0.13.0
[Since v1.1.0]: changelog.md#v1.1.0
