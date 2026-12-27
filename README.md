# Bloodleaf

Bloodleaf turns Markdown files into a website of plain HTML files. It is one program, written in
[Blood](https://blood-lang.org), and it is made for sites that people and AI agents edit together:

- **`diff` shows what a change does to the finished site**, not to its source. Lost pages, titles and
  headings come first, and an edit on 400 pages is one entry.
- **Mistakes stop the build.** A misspelled name in a template is an error with a line number and a fix,
  not an empty space on your site.
- **A failed build changes nothing.** The new site is written beside the old one first, and only then takes its place.

Bloodleaf is young, and versions before 1.0 can change how it works. Its tests pass on macOS with Apple silicon, and on Linux with Intel or ARM.

## Start

[Install Bloodleaf](https://imsus.github.io/bloodleaf/start/), then:

```sh
bloodleaf new my-site
cd my-site
bloodleaf dev
```

**[Read the documentation](https://imsus.github.io/bloodleaf/)**: how to write pages, templates, all commands
and every error code. It is made with Bloodleaf, from [site/](site). [examples/blog](examples/blog) is a small
blog to copy from.

The [roadmap](ROADMAP.md) says what comes when, and [ARCHITECTURE.md](ARCHITECTURE.md) explains how it works.

## Work on Bloodleaf

`sh check.sh` runs everything that CI checks. [AGENTS.md](AGENTS.md) has the rules, for people and AI agents,
and [CHANGELOG.md](CHANGELOG.md) says what changed.

## License

[MIT](LICENSE). The program also contains parts of Blood, under [its license](THIRD_PARTY.txt).
