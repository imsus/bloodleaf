# Benchmark: how fast is Bloodleaf?

Measured 2026-12-29, on a Mac with an Apple M2 and 16 GB. Bloodleaf is the code just after 0.12.0, with a faster search for
tags that comes in the next version.

**Answer: the fastest of five after an edit, and fast enough for a new site.** With 1,000 posts, an edit takes 0.11 s, and
Hugo comes second with 0.17 s. With 5,000 posts, it is 0.54 s and 0.68 s. For a new site, Zola is about twice as fast as both.

## Results

Medians in seconds, of five builds with 1,000 posts and three with 5,000. Memory is for 5,000 posts, the highest of the
three columns.

| 1,000 posts | New | Again | One text edited |
| --- | --- | --- | --- |
| Bloodleaf | 0.18 | 0.13 | 0.11 |
| Hugo 0.173.2 | 0.20 | 0.17 | 0.17 |
| Zola 0.23.6 | 0.11 | 0.24 | 0.23 |
| Eleventy 3.2.0 | 0.65 | 0.59 | 0.58 |
| Astro 7.5.3 | 1.17 | 1.22 | 1.23 |

| 5,000 posts | New | Again | One text edited | Memory |
| --- | --- | --- | --- | --- |
| Bloodleaf | 1.18 | 0.63 | 0.54 | 138 MB |
| Hugo 0.173.2 | 1.19 | 0.67 | 0.68 | 410 MB |
| Zola 0.23.6 | 0.56 | 1.10 | 1.04 | 188 MB |
| Eleventy 3.2.0 | 3.68 | 2.90 | 2.90 | 368 MB |
| Astro 7.5.3 | 2.91 | 3.28 | 3.22 | 1,335 MB |

"New" has no earlier site and nothing remembered. "Again" builds over the finished site, with nothing changed. "One text
edited" builds over it after a line was added to one post.

`bloodleaf check` does everything but writing. It takes 0.07 s for 1,000 posts and 0.33 s for 5,000.

**Bloodleaf 0.12.0** was measured on the same blogs, but on its own. With 5,000 posts, it took 0.66 s when nothing changed and
0.58 s after an edit. With 1,000 posts, the difference is too small to see.

## Where the time goes

With 5,000 posts, about 0.3 s is our own work. For a new site, the rest is the system creating folders and files.

Over an earlier site, Bloodleaf compares every page with the old one, and only writes what changed. Up to 0.6.0 it wrote
all files again and deleted the old ones, which took 1.7 s in 0.4.0. It still does that when more than half of the files
change, such as after an edit to the layout of every page, or when pages move.

An unchanged build opens many files, one by one: the posts, the folders of the finished site, and its old pages. With 20,000 posts,
that is almost half of the time. In a small test, four threads read such files about three times as fast as one. This isn't built.

Writing files in parallel would save 0.1 to 0.2 s for a new site. That was too little for the more complicated code.

## How far to trust this

- All five made the same blog: the text of every post was identical, and so was the order of the list. Each showed the
  edited line.
- It is one computer and one kind of made-up blog: 650 words per post, one code block, no images, feeds or colours in
  code.
- Other programs were running, so small differences mean nothing. This is the second of two runs, and
  [both are kept](benchmark/results). After an edit, Bloodleaf came first in both. With 5,000 posts, its lead over Hugo was
  0.11 to 0.14 s. When nothing changed, it was 0.02 to 0.04 s.
- Memory went up from 122 MB in 0.7.0 to 171 MB in 0.10.0, for 5,000 posts. After 0.10.0 it went down again, and is 138 MB now.
  Of what is left, 17 MB is for `page.headings`, also when no template uses it. Leaving that out would
  mean guessing what a template needs.
- There are other generators written in Blood. They weren't measured.
- Astro and Eleventy can do much more than this uses. Bloodleaf, Hugo and Zola also made a sitemap.

## Do it again

Everything is in [benchmark/](benchmark): 100 posts, a site for each generator, and the versions. On a Mac with an Apple chip,
this does it all. You need Python 3 and Node:

```sh
sh docs/benchmark/run.sh ./bloodleaf /tmp/bench
```

Use a Bloodleaf made with `--release`, or a published one. The script downloads the four others into the folder, and compares them
with their checksums. Nothing gets installed. It takes about three minutes after that. For other numbers of posts, add them at the end, such as
`1000`.

The 100 posts are used again and again until there are enough, each time with other titles, dates and links. Before it measures,
the script checks that all generators make the same blog, and it stops if they don't.

On another computer, get the generators yourself, and leave out the ones you don't want:

```sh
python3 docs/benchmark/sites.py /tmp/blogs 1000 5000
python3 docs/benchmark/compare.py /tmp/blogs bloodleaf=./bloodleaf hugo=/path/to/hugo zola=/path/to/zola \
  eleventy=/folder/with/its/packages astro=/folder/with/its/packages
```
