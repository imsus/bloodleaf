+++
title = "Error codes"

[extra]
description = "Every code that Bloodleaf can give, what it means and what to do."
+++

## Introduction

When something is wrong, Bloodleaf names the file, the line and the column, and says how to fix it where it can. At the
end of the first line is a code in brackets:

```text
content/index.md:7:22: `abuot.md` leads nowhere: there is no page `content/abuot.md` [link-missing]
  fix: correct the name of the file
```

If the message isn't enough, look for the code on this page. The codes never change, so scripts can rely on them. You
always get all problems at once, so you don't have to build again after each fix.

## Pages

These are about the files in `content/`.

| Code | Means |
| --- | --- |
| `alias-taken` | [Since v0.5.0] A page or file still uses an address in `aliases`. See [Moving pages](pages.md#old-addresses) |
| `bad-alias` | [Since v0.5.0] An address in `aliases` doesn't start with `/`, doesn't end with `/` or `.html`, or has a character that can't be in an address |
| `bad-diagram` | [Since v0.12.0] A diagram has a mistake, or is of a kind that Bloodleaf can't draw. See [Diagrams](markdown.md#diagrams) |
| `bad-note` | [Since v0.12.0] A quote starts with a kind of note that doesn't exist, or with text on the same line. See [Notes](markdown.md#notes) |
| `bad-tag` | [Since v0.3.0] A tag is empty, or has a character that can't be in an address. Write `cpp` for C++ |
| `bad-toggle` | [Since v0.12.0] A `<details>` in Markdown isn't complete, or has something else in it. See [Toggles](markdown.md#toggles) |
| `bad-url` | The name of the file or its `slug` has a character that can't be in an address. Use letters, digits, `-`, `_` and `.` |
| `comment-visible` | Readers would see this HTML comment as text |
| `content-link` | A link in the file system, which isn't followed because it can lead out of the site |
| `content-missing` | There is no `content/` folder |
| `content-not-markdown` | Only `.md` and `.markdown` files belong in `content/`. Others go in `static/` |
| `feed-no-address` | [Since v0.3.0] A feed needs full addresses, so `site.toml` needs an [`address`](settings.md#the-address) |
| `feed-not-index` | [Since v0.3.0] Only an `index.md` lists other pages, so only it can have a `feed` |
| `footnote-missing` | [Since v1.1.0] The text uses a footnote such as `[^1]`, and there is no line that starts with `[^1]:`. See [Footnotes](markdown.md#footnotes) |
| `footnote-name-taken` | [Since v1.1.0] Two footnotes on a page have the same name |
| `footnote-unsupported` | This kind of footnote doesn't work, such as one with two paragraphs, or one in a list. Before 1.1.0, no footnote did. See [Footnotes](markdown.md#when-a-footnote-isnt-right) |
| `frontmatter-missing` | The page doesn't start with a part between two `+++` or two `---` lines |
| `frontmatter-unclosed` | The second `+++` or `---` line is missing |
| `heading-name-taken` | [Since v0.5.0] A heading has a name such as `{#install}`, and something else on the page has it too. See [Linking to a heading](markdown.md#links-to-a-heading) |
| `hidden-character` | [Since v0.2.0] There is a character here that nobody can see. It can also be in a template or in `site.toml` |
| `hidden-text` | [Since v0.2.0] Programs read this text, but people don't see it. See [Text that readers can't see](markdown.md#hidden-text) |
| `html-blocked` | [Since v0.5.0] Readers would see this HTML as text. See [HTML in Markdown](markdown.md#html) |
| `leftover-code` | [Since v0.5.0] This looks like code from another site generator, such as `{% include … %}`. Bloodleaf doesn't run it, so readers would see it. See [Replacing old code](migrate.md#replacing-old-code) |
| `link-missing` | [Since v0.1.1] A link leads to a page or file that isn't there, or to a draft |
| `link-no-heading` | [Since v0.6.0] The part of a link after `#` names something that isn't on that page, so readers would land at its top. See [Linking to a heading](markdown.md#links-to-a-heading) |
| `link-refused` | A kind of link that isn't allowed in Markdown, such as `tel:` or `javascript:` |
| `per-page-not-index` | [Since v0.3.0] Only an `index.md` lists other pages, so only it can have `per_page` |
| `slug-on-index` | An `index.md` takes its address from its folder, so it can't have a `slug` |
| `tag-spelling` | [Since v0.3.0] Two pages write the same tag in different ways, such as `Garden` and `garden` |
| `yaml-syntax` | [Since v0.4.0] The YAML between the `---` lines can't be read. See [Settings in YAML](migrate.md#settings-in-yaml) |
| `yaml-unsupported` | [Since v0.4.0] YAML gives `&`, `*`, `!` and `<<` a special meaning that Bloodleaf doesn't support |

## Settings

These are about `site.toml`, and about the part at the top of a page.

| Code | Means |
| --- | --- |
| `bad-address` | [Since v0.1.1] `address` isn't a whole address, such as `https://example.com` |
| `config-missing` | There is no `site.toml` in this folder |
| `empty-value` | A setting has no text in it |
| `language-code` | [Since v0.13.0] This isn't the code of a language, such as `id` or `pt-BR`, or it is the main language of the site |
| `language-empty` | [Since v0.13.0] There are no pages in the folder of this language |
| `missing-key` | A setting that is required isn't there |
| `toml-syntax` | This isn't correct TOML |
| `unknown-key` | There is no setting with this name. Your own go under `[extra]` |
| `word-missing` | [Since v0.13.0] A word in `[words]`, or the word above a kind of note, has no translation. Or a word is only in another language |
| `wrong-type` | The value is of the wrong kind, such as text where `true` or `false` belongs, or a `date` that isn't like `2027-01-31` or `2027-01-31 10:00`, or a day or time that doesn't exist |

## Templates

These are about the files in [`templates/`](templates.md).

| Code | Means |
| --- | --- |
| `template-circle` | Templates that use each other in a circle |
| `template-file-name` | A dot in the name of a template would be read as a folder |
| `template-missing` | A page asks for a template that isn't there |
| `template-name` | A name in a template that doesn't exist |
| `template-not-html` | Only `.html` files belong in `templates/` |
| `template-place` | A value in a place where escaping can't make it safe. See [Scripts and styles](templates.md#scripts-and-styles) |
| `template-syntax` | The template can't be read |
| `template-value` | A value that doesn't fit here, such as text in a loop |
| `templates-missing` | A site needs at least one template |

## Promises

These are about [`promises.toml`](promises.md).

| Code | Means |
| --- | --- |
| `promise-address` | [Since v0.3.0] An address that doesn't start with `/`, or has a `*` in the wrong place |
| `promise-broken` | [Since v0.3.0] The finished site breaks a promise |
| `promise-empty` | [Since v0.3.0] The promise has a name but no rule |
| `promise-name` | [Since v0.3.0] Two promises have the same name |
| `promise-no-pages` | [Since v0.3.0] The promise is about no page at all, so it checks nothing |
| `promise-setting` | [Since v0.3.0] `must_have` asks for something that isn't a setting of a page |

## Evidence

These are about the [evidence](evidence.md) at the top of a page.

| Code | Means |
| --- | --- |
| `evidence-claim` | [Since v0.4.0] The page doesn't say this, or not in these words |
| `evidence-no-file` | [Since v0.4.0] The file isn't there |
| `evidence-path` | [Since v0.4.0] The path doesn't start from the site folder, or it is a web address |
| `evidence-stale` | [Since v0.4.0] The file no longer has the text, so the page may be wrong |

## Files and builds

These are about reading your files and writing the finished site.

| Code | Means |
| --- | --- |
| `build-running` | Another build of this site is busy |
| `file-unreadable` | The system doesn't let Bloodleaf read this |
| `not-utf8` | The file isn't UTF-8 text |
| `output-clash` | Two files would be written to the same place |
| `output-foreign` | The new site would replace a file that Bloodleaf didn't write |
| `output-is-source` | The site would be written over its own source |
| `output-leftover` | A folder left from an earlier build has a file that Bloodleaf didn't write |
| `output-not-folder` | The place for the site is a file or a link |
| `output-unknown` | The folder has files, and nothing says that Bloodleaf wrote it |
| `output-write` | The system doesn't let Bloodleaf write there |
| `preview-missing` | There is no finished site here. Run `bloodleaf build` first |
| `static-name` | A file in `static/` has a name that can't be published |

## New sites, diff and trace

These are about [the commands](commands.md) `new`, `diff` and `trace`.

| Code | Means |
| --- | --- |
| `diff-git` | This Git repository can't be read |
| `diff-no-commit` | Git has no branch, tag or commit with this name |
| `diff-no-git` | The site isn't in a Git repository |
| `diff-no-site` | There was no site here yet in that commit |
| `new-not-empty` | The folder for the new site isn't empty |
| `new-not-folder` | There is a file or a link with this name |
| `new-write` | The new site can't be written |
| `trace-no-page` | [Since v0.2.0] There is no page with this address or file |
| `trace-no-text` | [Since v0.2.0] The text isn't on this page |

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.3.0]: changelog.md#v0.3.0
[Since v0.4.0]: changelog.md#v0.4.0
[Since v0.5.0]: changelog.md#v0.5.0
[Since v0.6.0]: changelog.md#v0.6.0
[Since v0.12.0]: changelog.md#v0.12.0
[Since v0.13.0]: changelog.md#v0.13.0
[Since v1.1.0]: changelog.md#v1.1.0
