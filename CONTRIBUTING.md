# Contributing to Bloodleaf

Thank you for looking! There are two ways to help, and neither needs an account anywhere but on GitHub.

- **[Open an issue](https://github.com/imsus/bloodleaf/issues)** for a mistake, a question or an idea. This is open to everyone.
- **Read the code and tell us what you find.** [Read the code](#read-the-code) says where to start.

Only collaborators can open pull requests. If you have already fixed something, open an issue, and describe the change or link
to your fork.

## Report a mistake

Tell us these four things:

1. **What you did:** the command, and the smallest site or page that shows it.
2. **What happened:** the whole message. It ends with a code, such as `[link-missing]`.
3. **What you expected.**
4. **Your version and system:** what `bloodleaf --version` says, and macOS or Linux.

A message that you didn't understand is a mistake too. Please report it, also when you found the answer later.

### Report a security hole

Please don't open an issue for something that others could misuse, because everyone can read issues. Instead,
[report it privately](https://github.com/imsus/bloodleaf/security/advisories/new): only you and the maintainers can see that.

## Suggest an idea

Tell us what you wanted to do, and not only what Bloodleaf should have. Look at the [roadmap](ROADMAP.md) first: it says what is
planned, and what isn't and why. We only build what somebody needs now, so a real example helps most.

## Read the code

You don't have to read everything. The code is in `src/`, in folders that follow a build, and **a folder only uses the ones above
it**:

| Folder | What to look for |
| --- | --- |
| `core` | How a problem is reported, and how settings are read |
| `content` | What happens to one page, from its file to HTML |
| `site` | What templates see |
| `render` | How all finished files are made, in memory |
| `output` | How they get on the disk |
| `checks` | What stops a build |
| `review` | `diff` and `trace` |
| `commands` | What each command does, and the server of `dev` |

`template/` is the template language. It is a package of its own, and knows nothing about sites.

[ARCHITECTURE.md](ARCHITECTURE.md) says what each file does, and why things are the way they are.

### Follow one build

These functions are `bloodleaf build`, in this order:

1. `run` in `src/commands/main.blood` starts the command.
2. `load` in `src/content/source.blood` reads all files, and `Page.parse` in `content.blood` reads one page.
3. `Memory.fill` in `src/content/memory.blood` turns the Markdown into HTML.
4. `plan` in `src/render/build.blood` makes every finished file, in memory.
5. `check_finished` in `src/checks/finished.blood` looks for links that lead nowhere, and the like.
6. `publish` in `src/output/output.blood` writes the files, unless there was a problem.

### Check that it is safe

These are the questions we would ask about a program like this, and where the answers are:

| Question | Where to look |
| --- | --- |
| What can it write or delete? | `src/output/` and `src/commands/new.blood`. `src/review/` writes too, but only to files in memory: look for `MemFs` |
| Can somebody else reach `dev`? | `src/commands/dev.blood`. It only listens on your own computer |
| Can text on a page become a script? | `template/html.blood` for templates, and `src/content/markdown.blood` for Markdown |
| What can a function touch? | Its first line. After `needs` is everything it may use, such as `std.sys.Fs` for files. Blood refuses a function that uses more |
| Which code isn't ours? | `deps` in `package.blood`. All of it comes with Blood |

To see all functions that can touch files, run:

```sh
grep -rn "needs {.*Fs" src
```

## Change the code

This part is for collaborators, and for everyone who wants to try something in a copy of their own.

### Set up

You need a Mac with Apple silicon or a computer with Linux, and [Blood](https://blood-lang.org) **0.0.24**. Blood changes with
every release, so another version won't do. Then run:

```sh
git clone https://github.com/imsus/bloodleaf
cd bloodleaf
blood pkg fetch
sh scripts/check.sh
```

`scripts/check.sh` runs everything that GitHub runs: all tests, the documentation, and a few checks of the code itself. If it ends without
an error, you are ready.

### Try your change

To run Bloodleaf from the code on the example blog, use:

```sh
blood build bloodleaf.main -o bloodleaf
./bloodleaf dev examples/blog
```

To run only the tests with a word in their name, use:

```sh
blood test -k "promise"
```

### Before you call it done

- **Add a test** that fails without your change. The tests for `links.blood` are beside it, in `links_tests.blood`.
- **Change the documentation** in `site/content/` when people who use Bloodleaf will notice, and add a line to
  [CHANGELOG.md](CHANGELOG.md). `scripts/check.sh` says which files to make again.
- **Follow the rules** in [AGENTS.md](AGENTS.md#rules). They are short, and they are for people too.
- **Measure** when you change how pages are read, made or written. [The benchmark](docs/BENCHMARK.md) says how.
- **Run `sh scripts/check.sh`.**

If you use an AI agent, it reads `AGENTS.md` by itself. Read what it wrote before you share it: you should be able to explain every
line.

### Where a change goes

| To change | Start in |
| --- | --- |
| A method for templates, such as `.upper()` | `template/methods.blood`, and `site/content/methods.md` |
| What a page can have at its top | `src/content/settings.blood` and `Page.parse` in `content.blood` |
| What templates know about a page | `PAGE_KEYS` in `src/site/site.blood`, and `site/content/data.md` |
| A check of the finished site | `src/checks/`, called from `finished.blood`, and `site/content/errors.md` |
| A command | `Command` in `src/commands/main.blood`, and `site/content/commands.md` |
