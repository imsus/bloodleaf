+++
title = "Images and files"

[extra]
description = "Add images, styles, fonts and downloads, and use them in pages and templates."
search_title = "Images and static files"
+++

## Introduction

Everything that isn't a page or a template goes in the folder `static/`: images, stylesheets, fonts, scripts and downloads.
Bloodleaf copies these files into your site as they are, and checks that the links to them work.

## Adding files {#where-files-go}

Put the file in `static/`, in any folder you like. Its address is the path without `static`:

| File | Address |
| --- | --- |
| `static/style.css` | `/style.css` |
| `static/img/cat.jpg` | `/img/cat.jpg` |
| `static/downloads/menu.pdf` | `/downloads/menu.pdf` |

An image can't be next to the page that shows it, because `content/` is only for pages. To keep the images of a post together,
give them a folder with the same name, such as `static/blog/hello/`.

> [!NOTE]
> Bloodleaf doesn't make images smaller. A photo from a phone can be several megabytes, so make it smaller before you
> add it.

## Showing an image {#in-markdown}

To show an image in a page, write an exclamation mark, a description and the address:

```md
![A cat asleep on a chair](/img/cat.jpg)
```

The address starts with `/` and leaves out `static`. This also works when
[your site is in a folder](settings.md#publishing-in-a-folder), because `build` adds that folder for you.

People who can't see the image get the description, so say what is in it. If the image is only decoration, leave the
description empty:

```md
![](/img/line.svg)
```

If the name of the file has a space, write `%20` instead:

```md
![A cat asleep on a chair](/img/my%20cat.jpg)
```

### Turning an image into a link

Put the whole image where the text of a link would be. This one opens the menu when someone clicks it:

```md
[![Our menu, with a drawing of a cup](/img/menu.jpg)](/downloads/menu.pdf)
```

### Adding a caption

[Since v0.12.0] To show a text below an image, add it in quotes after the address. The image needs a paragraph of its own, so
leave an empty line above and below it:

```md
![A cat asleep on a chair](/img/cat.jpg "Her name is Miso")
```

The image becomes a `<figure>` with a `<figcaption>`, which you can give a style in your CSS. In the middle of a sentence, or
when the image is a link, the text only shows when someone points at the image. People on a phone don't see it then.

### Showing another image in dark mode {#dark-mode}

[Since v0.16.0] A light screenshot or a black drawing can look wrong on a dark page. To show another image there, put it next to the
first one, with `.dark` before the ending:

| File | Who sees it |
| --- | --- |
| `static/img/map.png` | Everyone |
| `static/img/map.dark.png` | People who use dark mode, instead of the first one |

In the page, you only write the first one:

```md
![The way to our shop](/img/map.png)
```

Bloodleaf finds the other image and adds both, and the browser shows the one that fits. This follows the setting of the device, and not a
button on your site. Both images need the same size and the same ending.

In a template or in HTML, you can write this yourself:

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="/img/map.dark.png">
  <img src="/img/map.png" alt="The way to our shop">
</picture>
```

## Linking to a download

A link to a file looks like a link to a page:

```md
Download [our menu](/downloads/menu.pdf).
```

## Replacing an image or a file {#replacing-a-file}

[Since v0.15.0] To replace an image, a stylesheet or another file, put the new one in `static/` with the same name, and publish
your site. You don't have to change any links, because `bloodleaf build` adds a version to each of them:

```html
<img src="/img/cat.jpg?v=77af778b" alt="Our cat">
```

The version comes from what is in the file, so another image gets another link. Browsers and hosts that kept a copy of the old
image then ask for the new one. A file that didn't change keeps its link, and its name in `public/` is always the same.

`bloodleaf dev` shows the links without a version, and a link that already has a `?` stays as you wrote it.

### Files that a stylesheet or a script uses {#files-in-a-stylesheet}

Bloodleaf copies stylesheets and scripts as they are, so a link inside them gets no version. When you replace such a file, give
it a new name, and change the link to it:

```css
body { background-image: url(img/paper-2.png); }
```

Otherwise, some visitors can still see the old one for a while. How long depends on [your host](deploy.md): on GitHub Pages it is
up to 10 minutes.

## When a file is missing

[Since v0.1.1] A link to a file that isn't there stops the build, so visitors never see a broken image. You see where the
link is:

```text
content/blog/hello.md:7:28: `/img/cta.jpg` leads nowhere [link-missing]
  fix: correct it, or write the full address, with https://, if something else serves it
```

Capital letters count, because they do on most hosts. So `cat.JPG` and `cat.jpg` are two different files.

## Sizes and videos {#a-size-a-caption-or-a-video}

Markdown can't give an image a size, and it can't show a video. You can use HTML for these, once you
[allow it](markdown.md#html) in `site.toml`. An image in HTML also has its caption in HTML:

```html
<figure>
<img src="/img/cat.jpg" alt="A cat asleep on a chair" width="600" height="400">
<figcaption>Miso, on her favourite chair</figcaption>
</figure>
```

For a video that you host yourself, use the `<video>` tag:

```html
<video src="/cat.mp4" controls></video>
```

If all your images should look the same, you don't need HTML. Set it once in your stylesheet. For example, this keeps every
image inside the page:

```text
img { max-width: 100%; height: auto; }
```

## Files in templates {#in-templates}

In a template, use the same addresses as in Markdown. Bloodleaf checks these too:

```html
<link rel="stylesheet" href="/style.css">
<img src="/img/logo.svg" alt="Pond Press" width="120" height="40">
```

### An image for each page

To show another image at the top of each post, let the page choose it. Put its address under `[extra]` in the page:

```toml
[extra]
image = "/img/cat.jpg"
image_text = "A cat asleep on a chair"
```

Then show it in the template, inside a `@section`. Pages without an image show nothing:

```html
@isset(page.extra.image)
  <img src="{{ page.extra.image }}" alt="{{ page.extra.image_text }}">
@endisset
```

## Files in stylesheets {#in-stylesheets-and-scripts}

Bloodleaf copies stylesheets and scripts without reading them. It doesn't check the addresses inside, and doesn't add the
folder of your site. So write them as seen from the stylesheet, without `/` at the start. In `static/style.css`:

```text
@font-face { font-family: "Inter"; src: url(fonts/inter.woff2); }
body { background-image: url(img/paper.png); }
```

[Since v0.1.1]: changelog.md#v0.1.1
[Since v0.12.0]: changelog.md#v0.12.0
[Since v0.15.0]: changelog.md#v0.15.0
[Since v0.16.0]: changelog.md#v0.16.0
