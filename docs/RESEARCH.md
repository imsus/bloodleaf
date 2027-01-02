# Research: can Blood power a static site generator?

Researched 2026-12-27 against Blood **0.0.24** (tag `v0.0.24`, commit `41b020de`) on macOS arm64.

**Answer: yes.** A throwaway probe of about 200 lines covered the main MVP path: walk, TOML
frontmatter, Markdown, template, parallel render, write, serve, watch and reload. No language
limitation blocks the MVP. The real risk is churn: Blood is pre-alpha and breaks often.

How claims are marked:

- **[ran]**: I compiled and ran it on 0.0.24.
- **[read]**: it is in the Blood source or docs, but I did not run it.
- **[open]**: not checked.

## Probe results

| Check | Result |
| --- | --- |
| Build 5,000 Markdown pages, 8 workers, non-durable writes | 0.20 to 0.30 s over six runs [ran] |
| Same build with `std.sys.write_text` | 24 to 25 s over three runs [ran] |
| Two builds of the same input | Byte-identical output [ran] |
| Edit a file, 100-page site, until the new version is served | 23 ms, one run [ran] |
| Broken frontmatter while the dev server runs | Prints `live/bad.md:2:9: expected a value`, keeps serving [ran] |
| `/p1`, missing page, `/../dev.log` | 308 to `/p1/`, 404, 404 [ran] |
| Heading traced back to its exact source bytes, link targets read, via `md.parse_events` | Passes [ran] |
| Whole build against an in-memory filesystem | Passes, no disk or mocks [ran] |
| Recursive template AST with `for`, `if`, escaping | Passes [ran] |
| Release build of the 5,000-page probe | 4.3 s cold, 1.4 MB binary [ran] |

The corpus was synthetic: about 5 KB per page, one tiny template. Treat the timings as proof that
Blood is fast enough, not as a benchmark against Hugo or Zola.

## Two traps to design around

**`Fs.write` is durable, and about 85 times slower here.** `std.sys.Fs.write` and
`std.sys.write_text` write a temporary file, `fsync` it, rename it and sync the directory. That is
right for a database and wrong for rebuildable output. It also creates new files with mode `0600`,
which a web server running as another user can't read. Both effects [ran].

Use `Fs.open(path, .Truncate)` with `Fs.write_all`, which gave `0644` files [ran].
`Fs.write_atomic` is documented as atomic without `fsync`; its file mode is [open].

**A runtime trap ends the process.** Overflow, a bad index or slicing a `str` inside a character
exits with status 101 and skips `defer` [read]. In `dev` that kills the server. Use `get_view` and
typed failures on anything that comes from user content.

## The language

| Topic | Finding |
| --- | --- |
| Install | `install.sh`, then `blood update`. Needs Clang 16+ [ran: update] |
| Create | `blood new NAME` (also `--lib`, `--workspace`) [ran] |
| Commands | `blood check`, `test`, `run`, `build`, `lint`, `bench` [ran: all but bench] |
| Manifest | `package.blood`: name, entry, deps, `caps`, `grants`, `toolchain` [ran] |
| Dependencies | Blood's own packages by name, others from Git tags. No central registry. `package.lock` pins contents [read] |
| Modules | `namespace a.b`, full dotted paths, no imports [ran] |
| Memory | Compile-time ownership, no GC, no lifetime syntax. Known gaps in the checker [read] |
| Errors | `fails { E }` in the signature, with `?`, `??`, `try`/`catch` [ran] |
| Effects | `needs { std.sys.Fs }` in the signature, supplied by `provide` [ran] |
| Concurrency | `scope`/`fork`, channels, `std.tasks.par_map_dynamic` [ran: par_map_dynamic] |
| Tests | Built in, with in-memory `Fs`, `Clock` and `Stdio`, property tests and model checking [ran: MemFs, Stdio.Null] |
| Targets | macOS arm64 and Linux x64/arm64 release binaries; Windows experimental [read] |

Limits that shape the design:

- **No `dyn` and no associated types** [read]. A plugin system can't be a list of trait objects.
- **Stored closures can't capture** [read]. Filters must be plain functions or an enum.
- **`par_map` closures can't fail**, so each page returns an outcome value [ran]. This suits us:
  one build reports every broken page.
