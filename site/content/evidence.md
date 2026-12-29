+++
title = "Evidence"

[[evidence]]
claim = "the newest 20 pages"
file = "../feed.blood"
has = "FEED_LENGTH: u64 = 20"

[extra]
description = "Say where a page has its facts from, and find out when they change."
+++

[Since v0.4.0] Pages often repeat something from another file, such as a default setting in a program. When that file
changes, nobody thinks of the page. With evidence, the build stops and names the sentence that may be wrong now.

Write it at the top of the page:

```toml
[[evidence]]
claim = "the newest 20 pages"
file = "../feed.blood"
has = "FEED_LENGTH: u64 = 20"
```

This is real: the [part about feeds](lists.md#feeds) says that a feed has the newest 20 pages, because the program has
this line. Add another `[[evidence]]` for each fact. In YAML, it looks like this:

```yaml
evidence:
  - claim: the newest 20 pages
    file: ../feed.blood
    has: "FEED_LENGTH: u64 = 20"
```

| Setting | Means |
| --- | --- |
| `claim` | Words from the page, as readers see them |
| `file` | Where the fact comes from. The path starts from the site folder and can lead out of it |
| `has` | What that file has to say for the claim to hold |

## What is checked

- **The file has the text.** Capital letters count. Line breaks and extra spaces don't. `4000` isn't found in `40000`.
- **The page still says the claim.** So evidence doesn't stay behind when you remove a sentence.

When the file changes, you get:

```text
content/pages.md:7:7: `FEED_LENGTH: u64 = 20` isn't in ../feed.blood any more, so "the newest 20 pages" may be wrong [evidence-stale]
  fix: look at the file, then correct the page and its evidence
```

`bloodleaf dev` shows this too, and keeps showing the site. It looks again when you change the site, but not when you
only change the other file.

[`bloodleaf diff`](commands.md) shows evidence that is gone or changed before anything else, because whoever breaks
it can also remove it.

## What it can't do

- It shows that the file still has the text, not that your sentence is true.
- It doesn't notice other changes in the file. So choose the text that decides whether the claim holds.
- The file has to be there when the site is built. If it is in another repository, your build server has to fetch both.
- A web page can't be evidence. The same site could then build today and fail tomorrow.

[Since v0.4.0]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
