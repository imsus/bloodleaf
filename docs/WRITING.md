# How we write the documentation

These are the rules for `site/content/`. They come from the documentation of Laravel, most of which Taylor Otwell wrote
himself. [Where they come from](#where-they-come-from) has the evidence, and what we do differently.

## The idea

**Someone comes with a task. Show the code for it as soon as possible, and explain just enough around it.**

Write the documentation first. Before you build a feature, write the example that a user would copy. When it is hard to
explain, change the feature and not the text. A feature without documentation isn't finished, so it isn't released.

## The menu

1. **Follow the way someone learns**, not the way the code is built: getting started, the basics, templates, checking
   your site, deployment, switching from another tool, reference.
2. **One page is one subject** that someone would look for by name. A main feature has its own page. When half of the
   readers skip half of a page, split it.
3. **Name pages with nouns**, such as "Pages" or "Deployment". Keep an address once it is published.

## A page

1. **Describe it in one line** as `description`. Search and the preview of a link show it, but not the page itself.
2. **Start with "Introduction"**: what this is, what it does for you, and when you need it. Two to five sentences, without
   exceptions. Someone who doesn't need this page can leave after it.
3. **Then the most common use**, complete enough to work when copied.
4. **Then options, one at a time**, from often needed to rarely needed. Special cases and limits come last.
5. **Repeat a little.** People arrive from a search, in the middle of a page. A section makes sense without the one before
   it, or links to it.

## A section

A section has one task, and almost always this shape:

1. One or two sentences: when you want this, and what to use. The last one ends with a colon.
2. The code.
3. If needed, one or two sentences about what happened, what the default is, or what comes next.

Then the next step, with its own sentence and its own code. Never two blocks of code without a sentence between them.

- **Name it after the task**: "Creating pages", "Linking to a heading". Not "Usage" or "Notes".
- **Keep it short**: about 30 to 120 words. Longer means it has two tasks, so give the second a heading of its own (`###`).
- **Say the default first**, then how to change it: "By default, a list shows every page. To split it, …"

## Sentences

- **Talk to the reader**: "you", in the present, with a verb that does something. The program is "Bloodleaf", or the name
  of the command.
- **Write whole sentences that connect**, mostly of 8 to 20 words. Use "for example", "however", "so" and "by default" to show how
  one follows from the other. A row of very short sentences is as hard to read as a long one.
- **Start from what the reader wants**: "To hide a page, …" or "If your site is in a folder, …".
- **Offer, don't order.** "You can" for a choice, a plain command for a step, and "must" only when it breaks otherwise.
- **Use plain words**, for someone who doesn't know the code. Explain a technical word where it first appears.
- **Be friendly, not excited.** No "simply", "just", "easy" or "powerful". Let the example show that.

## Code

- **Real, small and complete.** A blog, a shop or a menu, and not `foo`. Leave out what the section isn't about.
- **Say which file it is in**, in the sentence before it.
- **Show the result** when it isn't obvious: as a comment below it, or as a block with the output.
- **Everything shown has been run.** Copy output from the program.

## Tables, lists and notes

- **Prose and code explain. Tables are for looking up**, by someone who already knows what they are looking for: all
  settings, all options, all error codes. Put them after the explanation, or on a page of their own.
- **A long reference** starts with an index. Then each entry has its own heading and its own example.
- **Bullets** are for things that really are a list, not for loose remarks.
- **A note** is for something that can surprise you, and **a warning** for something that can do harm. At most a few on a page:
  `> [!NOTE]` and `> [!WARNING]`, with the text on the next line.

## Before you commit

- Each new feature has [its badge](../AGENTS.md#where-things-are).
- `sh scripts/manual.sh > src/commands/manual.blood`, then `sh scripts/check.sh`.
- Read the page once as someone who only wants one thing from it. How far did you have to scroll?

## Where they come from

Looked at on 2026-12-29: 12 pages of the [Laravel 13 documentation](https://github.com/laravel/docs/tree/13.x), about 27,000
words without code, next to our 14 pages of that
day, and the 23 that we wrote instead.

| | Laravel | Ours, before | Ours, now |
| --- | --- | --- | --- |
| Blocks of code that a sentence with a colon leads to | 98% | 77% | 100% |
| Words in a sentence, the middle one | 17 | 11 | 11 |
| Sentences with fewer than 8 words | 3% | 24% | 20% |
| Tables for each 1,000 words | 0.1 | 7.2 | 2.5 |
| Words in a section, the middle one | 50 to 90 on most pages | | 46 |
| "By default" and "for example", for each 1,000 words | 4.3 | 0 | 2.2 |

- Otwell has made about ten times as many changes to these pages as anyone else
  ([contributors](https://github.com/laravel/docs/graphs/contributors)).
- He starts a feature by writing the examples that its documentation would show, because that finds problems before there is
  code ([Tuple podcast, 2024](https://podcast.tuple.app/episodes/taylor-otwell-creator-of-laravel/transcript)).
- He didn't release Laravel at all until its documentation was nearly complete, because he believed that the tool with
  the best documentation would win
  ([OfferZen, 2023](https://www.offerzen.com/blog/taylor-otwell-importance-of-documentation-and-developer-experience-in-laravel)).
- When he edits a text, he makes the program the one who acts, splits sentences that do two things, and names the exact thing
  instead of "it" ([history](https://github.com/laravel/docs/commits/13.x/?author=taylorotwell)).

He hasn't published rules for writing, as far as we found. The rules above are our reading of what he does.

**What we do differently:** Laravel writes "you may" and "may be used to". We write "you can" and "use", which is
plainer for people whose first language isn't English. We leave out praise such as "amazing" and "a breeze", and we keep
sentences a little shorter.
