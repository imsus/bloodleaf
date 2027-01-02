# Built-in components (0.12)

The design. **Built**, for 0.12.

## The idea

Bloodleaf gives the right data and the right HTML, and the site decides how it looks. There are three layers:

1. **Only the data.** `page.pager`, `page.headings`, `page.previous` and `page.next` are there already.
2. **A built-in component**, with the right HTML and no looks.
3. **Your own.** A file with the same name in `templates/components/` is used instead. So a new built-in component never changes a site
   that already has one with that name.

Rules for the second layer:

- No CSS and no JavaScript.
- No class names of ours. What someone passes, such as `class` or `id`, goes on the outer tag.
- State is in the HTML, where CSS can find it: `aria-current`, `data-level`, `data-note`.
- Every word that readers see can be changed, because a site can be in any language.
- Nothing to show means no HTML.
- `new` puts a few lines of CSS for them in `style.css`, which belongs to the user.

## `<x-head>`

For search engines, and for apps that show a preview of a link. It goes in the `<head>` of a layout. `charset`, `viewport` and
stylesheets stay in the layout.

```html
<x-head :page="page" />
```

```html
<title>About - Heron Café</title>
<meta name="description" content="Breakfast by the pond.">
<link rel="canonical" href="https://heron.example/about/">
<link rel="alternate" type="text/markdown" href="/about/index.md">
<link rel="alternate" type="application/rss+xml" title="Blog" href="/blog/feed.xml">
<meta property="og:title" content="About">
<meta property="og:site_name" content="Heron Café">
<meta property="og:type" content="website">
<meta property="og:description" content="Breakfast by the pond.">
<meta property="og:url" content="https://heron.example/about/">
<meta property="og:image" content="https://heron.example/pond.jpg">
<meta property="og:image:alt" content="A heron in the pond">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
```

| Value | Default |
| --- | --- |
| `title` | The title of the page and of the site. On the homepage only the site |
| `description` | `description` under `[extra]` in the page, and then in `site.toml` |
| `image` | `image` under `[extra]` in the page, and then in `site.toml` |
| `alt`, `width`, `height` | `image_alt`, `image_width` and `image_height`, from the same place as the image |

- Each line is only there when there is something to say. Without `address` in `site.toml` there is no canonical link, `og:url` or image,
  because those need a full address.
- `og:type` is `article` for a page with a date.

## `<x-pagination>`

