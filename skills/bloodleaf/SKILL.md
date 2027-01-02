---
name: bloodleaf
description: Build and change websites made with Bloodleaf, a static site generator. Use in a folder that has site.toml next to content/ and templates/, to write or move pages, change templates, settings or tags, move a site from another generator, fix a problem that `bloodleaf` reports, or publish.
---

# Bloodleaf

Bloodleaf makes `public/` from Markdown in `content/`, HTML templates in `templates/`, files in `static/` and the settings
in `site.toml`. It looks like Blade, Jekyll and Hugo in places, but differs from each, so go by its manual. The manual is
in the program and matches the installed version:

| Before you | Read |
| --- | --- |
| Set up a site | `bloodleaf docs start` |
| Change `site.toml` | `bloodleaf docs settings` |
| Bring a site from another generator, or write settings in YAML | `bloodleaf docs migrate` |
| Bring a site from Jekyll | `bloodleaf docs jekyll` |
| Bring a site from Hugo | `bloodleaf docs hugo` |
| Add, move or rename a page, or change its settings | `bloodleaf docs pages` |
| Write links, headings, code or HTML in a page | `bloodleaf docs markdown` |
| See everything Markdown can do, with the result | `bloodleaf docs examples` |
| Add an image, a style or another file | `bloodleaf docs files` |
| Work on a list of pages, or split one | `bloodleaf docs lists` |
| Work on tags | `bloodleaf docs tags` |
| Show who wrote a post | `bloodleaf docs authors` |
| Change text on the page in `dev` | `bloodleaf docs editor` |
| Work on a feed | `bloodleaf docs feeds` |
| Translate a page, or work on a site with `[languages]` | `bloodleaf docs languages` |
| Change anything in `templates/` | `bloodleaf docs templates` |
| Change a layout or a component | `bloodleaf docs layouts` |
| Fill the `<head>`, or add page links or a table of contents | `bloodleaf docs components` |
| Use a value in a template, such as `page.url` | `bloodleaf docs data` |
| Filter, sort or format a value | `bloodleaf docs methods` |
| Use `diff` or `trace` | `bloodleaf docs review` |
| Touch `promises.toml` | `bloodleaf docs promises` |
| Touch `[[evidence]]` in a page | `bloodleaf docs evidence` |
| Put a site online, or choose a host | `bloodleaf docs deploy` |
| Use GitHub Pages | `bloodleaf docs github` |
| Use Cloudflare | `bloodleaf docs cloudflare` |
| Use Netlify | `bloodleaf docs netlify` |
| Use Vercel | `bloodleaf docs vercel` |
| Use GitLab Pages | `bloodleaf docs gitlab` |
| Copy a site to a server | `bloodleaf docs server` |
| Use a command in a script, or its JSON output | `bloodleaf docs commands` |
| Fix a problem by its code, such as `[link-missing]` | `bloodleaf docs errors` |
| Change this skill or the rules for agents | `bloodleaf docs agents` |

A link in it such as `pages.md#drafts` means the part "Drafts" of `bloodleaf docs pages`. A heading that ends in
`{#name}` goes by that name.

## Each change

1. **Read** the manual page for what you will touch, in full.
2. **Edit** the source. `public/` is output, and `build` replaces it. To find the source of a text on a page, run
   `bloodleaf trace /blog/hello/ --text "the text"`.
3. **Check** with `bloodleaf check` until it finds no problems. Each one names the file, the line and a fix.
4. **Compare** with `bloodleaf diff`, which shows what your work does to the finished pages since the last commit, and
   the file behind each change. It needs Git. You are done when you can explain every page it lists. Tell the person about
   pages that changed beyond what they asked for.

`bloodleaf dev` shows the site at <http://127.0.0.1:4000/> and keeps running, so start it in the background.

## What to know first

- **Templates** have Blade's directives and components, with names as `page.title`: without `$`, `->` or PHP. A name that
  doesn't exist is an error, so give what can be missing a default: `{{ page.extra.author ?? 'Me' }}`.
- **`<x-head :page="page" />`** writes the title, description and preview tags. Don't write those yourself. `<x-pagination :page="page" />` and
  `<x-contents :page="page" />` link the parts of a long list and the headings of a page.
- **Your own settings** go under `[extra]`, in a page or in `site.toml`. Templates read them as `page.extra` and `site.extra`.
- **HTML, scripts and `<x-…>` tags** go in templates. In Markdown they show up as text. A note there is a quote that starts
  with `[!WARNING]` on its own line. `<details>` with a `<summary>` works too, with an empty line after it.
- **Footnotes** are `[^name]` in the text, and `[^name]: the note` at the start of a line, in one paragraph.
- With `diagrams = true` under `[markdown]`, a ```` ```mermaid ```` block becomes a drawing: flowchart, sequence, state, class or pie.
- **Links** go to a page by its file, `../about.md`, and to a file in `static/` from the top, `/photo.jpg`.
- **An address** comes from the name of the file. When you rename a page, keep the old address in `aliases`.
- **Languages:** with `[languages]` in `site.toml`, the translation of `content/menu.md` is `content/id/menu.md`, with the same file name.
  When you change a page, change its translations too. `diff` names those you forgot. Words in templates go in `[words]`.
- **Promises and evidence** are the owner's checks on what pages say. When one fails, correct the page. If the check
  itself seems out of date, ask the person first.
