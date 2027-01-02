+++
title = "Languages"

[extra]
description = "Publish your site in several languages, with one set of templates."
search_title = "A static site in several languages"
+++

## Introduction

[Since v0.13.0] A site can have pages in more than one language. Each language has a folder of its own, and all of them use the
same templates. Bloodleaf links the translations of a page to each other, and stops the build when a word on a page would be in the
wrong language. For a site in one language, you only need [`language`](settings.md) in `site.toml`.

The examples on this page come from
[a small café](https://github.com/imsus/bloodleaf/tree/main/examples/languages) in English and Indonesian, which you can copy.

## Adding a language

Your site has a main language, which stays where it is. Give every other language a name in `site.toml`, and give the main one a name
too, because your visitors see both in a menu:

```toml
title = "Heron Café"
language = "en"

[languages.en]
name = "English"

[languages.id]
name = "Bahasa Indonesia"
title = "Kafe Bangau"
```

`id` is the code of the language. Other examples are `nl`, `ja` and `pt-BR`. A language without a `title` uses the main one.

Then create a folder with the same code in `content/`, and put its first page there:

```text
content/index.md       /
content/menu.md        /menu/
content/id/index.md    /id/
content/id/menu.md     /id/menu/
```

## Translating a page

To translate a page, copy it to the same place in the folder of the other language, and keep the name of the file. That name is how
Bloodleaf knows that `content/menu.md` and `content/id/menu.md` are the same page.

You can still translate the address. Set a `slug` in the settings of the page:

```toml
title = "Teras kedua"
slug = "teras-kedua"
```

The page `content/id/news/second-terrace.md` is then at `/id/news/teras-kedua/`. Folders keep their name in every language.

You don't have to translate everything. A page that is only there in one language works as usual. Lists, tags and the links to
the previous and next page only have pages in the same language.

## Linking the languages

To let your visitors choose, put `<x-languages>` in your layout:

```html
<x-languages :page="page" label="Languages" class="languages" />
```

This makes a `<nav>` with a list of the languages that have this page, without a style. The current language has `aria-current`, and
screen readers read the `label`. A page without a translation has no menu.

To build the menu yourself, go through `page.translations`. Each one has a `name`, `language`, `title`, `url` and `address`:

```html
@foreach(page.translations as other)
  <a href="{{ other.url }}" lang="{{ other.language }}">{{ other.name }}</a>
@endforeach
```

### Telling search engines

Search engines can show people the page in their own language. If your site has an [address](settings.md#the-address) and uses
[`<x-head>`](components.md#head), the links they need are already there.

## Translating your templates

Your templates have words of their own, such as "Latest news". Put them under `[words]`, and their translations under the language:

```toml
[words]
news = "Latest news"

[languages.id.words]
news = "Kabar terbaru"
```

A template then gets the word in the language of the page:

```html
<h2>{{ site.words.news }}</h2>
```

When a word has no translation, the build stops and names it. The [built-in components](components.md) have a few English words
too, such as "Previous". You can pass them yours:

```html
<x-pagination :page="page" :previous="site.words.newer" :next="site.words.older" />
```

### Linking to the home page

`site.url` is the home page in the language of the page, such as `/id/`. Use it where you would write `/`:

```html
<a href="{{ site.url }}">{{ site.title }}</a>
```

### Translating the menu and other settings

[Your own settings](settings.md#your-own-settings) can be different in each language. What you leave out keeps its main value, and a
list is replaced as a whole. This gives the Indonesian pages a menu of their own:

```toml
[[languages.id.extra.menu]]
name = "Kabar"
url = "/id/news/"
```

## Dates

`{{ page.date.date('j F Y') }}` needs the names of the months. English is built in, and for another language you write them once:

```toml
[languages.id.dates]
months = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
```

If you show days of the week or short names, add `days`, `short_months` or `short_days`. [Dates](methods.md#dates) shows all
of them. The build tells you when a page needs a name that isn't there.

## Notes

The word above a [note](markdown.md#notes) also needs a translation, for each kind that you use:

```toml
[languages.id.markdown.notes]
tip = "Kiat"
```

## Tags and feeds

Each language has its own [tags](tags.md). An Indonesian page with the tag "Taman" is listed at `/id/tags/taman/`, and
`site.tags` only has the tags of the language you are in.

A [feed](feeds.md) belongs to a list, so the list in each language can have one. Set `feed` in `content/id/news/index.md`, and
the feed is at `/id/news/feed.xml`, with the title and the language that go with it.

## Seeing what is left to translate

`check` counts the translated pages, and names the ones that you haven't done yet:

```text
No problems found in 10 pages.
Bahasa Indonesia: 4 of 5 pages translated
  not yet: content/news/new-oven.md
```

After you change a page, `diff` names the languages in which it is still the same. For example, this appears when you change a
price only in English:

```text
Look at these first
  changed, but not in Bahasa Indonesia: /menu/
```

## What Bloodleaf doesn't do

- It doesn't show the main language in place of a missing translation.
- It doesn't send visitors to a language by the settings of their browser. Some hosts can do that.
- There is one [page for addresses that lead nowhere](pages.md#the-page-for-missing-addresses), `content/404.md`, for all languages together.

[Since v0.13.0]: changelog.md#v0.13.0