The links between the parts of a [long list](../site/content/lists.md#long-lists).

```html
<x-pagination :page="page" previous="Newer" next="Older" class="pages" />
```

```html
<nav aria-label="Pages" class="pages">
  <ul>
    <li><a href="/blog/page/4/" rel="prev">Newer</a></li>
    <li><a href="/blog/">1</a></li>
    <li>…</li>
    <li><a href="/blog/page/4/">4</a></li>
    <li><a href="/blog/page/5/" aria-current="page">5</a></li>
    <li><a href="/blog/page/6/">6</a></li>
    <li>…</li>
    <li><a href="/blog/page/10/">10</a></li>
    <li><a href="/blog/page/6/" rel="next">Older</a></li>
  </ul>
</nav>
```

| Value | Default |
| --- | --- |
| `label` | `Pages`, for screen readers |
| `previous`, `next` | `Previous` and `Next` |

- The first, the last, this one and those beside it have a link. The rest is `…`, so 100 parts don't give 100 links.
- `…` never stands for only one part: its number is just as short.
- The first part has no link to a previous one, and the last none to a next one.

## `<x-contents>`

The headings of a page, as links.

```html
<x-contents :page="page" />
```

```html
<nav aria-label="On this page">
  <ul>
    <li data-level="2"><a href="#coffee">Coffee</a></li>
    <li data-level="3"><a href="#beans">Beans</a></li>
    <li data-level="2"><a href="#cake">Cake</a></li>
  </ul>
</nav>
```

| Value | Default |
| --- | --- |
| `label` | `On this page`, for screen readers |
| `from`, `to` | `2` and `3`: the levels of the headings to show |

A heading without an address, such as `## 日本語` without a name of its own, is there as text. It is one flat list, and CSS can indent `[data-level="3"]`. Lists inside lists go wrong when a page skips a level.

## Notes in Markdown

The syntax of GitHub, with its five types: `NOTE`, `TIP`, `IMPORTANT`, `WARNING` and `CAUTION`, in capitals or not.

```markdown
> [!WARNING]
> The pond is deep.
```

```html
<div role="note" data-note="warning">
<p><strong>Warning</strong></p>
<p>The pond is deep.</p>
</div>
```

- **`role="note"` and not `<aside>`:** a screen reader lists every `<aside>` as a region of the page, so a page with ten notes would have
  ten of them.
- **`<strong>`:** a feed reader shows a post without the CSS of the site. The word still stands out there.
- **Another type**, such as `[!DANGER]`, is reported, with the five that exist. Today readers see `[!DANGER]` as text, and nothing
  says so.
- **The words** can be changed in `site.toml`, for a site in another language:

  ```toml
  [markdown.notes]
  warning = "Let op"
  ```

- The Markdown copy of a page keeps `> [!WARNING]`.
- It isn't a component, so there is no own version of it. That would need templates while Markdown is read, and those two know nothing of
  each other.

`\[!NOTE]` stays text, because Bloodleaf looks at what is written and not at the HTML. Text on the same line, `> [!NOTE] Hello`, is reported:
GitHub doesn't make a note of that either.

## Captions in Markdown

An image that is alone in its paragraph and has a title gets a caption:

```markdown
![A heron between the reeds](/heron.jpg "The heron comes at eight.")
```

```html
<figure>
<img src="/heron.jpg" alt="A heron between the reeds" />
<figcaption>The heron comes at eight.</figcaption>
</figure>
```

- There is no `<x-figure>`. Captions are needed in a text, where there are no tags. In a template, `<figure>` is just as short.
- **This changes sites that exist:** the title was only visible when somebody pointed at the image. It is in the changelog under "When you
  update", and `diff` shows each place.
- An image in a sentence, or without a title, stays as it is.
- Decided on 2026-12-29: captions are part of 0.12, although they change sites that exist.

## Toggles in Markdown

Text that opens with a click, for questions and answers. HTML has this without JavaScript, and GitHub shows it too:

```markdown
<details>
<summary>Is there parking?</summary>

Yes, *behind* the mill.

</details>
```

- The page gets exactly these tags. They work without `unsafe_html`. Only these two, without attributes, and each on
  lines of its own. Everything else is reported as before.
- What is between them is Markdown. The words in `<summary>` are plain text.
- A toggle that is never closed is reported, because it would swallow the rest of the page.

With `unsafe_html`, they are HTML like any other, and nothing about them is checked.

## Diagrams

[Mermaid](https://mermaid.js.org) turns a few lines of text into a drawing. GitHub draws them too:

````markdown
```mermaid
flowchart LR
  A[Write] --> B{Mistakes?}
```
````

With `diagrams = true` under `[markdown]`, the page gets the drawing itself, as `<svg>`. Blood's package `mermaid` makes it during the
build, so visitors need no JavaScript and we need no browser.

- **Off at first**, because a site may already load Mermaid's own script for these blocks.
- **A mistake** in a diagram is reported with its line. A kind that the package can't draw stays code, and is reported too.
- **Colours** come from the site, so that dark mode works. The package writes fixed ones, which we replace.
- The Markdown copy of a page keeps the text of the diagram.

Tried on 2026-12-29 with the package of 0.0.24: flowchart, sequence, state, pie and class diagrams work, `gantt` and `erDiagram` don't. A
`<script>` in a label comes out as text. 
**Built.** Measured on 2026-12-29: 0.1 milliseconds for a small flowchart, and the program is 4.9 MB instead of 4.3. The words are text, so a
screen reader reads them, in the order of the drawing. `trace` finds the first line with the same words. Feeds keep the code, because
many programs that show them leave out SVG.

## Later

- **`<x-breadcrumbs>`:** the folders above a page, as links. The folders already say where a page is, but small sites rarely need it.

## Not planned

- **Tags in Markdown.** The text would only work in Bloodleaf, and text from someone else could run templates.
- **Embeds**, such as YouTube. They load things from another company, and break when it changes something.
- **Tabs.** They need JavaScript, and hide text.
- **Columns, and databases as in Notion.** The first are about looks, and lists in templates do what the second are for.
- **Cards, icons and badges.** They are about looks.

## Order

1. `<x-head>`, with built-in components and "your own wins".
2. `<x-pagination>` and `<x-contents>`.
3. Notes.
4. Captions.
5. Toggles.
6. Diagrams.
7. The page "Built-in components" in the documentation, the CSS in `new`, and our own site and the example blog use them.

**Done when:** a site that uses none of this comes out the same, byte for byte, except for notes, captions and toggles, and Bloodleaf isn't slower.
