# Benchmark: how fast is Bloodleaf?

Measured 2026-12-27 with Bloodleaf 0.4.0, on a Mac with an Apple M2 and 16 GB.

**Answer: fast enough.** 1,000 posts build in a third of a second or less. A new site takes about as long as with
Hugo, and Zola is about twice as fast as both. Building over an earlier site is our weak spot.

## Results

Medians in seconds, of five runs with 1,000 posts and three with 5,000. Memory is for 5,000 posts, the higher of new
and again.

| | 1,000 posts, new | 1,000, again | 5,000 posts, new | 5,000, again | Memory |
| --- | --- | --- | --- | --- | --- |
| Zola 0.23.6 | 0.11 | 0.23 | 0.59 | 1.22 | 186 MB |
| Hugo 0.173.1 | 0.19 | 0.17 | 1.20 | 0.71 | 423 MB |
| Bloodleaf 0.4.0 | 0.19 | 0.32 | 1.33 | 1.69 | 116 MB |
| Astro 7.5.3 | 1.22 | 1.39 | 3.57 | 3.38 | 1,339 MB |
| Eleventy 3.2.0 | 0.64 | 0.58 | 3.77 | 3.12 | 376 MB |

"New" has no earlier site and nothing remembered. "Again" builds over the finished site, with nothing changed.

`bloodleaf check` does everything but writing. It takes 0.06 s for 1,000 posts, 0.33 s for 5,000 and 0.68 s for
10,000. It was equally fast in 0.2.0, 0.3.0 and 0.4.0.

## Where the time goes

With 5,000 posts, only about 0.3 s is our own work. A small script that just writes the same files needs 0.5 s, and
deleting them takes 0.6 s. Bloodleaf does both each time, because it makes the new site beside the old one and then
swaps them. That is why a failed build changes nothing.

So if a real site is ever too slow, reuse the files that didn't change first. Making pages in parallel would save at
most 0.2 to 0.3 s.

## How far to trust this

- All five made the same blog: the text of every one of 1,000 posts was identical, and so was the order of the list.
- It is one computer and one kind of made-up blog: 650 words per post, one code block, no images, feeds or colours in
  code. Other programs were running, so small differences mean nothing.
- Astro and Eleventy can do much more than this uses. Bloodleaf, Hugo and Zola also made a sitemap.
- Hugo left out 3 of the 5,000 posts, because their date was the next day. The scripts now only use past dates.
- The scripts here are a tidied version of the ones that made these numbers. They were tried again with Bloodleaf,
  Eleventy and Astro. For Hugo and Zola, only the sites were compared with the ones that were measured.

## Do it again

You need Python 3, and Node for Eleventy and Astro. Get the generators yourself, and leave out the ones you don't want:

```sh
python3 docs/benchmark/sites.py /tmp/bench 1000 5000
python3 docs/benchmark/compare.py /tmp/bench bloodleaf=./bloodleaf hugo=/path/to/hugo zola=/path/to/zola \
  eleventy=/folder/with/its/packages astro=/folder/with/its/packages
```

Use a Bloodleaf made with `--release`, or a published one. The second script first checks that all make the same blog,
and stops if they don't.
