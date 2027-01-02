+++
title = "Installation"

[extra]
description = "Install Bloodleaf, make your first site and find your way around it."
search_title = "Install it and make your first site"
+++

## Introduction

Bloodleaf is a static site generator. You write pages in Markdown and decide how they look with templates, and Bloodleaf
turns them into plain HTML files that any host can serve. There is no database, and nothing to keep running on a server.

It is made for sites that change often, by the hands of several people or with the help of AI agents. Before you publish,
Bloodleaf shows [what a change does to the finished pages](review.md). When there is a mistake, such as a link that leads
nowhere, it stops and tells you the file, the line and the fix.

## Installing Bloodleaf {#install}

Bloodleaf is a single program for macOS and Linux. To install it, run this in a terminal:

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | sh
```

This downloads the newest version for your system, compares it with its published checksum, and puts it in `~/.local/bin`. It
doesn't ask for a password. If your terminal can't find `bloodleaf` afterwards, the last lines tell you what to add. To read
[the script](/install.sh) first, open it in your browser.

You need a Mac with Apple silicon, or Linux with an Intel, AMD or ARM processor. On Linux, you also need glibc 2.34 or newer, which
Ubuntu 22.04 and Debian 12 have.

### Updating Bloodleaf

To update Bloodleaf, run the same command again. It replaces the old program with the newest version.

### Choosing a version or a folder

By default, you get the newest version. To install a certain one, for example the same as your colleagues, name it:

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | BLOODLEAF_VERSION=1.0.0 sh
```

With `BLOODLEAF_DIR`, you can put the program in another folder:

```sh
curl -fsSL https://bloodleaf.imsus.dev/install.sh | BLOODLEAF_DIR="$HOME/bin" sh
```

You can also download a version yourself from [the releases](https://github.com/imsus/bloodleaf/releases). On macOS, use `curl` for
that, because a file that you download with a browser is blocked at first.

### Building it yourself

You can also build Bloodleaf from [its source](https://github.com/imsus/bloodleaf). With
[Blood 0.0.30](https://blood-lang.org) installed, run this in a copy of the repository:

```sh
blood build --release bloodleaf.main -o bloodleaf
```

## Creating a site {#make-a-site}

The `new` command makes a small site with a home page, a blog and a menu. Then `dev` shows it in your browser while you
work on it:

```sh
bloodleaf new my-site
cd my-site
bloodleaf dev
```

Open <http://127.0.0.1:4000/>, and change the text in `content/index.md`. The page in your browser reloads when you save.
You can also [click on the text in your browser](editor.md) and change it there.

If you prefer to start from a finished example, copy
[the small blog](https://github.com/imsus/bloodleaf/tree/main/examples/blog) from the repository.

## Directory structure

A new site has these files and folders:

```
my-site/
├── content/        your pages, in Markdown
│   ├── index.md
│   ├── about.md
│   └── blog/
├── templates/      how pages look, in HTML
│   ├── layouts/
│   ├── components/
│   ├── page.html
│   └── post.html
├── static/         images, styles and other files
│   └── style.css
└── site.toml       the settings of the site
```

Most of your work is in `content/`. The path of a file decides its address, so `content/blog/hello.md` becomes
`/blog/hello/`. When you want to change how pages look, go to `templates/` and `static/style.css`.

When you build the site, the finished pages end up in `public/`. Never change anything there, because the next build
replaces it.

## Working with AI agents {#work-with-an-ai-agent}

A new site also has instructions for AI agents, so you can ask one to add a page or change the design right away. To read what
they get, or to add them to a site you already have, see [AI agents](agents.md).

## Next steps

Now that you have a site, you may want to:

- Change its name and its menu in [the configuration](settings.md)
- [Write pages](pages.md), and [add images](files.md)
- Change how it looks with [templates](templates.md)
- [Put it online](deploy.md)
