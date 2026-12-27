# Bloodleaf

Bloodleaf turns Markdown files into a website of plain HTML files. It is one program, written in
[Blood](https://blood-lang.org), and it is made for sites that people and AI agents edit together:

- **`diff` shows what a change does to the finished site**, not to its source. Lost pages, titles and
  headings come first, and an edit on 400 pages is one entry.
- **Mistakes stop the build.** A misspelled name in a template is an error with a line number and a fix,
  not an empty space on your site.
- **A failed build changes nothing.** The new site takes the place of the old one in one step.

Version 0.1 is a first release. Its tests pass on macOS with Apple silicon, and on Linux with Intel or ARM.

## Install

Choose your system: `macos-arm64`, `linux-x86_64` or `linux-arm64`. Then download and unpack it:

```sh
target=macos-arm64
curl -fL "https://github.com/imsus/bloodleaf/releases/download/v0.1.1/bloodleaf-0.1.1-$target.tar.gz" | tar -xz
sudo mv "bloodleaf-0.1.1-$target/bloodleaf" /usr/local/bin/
bloodleaf --version
```

Linux needs glibc 2.34 or newer, such as Ubuntu 22.04 or Debian 12. On macOS, use `curl` as above: a file
downloaded with a browser is blocked at first, because it isn't signed with an Apple certificate.
[Each release](https://github.com/imsus/bloodleaf/releases) has a `SHA256SUMS.txt` to check it with.

To build it yourself, with [Blood 0.0.24](https://blood-lang.org), in a copy of this repository:

```sh
blood build --release bloodleaf.main -o bloodleaf
```

## Make a site

```sh
bloodleaf new my-site
cd my-site
bloodleaf dev
```

Open <http://127.0.0.1:4000/> and change a file. The page reloads when you save.

| Folder or file | Holds |
| --- | --- |
| `content/` | Pages, as Markdown |
| `templates/` | How pages look, in a language like Laravel's Blade: see [TEMPLATES.md](TEMPLATES.md) |
| `static/` | Images, styles and other files, copied as they are |
| `site.toml` | The site's title and your own settings |
| `public/` | The finished site, made by `bloodleaf build` |

[examples/blog](examples/blog) is a small blog with more of the template language in use.

## Write a page

`content/blog/hello.md` becomes `/blog/hello/`, and `content/blog/index.md` becomes `/blog/`:

```md
+++
title = "Hello"
date = 2027-01-31
template = "post"

[extra]
description = "My first post."
+++

Text in **Markdown**, with a [link](../about.md).
```

Link to a page by its file, as above, or by its address, `/about/`. Write other files as they are in
`static/`: `/photo.jpg`. A link that leads nowhere stops the build. `dev` shows the page anyway, with a
warning, so you can link to a page before you write it.

| Setting | Means |
| --- | --- |
| `title` | Required |
| `date` | Lists show the newest first |
| `template` | `post` uses `templates/post.html`. Without it, `templates/page.html` |
| `slug` | Another last part for the address |
| `draft` | `true` leaves the page out, unless you add `--drafts` |
| `[extra]` | Anything you like. Templates read it as `page.extra` |

In `site.toml`, `title` is required. `language` is `en` unless you set it, and `[extra]` works the same
way. `address` is where the site will be:

```toml
address = "https://me.github.io/blog"
```

Keep writing links from the top of your site, such as `/about/`. `build` makes that `/blog/about/` in the
finished pages, and `preview` serves them there too. `dev` leaves the folder out. Addresses in stylesheets
and scripts aren't changed, so write those without the first `/`, such as `url(photo.jpg)`.

With an `address`, `build` also writes `sitemap.xml`, the list of your pages for search engines. Yours is
used instead if you put one in `static/`. To tell search engines about it, add this line to
`static/robots.txt`: `Sitemap: https://example.com/sitemap.xml`.

`content/404.md` is what visitors see at an address that leads nowhere. Lists leave it out.

HTML in Markdown is shown as text, unless you add this:

```toml
[markdown]
unsafe_html = true
```

## Review a change

With your site in Git, on a branch:

```sh
bloodleaf diff main
```

```text
Compared with main (0c917ff): 51 changed, 0 added, 1 removed

Look at these first
  /about/ is gone, but 54 pages still link to it: /, /blog/guide-01/, /blog/guide-02/ and 51 more

content/pricing.md:7
  /pricing/
    - The limit is 230 files.
    + The limit is 320 files.
```

Without a name, it compares with your last commit. Files in Git LFS always show as changed.

## Publish

```sh
bloodleaf build
```

Upload what is in `public/` to any host for static files, such as Netlify, Cloudflare Pages, GitHub Pages or your
own server. The site has to be at the top of its address: `example.com` works, `example.com/docs/` doesn't
yet. `bloodleaf preview` shows the finished site on your own computer first.

`public/.bloodleaf` lists the files Bloodleaf wrote. It keeps files that aren't in this list, and stops
instead of deleting them.

## Commands

| Command | Does |
| --- | --- |
| `bloodleaf new my-site` | Makes a new site |
| `bloodleaf dev` | Shows the site while you work on it |
| `bloodleaf check` | Looks for problems and writes nothing |
| `bloodleaf diff main` | Shows what your changes do to the finished site |
| `bloodleaf build` | Writes the site to `public/` |
| `bloodleaf preview` | Shows what `build` wrote |

`check`, `diff` and `build` take `--json`, for scripts and agents. The exit status is 0 when all is well, 1
when the site has problems and 2 when the command is wrong. `diff` also gives 0 when it finds changes.

## Not there yet

- The part of a link after `#` isn't checked, and neither are links to other sites.
- No RSS, tags, pages of a long list, or colours in code.
- No footnotes in Markdown.

The [roadmap](ROADMAP.md) says what comes when. [ARCHITECTURE.md](ARCHITECTURE.md) explains how it works.

## Work on Bloodleaf

`sh check.sh` runs everything that CI checks. [AGENTS.md](AGENTS.md) has the rules, for people and AI agents,
and [CHANGELOG.md](CHANGELOG.md) says what changed.

## License

[MIT](LICENSE). The program also contains parts of Blood, under [its license](THIRD_PARTY.txt).
