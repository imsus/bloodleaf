+++
title = "Changelog"

# Made by changelog.sh from CHANGELOG.md. Change that, and not this file.
[extra]
description = "What is new in each version of Bloodleaf."
+++

To get the newest version, [run the install command again](start.md#updating-bloodleaf). Where a version needs something from
you, it says **When you update**. For news in a feed reader, follow [the releases on GitHub](https://github.com/imsus/bloodleaf/releases.atom).

## 1.1.0 {#v1.1.0}

2 January 2027 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v1.1.0)

- **Footnotes in Markdown:** write `[^1]` in the text, and `[^1]: the note` on a line of its own, as on GitHub. Bloodleaf numbers them, puts
  them at the end of the page, and links both ways. The build stops when a note is missing, or when nothing uses it. See
  [Footnotes](markdown.md#footnotes).
- **Names for headings in every script.** `## 戚风蛋糕` now has the name `戚风蛋糕`, and `## Héllo` has `héllo`, so you can link to them. Until
  now, only the letters from `a` to `z` and digits counted. See
  [Linking to a heading](markdown.md#links-to-a-heading).
- **Leave a page out of the sitemap.** Set `sitemap = false` at the top of a page that isn't useful in search results. See
  [Leaving a page out of the sitemap](settings.md#leaving-a-page-out-of-the-sitemap).
- **Describe the image in a link preview.** `<x-head>` now also writes the description and the size of the image, from `image_alt`,
  `image_width` and `image_height`. See [Describing the image](components.md#describing-the-image).
- **Guides for moving from Jekyll and Hugo**, with scripts that copy your pages and keep their addresses. See
  [Moving from Jekyll](jekyll.md) and [Moving from Hugo](hugo.md).

> **When you update:** names of headings such as `hllo` become `héllo`. The build points at each link inside your site that needs a change.
> For links from other sites, you can keep the old name with `## Héllo {#hllo}`. Headings with only the letters from `a` to `z` keep their name.

## 1.0.1 {#v1.0.1}

2 January 2027 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v1.0.1)

- **A smaller program.** Bloodleaf is now built with Blood 0.0.30. On a Mac, that makes the program about 9% smaller. You don't have to
  change anything in your site.
- In code blocks with JavaScript or TypeScript, a first line such as `#!/usr/bin/env node` now has the colour of a comment.

## 1.0.0 {#v1.0.0}

31 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v1.0.0)

- **Publish from the page itself.** The bar in `bloodleaf dev` has a new button, "What changed". It shows the pages that are different from
  what you pushed last, with the old and the new words. "Publish" then commits your changes in `content/` and pushes them with your own Git. When
  the new text is on your website, it says so. See [Publishing your changes](editor.md#publishing).
- **Fixed: a click in the open editor puts the cursor there.** Since 0.14.0, only the keyboard could move it, because the coloured text was
  in the way of the mouse.

## 0.16.0 {#v0.16.0}

31 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.16.0)

- **Another image in dark mode.** Put `map.dark.png` next to `map.png`, and people who use dark mode see that one. You don't have to
  change the page. See [Showing another image in dark mode](files.md#dark-mode).

## 0.15.0 {#v0.15.0}

31 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.15.0)

- **Visitors see a new image or stylesheet at once.** `bloodleaf build` adds a version to links to your files, such as
  `/cat.jpg?v=77af778b`, which changes when the file changes. So you can replace a file and keep its name. See
  [Replacing an image or a file](files.md#replacing-a-file).

## 0.14.0 {#v0.14.0}

31 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.14.0)

- **Change text on the page itself.** In `bloodleaf dev`, click on a paragraph, a list, a note, a table, some code, the title or
  the date. Its Markdown opens in a small editor on top of the page, with colours and the numbers of the lines, and Bloodleaf saves
  it in its file. A switch shows the page as visitors see it, and "Undo" takes a change back. See
  [Editing in the browser](editor.md).
- **[Markdown examples](examples.md):** a page with everything you can write, and the result below it. There is
  also an example of [each kind of diagram](markdown.md#diagrams).
- **A clearer message when a template looks for something that isn't there,** such as an author who has no page. It names what is
  empty, and says what to do.
- **Arrows in diagrams have more room,** so they no longer touch the words next to them.
- **Very long numbers in YAML** stay as you wrote them. Before, one with 20 digits or more became a number such as `1e20`.
- **The website has a new address:** [bloodleaf.imsus.dev](https://bloodleaf.imsus.dev/). The command to install Bloodleaf has it too.

## 0.13.0 {#v0.13.0}

30 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.13.0)

- **Several languages:** give each language a folder, such as `content/id/`, and a name in `site.toml`. All of them use the same
  templates. Each has its own title, menu, tags and feeds. [How to add a language](languages.md).
- **`<x-languages>`** makes a menu with the translations of a page, and `<x-head>` tells search engines about them.
- **Words that can't be forgotten:** put the words in your templates under `[words]`. The build stops when one has no translation.
- **`check` counts the pages that are translated,** and `diff` names a page that changed when its translation didn't.
- **Names of months and days** can be in your own language, also in a site with only one. [How to write them](methods.md#dates).
- **`check` and `build` are a bit faster on large sites.** With 5,000 posts, `check` takes about 0.36 s instead of 0.41, and a build
  after an edit 0.54 s instead of 0.58. The finished site is the same.
- **Notes in a new site** have a background in the colour of their kind, instead of a stripe at the side.

## 0.12.0 {#v0.12.0}

29 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.12.0)

- **`<x-head>` writes the `<head>` of your pages:** the title, the description, and what search engines and previews of a link
  need. [How to use it](components.md#head). A site with its own
  `templates/components/head.html` keeps using that.
- **`<x-pagination>` and `<x-contents>`** make the [links between the parts of a long list](lists.md#linking-the-parts)
  and the [table of contents of a page](components.md#contents). They bring the right
  HTML and no style, so they look like the rest of your site.
- **New sites use them,** and have CSS for them, and for notes, captions, toggles and diagrams.
- **Notes in Markdown:** a quote that starts with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]` becomes a note, as
  on GitHub. Before, your readers saw `[!NOTE]` as text. [How to give them a style, and other words](markdown.md#notes).
- **Toggles in Markdown:** text between `<details>` and `</details>` opens with a click, as on GitHub. You no longer have to allow
  all HTML for this. [How to write one](markdown.md#toggles).
- **Captions:** an image in a paragraph of its own shows its title below it. [How to add one](files.md#adding-a-caption).
- **Diagrams in Markdown:** with `diagrams = true` under `[markdown]`, a code block in the language `mermaid` becomes a drawing, without a
  script for your visitors. [Which kinds there are](markdown.md#diagrams).
- **`check` finds two more mistakes:** a kind of note that doesn't exist, and the tag of a component in Markdown, such as `<x-card>`.
  Your readers would see both as text.

> **When you update:** an image such as `![A cat](/cat.jpg "Miso")` in a paragraph of its own now shows "Miso" below it. Before, people
> only saw that when they pointed at the image. `bloodleaf diff` shows where this happens. If you don't want it, delete the title.

## 0.11.0 {#v0.11.0}

29 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.11.0)

- **A guide for each host:** [GitHub Pages](github.md),
  [Cloudflare](cloudflare.md), [Netlify](netlify.md),
  [Vercel](vercel.md), [GitLab Pages](gitlab.md) and
  [your own server](server.md). Also with `bloodleaf docs`.
- **`build` needs less memory:** about 141 MB instead of 171 for 5,000 posts. It held the HTML of every page twice.
- **The code is easier to read and check.** It is in folders that follow a build, and your site comes out the same.
  [CONTRIBUTING.md](https://github.com/imsus/bloodleaf/blob/main/CONTRIBUTING.md) says where to start reading, how to report a
  mistake, and how to report a security hole in private.

## 0.10.0 {#v0.10.0}

29 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.10.0)

- **`dev` shows an edit faster.** It remembers the pages that didn't change, instead of reading all Markdown again. With
  5,000 posts, the page is there about 0.3 seconds after you save, instead of 0.5. In return, it uses about a third more
  memory.
- **Colours in shell commands and YAML are right.** `local` in `/usr/local/bin` or `if` in a web address no longer looks
  like a word of the language, and `04` in `ubuntu-24.04` no longer looks like a number.
- **An image inside a link** now has its full address in the Markdown copy of a page too, and a mistake in it is reported
  at the right place.
- **Installing takes one command:** `curl -fsSL https://bloodleaf.imsus.dev/install.sh | sh`. It finds the newest
  version for your system and checks the download. Run it again to update.
- **The documentation is new.** Every page starts with what something is for, and shows each step with an example. There is a
  search, and each page lists its parts. New are the guides for [images and other files](files.md),
  [putting your site online](deploy.md) with GitHub Pages, and
  [moving from another generator](migrate.md).
  [Every method](methods.md) for templates has an example. `bloodleaf docs` lists the new pages.

## 0.9.0 {#v0.9.0}

28 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.9.0)

- **AI agents know how to work on your site.** `new` adds a skill for them. For a site you already have, see
  [AI agents](agents.md).
- **The manual is in the program:** `bloodleaf docs templates` shows the page about templates, for the version you have.
- **`diff` finds the right cause.** When more than one changed file could be behind a change, it now tries the site
  without each of them, instead of guessing. "Probably" is only there when that proves nothing. On a site with
  thousands of pages, this can take a few seconds longer.

## 0.8.0 {#v0.8.0}

28 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.8.0)

Templates can do much more. [The documentation](templates.md) has examples.

- **Templates can give a value a name:** `@set(posts = page.pages.take(5))`, or a block up to `@endset`.
- **Lists can be filtered, sorted and grouped,** with the names of Laravel's collections: `where`, `whereIn`,
  `whereNotNull`, `firstWhere`, `skip`, `unique`, `sort`, `sortBy`, `sortByDesc`, `groupBy`, `chunk`, `pluck`, `sum`,
  `isEmpty` and `isNotEmpty`. A chain of them can go on in the next line.
- **Text has more methods too,** with the names of Laravel's strings: `replace`, `before`, `after`, `startsWith`,
  `endsWith`, `explode`, `trim`, `squish`, `title`, `ucfirst`, `slug`, `words`, `wordCount`, `stripTags` and `markdown`.
  `page.content.readingTime()` gives the minutes that a page takes to read.
- **A table of contents:** `page.headings` lists the headings of a page, with `title`, `level` and `url`.

> **When you update:** if a template has the word `@set` as plain text, write `@@set` now.

## 0.7.0 {#v0.7.0}

28 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.7.0)

- **Building again after an edit is about three times as fast.** With 5,000 posts it takes 0.5 seconds instead of 1.6,
  because `build` now only writes the files that changed. Files that stay the same keep their date.
- These files are replaced one after another. If the power goes in that short moment, some can be new and others old.
  Build again, which repairs it. When more than half of the files change, or pages move, the whole site still changes
  in one step.

## 0.6.0 {#v0.6.0}

28 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.6.0)

> **When you update:** a new check can stop a site that built before. It finds links such as `/start/#install` when nothing
> on that page has the name `install`. Correct the name, or give the heading that name with `{#install}`. `dev` still shows
> the page, with a warning.

Also new:

- Templates can link to the pages before and after a page in its list, with `page.previous` and `page.next`.

## 0.5.0 {#v0.5.0}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.5.0)

> **When you update:** two new checks can stop a site that built before. `dev` still shows the page, with a warning.
>
> - HTML that readers would see as text. Use Markdown, set `unsafe_html = true` under `[markdown]` in `site.toml`, or put
>   the tag between backticks.
> - Code from another site generator that readers would see, such as `{% include … %}` or `{: .note }`.

Also new:

- A `date` can have a time and a time zone, such as `2027-01-31 10:00 +0700`. Posts of the same day are then in the
  right order, and feeds have the real time. The day stays as you wrote it.
- Pages can end in `.markdown` as well as `.md`.
- A page can list its old addresses in `aliases`. Bloodleaf makes a tiny page at each of them that sends people on.
- A heading can have its own name, as in `## Install {#install}`, so links to it keep working when its text changes.

## 0.4.0 {#v0.4.0}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.4.0)

- Pages can have their settings in YAML, between two `---` lines. The code `frontmatter-yaml` is gone, because it said
  that this didn't work.
- `[[evidence]]` at the top of a page says which file a fact comes from. The build stops when that file no longer has
  the text, or the page no longer says the claim. `diff` puts evidence that is gone or changed first.
- `highlight = true` under `[markdown]` prepares code blocks for colours, without a script. New sites start with this
  on, and with the colours in their CSS.

## 0.3.0 {#v0.3.0}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.3.0)

- `tags = ["One", "Two"]` in a page groups pages. With `templates/tag.html`, each tag gets a page, such as
  `/tags/one/`. Templates get `page.tags` and `site.tags`.
- `per_page = 10` in an `index.md` splits its list over `/blog/`, `/blog/page/2/` and so on. `tags.per_page` in
  `site.toml` does it for the pages of tags. Templates get `page.pager`.
- `feed = "What it is about"` in an `index.md` publishes an RSS feed of its newest pages, such as
  `/blog/feed.xml`. Templates get `page.feed`.
- `promises.toml` holds rules about the finished site, such as addresses that must exist and texts that must not be on
  a page. The build stops when one is broken, and `diff` puts changed promises first.
- `diff` says in one line when entries of a split list only moved to another part.

## 0.2.0 {#v0.2.0}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.2.0)

- The build stops at text that programs can read but people can't see: invisible characters, table cells outside the
  table, and unused `[name]: address` lines when pages are also published as Markdown.
- Comments in Markdown, with `unsafe_html = true`, no longer end up in the page.
- `trace` shows which file and line a text on a page comes from, also through layouts, components and Markdown.
- `build` writes `sitemap.xml` when `site.toml` has an `address`.
- `copies = true` under `[markdown]` also publishes each page as Markdown, for AI agents. New sites start with
  this on. Templates get `page.markdown`.

## 0.1.1 {#v0.1.1}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.1.1)

- A link to a page, an image or a file that isn't there stops the build. `dev` shows the page with a warning.
- Links can name the file of a page: `[text](other.md)`.
- `address` in `site.toml` says where the site will be. When that is in a folder, such as on GitHub Pages,
  links in the finished pages lead there. Templates get `page.address` and `site.address`.
- `content/404.md` becomes `404.html`. Before, it became `/404/`.

## 0.1.0 {#v0.1.0}

27 December 2026 · [Download](https://github.com/imsus/bloodleaf/releases/tag/v0.1.0)

The first release. Bloodleaf turns Markdown files into a website of plain HTML files. It runs on macOS with
Apple silicon, and on Linux with Intel or ARM.

- `new` makes a site that builds, and `dev` shows it while you work and reloads on each change.
- `build` writes the finished site in one step, so a failed build changes nothing.
- `diff` shows what a change does to the finished site, compared with an earlier version in Git.
- `check` finds mistakes and says where they are and how to fix them. With `--json`, scripts and agents can
  read them.
- Templates work like Laravel's Blade, with sections and components.

[Install it](start.md), and see
[what comes when](https://github.com/imsus/bloodleaf/blob/main/ROADMAP.md).
