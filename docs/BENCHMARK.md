# Benchmark: how fast is Bloodleaf?

Measured 2026-12-28 with the code for Bloodleaf 0.7.0 (commit `bf529f7`), on a Mac with an Apple M2 and 16 GB.

**Answer: fast enough.** After an edit, 5,000 posts build in half a second, faster than with the other four. A new site
takes about as long as with Hugo, and Zola is more than twice as fast as both.

## Results

Medians in seconds, of five runs with 1,000 posts and three with 5,000. Memory is for 5,000 posts, the highest of the
three.

| 1,000 posts | New | Again | One text edited |
| --- | --- | --- | --- |
| Bloodleaf 0.7.0 | 0.18 | 0.13 | 0.10 |
| Hugo 0.173.1 | 0.26 | 0.18 | 0.18 |
| Zola 0.23.6 | 0.12 | 0.25 | 0.27 |
| Eleventy 3.2.0 | 0.71 | 0.62 | 0.62 |
| Astro 7.5.3 | 1.42 | 1.30 | 1.37 |

| 5,000 posts | New | Again | One text edited | Memory |
| --- | --- | --- | --- | --- |
| Bloodleaf 0.7.0 | 1.41 | 0.60 | 0.51 | 118 MB |
| Hugo 0.173.1 | 1.32 | 0.71 | 0.72 | 410 MB |
| Zola 0.23.6 | 0.57 | 1.18 | 1.10 | 186 MB |
| Eleventy 3.2.0 | 3.76 | 2.98 | 3.23 | 375 MB |
| Astro 7.5.3 | 3.58 | 3.40 | 3.41 | 1,391 MB |

"New" has no earlier site and nothing remembered. "Again" builds over the finished site, with nothing changed. "One text
edited" builds over it after a line was added to one post.

`bloodleaf check` does everything but writing. It takes 0.07 s for 1,000 posts and 0.34 s for 5,000.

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
- Other programs were running, so small differences mean nothing. This is the second of two runs. The first was at a
  busier moment and up to a third slower. Over an earlier site, the order of the five was the same in both. For a new
  site, Bloodleaf and Hugo traded places.
- Astro and Eleventy can do much more than this uses. Bloodleaf, Hugo and Zola also made a sitemap.

## Do it again

You need Python 3, and Node for Eleventy and Astro. Get the generators yourself, and leave out the ones you don't want:

```sh
python3 docs/benchmark/sites.py /tmp/bench 1000 5000
python3 docs/benchmark/compare.py /tmp/bench bloodleaf=./bloodleaf hugo=/path/to/hugo zola=/path/to/zola \
  eleventy=/folder/with/its/packages astro=/folder/with/its/packages
```

Use a Bloodleaf made with `--release`, or a published one. The second script first checks that all make the same blog,
and stops if they don't.
