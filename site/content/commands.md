+++
title = "Commands"

[[evidence]]
claim = "Uses another port than 4000"
file = "../main.blood"
has = 'default: "4000"'

[extra]
description = "What each command does, its options, and what it answers to scripts."
+++

| Command | Does |
| --- | --- |
| `bloodleaf new DIR` | Makes a new site |
| `bloodleaf docs PAGE` | [Since v0.9.0] Shows a page of this manual, for the version you have. Without a page, lists them |
| `bloodleaf dev` | Shows the site while you work on it, and reloads on each change |
| `bloodleaf check` | Looks for problems and writes nothing |
| `bloodleaf diff COMMIT` | Shows what your changes do to the finished site. Without a name, since your last commit |
| `bloodleaf trace PAGE` | [Since v0.2.0] Shows [which file and line a text comes from](#find-where-a-text-comes-from) |
| `bloodleaf build` | Writes the site to `public/` |
| `bloodleaf preview` | Shows what `build` wrote |

`dev`, `check`, `build` and `preview` work in the folder you are in. To use another one, name it:
`bloodleaf build my-site`. For `diff` and `trace`, write `--dir my-site`.

## Options

| Option | For | Does |
| --- | --- | --- |
| `--drafts` | `dev`, `check`, `diff`, `trace`, `build` | Includes drafts |
| `--json` | `check`, `diff`, `trace`, `build` | Prints the result as JSON |
| `--out FOLDER` | `build`, `preview` | Uses another folder than `public/` |
| `--text TEXT` | `trace` | The text to look for |
| `--port PORT` | `dev`, `preview` | Uses another port than 4000 |

## Find where a text comes from

[Since v0.2.0] You see a mistake on a page and want to know which file to change. Give the address of the page
and the text:

```sh
bloodleaf trace /blog/hello/ --text "3 March"
```

```text
Posted on 3 March
  templates/post.html:9     <p>Posted on {{ page.date.date('j F') }}</p>
  content/blog/hello.md:3   date = 2026-03-03
```

The first line printed the text. The ones after it are where its value was handed on and written. When the text is
on the page more than once, you see each place.

It also finds page titles, descriptions, the text of images, and the addresses of links. It can't find what a
script adds later.

Without `--text`, it lists the files a page is made from. With a template, such as
`bloodleaf trace templates/post.html`, it tells which pages use it.

## For scripts and agents

| Exit status | Means |
| --- | --- |
| 0 | All is well. `diff` also gives 0 when it finds changes |
| 1 | The site has problems |
| 2 | The command is wrong |

`bloodleaf check --json` prints this on one line:

```json
{
  "schema": 1,
  "problems": [
    {
      "code": "link-missing",
      "file": "content/about.md",
      "at": { "line": 5, "column": 8 },
      "message": "`team.md` leads nowhere: there is no page `content/team.md`",
      "fix": "correct the name of the file"
    }
  ]
}
```

`at` and `fix` can be `null`. `schema` goes up when a field changes its meaning or goes away. A
[code](errors.md) never changes once it is released.

[Since v0.2.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.9.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
