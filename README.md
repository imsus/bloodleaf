<p align="center"><img src="site/static/leaf.svg" width="72" alt=""></p>

<h1 align="center">Bloodleaf</h1>

<p align="center">A static site generator that shows what an edit does to your finished site, <b>before</b> you publish it.<br>
Made for sites that people and AI agents edit together.</p>

<p align="center">
<a href="https://bloodleaf.imsus.dev/start/"><b>Documentation</b></a> ·
<a href="https://bloodleaf.imsus.dev/">Try it on the homepage</a> ·
<a href="https://bloodleaf.imsus.dev/#film">Film (90 seconds)</a> ·
<a href="https://github.com/imsus/bloodleaf/releases">Releases</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="site/static/editor-changes.dark.webp">
  <img src="site/static/editor-changes.webp" alt="A blog post in the browser, with a panel called What changed. It lists a new page and two changed pages, with the old word crossed out in red and the new word in green, and has a button Publish.">
</picture>

## Install

On a Mac with Apple silicon, or on Linux (x86_64 or arm64):

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | sh
```

It is one program, with nothing else to install. [The script](site/static/install.sh) compares the download with its checksum and doesn't ask
for a password. There is no version for Windows.

## Make your first site

```sh
bloodleaf new my-site     # a small site that works
cd my-site
bloodleaf dev             # see it in your browser, and edit it there
bloodleaf build           # write plain HTML to public/, for any host
```

Do you have a site already? Scripts copy your pages from **[Jekyll](https://bloodleaf.imsus.dev/jekyll/)** or
**[Hugo](https://bloodleaf.imsus.dev/hugo/)** and keep their addresses. You write the templates again.

## See what an edit does

Here someone changed a price in a template, and also deleted a page that the template still links to:

```
$ bloodleaf diff main
Compared with main (d7f3f97): 5 changed, 0 added, 1 removed

Look at these first
  /visit/ is gone, but 5 pages still link to it: /, /posts/1/, /posts/2/ and 2 more

templates/page.html:3
  5 times: /, /posts/1/, /posts/2/ and 2 more
    - Fresh coffee €3
    + Fresh coffee €4
```

`diff` compares the finished pages, and not only the files. Lost pages, titles and headings come first. An edit that changes 400 pages in
the same way is one entry. [More about `diff`](https://bloodleaf.imsus.dev/review/)

## Mistakes stop the build

You get every problem at once, with the file, the line and often the fix:

```
$ bloodleaf build
content/index.md:11:16: `/plan/` leads nowhere [link-missing]
  fix: correct it, or write the full address, with https://, if something else serves it
```

That goes for broken links, missing images and headings, and typos in settings and templates. A failed build leaves the finished site as
it was.

## What you get

| | |
| --- | --- |
| **Writing** | GitHub's Markdown with [notes, toggles, coloured code and diagrams](https://bloodleaf.imsus.dev/examples/), settings in TOML or YAML, drafts |
| **Editing in the browser** | [Click on a text](https://bloodleaf.imsus.dev/editor/) on your own page, change it, and publish it with Git. Your files stay plain Markdown |
| **Blogs** | [Lists](https://bloodleaf.imsus.dev/lists/) split over several pages, [tags](https://bloodleaf.imsus.dev/tags/), [authors](https://bloodleaf.imsus.dev/authors/) and [RSS feeds](https://bloodleaf.imsus.dev/feeds/) |
| **Templates** | HTML with [layouts and your own components](https://bloodleaf.imsus.dev/layouts/), such as `<x-card>`, and 45 [methods](https://bloodleaf.imsus.dev/methods/) for text, lists and dicts |
| **Languages** | [One set of templates](https://bloodleaf.imsus.dev/languages/) for a site in several languages |
| **Images** | [Captions, and another image in dark mode](https://bloodleaf.imsus.dev/files/). A changed file gets a new link, so nobody sees an old one |
| **Search engines** | A sitemap, link previews, and [old addresses](https://bloodleaf.imsus.dev/pages/#old-addresses) that lead to the new ones |
| **Your own rules** | [Promises](https://bloodleaf.imsus.dev/promises/) that stop the build when one is broken, and [evidence](https://bloodleaf.imsus.dev/evidence/) that tells you when a fact on a page has changed |
| **Publishing** | Guides for [GitHub Pages, Cloudflare, Netlify, Vercel, GitLab and your own server](https://bloodleaf.imsus.dev/deploy/) |

It has no themes, doesn't change images or compile Sass, and has no search of its own.
[Bloodleaf and Hugo](https://bloodleaf.imsus.dev/bloodleaf-vs-hugo/) says when Hugo is the better choice.

## With an AI agent

A new site has a skill for Claude Code and other agents, and the program contains the whole manual for its own version. So an agent can
look something up and check its own work:

```sh
bloodleaf docs templates       # read a page of the manual
bloodleaf check --json         # find mistakes
bloodleaf diff main --json     # see what changed on the finished site
```

You then read the same `diff` to see what the agent did. [More about AI agents](https://bloodleaf.imsus.dev/agents/)

## Commands

| Command | What it does |
| --- | --- |
| `bloodleaf new` | Makes a new site |
| `bloodleaf dev` | Shows the site while you work on it, and lets you edit it there |
| `bloodleaf check` | Looks for problems, without writing anything |
| `bloodleaf diff` | Shows what your changes do to the finished site |
| `bloodleaf trace` | Shows which file and line a text on a page comes from |
| `bloodleaf build` | Writes the finished site |
| `bloodleaf preview` | Shows the finished site |
| `bloodleaf docs` | Shows the manual |

[All commands and options](https://bloodleaf.imsus.dev/commands/)

## Speed

Seconds to build a blog with 1,000 posts again, after an edit to one of them:

| **Bloodleaf** | Hugo 0.173.2 | Zola 0.23.6 | Eleventy 3.2.0 | Astro 7.5.3 |
| --- | --- | --- | --- | --- |
| **0.11** | 0.17 | 0.23 | 0.58 | 1.23 |

For the first build of a new site, Zola is faster. This was measured on one Mac with an M2, on 29 December 2026.
[The benchmark](docs/BENCHMARK.md) has all results, and one command to measure it yourself.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) says how to report a mistake and how to change the code.

- **Examples:** [a small blog](examples/blog), [a site in two languages](examples/languages), and [our own website](site), which is made with
  Bloodleaf.
- **How it works:** [ARCHITECTURE.md](ARCHITECTURE.md), and the rules for people and AI agents in [AGENTS.md](AGENTS.md).
- **Versions:** [what changed](CHANGELOG.md), and [what comes next](ROADMAP.md).

Bloodleaf is written in [Blood](https://blood-lang.org), by [Imam Susanto](https://imsus.dev).

## License

[MIT](LICENSE). The program also contains parts of Blood, under [its license](THIRD_PARTY.txt).
The film is not under the MIT license: its voices were made with ElevenLabs.
