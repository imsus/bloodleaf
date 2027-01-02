# Architecture

Status: built up to 0.10. The evidence is in [RESEARCH.md](docs/RESEARCH.md), and what makes Bloodleaf different is
in [AGENTIC.md](docs/AGENTIC.md).

## Core idea

A build is four stages. Only the first and last touch the disk.

```mermaid
flowchart LR
    A[Load<br/>needs Fs] --> B[Parse<br/>pure]
    B --> C[Index<br/>pure]
    C --> D[Render<br/>pure]
    D --> E[Write<br/>needs Fs]
    B -. problems .-> F[Report]
    C -. problems .-> F
    D -. problems .-> F
```

If any stage reports an error, nothing is written, so a failed build leaves the last good site in
place. Blood's `needs` clause keeps this honest: a render function that tries to read a file won't
compile unless its signature says so.

Nothing runs in parallel yet. A new site of 5,000 pages takes 1.2 s on a Mac, and 0.5 s after an edit. About
0.3 s of that is our own work, and most of the rest is the system creating files.
[BENCHMARK.md](docs/BENCHMARK.md) compares it with other generators.

## Modules

The code is in `src/`, in folders that follow a build. The template language is a package of its own, in `template/`. Tests are
beside the code, as `*_tests.blood`. `src/content/golden/` has Markdown with the HTML that should come out.

