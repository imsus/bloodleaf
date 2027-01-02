# Bloodleaf and Hugo, the same mistakes

The evidence for [the comparison page](../site/content/bloodleaf-vs-hugo.md). Tested on 2027-01-02 with Hugo 0.174.0, the newest release, and
Bloodleaf just after 1.0.1. Both had the default settings and the same site of two pages, with one template.

Each mistake was made alone, in `content/x.md` or at the end of the page template. Then both built the site.

| Mistake | Written as | Hugo | Bloodleaf |
| --- | --- | --- | --- |
| Link to a page | `[menu](/menu/)`, and `[menu](menu.md)` | Exit 0, no message | `link-missing` |
| Link to a heading | `[a](/about/#nope)` | Exit 0, no message | `link-no-heading` |
| Image | `![a](/cat.jpg)` | Exit 0, no message | `link-missing` |
| Link in a template | `<a href="/menu/">` | Exit 0, no message | `link-missing` |
| Setting of a page | `drfat: true` | Exit 0, no message | `unknown-key` |
| Own setting in a template | `.Site.Params.descripton`, `site.extra.descripton` | Exit 0, empty | `template-name` |
| HTML | `a <kbd>Ctrl</kbd> b` | Exit 0, a warning, `<!-- raw HTML omitted -->` | `html-blocked` |
| Script | `<script>alert(1)</script>` | Exit 0, a warning, `<!-- raw HTML omitted -->` | `html-blocked` |
| Built-in name | `.Titel`, `page.titel` | Exit 1 | `template-name` |
| `relref` | `{{< relref "menu.md" >}}` | Exit 1, `REF_NOT_FOUND` | Doesn't have it |
| Footnote, which is no mistake | `a[^1]` | Works | `footnote-unsupported`. Works since 1.1.0 |

Hugo's documentation says of its [own link hook](https://gohugo.io/render-hooks/links/): "It does not log an error or warning if it
cannot resolve a destination." What Hugo has that Bloodleaf doesn't is from [its list of features](https://gohugo.io/about/features/).

Test again when either of them has a new version that changes this, and change the date on the page.