- **A layer can't hold a view of a local** [ran]. Dev-server state became its own `Reload` service.
- **`pkg/watch` needs `std.os.Libc`**, so our package must declare `ffi: Ffi { symbols: [] }` and
  grant `allow_ffi` to `watch` and `walk` [ran].

## Feasibility by feature

| Feature | Status | Notes |
| --- | --- | --- |
| Files, paths, hashing | In `std` | `xxh64` [ran], BLAKE3 [read] |
| CLI parsing and help | In `std` | `@derive(cli.Command)` [read] |
| Parallel rendering | In `std` | [ran] |
| Markdown and GFM | `pkg/md` | Tables, optional heading IDs, `language-*` classes [ran]. Raw HTML escaped by default [ran]. **No footnotes**: `[^1]: note` turns into a link [ran], so since 1.1.0 we [read them ourselves](../src/content/footnotes.blood). IDs drop non-ASCII letters [ran], so since 1.1.0 we [make those ourselves](../src/content/heading_names.blood), with the rules of GitHub: the same for 656 of 668 headings in 20 READMEs, and the others have an emoji that was written as a word, such as `:rocket:` [ran]. Links other than relative, `http`, `https` and `mailto` lose their target [ran] |
| TOML config and frontmatter | `pkg/toml` | Errors carry line and column [ran] |
| YAML frontmatter | `pkg/yaml` | Marked early; no published conformance count [read] |
| HTML escaping | `pkg/html` | [ran]. Its `html"..."` templates are compile-time only [read] |
| HTTP server, static files | `pkg/http` | `serve_file` handles redirects and 404s [ran] |
| File watching | `pkg/watch` | [ran] on macOS; Linux and Windows [open] |
| Live reload | Small custom code | Version endpoint [ran]; browser script [open] |
| Runtime templates | **Custom** | No first-party engine. Core evaluator probed [ran]; parser and inheritance [open] |
| Links, highlighting, shortcodes in Markdown | **Custom** | `md`'s HTML renderer has no hooks. Needs our own renderer over `md.EventStream`. Events and source positions [ran]; full renderer [open] |
| Collections, taxonomies, sitemap, RSS | **Custom** | Ordinary code |
| Syntax highlighting | `pkg/syntax` plus custom HTML | Lexer for 13 languages [read] |
| Fingerprinting | **Custom** | Hash plus a manifest |
| Comparing two builds (`diff`) | `pkg/diff` plus custom code | Line diffs exist [read]; grouping changes is ours |
| MCP server | `pkg/mcp` | Tools and resources over stdio [read]. Not planned for 0.1 |
| CSS/JS bundling, Sass | **Missing** | Nothing first-party. Shell out if ever needed |
| Native plugins | **Not practical** | No `dyn`. `pkg/lua` (early, sandboxed) or a subprocess are the options [read] |

Nothing in the MVP is blocked.

## Maturity

- The repository was created on 2026-12-12.
- 0.0.19 to 0.0.24 shipped between 22 and 26 December: six releases in four days.
- The 0.0.24 migration file has 57 renames and 78 notes. There is no backward compatibility
  before 1.0.
- Cryptography and TLS are unaudited. We need neither: `dev` serves plain HTTP on loopback.

What to do about it: pin `toolchain: "0.0.24"`, depend only on Blood's own packages, upgrade
deliberately in a commit of its own, and don't promise stability before Blood does.

## Existing Blood projects

I read READMEs and listings, not their code. Their performance claims are their own.

