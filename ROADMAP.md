# Roadmap

Each milestone ends with something you can run. M0 to M8 are the MVP. Every milestone also needs
`blood check`, `blood test` and `blood lint` to pass.

```mermaid
flowchart LR
    M0 --> M1 --> M2 --> M4
    M0 --> M3 --> M4
    M4 --> M5 --> M6 --> M8
    M4 --> M7 --> M8
```

## M0: Skeleton

**Built.** All criteria pass on macOS. CI is written but hasn't run, so Linux is still unproven.

- **Objective:** a pinned, tested project with a working CLI.
- **Files:** `package.blood`, `main.blood`, `problem.blood`, `smoke.sh`, CI.
- **Depends on:** the name (see [NAMING.md](docs/NAMING.md)).
- **Accept when:** `--help` and `--version` work, bad usage exits 2, `--json` prints problems with stable
  codes, and CI passes on macOS and Linux.
- **Tests:** argument parsing, problem formatting.
- **Blood risk:** none left. `@derive(cli.Command)` gave help, suggestions and exit codes for free.

## M1: Load a site

**Built.** All criteria pass on macOS. Decided along the way:

- `title` is required, and dates are plain dates such as `2027-01-31`, so they sort correctly.
- Only `.md` files belong in `content/`. Other files and links are errors, not skipped, so nothing
  goes missing silently. Images go in `static/`.
- File names and slugs must be safe in a URL.

- **Objective:** read `site.toml` and `content/` into typed pages.
- **Files:** `fields.blood` (TOML with positions), `config.blood`, `content.blood`, `source.blood`.
- **Depends on:** M0.
- **Accept when:** three broken files produce three errors in one run, each with file, line and
  column; an unknown frontmatter key is an error.
- **Tests:** missing or unclosed frontmatter, CRLF, byte-order mark, invalid UTF-8, drafts. A
  property test that no input traps.
- **Blood risk:** slicing a `str` inside a character traps.

## M2: Markdown

**Built.** All criteria pass on macOS. `check` also reports three things `md` gets wrong without
saying so: links it would drop (such as `tel:`), comments readers would see, and footnotes. Footnotes work
since 1.1.

The heading IDs of `md` keep only ASCII letters and digits. Since 1.1, a heading with others gets the
name that GitHub makes, so `## Héllo` gets `héllo`, and `## 世界` gets `世界`.

- **Objective:** page bodies become HTML.
- **Files:** `markdown.blood`.
- **Depends on:** M1.
- **Accept when:** GFM works, headings have IDs, and raw HTML is escaped unless enabled.
- **Tests:** golden files in `src/content/golden/` for tables, code, links and escaping. A property test that page
  text never becomes a tag or attribute of its own.
- **Blood risk:** `md` has no footnotes or render hooks. Document it; don't work around it yet. In 1.1, footnotes came as
  marks around `md`, like notes and toggles.

## M3: Templates

**Built.** All criteria pass on macOS. Decided along the way:

