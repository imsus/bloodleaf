+++
title = "Images and files"

[extra]
description = "Where images, styles, fonts and downloads go, and how to use them in Markdown and templates."
+++

## Where files go

Everything that isn't a page or a template goes in `static/`. `build` copies it as it is, to the top of the site, so the
address is the path without `static`:

| File | Address |
| --- | --- |
| `static/style.css` | `/style.css` |
| `static/img/cat.jpg` | `/img/cat.jpg` |
| `static/downloads/menu.pdf` | `/downloads/menu.pdf` |
| `static/.well-known/security.txt` | `/.well-known/security.txt` |

Make folders as you like. Only pages can be in `content/`, so an image can't be next to the page that shows it. To keep the
images of a post together, give them a folder such as `static/blog/hello/`.

Bloodleaf doesn't make images smaller or change them in another way. Do that before you add them.

## In Markdown

Write the address from the top of the site, with a `/` first and without `static`:

```md
![A cat asleep on a chair](/img/cat.jpg)

[Our menu as a PDF](/downloads/menu.pdf)
```

The text between `[` and `]` is for people who can't see the image. Leave it empty for an image that is only decoration:
`![](/img/line.svg)`.

| To get | Write |
| --- | --- |
| A text when you point at the image | `![A cat](/img/cat.jpg "Her name is Miso")` |
| An image that is a link | `[![A cat](/img/cat.jpg)](/downloads/menu.pdf)` |
| A name with a space in it | `![A cat](/img/my%20cat.jpg)` |
| An image from another site | `![A cat](https://example.com/cat.jpg)` |

Start with `/` also when [your site is in a folder](settings.md#the-address), as in `me.github.io/blog`. `build` puts the
folder before it.

[Since v0.1.1] A file that isn't there stops the build, and you see where the link is:

```text
content/blog/hello.md:7:10: `/img/cta.jpg` leads nowhere [link-missing]
  fix: correct it, or write the full address, with https://, if something else serves it
```

Capital letters count: `cat.JPG` and `cat.jpg` are two files.

## A size, a caption or a video

Markdown has nothing for these, so they need HTML. That shows as text, unless you allow it in `site.toml`:

```toml
[markdown]
unsafe_html = true
```

Then you can write this in a page:

```html
<figure>
<img src="/img/cat.jpg" alt="A cat asleep on a chair" width="600" height="400">
<figcaption>Miso, on her favourite chair</figcaption>
</figure>

<video src="/cat.mp4" controls></video>
```

Do this only when you trust everyone who writes pages. When all images should look the same, you don't need it: use your
CSS, such as `img { max-width: 100%; height: auto; }`.

## In templates

Write the address in the same way:

```html
<link rel="stylesheet" href="/style.css">
<img src="/img/logo.svg" alt="My site" width="120" height="40">
```

For an image that each page chooses, put its address under `[extra]` in the page:

```toml
[extra]
image = "/img/cat.jpg"
image_text = "A cat asleep on a chair"
```

Then show it in the template, inside a `@section`:

```html
@isset(page.extra.image)<img src="{{ page.extra.image }}" alt="{{ page.extra.image_text }}">@endisset
```

These addresses are checked too.

## In stylesheets and scripts

Bloodleaf copies these files without reading them. So it doesn't find a wrong address there, and doesn't add the folder of
your site. Write addresses in a stylesheet as seen from its own place, without a `/` first. In `static/style.css`:

```text
@font-face { font-family: "Inter"; src: url(fonts/inter.woff2); }
body { background-image: url(img/paper.png); }
```

[Since v0.1.1]: https://github.com/imsus/bloodleaf/blob/main/CHANGELOG.md