| Project | What it is |
| --- | --- |
| [coagulate](https://github.com/knorthfield/coagulate) | General SSG with collections, components and `watch`. Claims about 2,400 pages in under a second |
| [bloodline](https://github.com/G9Pedro/bloodline) | Docs sites. Dev server, link checker, search |
| [blood-blog-template](https://github.com/nbellocam/blood-blog-template) | Blog template for GitHub Pages or Firebase |
| [ichor](https://github.com/bitznbrewz/ichor) | Markdown journal with tags and RSS |
| [blood-html-template](https://github.com/grierj/blood-html-template), [Daywalker](https://github.com/knorthfield/daywalker), [blood-jinja](https://github.com/0xZKnw/blood-jinja) | Template engines, see [below](#template-engines) |

"The first SSG in Blood" is taken, and so is "the SSG for coding agents": outside Blood,
[seite](https://github.com/seite-sh/seite) already does that well. The opening is helping people
trust what agents changed. See [AGENTIC.md](AGENTIC.md).

## Template engines

Checked on 2026-12-27. The first two pass their own tests on 0.0.24 after raising a version pin
[ran]. Their speed and output were not compared side by side.

| | blood-html-template | Daywalker | blood-jinja |
| --- | --- | --- | --- |
| Syntax | Go | Components, Blood expressions | Jinja |
| Layouts | Yes | Yes | No |
| Escaping | For each context, very thorough | Text and quoted attributes | None |
| Position of a missing value | **Line 0, column 0** [read] | Line, with a suggestion [read] | None [read] |
| Blocks us | Refuses `<meta name="description" content="{{ }}">` [read] | No columns, and no way to see which templates a page used [read] | No layouts, escaping or positions |

- **blood-html-template** has the best security, but every site needs a description tag, and a
  misspelt name must say where it is.
- **Daywalker** is the closest fit, and its messages are the model for ours. It is days old, and
  replaced its whole syntax on 24 December.
- **We write our own**, because `trace` and `diff` need to know which template and line produced
  each value. That has to be built into the engine. It is Blade-like, with sections and components.

## Lessons from established SSGs

| Tool | Take | Leave |
| --- | --- | --- |
| [Hugo](https://gohugo.io/content-management/page-bundles/) | Page bundles keep assets beside content; asset results are [cached per pipe chain](https://gohugo.io/hugo-pipes/introduction/) | `index.md` versus `_index.md` as the only signal of page type |
| [Zola](https://www.getzola.org/documentation/content/linking/) | One binary; broken internal links are errors; Jinja-like templates | Some changes [need a `serve` restart](https://www.getzola.org/documentation/getting-started/cli-usage/) |
| [Astro](https://docs.astro.build/en/guides/content-collections/) | Collections with a schema | A JavaScript toolchain |
| [Eleventy](https://www.11ty.dev/docs/usage/incremental/) | Falls back to a full build when config changes | A [many-level data cascade](https://www.11ty.dev/docs/data-cascade/) |
| [VitePress](https://vitepress.dev/reference/site-config) | Dead links fail the build by default | A client-side app on every page |

## Incremental builds

Read on 2026-12-29, from the documentation and source code of each. What we couldn't confirm is left out.

| Tool | Where | What it follows | Weak spot |
| --- | --- | --- | --- |
| [Hugo](https://raw.githubusercontent.com/gohugoio/hugo/master/hugolib/hugo_sites_build.go) | Only its server | Pages, templates and more, in detail | [The release that rewrote it](https://github.com/gohugoio/hugo/releases/tag/v0.123.0) lists many fixes to rebuilds |
| [Zola](https://raw.githubusercontent.com/getzola/zola/master/src/cmd/serve.rs) | Only its server | The kind of file that changed | A template rebuilds everything |
| [Eleventy](https://www.11ty.dev/docs/usage/incremental/) | An option | Layouts and includes, and lists that you declare | Newer parts are only in a test version |
| [Jekyll](https://jekyllrb.com/docs/configuration/incremental-regeneration/) | An option, with a file on disk | Layouts and includes | Doesn't notice pages used in lists. Experimental |
| [Astro](https://docs.astro.build/en/reference/experimental-flags/incremental-build/) | Experimental, also for builds, on disk | Code, and a key that you write for each page | Pages without a key are always made again |
| [Gatsby](https://www.gatsbyjs.com/docs/reference/release-notes/v3.0/) | Also for builds, on disk | Templates and results of queries | Two folders have to stay between builds |

**What we took:** only `dev` remembers, as in Hugo and Zola. We don't follow which template uses what, because rendering
is the cheapest step here. See [ARCHITECTURE.md](../ARCHITECTURE.md#what-dev-remembers).
