+++
title = "AI agents"

[extra]
description = "Let an AI agent work on your site, and check what it did."
+++

## Introduction

AI agents such as Claude Code can write pages, change templates and repair mistakes in your site. Bloodleaf helps in two
ways. It tells the agent how your version works, so it doesn't have to guess, and it shows you what the work did to the
finished pages, so you don't have to trust it blindly.

## The skill

[Since v0.9.0] Every new site has a *skill*: a short text that an agent reads when it starts to work on the site. It explains
where things are, and that each change ends with a check. You don't have to do anything to use it. Open your agent in the
folder of the site, and say what you want:

```text
Add a page about our opening hours, and put it in the menu.
```

The skill is in two places, because Claude Code looks in `.claude/skills/` and most other agents look in
`.agents/skills/`.

### Adding the skill to an existing site

To add the skill to a site you already have, run these commands in its folder. After you update Bloodleaf, you can run them
again to get the newest text:

```sh
mkdir -p .claude/skills/bloodleaf .agents/skills/bloodleaf
bloodleaf docs skill | tee .claude/skills/bloodleaf/SKILL.md > .agents/skills/bloodleaf/SKILL.md
```

### Adding your own rules

The skill only knows about Bloodleaf. Write what is special about your site, such as how your texts should sound, in a file
of your own. Most agents read `AGENTS.md`, and Claude Code reads `CLAUDE.md`:

```md
- Write in British English, and address the reader as "you".
- Every blog post needs a description.
- Ask before you change anything in `templates/`.
```

## The manual in the program

[Since v0.9.0] This whole documentation is also inside the program, for the version you have installed. An agent can read
it without a connection, and never reads about a feature that you don't have yet. To see the list of pages, run:

```sh
bloodleaf docs
```

Add the name of a page to read it:

```sh
bloodleaf docs templates
```

## Checking the work of an agent

An agent can change more than you asked for. To see what its work does to the finished site, run `diff` before you
commit:

```sh
bloodleaf diff
```

You get the changes that readers will see, with lost pages and titles first. [Reviewing changes](review.md) explains the
output. If some things must never change, such as a legal notice, write them down as [promises](promises.md). The build then
stops when an agent breaks one.

## Letting agents read your site

[Since v0.2.0] Agents also visit your site as readers, and they read Markdown more easily than HTML. New sites therefore
publish each page twice: as HTML, and as Markdown at the same address with `index.md` after it. You can turn this off, or
add it to an older site, with [the `copies` setting](settings.md#markdown-copies).

[Since v0.2.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
[Since v0.9.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
