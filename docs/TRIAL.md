# Trial: moving a real site to Bloodleaf

Done 2026-12-27 with Bloodleaf 0.4.0. The site was [Jekyll's own](https://jekyllrb.com), from the `docs/` folder of
[its project](https://github.com/jekyll/jekyll) at commit `97c3bdc`: 102 posts, 90 pages of documentation, 9 tutorials
and 11 other pages. It has the MIT licence. The copy was compared with the public site and never published.

**Answer: it works.** The whole site builds, and looks almost the same. But Bloodleaf kept silent about code that it
published as text, and that has to change first.

## How close the copy is

- **Text:** 206 pages have the same address in both. On 193 of them the text is the same, apart from emoji, the "Back"
  and "Next" links, and curly quotes and dashes.
- **Addresses:** 3 of 209 differ. Jekyll put those posts on the day before, because of its time zone.
- **Links:** Bloodleaf found one that is broken on the public site too, from the page about security to the team.
- **Speed:** 210 pages build in 0.3 s.

Menus, tags, lists, layouts and chosen addresses all worked. The menus moved from data files to `[extra]` in
`site.toml`. The finished CSS came from the public site, because the original is written in Sass.

A script of about 150 lines changed the pages, and the templates were written again. The script was only for this site,
so it isn't kept.

## What was hard

| Problem | How often |
| --- | --- |
| Leftover code, such as `{% include … %}` and `{: .note }`, is published as text without a warning | 97 pages have such code |
| Embedded videos (`<iframe>`) show as code, also without a warning, even with `unsafe_html = true` | 2 pages |
| Dates with a time are refused. Without it, two releases from one day are in the wrong order | 107 pages |
| `.markdown` files are refused, with the wrong advice to move them to `static/` | 96 pages |
| An old address that sends people on needs an HTML file in `static/`, made by hand | 18 addresses |
| Tables and lists made from data files, in the middle of a text | 7 pages |
| Links to the previous and next page need a long loop in the template (corrected 2026-12-28: this said that they can't be made) | 18 pages |
| Headings get another name after `#`, so links from other sites miss their place. `{#name}` shows as text | 30 headings |
| A feed for one tag, such as only releases | 1 feed |
| No colours for Ruby and Liquid, the template language of Jekyll | 144 code blocks |

Smaller things: footnotes are refused with a clear message (they work since 1.1.0), but emoji such as `:tada:`, names such as `@someone`, and
Markdown inside an HTML block stay as they were written. In a template, `and` instead of `&&` only gives "expected
`)`".

## What follows for 0.5

1. **Report leftover code and blocked HTML**, with the line and a fix. This comes first, because it breaks our rule
   to report every problem.
2. **Accept dates with a time**, and use it for the order.
3. **Accept `.markdown` files.**
4. **Old addresses** that send people on to the page.
5. **Own names for headings**, such as `## Install {#install}`.

Not planned: data files inside a text. Only 7 pages need them, and they would make the language much bigger. Links to
the previous and next page could come later.

## How far to trust this

- It is one site, and a demanding one: it documents Jekyll itself, so its texts are full of template code. A normal
  blog should be easier.
- The person who moved it knows Bloodleaf well. Whether someone new can do it is still open.
- The texts were compared by a script. Only a few pages were compared by eye, and only on a wide screen.
