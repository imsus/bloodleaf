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
| Write or move a page | `bloodleaf docs pages` |
| Add an image, a style or another file | `bloodleaf docs files` |
| Split a list, or work on tags or a feed | `bloodleaf docs lists` |
| Change `site.toml` | `bloodleaf docs settings` |
| Change anything in `templates/` | `bloodleaf docs templates` |
| Fix a problem by its code, such as `[link-missing]` | `bloodleaf docs errors` |
| Touch `promises.toml` | `bloodleaf docs promises` |
| Touch `[[evidence]]` in a page | `bloodleaf docs evidence` |
| Use `diff`, `trace` or JSON output | `bloodleaf docs commands` |
| Set up a site | `bloodleaf docs start` |
| Put a site online | `bloodleaf docs deploy` |

A link in it such as `lists.md#tags` means the part "Tags" of `bloodleaf docs lists`.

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
- **Your own settings** go under `[extra]`, in a page or in `site.toml`. Templates read them as `page.extra` and `site.extra`.
- **HTML and scripts** go in templates. In Markdown they show up as text.
- **Links** go to a page by its file, `../about.md`, and to a file in `static/` from the top, `/photo.jpg`.
- **An address** comes from the name of the file. When you rename a page, keep the old address in `aliases`.
- **Promises and evidence** are the owner's checks on what pages say. When one fails, correct the page. If the check
  itself seems out of date, ask the person first.
