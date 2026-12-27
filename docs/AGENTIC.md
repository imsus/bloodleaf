# Bloodleaf in the agentic era

Status: proposal, 2026-12-27.

## The bet

Writing pages is cheap now. An agent can change 200 pages in a minute. Knowing whether those 200
pages are right is the slow part, and it still falls on a person.

> **Other generators help agents write a site. Bloodleaf helps you trust what they wrote.**

## What is already common

These are worth having, but none of them makes us different.

| Feature | Already in |
| --- | --- |
| Markdown copy of each page, `llms.txt` | [seite](https://github.com/seite-sh/seite), [bloodline](https://github.com/G9Pedro/bloodline), [Mintlify](https://www.mintlify.com/library/llms.txt) |
| `check` with JSON output, link checking | seite, bloodline |
| Typed frontmatter | seite, [Astro](https://docs.astro.build/en/guides/content-collections/) |
| Agent skill, check hooks, MCP server | seite |
| Dev server that suits agents | seite, [Astro 7 alpha](https://www.gitclear.com/open_repos/withastro/astro/release/astro@7.0.0-alpha.2) |

`seite` is the closest competitor: a Rust binary built around coding agents, with far more features
than our MVP. We shouldn't race it on feature count.

I checked its README, not its full docs. "Not found" below means not found there, in bloodline's
README, or in a few web searches.

## Five features that would be different

### 1. `diff`: review the site, not the source

A one-line template edit can change 400 pages, and a Git diff shows one line. `bloodleaf diff main`
builds both versions and reports what readers will see:

```text
Compared with main (0c917ff): 51 changed, 1 added, 1 removed

Look at these first
  /about/ is gone, but 54 pages still link to it: /about-us/, /blog/guide-01/, /blog/guide-02/ and 51 more
  no main heading any more: /blog/guide-01/, /blog/guide-02/, /blog/guide-03/ and 48 more

content/blog/guide-23.md
  /blog/guide-23/
    - The limit is 230 files.
    + The limit is 320 files.
```

- Identical changes are grouped, so 410 repeats read as one line.
- Lost URLs, titles, descriptions and main headings are listed first.
- `--json` gives an agent the same report, so it can check its own work before asking for review.

**Prior art:** [Read the Docs](https://docs.readthedocs.com/platform/latest/visual-diff.html) and
[SiteDiff](https://github.com/evolvingweb/sitediff) compare built pages. I found none that links
each change to its cause, which only the generator knows.

**Why it works here:** builds are repeatable and took 0.3 s for 5,000 pages, so building twice is
cheap.

### 2. `trace`: every page can explain itself

An agent told "the date on this page is wrong" has to guess which file made it. Bloodleaf records
where output came from, in both directions:

```text
$ bloodleaf trace /blog/hi/ --text "3 March"
templates/post.html:9      {{ page.date }}
content/blog/hi.md:3       date = 2026-03-03

$ bloodleaf trace templates/post.html
used by 410 pages
```

In `dev`, clicking an element shows its source. Position data never goes into the published site.

**Prior art:** Markdown plugins can stamp source lines on HTML. I found no generator that follows a
value through templates and data as well.

**Why it works here:** `md.EventStream` gives the source bytes of every block. I ran this on 0.0.24.

### 3. Promises: tests for a site

Rules in a prompt are suggestions. A promise is checked on every build, in `promises.toml`:

```toml
[[promise]]
name = "Published URLs never disappear"
keep_urls = true

[[promise]]
name = "Every post can be shared"
pages = "blog/**"
require = ["description", "image"]

[[promise]]
name = "Prices live in one place"
forbid_text = '\$\d+'
except = ["pricing.md"]
```

An agent could also delete the promise it just broke, so `diff` always puts changes to
`promises.toml` first.

**Prior art:** schemas check one page's fields. Promises cover the whole site and its history.

### 4. Evidence: pages that know when they are out of date

A page can name what it was checked against:

```toml
[[evidence]]
claim = "The default port is 4000"
source = "../app/src/config.ts#DEFAULT_PORT"
checked = "b3:9f2c41"
```

When that source changes, `check` marks the claim as stale. `bloodleaf evidence --stale` gives an
agent an exact list to re-check, instead of "review the docs". Accepting a claim updates the hash,
which shows up in the diff.

This proves that a source changed, not that the sentence is true. The docs must say so.

**Prior art:** bloodline includes real code in pages, which keeps code samples right. This covers
the prose around them.

### 5. One truth for people and agents

Agents often read raw Markdown, where HTML comments and invisible characters survive that a person
never sees. [Researchers have used this](https://arxiv.org/abs/2602.10498) to pass hidden
instructions to agents.

- The Markdown copy is made from the same parsed page as the HTML, so both say the same thing.
- Comments are removed, and zero-width and direction-changing characters are reported.
- Building never runs content, templates or network calls. A site from a stranger, or from an agent
  that read something hostile, is safe to build.

This closes hidden channels. It can't detect hostile instructions written in plain sight.

## How an agent would use it

```mermaid
flowchart LR
    A[Agent edits files] --> B[check --json]
    B -->|problems with file and line| A
    B -->|clean| C[diff main --json]
    C -->|unexpected pages changed| T[trace] --> A
    C -->|as intended| D[Person reads a short diff]
    D --> E[Publish]
```

Rules for every command:

- `--json` everywhere, with a version number and stable problem codes.
- Problems include a suggested fix when there is only one sensible answer.
- Nothing is interactive, and exit codes always mean the same thing.
- `bloodleaf guide` prints docs for the installed version, as `blood guide` does.

## What we leave out

| Idea | Why not |
| --- | --- |
| Writing content with a built-in model | Your agent already does this, and it would need keys and a network |
| A chat box on the site | A separate product with running costs |
| MCP server at launch | Coding agents have a shell. Add it for apps that don't; Blood has an `mcp` package |
| Embeddings and vector search | Goes stale, isn't repeatable, and depends on a provider |
| "Written by AI" badges | Can't be verified. Evidence is more useful |

We don't generate `llms.txt`:
[Ahrefs](https://ahrefs.com/blog/llmstxt-study/) reports that 97% of these files got no requests.
Markdown copies look more useful. On [one agency's site](https://evilmartians.com/chronicles/which-ai-actually-reads-your-site-two-months-of-llm-traffic-measured),
agents chose Markdown for 56% of tracked reads. I have both figures from search summaries.

[Is Agentic](https://is-agentic.com/methodology), a checker from Vercel, agrees on the order. I read its
report on a documentation site on 27 December 2026. It shows what one checker looks for, not that agents
do better with it:

| It calls this | For a content site | Who can do it |
| --- | --- | --- |
| Essential | Text without JavaScript, no sign-in, clean redirects | Any static site has it |
| Essential | Markdown when `Accept: text/markdown` asks for it | We write the copy, the host has to choose it |
| Essential | A real 404 that says where to go, also in Markdown | The site's 404 page, and the host |
| Recommended | Sitemap, canonical address, language, JSON-LD, pages that aren't too long | Us and the templates. The first two need a base address |
| Bonus | `llms.txt`, a `<link>` to the Markdown copy, frontmatter in that copy | The last two are cheap once copies exist |

## Order

1. **In 0.1:** `--json`, stable codes, per-page record of inputs, and `diff`. Without `diff`, 0.1 is
   just a smaller `seite`.
2. **0.2:** `trace` down to the line, checked links, Markdown copies.
3. **0.3:** promises.
4. **0.4:** evidence, tried first on Bloodleaf's own docs.

## What could prove this wrong

- **People may not read the diff either.** Test it: give someone a 50-page agent change with three
  planted mistakes, using a Git diff and then ours. If ours doesn't find more, rethink the bet.
  A first try without a person: with three mistakes in a 50-page change, `git diff` had 618 lines and ours
  25, with all three in plain sight. Whether people read those 25 is still open.
- **Grouping may be hard.** If similar changes don't collapse well, a 400-page report is noise.
- **`seite` could add it.** Being good at it matters more than being first.
