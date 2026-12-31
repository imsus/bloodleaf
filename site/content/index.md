+++
title = "Bloodleaf"
template = "home"
+++

## Safe to publish

You don't have to trust every edit, because Bloodleaf checks the whole site first:

- **A failed build changes nothing.** The new site is written beside the old one, and only then takes its place.
- **You see where the mistake is.** You get the file, the line and often the fix, for every problem at once.
- **Nothing hidden gets in.** HTML in Markdown is off until you allow it, and the build stops at
  [text that readers can't see](markdown.md#hidden-text).
- **No more access than needed.** Bloodleaf is written in [Blood](https://blood-lang.org), where every package has to say what it
  may use. The one that reads your Markdown can't open files or go online.

## Ready for your AI agent

A new site has a skill that teaches agents how Bloodleaf works, and the program contains the whole manual. Agents can check
their own work too, because `check`, `diff` and `build` can print JSON. [AI agents](agents.md) shows how:

```sh
bloodleaf docs templates
bloodleaf check --json
bloodleaf diff main --json
```
