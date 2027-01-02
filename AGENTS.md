# Working on Bloodleaf

A static site generator in [Blood](https://blood-lang.org) 0.0.30. Blood changes with every release, so
use exactly this version. For people and AI agents alike.

## Check your work

```sh
sh scripts/check.sh              # everything CI runs
blood test -k "part of a name"   # only some tests
```

Run `scripts/check.sh` before you say that something works. If you change the release build, also run
`sh scripts/smoke.sh` on a binary made with `--release`.

## Where things are

[ARCHITECTURE.md](ARCHITECTURE.md) says what each folder in `src/` is for, and what each file may touch. In short: Load,
Parse, Index, Render, Write. The template language is in `template/`. Tests for `x.blood` are in `x_tests.blood`. [ROADMAP.md](ROADMAP.md) says what is
planned, and `docs/` why. `site/` is the homepage and the documentation. Change it together with the code.
**Every new feature gets a badge** with the version it first comes in, also before that version is out: write
`[Since v0.2.0]` before its text, and `[Since v0.2.0]: changelog.md#v0.2.0` at the end of the page, as `pages.md`
does. What was in 0.1.0 has none.

**Before you write or change a page in `site/content/`, read [docs/WRITING.md](docs/WRITING.md).** It says how the menu, a
page, a section and a sentence are built. A new page also goes in the menu in `site/site.toml`, in `scripts/manual.sh` and in
`skills/bloodleaf/SKILL.md`.

`skills/bloodleaf/SKILL.md` is what AI agents of our users read first. Keep it short, and put details in `site/`. After a
change in `site/content/` or `skills/`, run `sh scripts/manual.sh > src/commands/manual.blood`, which puts both in the program.

The examples and the times on the homepage come from `scripts/homepage.sh`, which runs the real program and reads
[docs/BENCHMARK.md](docs/BENCHMARK.md). When `scripts/check.sh` says that they are out of date, look at what changed, and then run
`sh scripts/homepage.sh site/templates/components`.

## Rules

- **The same input gives the same bytes.** Sort everything that comes from a folder or a map.
- **Only `output.blood`, `update.blood` and `new.blood` write or delete files.** Planning a site is pure.
- **A failed build changes nothing** in the finished site.
- **Report every problem at once**, as a `Problem` with a file, a line and a fix. Its `code` never changes
  once it is released.
- **No new dependencies** without a reason in ARCHITECTURE.md. Only `markdown.blood` calls `md`, only
  `yaml.blood` calls `yaml`, only `highlight.blood` calls `syntax`, and only `diagrams.blood` calls `mermaid`.
- **A folder in `src/` only uses the ones before it:** core, content, site, render, output, checks, review, commands. When
  two need the same thing, move it to the first of them. `scripts/check.sh` looks.
- **Don't build for later.** No options, layers or plugins that nothing uses yet.
- Check what Blood can do by running it. Its docs and your memory can be out of date.

## Traps in Blood 0.0.30

- Cutting a `str` in the middle of a character stops the program.
- "borrows … past its scope": add `.clone()` where the part is passed on.
- A layer declared inside a private service can't be provided from another file.
- Files can't be embedded in the binary, so `starter.blood` holds the new site as text.

## Changes

- Add a line to [CHANGELOG.md](CHANGELOG.md) when people who use Bloodleaf will notice, under
  `## Unreleased` at the top.
- Write docs and messages in plain words, for someone who doesn't know the code.
- **To release:** set the version in `package.blood` and `main.blood`, give it a part in CHANGELOG.md, and
  push a signed tag such as `v0.1.1`. That makes a draft release, which a person looks at and publishes.
  Then change the version in the install commands: in `site/content/start.md` and in the pages about hosts. The build stops
  until all of them have it.
