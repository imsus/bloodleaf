+++
title = "Get started"

[extra]
description = "Install Bloodleaf, make a site, review a change and publish it."
+++

## Install

Choose your system: `macos-arm64`, `linux-x86_64` or `linux-arm64`. Then download and unpack it:

```sh
version=0.9.0
target=macos-arm64
releases=https://github.com/imsus/bloodleaf/releases/download
curl -fL "$releases/v$version/bloodleaf-$version-$target.tar.gz" | tar -xz
sudo mv "bloodleaf-$version-$target/bloodleaf" /usr/local/bin/
bloodleaf --version
```

Linux needs glibc 2.34 or newer, such as Ubuntu 22.04 or Debian 12. On macOS, use `curl` as above: a file
downloaded with a browser is blocked at first, because it isn't signed with an Apple certificate.
[Each release](https://github.com/imsus/bloodleaf/releases) has a `SHA256SUMS.txt` to check it with.

To build it yourself, with [Blood 0.0.24](https://blood-lang.org), in a copy of
[the source](https://github.com/imsus/bloodleaf):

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
| `content/` | [Pages](pages.md), as Markdown |
| `templates/` | [How pages look](templates.md) |
| `static/` | Images, styles and other files, copied as they are |
| `site.toml` | The site's title and [its other settings](settings.md) |
| `public/` | The finished site, made by `bloodleaf build` |

There is also [a small blog](https://github.com/imsus/bloodleaf/tree/main/examples/blog) to copy from.

## Work with an AI agent

[Since v0.9.0] A new site has a skill for AI agents: a short text that tells them how to change the site, check it and
compare the result. It is there twice, because Claude Code looks in `.claude/skills/` and most other agents in
`.agents/skills/`. Agents that know skills read it when they need it, so you can just say what you want.

The skill sends them to the manual in the program, `bloodleaf docs`, which always matches your version. To add the
skill to a site you already have, or to renew it:

```sh
mkdir -p .claude/skills/bloodleaf .agents/skills/bloodleaf
bloodleaf docs skill | tee .claude/skills/bloodleaf/SKILL.md > .agents/skills/bloodleaf/SKILL.md
```

Put rules of your own, such as how your texts should sound, in a file such as `AGENTS.md` or `CLAUDE.md`.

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
bloodleaf preview
```

`build` writes the finished site to `public/`, and `preview` shows it on your own computer. Upload what is in
`public/` to any host for static files, such as Netlify, Cloudflare Pages or GitHub Pages.

If the site won't be at the top of its address, as in `me.github.io/blog`, first
[set its address](settings.md#the-address).

`public/.bloodleaf` lists the files Bloodleaf wrote. It keeps files that aren't in this list, and stops
instead of deleting them.

[Since v0.7.0] After a small edit, `build` only replaces the files that changed, one after another. If the power goes in
that short moment, some files can be new and others old. Build again, which repairs it.

[Since v0.7.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.9.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
