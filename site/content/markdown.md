+++
title = "Writing Markdown"

[extra]
description = "Links, headings, code and HTML in the text of a page."
+++

## Introduction

The text of a page is written in Markdown. If that is new to you,
[this guide](https://www.markdownguide.org/basic-syntax/) shows it in a few minutes. The page you are reading now is about what
Bloodleaf adds, and about the mistakes it finds for you. [Markdown examples](examples.md) shows everything you can write, with the result.

## Which Markdown {#gfm}

Bloodleaf reads GitHub Flavored Markdown. That is [CommonMark](https://commonmark.org), the common standard, with
[the additions of GitHub](https://github.github.com/gfm/): tables, task lists, text with a line through it, and addresses that become links by
themselves:

```md
| Bird | Seen |
| --- | --- |
| Heron | ~~3~~ 4 |

- [x] Count the ducks
- [ ] Repair the bench

More on www.example.com.
```

[Notes](#notes) and [footnotes](#footnotes) work as on GitHub too.

## Links

To link to another page, use the path to its file, as seen from the file you are in:

```md
Read more [about us](about.md), or go to [the blog](blog/index.md).
```

Bloodleaf turns this into the address of the page. The link also works in your editor and on GitHub, because it leads to a
real file. If you prefer addresses, `/about/` works as well.

[Since v0.1.1] When a link leads nowhere, the build stops and names the line:

```text
content/index.md:7:22: `abuot.md` leads nowhere: there is no page `content/abuot.md` [link-missing]
  fix: correct the name of the file
```

While you write, `dev` shows the page anyway, with a warning. So you can link to a page before you create it.

> [!NOTE]
> Links that start with `https://` aren't checked, even when they lead to your own site.

To link to an image or a download, see [Images and files](files.md).

### Linking to a heading {#links-to-a-heading}

Every heading has a name, which Bloodleaf makes from its text. For example, `## Opening hours` has the name `opening-hours`.
To link to it, add that name after a `#`:

```md
See our [opening hours](about.md#opening-hours).
```

[Since v1.1.0] This works in every script, and the names are those that GitHub makes. For example, `## Où dormir ?` has the name
`où-dormir-`, and `## 戚风蛋糕（一）` has `戚风蛋糕一`. Letters become small, each space becomes a `-`, and other characters go away. When a
page has the same heading twice, the second name ends in `-1`.

[Since v0.6.0] The build stops when that page has nothing with this name. An `id` in a template or in your own HTML counts
too. Capital letters matter, as they do in browsers.

### Naming a heading yourself

When you change the text of a heading, its name changes too, and links from other sites no longer find it.
[Since v0.5.0] To keep the name, write it at the end of the heading, between `{#` and `}`:

```markdown
## When we are open {#opening-hours}
```

Readers don't see this part. A name can have letters, digits, `-`, `_` and `.`, and each name can be on a page only once.

You also need this for a heading without any letter or digit, such as `## 🎉`, because Bloodleaf can't make a name from that. To show the characters `{#name}` to your readers, put them between backticks.

## Notes

[Since v0.12.0] To make something stand out from the text, such as a warning, start a quote with its kind. Write this on a line
of its own:

```markdown
> [!WARNING]
> The pond is deep.
```

There are five kinds: `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` and `[!CAUTION]`. GitHub knows the same five, so your text
also looks right there. When you write another one, such as `[!DANGER]`, the build stops and names the line.

### Giving notes a style

A note is a `<div>` that starts with its kind in bold. Bloodleaf adds no style, so give it one in your stylesheet:

```css
[data-note] { padding: 0.5rem 1rem; border-radius: 6px; background: #eef2f6; }
[data-note="warning"] { background: #fdf0dc; }
```

The kinds are in small letters: `note`, `tip`, `important`, `warning` and `caution`.

### Changing the words

Your readers see "Warning" above the text. For a site in another language, choose your own words in `site.toml`:

```toml
[markdown.notes]
note = "Catatan"
warning = "Awas"
```

A kind that you leave out keeps its English word.

## Toggles

[Since v0.12.0] To hide a long text until someone asks for it, such as an answer, write this:

```markdown
<details>
<summary>How do you count the birds?</summary>

Every morning at eight, from *the same bench*.

</details>
```

This is how it looks here:

<details>
<summary>How do you count the birds?</summary>

Every morning at eight, from *the same bench*.

</details>

Your readers see the question, and a click opens the rest. This needs no script. GitHub shows it in the same way.

Leave an empty line after the `<summary>`, and one after `</details>`. In between, you can use all of Markdown. The `<summary>`
itself can only have text. When something isn't right, such as a missing `</details>`, the build stops and names the line.

## Footnotes

[Since v1.1.0] To give a source or a detail without interrupting the text, put a name such as `[^map]` where the number should be. Then
write the note with the same name, at the start of a line:

```markdown
The pond was dug in 1890.[^map]

[^map]: It is on [the map of that year](https://example.com/map), but not on the one of 1880.
```

Your readers see a small number, which leads to the note at the end of the page. An arrow after the note leads back.
[The examples](examples.md#footnotes) show how this looks.

The name can be a number or a word without spaces, and readers don't see it. Bloodleaf numbers the notes in the order in which the text
uses them, so it doesn't matter where in the file you write them. You can use one note several times.

A note is one paragraph, which can have links, code and bold or italic text. It can go on in the next lines, with four spaces before each.

### When a footnote isn't right

The build stops and names the line when:

- the text uses a note that isn't there, or a note is there that nothing uses
- two notes have the same name
- a note has more than one paragraph, or a list, a table or a block of code
- a note is in a list or a quote, or has spaces before it. The text in a list or a quote can use notes
- a footnote is used in another footnote, in a link, or in the text of an image

To show the characters `[^map]` to your readers, write `\[^map]`, or put them between backticks.

### Giving footnotes a style

The notes are a list in a `<section>`, after a line. Bloodleaf adds no style, so you can give it one in your stylesheet:

```css
sup { line-height: 0; }
[role="doc-endnotes"] { font-size: 0.9rem; }
```

The first rule keeps the small numbers from moving the lines of a text apart.

## Code blocks

To show code, put it between two lines with three backticks. Write the name of the language after the first three:

````md
```toml
title = "Hello"
```
````

[Since v0.4.0] Bloodleaf can mark the parts of the code, so that your stylesheet can colour them. Your readers need no
script for this. New sites have it turned on in `site.toml`:

```toml
[markdown]
highlight = true
```

New sites have the colours too. If your site is older, add something like this to your stylesheet:

```text
.code-comment { color: #6b5f5d; }
.code-keyword, .code-removed { color: #a3182b; }
.code-string, .code-added { color: #2f6a2b; }
.code-constant { color: #8a4b00; }
.code-name { color: #2a5a92; }
```

These are all the classes:

| Class | For |
| --- | --- |
| `code-comment` | Comments |
| `code-keyword` | Words of the language, such as `return`, and the names of HTML tags |
| `code-string` | Texts in quotes |
| `code-constant` | Numbers, `true`, `null`, and `{{ … }}` in a template |
| `code-name` | Settings, functions, types and attributes |
| `code-added`, `code-removed` | Lines in a diff |

Bloodleaf knows Blood, C, C++, diff, HTML, JavaScript, JSON, Kotlin, Objective-C, Python, Rust, shell, SQL, SVG, Swift, TOML,
TypeScript, XML and YAML. Other code, such as CSS, stays without colours.

## Diagrams

[Since v0.12.0] To show how one step leads to the next, describe it in a few lines, and Bloodleaf draws it. First turn this on in
`site.toml`:

```toml
[markdown]
diagrams = true
```

Then write a code block with the language `mermaid`, as on GitHub:

````markdown
```mermaid
flowchart LR
  A[Write] --> B{Mistakes?}
  B -->|no| C[Publish]
  B -->|yes| D[Correct]
```
````

This becomes a drawing:

```mermaid
flowchart LR
  A[Write] --> B{Mistakes?}
  B -->|no| C[Publish]
  B -->|yes| D[Correct]
```

The drawing is part of the page, so your visitors need no script. It has the colour of the text around it, so it also works on a dark
page.

Bloodleaf can draw these kinds. The [documentation of Mermaid](https://mermaid.js.org) shows how to write each of them:

| First line | Shows |
| --- | --- |
| `flowchart LR` | Steps and choices, from left to right. `TD` goes from top to bottom |
| `sequenceDiagram` | Who says what to whom, one after the other |
| `stateDiagram-v2` | The states that something can be in |
| `classDiagram` | Kinds of things, and what they have in common |
| `pie` | The parts of a whole |

Other kinds, such as `gantt`, and diagrams with a mistake stop the build. To show one as code, write `text` instead of `mermaid`.

Feeds and the Markdown copies of your pages keep the lines that you wrote. So does [`markdown()`](templates.md) in a template.

### Steps and choices

The brackets give a step its shape, such as `[ ]` for a box, `( )` for round corners and `{ }` for a choice. A `subgraph` draws a frame
around several steps:

````markdown
```mermaid
flowchart TD
  A(See a bird) --> B{Do you know it?}
  B -->|yes| C[Write it down]
  B -->|no| D[Take a photo]
  subgraph At home
    D -.-> E[Look it up]
  end
  E --> C
```
````

```mermaid
flowchart TD
  A(See a bird) --> B{Do you know it?}
  B -->|yes| C[Write it down]
  B -->|no| D[Take a photo]
  subgraph At home
    D -.-> E[Look it up]
  end
  E --> C
```

### Messages

`->>` is a message, and `-->>` an answer. With `alt` and `else` you show what can happen, and with `Note` you explain something:

````markdown
```mermaid
sequenceDiagram
  actor Ann
  participant Shop
  Ann->>Shop: Is the bird guide there?
  alt in the shop
    Shop-->>Ann: Yes, come and get it
  else sold out
    Shop-->>Ann: Next week
    Note over Ann,Shop: Ann gets a message
  end
```
````

```mermaid
sequenceDiagram
  actor Ann
  participant Shop
  Ann->>Shop: Is the bird guide there?
  alt in the shop
    Shop-->>Ann: Yes, come and get it
  else sold out
    Shop-->>Ann: Next week
    Note over Ann,Shop: Ann gets a message
  end
```

### States

`[*]` is the start when an arrow leaves it, and the end when an arrow goes to it:

````markdown
```mermaid
stateDiagram-v2
  direction LR
  [*] --> Draft
  Draft --> Review: ready
  Review --> Draft: mistakes
  Review --> Published: approved
  Published --> [*]
```
````

```mermaid
stateDiagram-v2
  direction LR
  [*] --> Draft
  Draft --> Review: ready
  Review --> Draft: mistakes
  Review --> Published: approved
  Published --> [*]
```

### Kinds of things

`<|--` means that one is a kind of the other. `*--` means that one is made of the other, and `o--` that it can hold it:

````markdown
```mermaid
classDiagram
  class Bird {
    +name
    +sing()
  }
  Bird <|-- Duck
  Bird <|-- Heron
  Nest o-- Bird : lives in
  Nest *-- Twig
```
````

```mermaid
classDiagram
  class Bird {
    +name
    +sing()
  }
  Bird <|-- Duck
  Bird <|-- Heron
  Nest o-- Bird : lives in
  Nest *-- Twig
```

### Parts of a whole

Bloodleaf works out the percentages. With `showData`, readers also see your numbers:

````markdown
```mermaid
pie showData
  title Birds at the pond
  "Ducks" : 12
  "Herons" : 3
  "Wrens" : 5
```
````

```mermaid
pie showData
  title Birds at the pond
  "Ducks" : 12
  "Herons" : 3
  "Wrens" : 5
```

### Giving diagrams a style

A wide drawing doesn't fit on a phone until your CSS lets it shrink:

```css
.diagram svg { max-width: 100%; height: auto; }
```

A drawing follows the `color` of your page. To give it colours of its own, set them here:

```css
.diagram { color: #92400e; }
.diagram-box { fill: #fde68a; fill-opacity: 1; }
.diagram-text { fill: #1c1917; }
```

`diagram-group` is the area around several boxes, and `diagram-border` and `diagram-line` are the lines.

## HTML in Markdown {#html}

By default, readers see HTML in your Markdown as text. That is almost never what you want, so the build stops when it finds a
tag such as `<div>`. Only [toggles](#toggles) work. [Since v0.5.0] You see where it is, and `dev` shows the page with a warning.

The tags of [components](layouts.md#components), such as `<x-card>`, only work in templates. In Markdown, the build stops there too.

If you trust everyone who writes for your site, allow HTML in `site.toml`:

```toml
[markdown]
unsafe_html = true
```

You can then use most tags in a page, for example for the keys on a keyboard:

```html
Press <kbd>Ctrl</kbd> and <kbd>C</kbd> to stop.
```

HTML comments work too. They don't end up on the page, or in its Markdown copy.

### Embedding a video

Some tags always show up as text, such as `<script>`, `<style>` and `<iframe>`. They can do too much to be in a text, so they
belong in a template. For a video, put its address in the settings of the page:

```toml
[extra]
video = "https://www.youtube.com/embed/T1itpPvFWHI"
```

Then show it in the template of that page:

```html
@isset(page.extra.video)
  <iframe src="{{ page.extra.video }}" title="Video" allowfullscreen></iframe>
@endisset
```

## Text that readers can't see {#hidden-text}

[Since v0.2.0] AI agents read text that people don't see. If someone sends you a page, they could hide instructions for an
agent in it. To protect you, the build stops at these things:

- **Invisible characters**, such as a space without a width. Emoji and languages that need some of them, such as Persian,
  still work.
- **Table cells outside the table**, which browsers leave out.
- **Lines such as `[//]: # (a note)`** that nothing on the page uses. This only counts when you publish
  [Markdown copies](settings.md#markdown-copies).
- **[Footnotes](#footnotes)** that nothing on the page uses.

If you need an invisible character, write it so that everyone can see it in the source: `&#x200B;` in a page or a template, or
`"\u200B"` in a setting.

> [!NOTE]
> Bloodleaf doesn't find text that a style or a script hides, and doesn't look inside `static/`. It also can't tell
> whether a visible text means harm.

## Showing curly braces {#leftover-code}

[Since v0.5.0] Code such as `{% include video.html %}` or `{{ site.title }}` does nothing in Markdown. It is often
[left over from another generator](migrate.md#replacing-old-code), so the build stops when readers would see it. To show such
code on purpose, put it between backticks or in a code block. In normal text, write `\{{` and `\{%`.

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.4.0]: changelog.md#v0.4.0
[Since v0.5.0]: changelog.md#v0.5.0
[Since v0.6.0]: changelog.md#v0.6.0
[Since v0.12.0]: changelog.md#v0.12.0
[Since v1.1.0]: changelog.md#v1.1.0
