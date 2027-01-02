+++
title = "Markdown examples"

[extra]
description = "Everything you can write in Markdown, with the result below it."
+++

## Introduction

This page shows everything you can write in the text of a page: first the Markdown, and then what your readers see. Copy what you need.
[Writing Markdown](markdown.md) explains the parts that Bloodleaf adds, and [Images and files](files.md) tells more about pictures.

The results have the style of this website. On your own site, your stylesheet decides how they look, so this page is also useful to
test one: copy its Markdown into a page of your own, and look at it in `dev`.

## Text

To start a new paragraph, leave an empty line. One line break in the source doesn't show:

```markdown
The heron stands still.
It waits for a fish.

Then it moves.
```

This becomes:

The heron stands still.
It waits for a fish.

Then it moves.

To start a new line within a paragraph, end the line with a backslash:

```markdown
Pond Lane 4\
Open every day
```

This becomes:

Pond Lane 4\
Open every day

## Bold, italic and code

Put marks around a word to change how it looks:

```markdown
**Bold**, *italic*, ***both***, ~~no longer true~~ and `code`.
```

This becomes:

**Bold**, *italic*, ***both***, ~~no longer true~~ and `code`.

To show a mark itself, write a backslash before it:

```markdown
This is \*not italic\*, and 5 \* 3 is 15.
```

This becomes:

This is \*not italic\*, and 5 \* 3 is 15.

## Headings

The number of `#` marks gives the level. The title of the page is already level 1, so start with two:

```markdown
## Birds at the pond

### In winter

#### At night
```

The headings on this page have level 2. Bloodleaf gives each heading a name, so that you can
[link to it](markdown.md#links-to-a-heading).

## Links

Link to another page with the path to its file. A link to another website has its whole address:

```markdown
Read [how to add a page](pages.md), go to [lists](#lists), or visit
[CommonMark](https://commonmark.org "The standard").
```

This becomes:

Read [how to add a page](pages.md), go to [lists](#lists), or visit
[CommonMark](https://commonmark.org "The standard").

An address on its own becomes a link too:

```markdown
More on https://commonmark.org.
```

This becomes:

More on https://commonmark.org.

When you use an address more than once, you can give it a name, and write it in one place:

```markdown
The [first guide][guide] and the [same guide][guide] again.

[guide]: https://www.markdownguide.org/basic-syntax/
```

This becomes:

The [first guide][guide] and the [same guide][guide] again.

[guide]: https://www.markdownguide.org/basic-syntax/

## Lists

Start each point with a `-`. Put spaces before a point to make it part of the one above it:

```markdown
- Ducks
- Herons
  - Grey heron
  - Purple heron
- Wrens
```

This becomes:

- Ducks
- Herons
  - Grey heron
  - Purple heron
- Wrens

For steps, use numbers:

```markdown
1. Open the gate.
2. Walk to the bench.
3. Wait.
```

This becomes:

1. Open the gate.
2. Walk to the bench.
3. Wait.

The list starts with your first number. A point can also have more than one paragraph, or code, when you put spaces before it:

````markdown
4. Fill the feeder.

   Use seeds without salt.

5. Write down what you see:

   ```toml
   birds = 4
   ```
````

This becomes:

4. Fill the feeder.

   Use seeds without salt.

5. Write down what you see:

   ```toml
   birds = 4
   ```

## Task lists

Write `[ ]` for something to do, and `[x]` for something that is done:

```markdown
- [x] Count the ducks
- [ ] Repair the bench
```

This becomes:

- [x] Count the ducks
- [ ] Repair the bench

## Tables

Put `|` between the cells. The colons in the second line say where the text goes: left, in the middle or right.

```markdown
| Bird | Seen | Weight |
| :--- | :---: | ---: |
| Heron | yes | 1,500 g |
| Wren | no | 9 g |
| **Duck** | [often](#lists) | 1,100 g |
```

This becomes:

| Bird | Seen | Weight |
| :--- | :---: | ---: |
| Heron | yes | 1,500 g |
| Wren | no | 9 g |
| **Duck** | [often](#lists) | 1,100 g |

## Quotes

Start each line with a `>`. A quote can have more than one paragraph, and another quote in it:

```markdown
> The pond was frozen this morning.
>
> > And the ducks?
>
> They walked.
```

This becomes:

> The pond was frozen this morning.
>
> > And the ducks?
>
> They walked.

## Notes

There are [five kinds](markdown.md#notes), for things that should stand out from the text:

```markdown
> [!NOTE]
> The gate closes at six.

> [!TIP]
> Come early, when it is quiet.

> [!IMPORTANT]
> Keep your dog on a lead.

> [!WARNING]
> The pond is deep.

> [!CAUTION]
> Don't walk on the ice.
```

This becomes:

> [!NOTE]
> The gate closes at six.

> [!TIP]
> Come early, when it is quiet.

> [!IMPORTANT]
> Keep your dog on a lead.

> [!WARNING]
> The pond is deep.

> [!CAUTION]
> Don't walk on the ice.

## Footnotes

A [footnote](markdown.md#footnotes) gives a source or a detail, without interrupting the text:

```markdown
The heron came back in March.[^first] It nests in the old oak.[^oak]

[^first]: Ann saw it first, on the **third**.
[^oak]: The tree next to [the gate](#links).
```

This becomes the text below. The notes are at the end of this page:

The heron came back in March.[^first] It nests in the old oak.[^oak]

[^first]: Ann saw it first, on the **third**.
[^oak]: The tree next to [the gate](#links).

## Toggles

A [toggle](markdown.md#toggles) hides a text until someone asks for it:

```markdown
<details>
<summary>When is the best time to come?</summary>

In the **morning**, before nine:

- it is quiet
- the birds are hungry

</details>
```

This becomes:

<details>
<summary>When is the best time to come?</summary>

In the **morning**, before nine:

- it is quiet
- the birds are hungry

</details>

## Code

Put code in a sentence between backticks. For more lines, use three, with the name of the language after the first ones:

````markdown
```python
# How many birds did we see?
birds = {"duck": 12, "heron": 3}
print(sum(birds.values()))
```
````

This becomes:

```python
# How many birds did we see?
birds = {"duck": 12, "heron": 3}
print(sum(birds.values()))
```

With `diff`, you show what changed:

````markdown
```diff
-birds = 3
+birds = 4
```
````

This becomes:

```diff
-birds = 3
+birds = 4
```

## Images

Between the brackets, say what is in the picture, for people who can't see it. A text between quotes becomes
[a caption](files.md#adding-a-caption):

```markdown
![A café in the snow](/film.jpg "The start of our film")
```

This becomes:

![A café in the snow](/film.jpg "The start of our film")

## Diagrams

Describe a drawing in a few lines. [Diagrams](markdown.md#diagrams) shows the five kinds, and how to turn them on:

````markdown
```mermaid
flowchart LR
  A[See a bird] --> B{Do you know it?}
  B -->|yes| C[Write it down]
  B -->|no| D[Take a photo]
```
````

This becomes:

```mermaid
flowchart LR
  A[See a bird] --> B{Do you know it?}
  B -->|yes| C[Write it down]
  B -->|no| D[Take a photo]
```

## Lines between parts

Three dashes, with an empty line above them, draw a line:

```markdown
The end of the winter.

---

The start of the spring.
```

This becomes:

The end of the winter.

---

The start of the spring.

## What doesn't work

- **HTML** stops the build, until you [allow it](markdown.md#html).
- **Components** such as `<x-card>` only work [in templates](layouts.md#components).
