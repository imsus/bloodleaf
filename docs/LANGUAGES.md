# Languages (0.13)

The design. **Built.** [The guide](../site/content/languages.md) shows how to use it, and
[examples/languages](../examples/languages) is a small site to copy from.

## The idea

One site in several languages, with one set of templates. A translator gets one folder, and mistakes that only people who read
the other language would see are found by `check` and `diff`.

The main settings are at the top, as in a site with one language. Under `[languages.en]`, the main language only has its name.

```toml
title = "Heron Café"
language = "en"

[words]
read_more = "Read more"

[languages.en]
name = "English"

[languages.id]
name = "Bahasa Indonesia"
title = "Kafe Bangau"

[languages.id.words]
read_more = "Baca selengkapnya"
```

`content/menu.md` stays at `/menu/`, and `content/id/menu.md` is at `/id/menu/`.

## Folders, and not `menu.id.md`

Hugo and Zola can mark the language in the name of the file, and Astro and Starlight use folders. In Bloodleaf, the place of
a file is its address already, so a folder needs no new rule. Links between files keep working, also on GitHub.

The same path in two languages is the same page. `slug` changes the last part of an address, and the pages still belong together.
Folders have the same name in every language: `/id/blog/`, and not `/id/tulisan/`.

## What templates see

`site` is the one of the page's language:

| Name | In another language |
| --- | --- |
| `site.title` | Its own, or else the main one |
| `site.language` | Its code, such as `id` |
| `site.url` | Its home page, such as `/id/`. New, and `/` in the main language |
| `site.words` | Its own. New |
| `site.extra` | Its own settings on top of the main ones. A list is replaced as a whole |
| `site.pages` | Its own pages |
| `site.tags` | Its own tags |

**Words are strict, and `extra` isn't.** A word without a translation stops the build. Hugo shows the word of the main
language instead, and then nobody notices. `extra` also holds things that are the same everywhere, such as a picture, so what is
left out there keeps its main value.

## Translations of a page

`page.translations` lists the page in every language that has it, the main language first, and the page itself too. Each has
`language`, `name`, `title`, `url` and `address`. For a page that is only there in one language, the list is empty.

```html
<x-languages :page="page" />
```

This is a menu with the names of the languages, each in its own language, and `aria-current` on the one of this page. A page
without translations has no menu. `label` changes "Languages", which screen readers say.

`<x-head>` adds a link to each translation for search engines. Those only count with a full address, so a site without
`address` gets none. Later parts of a long list get none either, because they have no fixed partner in another language.

## Dates, notes, tags and feeds

The settings for a language have the same names as those at the top:

```toml
[languages.id.dates]
months = ["Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus", "September", "Oktober", "November", "Desember"]
days = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"]

[languages.id.markdown.notes]
tip = "Kiat"
```

- **Nothing is missing in silence.** When a page needs the name of a month or the word above a note and its language has none, the
  build stops. Nobody has to add names that no page uses. English is built in. A site with one language gets English for what
  it leaves out, as before.
- **Bloodleaf has no names for other languages**, because nobody here could check them all. Some languages also write a
  month in another way after a day, and only the site knows which of the two it needs.
- **Tags belong to one language.** `Kopi` is at `/id/tags/kopi/`. The same word in two languages is two tags, and they aren't linked.
- **A feed** has the title and the code of its language.

One thing is left: a note inside `markdown()` in a template gets the English word when its language has none.

## Keeping up

`check` counts the pages of the main language that have a translation, and names the others. It also names pages that are only
there in another language, because a wrong file name looks like that. None of this is a problem: a site can be translated
bit by bit.

`diff` names a page when a reader sees something new that came from its own file, and the file of a translation is the same as before.
- **A template counts for nothing**, because it changes every language.
- **Only the main language counts.** Otherwise every correction by a translator would ask for work on the main page.
- **Any change in the translation is enough.** Nobody can tell from outside whether it is the right one.

## Steps

1. **Settings, folders and `site` for each language.** **Built.**
2. **Translations.** `page.translations`, `<x-languages>` for a menu, and links between translations in `<x-head>`. **Built.**
3. **Dates, notes, tags and feeds.** Names of months and days, words above notes, and tags and feeds of its own. **Built.**
4. **`check` and `diff`.** `check` counts the pages that are translated. `diff` names a page that changed when its translations didn't, so
   that a new price doesn't stay old in another language. **Built.**
5. **Documentation**, an example, and the skill for AI agents. **Built.**

**Done when:** a site without `[languages]` comes out the same, byte for byte, and isn't slower.

## Not planned

- **The main language in place of a missing page.** Readers get a language they didn't ask for, and search engines get the
  same text twice. A page that isn't translated isn't in the menu for languages.
- **A page for all other languages** (`x-default`), because search engines don't need it.
- **Translating** by itself.
- **Sending people on** by the language of their browser. That needs a host that does it.
- **A domain for each language**, until someone needs it.
- **A setting for right-to-left.** A template can use `site.extra` for it.
