# Architecture

Status: proposal. The evidence is in [RESEARCH.md](RESEARCH.md), and what makes Bloodleaf different is
in [AGENTIC.md](AGENTIC.md).

## Core idea

A build is four stages. Only the first and last touch the disk.

```mermaid
flowchart LR
    A[Load<br/>needs Fs] --> B[Parse<br/>pure, parallel]
    B --> C[Index<br/>pure, serial]
    C --> D[Render<br/>pure, parallel]
    D --> E[Write<br/>needs Fs]
    B -. problems .-> F[Report]
    C -. problems .-> F
    D -. problems .-> F
```

If any stage reports an error, nothing is written, so a failed build leaves the last good site in
place. Blood's `needs` clause keeps this honest: a render function that tries to read a file won't
compile unless its signature says so.

## Modules

One package, one namespace per module, tests beside the code as `*_tests.blood`.

| File | Job | Needs |
| --- | --- | --- |
| `main.blood` | Commands and exit status | everything, at the root only |
| `fields.blood` | TOML with positions: typed lookups and unknown keys | none |
| `config.blood` | `site.toml` into a typed `Config` | none |
| `source.blood` | Walk and read input files | `Fs` |
| `content.blood` | Frontmatter, `Page`, URLs, drafts | none |
| `markdown.blood` | The only file that calls `md` | none |
| `template.blood`, `template/` | Lexer, parser, evaluator | none |
| `site.blood` | Sort pages, build sections and collections, find URL clashes | none |
| `build.blood` | Run the stages | `Tasks` |
| `output.blood` | Write files, remove stale ones | `Fs` |
| `diff.blood` | Compare two builds and group the changes | none |
| `dev.blood` | Serve, watch, reload | `Fs`, `Net`, `Poll`, `Clock`, `Libc` |
| `problem.blood` | One error type and how it prints | none |

This drops `src/`, `utils/` and `plugins/` from the original sketch. `blood new` puts sources at
the package root, `utils` has no single job, and plugins aren't in the MVP.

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

Runtime templates are the largest custom piece. Syntax follows Jinja, which Zola and Eleventy users
already know.

```mermaid
flowchart LR
    S[Template text] --> L[Lexer] --> P[Parser] --> N[Node tree]
    N --> R[Resolve extends and include<br/>reject cycles]
    R --> V[Evaluate per page<br/>shared across workers]
```

- **MVP syntax:** `{{ page.title }}`, `if`/`else`, `for`, `include`, `extends`/`block`, and a fixed
  set of filters.
- **Values:** one enum: `None`, `Bool`, `Int`, `Str`, `Html`, `List`, `Table`.
- **Escaping:** `Str` is always HTML-escaped. Only `Html`, which `page.content` has, prints raw. No
  `safe` filter is needed for the common case.
- **Limit:** this is safe for text and quoted attributes. It is not context-aware inside
  `<script>`, `<style>` or URLs, and the docs must say so.
- **Missing variables are errors** with the template's file and line.
- **Filters** are an enum matched in one function, because stored closures can't capture.

Before writing the parser, spend one short spike on `blood-html-template`: it is context-aware,
which is better than the above. Reject it if it lacks inheritance, gives poor error positions or
doesn't build on our pinned compiler.

## Build graph

There isn't one in the MVP. Every change triggers a full build. When a real site takes over about
200 ms per rebuild, add steps in this order:

1. Skip writing files whose bytes are unchanged.
2. Cache parsed pages by content hash.
3. Track which templates each page used and re-render only those.

Any config change, or an added or deleted file, always means a full build.

## Origins and diff

Each rendered page carries a list of what made it: its content file, every template used, and every
data file read. This has to be there from the start, because adding it later means changing every
stage.

`diff` builds two versions in memory and compares pages by URL. The older version comes from Git
into a temporary folder. For each changed page it finds the inputs that differ, then groups pages
that share both the cause and the text change.

Line-level tracing comes in 0.2 and needs our own Markdown renderer over `md.EventStream`. Keeping
all Markdown work in `markdown.blood` means that swap touches one file.

## Output

- Write with `Fs.open(.Truncate)` and `Fs.write_all`, never `Fs.write`. See the
  [write trap](RESEARCH.md#two-traps-to-design-around).
- Write a manifest of generated files. The next build deletes only files in the old manifest that
  are missing from the new one.
- Refuse to write into a non-empty folder that has no manifest. This prevents
  `--out ~/Documents` from doing damage.

## Assets

The MVP copies `static/` as it is. Next comes an `asset("app.css")` template function that returns
a fingerprinted name. Bundling and Sass stay out: run another tool before the build.

## Dev server

```mermaid
sequenceDiagram
    participant W as Watcher
    participant S as Server loop
    participant B as Browser
    B->>S: GET /blog/hi/
    S-->>B: HTML and reload script
    W->>S: files changed, seen on the 50 ms tick
    S->>S: full build
    B->>S: GET /__reload
    S-->>B: new version number
    B->>B: reload
```

One thread serves, watches and rebuilds, so there are no locks. Requests wait during a rebuild,
which is fine while builds take milliseconds. The version lives in a small `Reload` service that
tests can call directly.

A failed build keeps the last good site, prints the problem and shows it in the browser. `dev`
builds into a temporary folder, so the reload script can't end up in a deployed site. Editors
create temporary files, so dotfiles are ignored. The server listens on `127.0.0.1` only.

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
did. Keep output in memory until the write stage: 5,000 pages of 5 KB is about 25 MB. Add a
1,000-page benchmark before optimising anything.
