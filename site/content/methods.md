+++
title = "Methods"

[extra]
description = "Every method for text, dates and lists in templates, each with an example."
search_title = "Template methods for text, dates and lists"
+++

## Introduction

Methods change a value before a template shows it. You write them after a dot, and you can put several in a row:

```html
{{ page.title.lower().replace(' ', '-') }}
```

Most have the name and the meaning of the string helpers and collections in Laravel. The examples below show the result in a
comment. Those with `page.pages` are for a blog with three posts.

**Text:** [`upper`](#text-upper) [`lower`](#text-lower) [`title`](#text-title) [`ucfirst`](#text-ucfirst)
[`limit`](#text-limit) [`words`](#text-words) [`replace`](#text-replace) [`before`](#text-before) [`after`](#text-after)
[`startsWith`](#text-startswith) [`endsWith`](#text-endswith) [`contains`](#text-contains) [`explode`](#text-explode)
[`trim`](#text-trim) [`squish`](#text-squish) [`slug`](#text-slug) [`count`](#text-count) [`wordCount`](#text-wordcount)
[`readingTime`](#text-readingtime) [`stripTags`](#text-striptags) [`markdown`](#text-markdown) [`isEmpty`](#text-isempty)

**Dates:** [`date`](#dates)

**Lists:** [`count`](#list-count) [`first`](#list-first) [`last`](#list-last) [`take`](#list-take) [`skip`](#list-skip)
[`reverse`](#list-reverse) [`join`](#list-join) [`contains`](#list-contains) [`where`](#list-where)
[`whereIn`](#list-wherein) [`whereNotNull`](#list-wherenotnull) [`firstWhere`](#list-firstwhere) [`pluck`](#list-pluck)
[`unique`](#list-unique) [`sort`](#list-sort) [`sortBy`](#list-sortby) [`sortByDesc`](#list-sortbydesc)
[`groupBy`](#list-groupby) [`chunk`](#list-chunk) [`sum`](#list-sum) [`isEmpty`](#list-isempty)

**Dicts:** [`count`](#dict-count) [`contains`](#dict-contains), and [`isEmpty`](#list-isempty) as for lists

**Attributes of a component:** [`merge` and `only`](layouts.md#passing-attributes)

## Examples

### Using the content of a page

[Since v0.8.0] `page.content` is HTML, so take the text out of it with `stripTags` before you cut it. This uses the
description of a page, and makes one from its first words when there is none:

```html
<meta name="description" content="{{ page.extra.description ?? page.content.stripTags().words(30) }}">
```

A page without text has an empty content, and then so is the description.

> [!NOTE]
> Chinese, Japanese and Thai have no spaces between words, so `words`, `wordCount` and `readingTime` don't suit them.

### Grouping pages by year

[Since v0.8.0] `groupBy` gives a list for each value. For a date, add which part of it counts, here the year. The loop
then gets the year and its posts:

```html
@foreach(page.pages.groupBy('date', 'Y') as year => posts)
  <h2>{{ year }}</h2>
  @foreach(posts as post)
    <a href="{{ post.url }}">{{ post.title }}</a>
  @endforeach
@endforeach
```

## Dates

`date()` shows a date the way you want. Each letter stands for a part of it. When a page can be without a date,
[check that first](templates.md#checking-whether-a-value-exists):

```html
{{ page.date.date('l j F Y') }}
{{-- Sunday 31 January 2027 --}}
```

To show a letter as it is, put a backslash before it.

[Since v0.13.0] The names of days and months are in English, unless `site.toml` has others. `months` starts with January, and
`days` with Monday. For `M` and `D`, add `short_months` and `short_days`:

```toml
[dates]
months = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
days = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"]
```

| Letter | Gives |
| --- | --- |
| `j`, `d` | The day: `5` or `05` |
| `l`, `D` | The day of the week: `Sunday` or `Sun` |
| `n`, `m` | The month: `1` or `01` |
| `F`, `M` | The name of the month: `January` or `Jan` |
| `Y`, `y` | The year: `2027` or `27` |

## Text

### `upper()` {#text-upper}

Writes the text in capital letters:

```html
{{ 'Winter birds'.upper() }}
{{-- WINTER BIRDS --}}
```

### `lower()` {#text-lower}

Writes the text in small letters:

```html
{{ 'Winter birds'.lower() }}
{{-- winter birds --}}
```

### `title()` {#text-title}

[Since v0.8.0] Gives each word a capital, and small letters for the rest:

```html
{{ 'snow on the pond'.title() }}
{{-- Snow On The Pond --}}
```

### `ucfirst()` {#text-ucfirst}

[Since v0.8.0] Gives only the first letter a capital:

```html
{{ 'snow on the pond'.ucfirst() }}
{{-- Snow on the pond --}}
```

### `limit()` {#text-limit}

Keeps the first characters, and adds `…` when there were more:

```html
{{ 'Snow on the pond'.limit(7) }}
{{-- Snow on… --}}
```

### `words()` {#text-words}

[Since v0.8.0] Keeps the first words, and adds `…` when there were more:

```html
{{ 'Snow on the pond'.words(2) }}
{{-- Snow on… --}}
```

This is useful for a [summary of a page](#using-the-content-of-a-page).

### `replace()` {#text-replace}

[Since v0.8.0] Changes every place where a text occurs into another text:

```html
{{ '10:00 and 12:00'.replace(':', '.') }}
{{-- 10.00 and 12.00 --}}
```

### `before()` {#text-before}

[Since v0.8.0] Gives what comes before the first place where a text occurs. If it doesn't occur, you get the whole text:

```html
{{ 'ann@pond.example'.before('@') }}
{{-- ann --}}
```

### `after()` {#text-after}

[Since v0.8.0] Gives what comes after the first place where a text occurs. If it doesn't occur, you get the whole text:

```html
{{ 'ann@pond.example'.after('@') }}
{{-- pond.example --}}
```

### `startsWith()` {#text-startswith}

[Since v0.8.0] Tells whether the text starts with another text. For example, this marks a whole part of the site in a menu:

```html
{{ page.url.startsWith('/blog/') ? 'In the blog' : 'Somewhere else' }}
{{-- In the blog --}}
```

### `endsWith()` {#text-endswith}

[Since v0.8.0] Tells whether the text ends with another text:

```html
{{ 'menu.pdf'.endsWith('.pdf') ? 'A download' : 'A page' }}
{{-- A download --}}
```

### `contains()` {#text-contains}

Tells whether another text is in the text. Capital letters count:

```html
{{ 'Winter birds'.contains('birds') ? 'yes' : 'no' }}
{{-- yes --}}
```

### `explode()` {#text-explode}

[Since v0.8.0] Splits the text into a list:

```html
{{ 'tea, coffee, juice'.explode(', ').last() }}
{{-- juice --}}
```

### `trim()` {#text-trim}

[Since v0.8.0] Removes the spaces around the text:

```html
{{ '[' + '  tea  '.trim() + ']' }}
{{-- [tea] --}}
```

### `squish()` {#text-squish}

[Since v0.8.0] Removes the spaces around the text, and makes one space of several inside it:

```html
{{ '[' + '  tea   and  juice '.squish() + ']' }}
{{-- [tea and juice] --}}
```

### `slug()` {#text-slug}

[Since v0.8.0] Makes a text that fits in an `id` or a class. Letters such as `é` stay:

```html
{{ 'My first post!'.slug() }}
{{-- my-first-post --}}
```

The address of a tag can differ from this, so use the `url` in [`page.tags`](tags.md#showing-the-tags-of-a-page) for links.

### `count()` {#text-count}

Counts the characters:

```html
{{ 'pond'.count() }}
{{-- 4 --}}
```

### `wordCount()` {#text-wordcount}

[Since v0.8.0] Counts the words. It also works on `page.content`:

```html
{{ 'Snow on the pond'.wordCount() }}
{{-- 4 --}}
```

### `readingTime()` {#text-readingtime}

[Since v0.8.0] Gives how many minutes it takes to read the text, with 200 words a minute and rounded up. It also works on
`page.content`:

```html
{{ page.content.readingTime() + ' min read' }}
{{-- 1 min read --}}
```

### `stripTags()` {#text-striptags}

[Since v0.8.0] Keeps only the text of some HTML, on one line, without the numbers of [footnotes](markdown.md#footnotes):

```html
{{ page.content.stripTags() }}
{{-- Notes from the pond. --}}
```

### `markdown()` {#text-markdown}

[Since v0.8.0] Turns Markdown into HTML. Use it for text in your settings:

```html
{{ 'Open **every** day'.markdown() }}
{{-- <p>Open <strong>every</strong> day</p> --}}
```

You get whole paragraphs, so put it in a `<div>` and not in a `<p>`. Write links in it from the top of your site, such as
`/about/`, and not as `about.md`.

### `isEmpty()` {#text-isempty}

[Since v0.8.0] Tells whether there is no text:

```html
{{ ''.isEmpty() ? 'Nothing here' : 'Something' }}
{{-- Nothing here --}}
```

`isNotEmpty()` is the opposite.

## Lists

### `count()` {#list-count}

Counts the items:

```html
{{ page.pages.count() }}
{{-- 3 --}}
```

### `first()` {#list-first}

Gives the first item, or nothing when the list is empty:

```html
{{ page.pages.first().title }}
{{-- Snow on the pond --}}
```

### `last()` {#list-last}

Gives the last item, or nothing when the list is empty:

```html
{{ page.pages.last().title }}
{{-- A new bench --}}
```

### `take()` {#list-take}

Keeps the first items:

```html
{{ page.pages.take(2).pluck('title').join(', ') }}
{{-- Snow on the pond, Ducks --}}
```

### `skip()` {#list-skip}

[Since v0.8.0] Leaves out the first items:

```html
{{ page.pages.skip(2).pluck('title').join(', ') }}
{{-- A new bench --}}
```

### `reverse()` {#list-reverse}

Turns the order around:

```html
{{ page.pages.reverse().pluck('title').join(', ') }}
{{-- A new bench, Ducks, Snow on the pond --}}
```

### `join()` {#list-join}

Makes one text of the items, with something between them:

```html
{{ ['tea', 'juice'].join(' and ') }}
{{-- tea and juice --}}
```

### `contains()` {#list-contains}

Tells whether something is in the list:

```html
{{ ['tea', 'juice'].contains('tea') ? 'yes' : 'no' }}
{{-- yes --}}
```

### `where()` {#list-where}

[Since v0.8.0] Keeps the items that have a certain value:

```html
{{ page.pages.where('extra.author', 'Ann').pluck('title').join(', ') }}
{{-- Snow on the pond, A new bench --}}
```

A dot goes deeper, so `'extra.author'` is the setting `author` under `[extra]`. You can also compare, with `=`, `!=`, `<`,
`<=`, `>` or `>=`:

```html
{{ page.pages.where('extra.price', '<', 10).pluck('title').join(', ') }}
{{-- Ducks --}}
```

What is under `extra` may be missing from some items. Any other name has to exist, so a spelling mistake never gives an empty
list.

### `whereIn()` {#list-wherein}

[Since v0.8.0] Keeps the items that have one of several values:

```html
{{ page.pages.whereIn('extra.author', ['Ann', 'Bo']).count() }}
{{-- 3 --}}
```

### `whereNotNull()` {#list-wherenotnull}

[Since v0.8.0] Keeps the items that have a value at all:

```html
{{ page.pages.whereNotNull('extra.price').pluck('title').join(', ') }}
{{-- Ducks, A new bench --}}
```

### `firstWhere()` {#list-firstwhere}

[Since v0.8.0] Gives the first item with a certain value, or nothing:

```html
{{ page.pages.firstWhere('extra.author', 'Bo').title }}
{{-- Ducks --}}
```

### `pluck()` {#list-pluck}

[Since v0.8.0] Keeps only one value of each item. Items without it are left out:

```html
{{ page.pages.pluck('title').join(', ') }}
{{-- Snow on the pond, Ducks, A new bench --}}
```

### `unique()` {#list-unique}

[Since v0.8.0] Keeps each value once:

```html
{{ ['tea', 'juice', 'tea'].unique().join(', ') }}
{{-- tea, juice --}}
```

To compare one value of each item, name it: `unique('extra.author')` keeps the first post of each author.

### `sort()` {#list-sort}

[Since v0.8.0] Puts texts or numbers in order. Capital letters make no difference:

```html
{{ ['tea', 'Juice', 'coffee'].sort().join(', ') }}
{{-- coffee, Juice, tea --}}
```

### `sortBy()` {#list-sortby}

[Since v0.8.0] Puts items in the order of one of their values. Items without it come last:

```html
{{ page.pages.sortBy('title').pluck('title').join(', ') }}
{{-- A new bench, Ducks, Snow on the pond --}}
```

### `sortByDesc()` {#list-sortbydesc}

[Since v0.8.0] Does the same from high to low. Items without the value still come last:

```html
{{ page.pages.sortByDesc('extra.price').pluck('title').join(', ') }}
{{-- A new bench, Ducks, Snow on the pond --}}
```

### `groupBy()` {#list-groupby}

[Since v0.8.0] Makes groups of items with the same value. This one needs [a loop](#grouping-pages-by-year). To see how many
authors there are, count the groups:

```html
{{ page.pages.groupBy('extra.author').count() }}
{{-- 2 --}}
```

### `chunk()` {#list-chunk}

[Since v0.8.0] Cuts the list into pieces of a certain size, for example to make rows of three:

```html
{{ page.pages.chunk(3).count() + ' rows' }}
{{-- 1 rows --}}
```

### `sum()` {#list-sum}

[Since v0.8.0] Adds up numbers:

```html
{{ [2, 3, 5].sum() }}
{{-- 10 --}}
```

To add up one value of each item, name it: `sum('extra.price')`.

### `isEmpty()` {#list-isempty}

[Since v0.8.0] Tells whether the list has no items:

```html
{{ page.tags.isEmpty() ? 'No tags' : 'Tags' }}
{{-- No tags --}}
```

`isNotEmpty()` is the opposite.

## Dicts

A dict is a group of values with names, such as `page.extra`.

### `count()` {#dict-count}

Counts the names:

```html
{{ ['tea' => 2, 'juice' => 3].count() }}
{{-- 2 --}}
```

### `contains()` {#dict-contains}

Tells whether a name is there:

```html
{{ page.extra.contains('author') ? 'yes' : 'no' }}
{{-- yes --}}
```

[Since v0.8.0]: changelog.md#v0.8.0
[Since v0.13.0]: changelog.md#v0.13.0
