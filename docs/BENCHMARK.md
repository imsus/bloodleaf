# Benchmark: how fast is Bloodleaf?

Measured 2026-12-29 with Bloodleaf 0.10.0, on a Mac with an Apple M2 and 16 GB.

**Answer: the fastest of five after an edit, and fast enough for a new site.** With 1,000 posts, an edit takes 0.11 s, and
Hugo comes second with 0.17 s. With 5,000 posts, the two are close. For a new site, Zola is about twice as fast as both.

## Results

Medians in seconds, of five builds with 1,000 posts and three with 5,000. Memory is for 5,000 posts, the highest of the
three columns.

| 1,000 posts | New | Again | One text edited |
| --- | --- | --- | --- |
| Bloodleaf 0.10.0 | 0.19 | 0.14 | 0.11 |
| Hugo 0.173.2 | 0.20 | 0.17 | 0.17 |
| Zola 0.23.6 | 0.10 | 0.22 | 0.22 |
| Eleventy 3.2.0 | 0.64 | 0.57 | 0.57 |
| Astro 7.5.3 | 1.15 | 1.23 | 1.18 |

| 5,000 posts | New | Again | One text edited | Memory |
| --- | --- | --- | --- | --- |
| Bloodleaf 0.10.0 | 1.29 | 0.67 | 0.57 | 167 MB |
| Hugo 0.173.2 | 1.22 | 0.67 | 0.65 | 415 MB |
| Zola 0.23.6 | 0.56 | 1.08 | 1.08 | 188 MB |
| Eleventy 3.2.0 | 3.36 | 2.88 | 2.93 | 376 MB |
| Astro 7.5.3 | 3.05 | 3.36 | 3.16 | 1,342 MB |

"New" has no earlier site and nothing remembered. "Again" builds over the finished site, with nothing changed. "One text
edited" builds over it after a line was added to one post.

`bloodleaf check` does everything but writing. It takes 0.08 s for 1,000 posts and 0.39 s for 5,000.

## Where the time goes

With 5,000 posts, about 0.3 s is our own work. For a new site, the rest is the system creating folders and files.

Over an earlier site, Bloodleaf compares every page with the old one, and only writes what changed. Up to 0.6.0 it wrote
all files again and deleted the old ones, which took 1.7 s in 0.4.0. It still does that when more than half of the files
change, such as after an edit to the layout of every page, or when pages move.

Writing files in parallel would save 0.1 to 0.2 s for a new site. That was too little for the more complicated code.

## How far to trust this

- All five made the same blog: the text of every post was identical, and so was the order of the list. Each showed the
  edited line.
- It is one computer and one kind of made-up blog: 650 words per post, one code block, no images, feeds or colours in
  code.
- Other programs were running, so small differences mean nothing. This is the second of two runs, and
  [both are kept](benchmark/results). After an edit, Bloodleaf came first in both. With 5,000 posts, its lead over Hugo was
  0.08 to 0.11 s. When nothing changed, the two were equal.
- Memory went up from 122 MB in 0.7.0 to 171 MB in 0.10.0, for 5,000 posts. After 0.10.0 it went down to 141 MB, which isn't in
  the tables yet. Of what is left, 17 MB is for `page.headings`, also when no template uses it. Leaving that out would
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
