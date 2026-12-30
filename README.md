# Bloodleaf

Bloodleaf turns Markdown files into a website of plain HTML files. It is one program, written in
[Blood](https://blood-lang.org), and it is made for sites that people and AI agents edit together:

- **`diff` shows what a change does to the finished site**, not to its source. Lost pages, titles and
  headings come first, and an edit on 400 pages is one entry.
- **Mistakes stop the build.** A misspelled name in a template is an error with a line number and a fix,
  not an empty space on your site.
- **A failed build changes nothing.** The new site is written beside the old one first, and only then takes its place.

[![A café on New Year's Eve, with nobody at the tables](site/static/film.jpg)](https://imsus.github.io/bloodleaf/#film)

**[Watch the film](https://imsus.github.io/bloodleaf/#film)**: one small change on New Year's Eve, in 90 seconds with sound.

Bloodleaf is young, and versions before 1.0 can change how it works. Its tests pass on macOS with Apple silicon, and on Linux with Intel or ARM.

## Start

```sh
curl -fsSL https://imsus.github.io/bloodleaf/install.sh | sh
bloodleaf new my-site
cd my-site
bloodleaf dev
```

**[Read the documentation](https://imsus.github.io/bloodleaf/)**: how to write pages, templates, all commands
and every error code. It is made with Bloodleaf, from [site/](site). [examples/blog](examples/blog) is a small
blog to copy from, and [examples/languages](examples/languages) a site in two languages.

The [roadmap](ROADMAP.md) says what comes when, and [ARCHITECTURE.md](ARCHITECTURE.md) explains how it works.

## Work on Bloodleaf

[CONTRIBUTING.md](CONTRIBUTING.md) says how to report a mistake, where to start reading the code, and how to change it.
[AGENTS.md](AGENTS.md) has the rules, for people and AI agents, and [CHANGELOG.md](CHANGELOG.md) says what changed.

## License

[MIT](LICENSE). The program also contains parts of Blood, under [its license](THIRD_PARTY.txt).
The film is not under the MIT license: its voices were made with ElevenLabs.
