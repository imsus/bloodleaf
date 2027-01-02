+++
title = "Commands"

[[evidence]]
claim = "The default is 4000"
file = "../src/commands/main.blood"
has = 'default: "4000"'

[extra]
description = "Every command with its options, and how to use them in scripts."
search_title = "Commands and options"
+++

## Introduction

You use Bloodleaf in a terminal. These are all commands:

| Command | Does |
| --- | --- |
| [`new`](#new) | Makes a new site |
| [`dev`](#dev) | Shows the site while you work on it |
| [`check`](#check) | Looks for problems |
| [`diff`](#diff) | Shows what your changes do to the finished site |
| [`trace`](#trace) | [Since v0.2.0] Shows where a text on a page comes from |
| [`build`](#build) | Writes the finished site |
| [`preview`](#preview) | Shows the finished site |
| [`docs`](#docs) | [Since v0.9.0] Shows this documentation |

To see the options of a command in your terminal, add `--help`:

```sh
bloodleaf build --help
```

By default, a command works on the site in the folder you are in. For `dev`, `check`, `build` and `preview`, you can name
another folder at the end. For `diff` and `trace`, use `--dir`:

```sh
bloodleaf build my-site
bloodleaf diff --dir my-site
```

## Creating a site {#new}

`new` makes a [small site](start.md#make-a-site) in a new folder:

```sh
bloodleaf new my-site
```

## Working on a site {#dev}

`dev` shows the site at <http://127.0.0.1:4000/>, and reloads your browser when you save a file. Problems are shown as warnings
where possible, so you can keep working:

```sh
bloodleaf dev
```

- `--port PORT` uses another port. The default is 4000.
- `--drafts` includes your [drafts](pages.md#drafts).

[Since v0.14.0] You can also [change text on the page itself](editor.md).

## Looking for problems {#check}

`check` finds the same problems as `build`, but writes nothing:

```sh
bloodleaf check
```

- `--drafts` includes your drafts.
- `--json` prints the problems [for a script](#using-bloodleaf-in-a-script).

[Since v0.13.0] When a site with [several languages](languages.md) has no problems, `check` also says how much of it is translated:

```text
No problems found in 10 pages.
Bahasa Indonesia: 4 of 5 pages translated
  not yet: content/news/new-oven.md
```

It also names pages that are "only in this language". That can be right, but look at the name of the file. When it differs from
the one in the main language, Bloodleaf doesn't know that they are the same page. With `--json`, you get the full lists under `languages`.

## Reviewing a change {#diff}

`diff` compares the finished site with your last commit, or with the branch, tag or commit that you name.
[Reviewing changes](review.md) explains the result:

```sh
bloodleaf diff main
```

- `--dir FOLDER` uses the site in another folder.
- `--drafts` includes your drafts.
- `--json` prints the changes for a script.

## Finding a text {#trace}

[Since v0.2.0] `trace` shows which file and line [a text comes from](review.md#finding-where-a-text-comes-from):

```sh
bloodleaf trace /blog/hello/ --text "3 March"
```

- `--text TEXT` is the text to look for. Without it, you get the files that the page is made from.
- `--dir FOLDER` uses the site in another folder.
- `--drafts` includes your drafts.
- `--json` prints the result for a script.

## Building the site {#build}

`build` writes the finished site to `public/`. When there is a problem, it stops and leaves the old site as it was:

```sh
bloodleaf build
```

- `--out FOLDER` writes to another folder.
- `--drafts` includes your drafts.
- `--json` prints the problems for a script.

Bloodleaf keeps a list of the files it wrote in `public/.bloodleaf`. If it finds a file there that it didn't write, it stops
instead of deleting it.

[Since v0.7.0] After a small edit, `build` only replaces the files that changed, one after another. If the power goes in
that short moment, some files can be new and others old. Build again to repair it.

## Showing the finished site {#preview}

`preview` shows what `build` wrote, at the same address as `dev`. Use it to look at the site once more before you publish:

```sh
bloodleaf preview
```

- `--out FOLDER` shows the site in another folder.
- `--port PORT` uses another port.

## Reading the documentation {#docs}

[Since v0.9.0] `docs` shows a page of this documentation, for the version you have. Without a name, it lists the pages:

```sh
bloodleaf docs templates
```

## Using Bloodleaf in a script

A script can see from the exit code whether a command worked:

| Exit code | Means |
| --- | --- |
| 0 | All is well. `diff` also gives 0 when it finds changes |
| 1 | The site has problems |
| 2 | The command is wrong |

To work with the problems themselves, add `--json`:

```sh
bloodleaf check --json
```

This prints everything on one line. Here it is over several lines, so you can read it:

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

Both `at` and `fix` can be `null`. An [error code](errors.md) never changes once it is released. When a field changes its
meaning or goes away, `schema` goes up.

[Since v0.2.0]: changelog.md#v0.2.0
[Since v0.7.0]: changelog.md#v0.7.0
[Since v0.9.0]: changelog.md#v0.9.0
[Since v0.13.0]: changelog.md#v0.13.0
[Since v0.14.0]: changelog.md#v0.14.0
