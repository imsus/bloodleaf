+++
title = "Commands"

[extra]
description = "What each command does, its options, and what it answers to scripts."
+++

| Command | Does |
| --- | --- |
| `bloodleaf new DIR` | Makes a new site |
| `bloodleaf dev` | Shows the site while you work on it, and reloads on each change |
| `bloodleaf check` | Looks for problems and writes nothing |
| `bloodleaf diff COMMIT` | Shows what your changes do to the finished site. Without a name, since your last commit |
| `bloodleaf build` | Writes the site to `public/` |
| `bloodleaf preview` | Shows what `build` wrote |

`dev`, `check`, `build` and `preview` work in the folder you are in. To use another one, name it:
`bloodleaf build my-site`. For `diff`, write `--dir my-site`.

## Options

| Option | For | Does |
| --- | --- | --- |
| `--drafts` | `dev`, `check`, `diff`, `build` | Includes drafts |
| `--json` | `check`, `diff`, `build` | Prints the result as JSON |
| `--out FOLDER` | `build`, `preview` | Uses another folder than `public/` |
| `--port PORT` | `dev`, `preview` | Uses another port than 4000 |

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