| Folder in `src/` | Job |
| --- | --- |
| [`core/`](#core) | What everything else uses: problems, `site.toml` and small helpers |
| [`content/`](#content) | Reads the files of a site, and knows everything about one page |
| [`site/`](#site) | What templates see of the site as a whole: lists, tags, previous and next |
| [`render/`](#render) | Makes the finished files, in memory |
| [`output/`](#output) | Writes them to the disk |
| [`checks/`](#checks) | Looks for mistakes in the finished site: links, promises, evidence |
| [`review/`](#review) | Explains what changed, and where a text comes from |
| [`commands/`](#commands) | The program itself, and what each command does |

**A folder only uses the ones above it.** So you can read them from top to bottom, and a change in one can't break those above
it. `scripts/check.sh` refuses anything else, with the uses that Blood itself counts. Tests may use everything.

All of `src/` is one package and one namespace, so a file can move without a change in the code. More packages would only
add paperwork: `template/` is one because it knows nothing about sites.

### core

| File | Job | Needs |
| --- | --- | --- |
| `problem.blood` | One error type and how it prints. Reports a mistake on many pages once | none |
| `text.blood` | Small helpers for text, addresses and messages | none |
| `config.blood` | `site.toml` into a typed `Config` | none |
| `fields.blood` | TOML with positions: typed lookups and unknown keys | none |
| `yaml.blood` | The YAML of a page as the same `Fields`. The only file that calls `yaml`, which existing sites need and Blood ships | none |

### content

| File | Job | Needs |
| --- | --- | --- |
| `source.blood` | Walk and read input files | `Fs` |
| `components.blood` | The built-in components, as text. A site that has one with the same name uses its own | none |
| `content.blood` | One Markdown file into a `Page`, with its address | none |
| `settings.blood` | The settings at the top of a page: finds them, and reads tags, old addresses and evidence | none |
| `markdown.blood` | The only file that calls `md` | none |
| `headings.blood` | Gives a heading the name in `{#name}`. `markdown.blood` calls it before and after `md`. Lists them for `page.headings` | none |
| `heading_names.blood` | Gives a heading with letters outside ASCII the name that GitHub makes. `markdown.blood` calls it before and after `md` | none |
| `notes.blood` | Turns a quote that starts with `[!NOTE]` into a note. `markdown.blood` calls it before and after `md` | none |
| `footnotes.blood` | Finds `[^1]` and `[^1]: the note`, and every mistake in them. Moves the notes to a list at the end. `markdown.blood` calls it before and after `md` | none |
| `dark.blood` | Finds pictures for dark mode, and adds them to images in Markdown | none |
| `captions.blood`, `toggles.blood` | The same for an image with a title, and for `<details>` | none |
| `highlight.blood` | Colours in code blocks. The only file that calls `syntax`, which Blood ships and which saves us a lexer for each language. HTML is our own | none |
| `diagrams.blood` | Drawings for code blocks in the language `mermaid`. The only file that calls `mermaid`, which Blood ships. Reading diagrams and finding a place for each part is a program of its own, and the other way is a large script for each visitor. It makes Bloodleaf 0.6 MB bigger. `color` is only there because `mermaid` wants its colours in it | none |
| `leftover.blood` | Find code from other generators and blocked HTML that readers would see. `markdown.blood` calls it for each block | none |
| `hidden.blood` | Finds characters that only programs would read | none |
| `html.blood` | Splits HTML into tags and texts, finds links and comments | none |
| `page_links.blood` | The links in a page. Turns `other.md` into an address | none |
| `page_text.blood` | What people see or hear of a finished page, as plain text | none |
| `rules.blood` | Reads `promises.toml` | none |
| `memory.blood` | What `dev` keeps of pages that didn't change. A build that runs once starts with an empty one | none |
| `editable.blood` | For the editor in `dev`: where blocks, titles and dates are in a file, and the file after a change | none |

### site

| File | Job | Needs |
| --- | --- | --- |
| `site.blood` | What templates see: `site`, `page` and listings | none |
| `tags.blood` | Groups pages by their tags | none |
| `pager.blood` | Splits long lists over several pages | none |
| `translations.blood` | Finds the same page in other languages, and counts what is translated. `site.blood` calls it | none |
| `neighbours.blood` | Finds the pages before and after a page in its list. `site.blood` calls it | none |

### render

| File | Job | Needs |
| --- | --- | --- |
| `printed.blood` | Reads a site and prints all its pages, in memory: the first four steps of a build | `Fs` |
| `build.blood` | Print all pages and the sitemap, list their inputs, find clashes | none |
| `editing.blood` | For the editor in `dev`: puts names on the titles and dates in a page | none |
| `aliases.blood` | Makes the tiny pages at old addresses that send people on | none |
| `feed.blood` | Writes the RSS feed of a list | none |
| `copies.blood` | Each page as Markdown, with full addresses | none |
| `folder.blood` | Puts the folder of `address` before links. That is the last step, so `dev` and `diff` work without the folder | none |
| `origin.blood` | Finds the file and line behind a text on a page. `trace` and the promises use it | `Fs` |

### output

| File | Job | Needs |
| --- | --- | --- |
| `output.blood` | Write the site and swap it in. Only this, `update.blood` and `new.blood` write or delete. Also changes a page for the editor | `Fs` |
| `update.blood` | Changes only some files of a finished site. `output.blood` calls it | `Fs` |
| `versions.blood` | Adds a version to links to files from `static/`. Only `build` uses it | `Fs` |

### checks

| File | Job | Needs |
| --- | --- | --- |
| `finished.blood` | Starts all checks of the finished site | `Fs` |
| `links.blood` | Reports links that lead nowhere | none |
| `anchors.blood` | Finds links whose part after `#` names nothing on the page they lead to. `links.blood` calls it | none |
| `promises.blood` | Checks the rules in `promises.toml` on the finished site | `Fs` |
| `evidence.blood` | Checks that the files a page names still have the text it leans on | `Fs` |

### review

| File | Job | Needs |
| --- | --- | --- |
| `diff.blood` | Compare two builds and group the changes | none |
| `causes.blood` | Try the new site without a changed file, to be sure what caused an edit. `diff.blood` calls it | none |
| `claims.blood` | What changed in promises and evidence, for `diff` | none |
| `history.blood` | Read an earlier version from Git | `Fs` |
| `trace.blood` | Answers `trace`: the lines behind a text, or the files behind a page | `Fs` |

### commands

| File | Job | Needs |
| --- | --- | --- |
| `main.blood` | Commands and exit status | everything, at the root only |
| `dev.blood` | Serve, watch, reload, preview | `Fs`, `Stdio`, `Net`, `Poll`, `Clock`, `Signals`, `Libc` |
| `editor.blood` | The editor in `dev`: answers its requests, and holds its script | `Fs` |
| `publish.blood` | "What changed" and "Publish" in the editor. The only file that runs `git` and `curl` | `Process`, `Fs` |
| `new.blood`, `starter.blood` | Make a new site, and the files in it | `Fs` |
| `manual.blood` | The documentation and the agent skill as text, for `docs` and `new`. Made by `scripts/manual.sh`, never by hand | none |

### Outside `src/`

| File | Job | Needs |
| --- | --- | --- |
| `template/` | The template language, a package of its own | none |
| `scripts/` | `check.sh` runs everything that CI checks. The others are its parts: tests of the finished program, and what makes the manual, the changelog page and the examples on the homepage | none of it is in the program |
| `site/static/install.sh` | Installs the program from a release. `scripts/install_test.sh` tests it without a network | the folder that the user chose |

Wrapping `md` and `http` in one file each limits what a Blood upgrade can break.

## Content pipeline

1. Walk `content/` and sort paths. All later order comes from explicit sorts.
2. Split `+++` TOML frontmatter. Body line numbers are kept for error messages.
3. Read known fields into `Page`: `title`, `date`, `draft`, `template`, `slug`. Unknown top-level
   keys are errors, so `titel` is caught. Free-form values go under `[extra]`.
4. Render Markdown with GFM and heading IDs on. Raw HTML is escaped unless `site.toml` sets
   `markdown.unsafe_html = true`. That setting also allows any kind of link, so it is only for
   content you trust.
5. Index: `blog/hi.md` becomes `/blog/hi/`. Two pages with one URL is an error naming both files.

## Templates

The language works like Laravel's Blade, with both of its styles: sections (`@extends`, `@section`,
`@yield`) and components (`<x-card>`, slots, `@props`). [The documentation](site/content/templates.md) describes it.

It is our own package, `template/`, in this repository's workspace. It takes text and gives HTML,
has no capabilities, and knows nothing about sites. It uses the package `html` to read `&mdash;` and the like in
`stripTags()`, which `md` already brings along. For `markdown()`, the site hands it a function.

```mermaid
flowchart LR
    S[Template text] --> P[Parse<br/>follows the HTML around each value]
    P --> C[Check all templates together<br/>names, props, circles]
    C --> R[Render per page<br/>shared globals]
```

| File | Does |
| --- | --- |
| `expression.blood` | Reads what is between `{{ }}` and in brackets |
| `html.blood` | Knows whether a value is in text, an attribute, a link or a script |
| `parse.blood` | Builds the tree; finds every mistake that doesn't depend on data |
| `evaluate.blood`, `methods.blood`, `lists.blood`, `texts.blood` | Work out values |
| `render.blood` | `Set`: add, check and render templates |
| `value.blood` | Data for templates |

- **Values are handles into a store.** Blood copies a value when it is kept, so passing a list of all
  posts to every page would copy it every time. A page's store refers to the shared one instead.
- **Escaping depends on the place.** Where it can't make a value safe, the template is refused. Each
  branch of an `@if` has to end in the same kind of place, so this holds whatever the data is.
- **No silent conversions.** Missing names, printing a list or comparing text with a number are
  errors with a line, a column and a fix.
- **Limit:** quotes in a regular expression in a `<script>` can mislead the check on `@json` for the
  rest of that line.

We looked at three existing engines before deciding to write one. See
[RESEARCH.md](docs/RESEARCH.md#template-engines).

## What `dev` remembers

`build` always starts fresh, and only skips writing files that stay the same. `dev` keeps a `Memory` between builds, so
that an edit only costs work for what changed:

| Remembered | Used again when |
| --- | --- |
| The settings, links, HTML and headings of each page | Its file has the same text, and `[markdown]` in `site.toml` the same settings. The HTML also needs every page to have the same address as before |
| The links in each finished page | Its HTML is the same |

- **Templates always run again,** for every page. So nothing has to know which list, tag, feed or layout uses a page, and
  nothing old can stay behind. With 5,000 posts they took 12 of 330 ms, so there was little to gain.
- **Files are read and compared,** because a date can be the same after a change.
- **A page with a problem isn't kept,** so the problem is found again each time.
- **There is no cache on disk.** It could be out of date, and `build` is what gets published.

`memory_tests.blood` makes random edits, and compares each build with a fresh one. We looked at how
[others do it](docs/RESEARCH.md#incremental-builds) first.

## Origins and diff

Each rendered page carries a list of what made it: its content file, every template used, and every
data file read. This has to be there from the start, because adding it later means changing every
stage.

`diff` builds two versions in memory and compares pages by URL. `pkg/git` reads the older one, so Git
doesn't have to be installed, and nothing is written. It is the commit where the current branch left the
one you name, so later work there doesn't look undone.

- **Edits are grouped, not pages.** Two edits are the same when the same words or tags changed.
- **The cause of an edit** is a changed file whose own changed lines hold the same words. When that
  leaves doubt, `causes.blood` builds the new site again in memory with one changed file as it was before. If the edit
  is gone, that file is a cause. It tries at most 10 files, and looks at 20 pages of an edit that is on more. If nothing
  is proven, it is the changed file that all these pages use and the fewest others do, and we say "Probably".

Line-level tracing comes in 0.2 and needs our own Markdown renderer over `md.EventStream`. Keeping
all Markdown work in `markdown.blood` means that swap touches one file.

## Output

```mermaid
flowchart LR
    A[Write everything to<br/>.public.bloodleaf-new] --> B[Trade places with public<br/>one step]
    B --> C[Delete the old site]
```

- **A whole site changes in one step**, when it is new or when more than half of its files change. So at every moment
  `public/` holds the complete old site or the complete new one. macOS and Linux can swap two folders in one step
  (`Fs.exchange`). A disk that can't gives an error, not a half-safe build.
- **A small change replaces only its files.** They are compared with the old ones, and the new ones are written beside
  the site first. Then each trades places with its old version, and when a step fails, the ones before it are undone.
  Only a power cut between those steps can leave some files new and others old, and the next build repairs that,
  because it compares all files. Pages that move, so that files both come and go, are a whole new site.
- **Only our own files are deleted.** Each output folder has a list of them, `.bloodleaf`, written
  first and deleted last. A folder with anything else in it is refused, and so is the site's own
  source. Links are never followed. Only `.DS_Store` is ignored.
- **One build at a time:** a build locks `site.toml`.
- **No two files in one place**, also when they differ only in upper and lower case, because macOS
  and Windows can't tell them apart.
- **Files are written with `Fs.open` and `Fs.write_all`, never `Fs.write`.** See the
  [write trap](docs/RESEARCH.md#two-traps-to-design-around). The smoke test checks the file modes.

A `verify` model tries every order of steps and crashes, and a test fails the disk at each step of a
real build in memory. The model also has two wrong designs, to show that it notices them.

## Assets

`static/` is copied as it is. The last step of `build` adds a version to the links to it, made from the SHA-256 of the file. The
file keeps its name, and [the roadmap](ROADMAP.md#changed-css-and-pictures-015) says why. Bundling and Sass stay out: run another tool before the build.

## Dev server

```mermaid
sequenceDiagram
    participant W as Watcher
    participant S as Server loop
    participant B as Browser
    B->>S: GET /blog/hi/
    S-->>B: HTML and reload script
    W->>S: files changed, seen on the 50 ms tick
    S->>S: build, without pages that are the same
    B->>S: GET /__bloodleaf
    S-->>B: version number
    B->>B: reload
```

One thread serves, watches and rebuilds, so there are no locks. Requests wait during a rebuild,
which is fine while builds take milliseconds. The version and pages live in a small `Live` service that
tests can call directly.

A failed build keeps the last good site, prints the problem and shows it on the page. `dev` builds in
memory and writes nothing in the finished site, so the reload script can't end up in a deployed site. Editors create
temporary files, so dotfiles are ignored, except `.well-known`.

`dev` and `preview` listen on `127.0.0.1` only, and refuse requests that used another name than
`localhost`, `*.localhost` or `127.0.0.1`. Otherwise a website could point its own name at this machine
and read drafts through the browser.

### The editor

In `dev`, tags around a text say where it is from, such as `data-bloodleaf="blog/hi.md 3"` for the fourth block. For titles
and dates, `dev` prints pages with the marks of `trace`, so it knows them by their value and not by how they look. That costs
about 60 ms more after an edit with 5,000 pages (2026-12-31). `build` does none of this.

`POST /__bloodleaf/edit` is the only request that writes. These keep others out:

- It needs a secret, new for each start of `dev`, an `Origin` that is the site itself, and the names above.
- The secret is only in a page that a browser says somebody opened in a tab (`Sec-Fetch-Dest`), and not in one that a script asks for.
  The script of the editor comes before all others, and takes itself off the page. It only acts on real clicks and keys.
- A request names a page that `dev` knows, and never a file.

Before it writes, it compares the text with what the browser had, and reads the changed page again. When anything else would
change, it refuses. `rewrite` in `output.blood` writes a new file beside the old one, and then puts it in its place. "Undo" is a
list in memory. It only puts a file back that is still as the editor left it.

Nothing on the page moves. The editor lies on top of it, and after a change the script compares the old page with the new one, and
replaces only what differs. When the page isn't as it expects, for example because a script of the site changed it, it loads the page
again. The colours are ours: a text field with see-through letters lies on top of the same text with colours.

## Errors

```text
error: expected a value
  --> content/blog/hi.md:2:9
   |
 2 | title =
   |         ^
```

A `Problem` holds a stable code, file, line, column, message and optional fix. `--json` prints the
same data. A build reports all of them,
sorted by path. Exit status: 0 for success, 1 for site errors, 2 for bad usage.

## Extensibility

Not in the MVP. Without `dyn` or dynamic loading, compiled-in plugins would mean everyone builds
their own binary. If demand appears, evaluate in this order:

1. A command hook that receives the site as JSON. Works with any language.
2. Lua filters through `pkg/lua`, which has no file or network access.

## Testing

- **Pure stages:** ordinary unit tests.
- **Whole builds:** `provide { std.sys.MemFs, std.tasks.PoolTasks }` and compare output.
- **Properties:** no input makes the frontmatter or template parser trap; a rendered `Str` never
  contains a raw `<`.
- **Determinism:** build twice and compare bytes.
- **Real disk:** a few tests for file modes and stale-file cleanup, which `MemFs` can't show.
- **Dev server:** call the app through `http.Call.Loopback`, plus one real-socket test.

## Performance

Parse each template once and share it. Avoid copying scopes for every loop iteration, as the probe
did. Keep output in memory until the write stage: 5,000 pages of 5 KB is about 25 MB. Run
[the benchmark](docs/BENCHMARK.md) before and after optimising anything.
