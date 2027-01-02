+++
title = "Editing in the browser"

[extra]
description = "Click on a text on your own site, change it there, and Bloodleaf saves it in its file."
search_title = "Edit a static site in the browser"
+++

## Introduction

[Since v0.14.0] While you work with `bloodleaf dev`, you can change text on the page itself. You click on a paragraph, change its
Markdown, and save. Bloodleaf writes your change in the file that the text comes from, and leaves the rest of that file as it was.
This is useful for a typo or a better sentence, because you don't have to look for the file first.

The editor is for you, on your own computer. It is only in `dev`, and never in the site that `build` makes.

## Changing a text

Start the dev server in the folder of your site:

```sh
bloodleaf dev
```

Open <http://127.0.0.1:4000/>. Everything that you can change has a dashed line around it: paragraphs, headings, lists, quotes,
notes, tables, code, diagrams and images with a caption. Click on one, and a small editor opens on top of it, with the Markdown, the name
of the file and the numbers of the lines. A list, a quote or a note opens as a whole, so you can also change the kind of a note:

![A blog post with a small editor on top of a list. It shows the three points in Markdown, with the numbers of their lines, the name of the file, and the buttons Cancel and Save](/editor-open.webp "A list, open in the editor")

Choose "Save", and the page shows your change.

You can also use the keyboard:

- Tab goes to the next text, and Enter opens it.
- Ctrl+Enter saves. On a Mac, Cmd+Enter does too. For a title or a date, Enter is enough.
- Enter in a list or a quote starts the next point or line, with its mark. Press it again to end the list or the quote.
- Escape closes the editor without saving. If that was a mistake, choose "Bring it back".

## Changing a title or a date

Click on the title or the date of a page. Bloodleaf changes `title` or `date` in
[the settings of that page](pages.md), in TOML and in YAML. The date can be shown in any way, such as "13 December 2026".

This also works in a list of posts, as long as the text isn't a link. A click on a link opens that page, and there you can change its
title.

## Seeing the page as a visitor

The bar in the corner of the page has a switch, "Edit":

![The same post after saving. Dashed lines are around the title, the date, the text, the list and the tip, and a bar in the corner has the button Undo and the switch Edit, which is on](/editor-saved.webp "The bar in the corner, after a change")

The switch is on when you start. Turn it off, and the page looks and works as it does for your visitors. Your
browser remembers this until you turn it on again.

## Undoing a change

After you save, choose "Undo" in the bar to take back your last change. You can do that more than once, back to when you started `dev`. If the
file has changed in another way since then, Bloodleaf leaves it alone, and says so.

## Publishing your changes {#publishing}

[Since v1.0.0] Most hosts publish your site when you push it to Git. Then you can do that from the page too. The bar has the button
"What changed" when your site is in Git and its branch has a place to push to. If you followed one of our pages about
[putting your site online](deploy.md), it has.

"What changed" compares your files with what you pushed last. It shows the pages that are new, gone or different, with the old and the
new words:

![A panel with the title What changed. It lists a new page and two pages that changed, with the old word crossed out in red and the new words in green, and has the buttons Close and Publish](/editor-changes.webp "What changed, before you publish")

Choose "Publish" to send it. Bloodleaf makes a commit with the changed files in `content/`, and pushes it with the Git and the sign-in that
you already have. It never asks for a password.

The bar then says "Sent", because your host still has to build the site. When the new text is on your website, it says
"✓ Published". For this, `site.toml` needs [the address of your site](settings.md).

### When you can't publish

- **"Your site has a mistake"**: correct the problems in the list first. If it says that an image leads nowhere, but you do see
  it on the page, the image isn't in Git yet. Commit it, and look again.
- **"Not part of this"**: only `content/` is published here. Commit changes in templates, styles and images yourself. When you publish
  after that, those commits go along.
- **"Somebody else changed"**: run `git pull`, look at the result, and publish again. Bloodleaf never overwrites the work of others.
- **"Git says"**: this is the answer of Git itself, such as when your sign-in has expired. Run `git push` in a terminal to solve it.
- **"Your website doesn't show it yet"**: ten minutes have passed. Look at your host, because the build may have failed there.

There is no button "What changed" when the site isn't in Git, or when you never pushed this branch. Run this once, and start `dev`
again:

```sh
git push -u origin main
```

## What you can't change here

Text without a dashed line comes from somewhere else, such as a template, `site.toml` or another setting of the page. To find out
where, use [`trace`](review.md#finding-where-a-text-comes-from). [Footnotes](markdown.md#footnotes) have no dashed line either, so change those in the file.

Bloodleaf saves nothing when it isn't sure of the result:

- **"This would also change the text around it"**: a mark such as the end of a code block may be missing.
- **"This would also change the footnotes below the text"**: you added or removed a footnote. Do that in the file itself.
- **"The file has changed since you opened this"**: another program saved the file while you were typing. Copy your text, load the page
  again, and put it in.
- **"This can only be changed in the file itself"**: a title in the settings that has more than one line, for example.

## Who can change your files

Only a page that you opened yourself from `dev` can save a change, and only in the pages of this site. Other websites
that you visit can't, and neither can other computers in your network. The same goes for publishing.

[Since v0.14.0]: changelog.md#v0.14.0
[Since v1.0.0]: changelog.md#v1.0.0