- The language is Blade-like, not Jinja-like, with sections and components.
- It is a package of its own in this repository. No existing engine fits, see
  [RESEARCH.md](docs/RESEARCH.md#template-engines).
- `check` also reads `templates/`. Printing pages with them comes with M4.

- **Objective:** values, conditions, loops, includes, layouts with sections, components with slots.
- **Files:** `template/`, `source.blood`, [the documentation](site/content/templates.md).
- **Depends on:** M0. Can be built alongside M1 and M2.
- **Accept when:** an unknown variable names the template, line and column; include cycles are
  errors; text is escaped by default.
- **Tests:** each construct, most errors, and three property tests: page text never adds markup to a
  fixed page or to random templates, and no random template traps.
- **Blood risk:** none left for M4. 5,000 pages with 5,000 shared posts render in about 0.05 s.

## M4: Build

**Built.** All criteria pass on macOS. Decided along the way:

- A page uses the template `page`, unless it sets `template`.
- `check` does everything a build does except writing, so it finds the same problems. Both take
  `--drafts`.
- The new site is written beside the old one and swapped in. See
  [ARCHITECTURE.md](ARCHITECTURE.md#output).
- Rendering isn't parallel, because it isn't what takes the time.

- **Objective:** `build` writes a complete site.
- **Files:** `site.blood`, `build.blood`, `output.blood`.
- **Depends on:** M2, M3.
- **Accept when:** static files are copied; two builds are byte-identical; a failed build changes
  nothing; stale files go; an unknown non-empty output folder is refused; files are `0644`; every page lists its inputs;
  `check` reports problems without writing.
- **Tests:** whole builds in `MemFs`; modes and cleanup on a real disk; duplicate URLs.
- **Model check:** describe the output swap as a small `verify` model and try every failure point. The
  old or new site is always complete, and files we didn't write are never deleted. This proves the
  design, not the code, so also run the real code in `MemFs` with a failure at each step.
- **Blood risk:** the `Fs.write` trap. Add a test or lint so nobody reintroduces it.

## M5: New site

**Built.** All criteria pass on macOS. Decided along the way:

- The starter is a small blog that shows a layout, a component, a listing and a menu.
- The title comes from the folder's name. The first post has no date, so the same version always makes
  the same site.
- Only `.git` and `.DS_Store` may already be in the folder. If something fails, what was made is
  deleted again.

- **Objective:** `new my-site` creates a site that builds.
- **Files:** `new.blood`, `starter.blood`.
- **Depends on:** M4.
- **Accept when:** `new` then `build` succeeds, and an existing non-empty folder is refused.
- **Tests:** scaffold and build in one test.
- **Blood risk:** none left. Blood 0.0.30 has no way to embed files, so they are string constants.

## M6: Dev server

**Built.** All criteria pass on macOS. Decided along the way:

- `dev` keeps the site in memory instead of a temporary folder.
- With 5,000 pages, a save shows up after about a second, and an idle server uses almost no CPU.

- **Objective:** `dev` serves, watches and reloads; `preview` serves the built output.
- **Files:** `dev.blood`.
- **Depends on:** M4.
- **Accept when:** saving a file reloads a real browser; a broken file shows its error and the
  server recovers after the fix; a busy port gives a clear message; Ctrl-C exits cleanly.
- **Tests:** loopback requests, one socket test, and a watch test on macOS and Linux.
- **Blood risk:** `watch` needs an FFI declaration, and any trap kills the server. `watch` and `http`
  also widen what our package may do: network, processes, random numbers and foreign calls.

## M7: Diff

**Built.** All criteria pass on macOS. Decided along the way:

- `diff` without a name compares with the last commit.
- Grouping whole paragraphs hid a wrong number among 50 harmless edits, so edits are grouped by the words
  that changed.
- Known limits: a renamed page shows as one gone and one new, files kept in Git LFS always look changed,
  and links in CSS aren't followed.

- **Objective:** `diff main` shows what a change does to the finished site, and why.
- **Files:** `diff.blood`, `html.blood`, `history.blood`.
- **Depends on:** M4, including its per-page record of inputs.
- **Accept when:** a one-line template edit across 100 pages is reported as one group naming the
  template; a price change shows old and new text; a removed URL lists the pages linking to it; no
  change reports nothing.
- **Tests:** each case above in `MemFs`; text and `--json` agree.
- **Blood risk:** `pkg/git` is marked early. The smoke test checks it against repositories made by real
  `git`: loose and packed files, branches, a subfolder and a linked worktree.
- **Then try it:** the planted-mistakes test in [AGENTIC.md](docs/AGENTIC.md#what-could-prove-this-wrong).

## M8: Release 0.1

**Released as 0.1.0.** CI passes on macOS and Linux. Still open:

- Let someone who hasn't seen the project follow the README. We moved [a real site](docs/TRIAL.md) ourselves.
- Ask a trademark lawyer before spending real money on the name. A [first search](docs/NAMING.md#trademarks) found
  nothing.

- **Objective:** someone else can use it.
- **Files:** `README.md`, `LICENSE`, `examples/blog/`, release workflow.
- **Depends on:** M5, M6, M7.
- **Accept when:** a person who hasn't seen the project publishes a site using only the README, and
  a real site has been moved to it.
- **Tests:** CI builds the example site from the release binary.
- **Blood risk:** a compiler release may land mid-way. Stay on the pin until 0.1 ships.

## After the MVP

| Version | Adds |
| --- | --- |
| 0.2 | Checked links and links to `.md` files, a base address, a sitemap, a homepage and docs site, Markdown copies, line-level `trace`, hidden-text checks. Released |
| 0.3 | Tags, pagination, RSS, promises. Released |
| 0.4 | YAML frontmatter, evidence, syntax highlighting. Released |
| 0.5 | What [moving a real site](docs/TRIAL.md) showed: report leftover code and blocked HTML, dates with a time, `.markdown` files, old addresses that send people on, own names for headings. Released |
| 0.6 | Check that links to a heading lead to one that is there, links to the previous and next post. Released |
| 0.7 | Faster builds over an earlier site: only write what changed, and [the benchmark](docs/BENCHMARK.md) measured again. Released |
| 0.8 | More for templates, with the names of Laravel: names of your own, lists, text and a table of contents. Released |
| 0.9 | A skill for AI agents, the manual in the program, and the right cause for each change in `diff`. Released |
| 0.10 | `dev` only works on [pages that changed](ARCHITECTURE.md#what-dev-remembers), new documentation, and an install command. Released |
| 0.11 | [Code that is easier to read and check](#easier-to-read-and-check-011). Nothing changes for people who use Bloodleaf. Released |
| 0.12 | [Built-in components](docs/COMPONENTS.md): tags for the `<head>`, page links and contents, and notes, captions, toggles and diagrams in Markdown. They bring the right HTML, and no looks. Released |
| 0.13 | [Several languages](docs/LANGUAGES.md): a folder for each, words that can't be forgotten, links between translations, and a `diff` that finds old ones. Released |
| 0.14 | The first part of [the editor on the page itself](#an-editor-on-the-page-itself-10): blocks of Markdown, the title and the date. Released |
| 0.15 | [Versions in the links to CSS and pictures](#changed-css-and-pictures-015), so that nobody sees an old file. Released |
| 0.16 | Another image in dark mode, by the name of the file. Released |
| 1.0 | "What changed" and ["Publish"](#publishing-from-the-editor-10) in [the editor](#an-editor-on-the-page-itself-10), with Git. Released |
| 1.1 | [Footnotes](site/content/markdown.md#footnotes) in Markdown, and [names for headings](site/content/markdown.md#links-to-a-heading) in every script, as on GitHub. Not released yet |
| Later | More to change in the editor: a new post, the author, settings of your own and `site.toml`. Breadcrumbs, collection schemas, MCP server |
| Only if needed | Remembering pages between runs of `build`, extensions |

### Easier to read and check (0.11)

So that a person can check the code without reading all of it, and change one part without knowing the others.

1. **Folders** that follow a build. [ARCHITECTURE.md](ARCHITECTURE.md#modules) lists them. No code changes. **Built.**
2. **One direction.** A folder only uses the ones above it. What several folders need moved to the lowest of them, and
   `check.sh` refuses new uses that go the other way. No code changed, it only moved. **Built.**
3. **Shorter functions.** 12 of 464 were longer than 60 lines. The 9 that did several jobs, one after the other, are split.
   Those that are left are one long `match` or loop with a part for each kind of thing, such as `follow` in
   `template/html.blood`. They are easier to read in one piece. **Built.**
4. **[CONTRIBUTING.md](CONTRIBUTING.md):** how to report a mistake, what to read first, and how to set up. **Built.**

**Done when:** the finished site is the same, byte for byte, and Bloodleaf isn't slower and doesn't need more memory than
before: 0.11 s after an edit with 1,000 posts, and 141 MB for 5,000. Measure both before and after each step.

**Not planned:** plugins, more layers, or a package for each folder. See
[Extensibility](ARCHITECTURE.md#extensibility).

### Homepage and docs site (0.2)

**Built** with Bloodleaf itself, in [site/](site), for `bloodleaf.imsus.dev`, on Cloudflare Pages. Each push
to `main` publishes it with the Bloodleaf from that same commit, so each feature that came after 0.1.0 has a
badge with its version, such as "Since v0.2.0".

### An editor on the page itself (1.0)

You run `bloodleaf dev`, open your own site and click on what you want to change. It changes in the same place, and Bloodleaf
writes it in the file it came from. There is no separate admin, and the files stay the only truth.

**For one person**, who has the site on their own computer. Other authors don't sign in: an author is
[a page and a setting](site/content/authors.md), and that already works.

| You click on | What gets saved |
| --- | --- |
| A paragraph or another block, which shows its Markdown | Those lines in the file of the page |
| The title, the date or a setting of your own | That line of the settings |
| The author | The setting in the post, with a choice from the authors there are. A new name makes their page |
| Something from `site.toml`, such as the menu | That line, after saying on how many pages it is |
| Text from a template | Nothing. It says which file and line |
| "New post" | A new file, with a title and the date of today |

Before you publish, "What changed" shows what `diff` says, and whether the checks pass. "Save" has no
green tick, because it changes a file on your computer and publishes nothing.

**Built, for 0.14:** all blocks of Markdown, the title and the date, a switch between editing and looking, and "Undo". "What
changed" and "Publish" come in 1.0, and the rest of the table after that. A trial with one paragraph came first. On 266 Markdown files of other projects:

1. **We know where a text starts and ends.** Of 5,526 blocks, none was in the wrong place, and 5,512 can be changed. The
   others are pieces of HTML, such as a closing tag.
2. **The rest of the file stays the same.** Bloodleaf reads the page again before it writes, and refuses when anything else
   would change.
3. **No other website can write files.** [ARCHITECTURE.md](ARCHITECTURE.md#dev-server) says how.

There is no key to switch editing on and off, because browsers already use Cmd+E and Ctrl+E.

**Not planned:** accounts, roles, editing online and a database. Nothing of the editor is in the finished site.

### Publishing from the editor (1.0)

The editor is a CMS that keeps everything in Git. Most hosts publish a site when you push it, so "Publish" can do that for you:

1. **"What changed" comes first:** the pages that are different, and whether the checks pass. With a mistake, you can't publish.
2. **"Publish" commits the changed files in `content/` and pushes them,** with the `git` and the sign-in that you already have. Bloodleaf
   never asks for a password or a key.
3. **First it says "Sent".** It says "✓ Published" only when the new version is at the `address` in `site.toml`, because the host still
   has to build the site.

**Limits:** no button for a site without Git, or without a place to push to. Changes outside `content/` stay out, and it says so. It never
forces a push: when someone else changed the site, it stops.

**Built:** as above. What will be sent is built first from Git, and not from the disk, because a picture that isn't in Git yet would be
missing on the host. To see whether it is published, we ask the website with `curl`: the part of Blood for safe connections isn't ready for
that yet. While it pushes, `dev` waits, so other pages load a moment later.

### Changed CSS and pictures (0.15)

Someone replaces `cat.jpg` with another picture and keeps the name. Browsers and hosts look at the name, so some visitors
see the old picture. On 2026-12-28 we left this for later, because Netlify and Cloudflare Pages let browsers ask each time,
and GitHub Pages allows 10 minutes. On 2026-12-30 it happened on our own website: a rule in `_headers` made Cloudflare keep an
old script, also after its time was over.

**Built:** `build` adds a version made from the content of the file to each link, as in `/img/cat.jpg?v=3f9a1c02`. Another
picture under the same name gets another link, so nobody sees the old one, and a file that didn't change keeps its link.

- **The file keeps its name.** With a new name, `build` would remove the old file, and a page that a browser still has would
  lose its styling.
- **Where:** links to files in `static/`, in Markdown and in templates, also in `srcset` and with the full address, as in
  `og:image`. The same input still gives the same bytes.
- **It is the last step of `build`**, on finished pages. So `diff` says once that a picture changed, and doesn't name each page
  that shows it, and `dev` has nothing to remember.
- **Not in stylesheets and scripts**, which are copied as they are, nor in RSS and the Markdown copies. The guide says to use
  [a new name](site/content/files.md) for a file that only a stylesheet uses.
- **What it costs:** about 0.15 seconds for 5,000 pages with a picture each, measured on 2026-12-31. That was 1.3 seconds for a
  first build.

**Not planned:** making pictures smaller, or joining and shrinking CSS and scripts. Those need more than a link.
