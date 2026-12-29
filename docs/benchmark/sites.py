"""Makes the same blog for five site generators, from `posts/` and `sites/`. See ../BENCHMARK.md.

    python3 sites.py FOLDER 1000 5000

FOLDER has to be new. In it, each generator gets a folder per number of posts, such as `hugo-1000`.
"""
import glob
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

# Where the posts go, the lines around their settings, and how they link to each other.
GENERATORS = {
    'bloodleaf': ('content/blog', '+++', 'p%s.md'),
    'hugo': ('content/blog', '+++', '/blog/p%s/'),
    'zola': ('content/blog', '+++', '/blog/p%s/'),
    'eleventy': ('src/blog', '---', '/blog/p%s/'),
    'astro': ('src/content/blog', '---', '/blog/p%s/'),
}


def read_posts(count):
    """The posts in `posts/`, again and again until there are enough. Each gets its own title, date and links."""
    texts = []
    for path in sorted(glob.glob(HERE + '/posts/*.md')):
        with open(path) as file:
            texts.append(re.fullmatch(r'---\ntitle: "(.*)"\ndate: (\d+)(-\d\d-\d\d)\n---\n(.*)', file.read(), re.S).groups())
    for i in range(count):
        turn, place = divmod(i, len(texts))
        title, year, day, body = texts[place]
        # Every date is in the past, because Hugo leaves out posts from the future.
        date = f'{2009 + (int(year) - 2009 + turn) % 17}{day}'
        links = lambda found: str((int(found[1]) + turn * len(texts)) % count)
        yield i, f'Post {i} {title}', date, re.sub(r'LINK(\d+)', lambda found: f'LINK{links(found)}', body)


def write_posts(folder, posts, fence, link):
    os.makedirs(folder, exist_ok=True)
    for i, title, date, body in posts:
        settings = f'title = "{title}"\ndate = {date}' if fence == '+++' else f'title: "{title}"\ndate: {date}'
        body = re.sub(r'\(LINK(\d+)\)', lambda found: f'({link % found[1]})', body)
        with open(f'{folder}/p{i}.md', 'w') as file:
            file.write(f'{fence}\n{settings}\n{fence}\n{body}')


if __name__ == '__main__':
    if len(sys.argv) < 3 or os.path.exists(sys.argv[1]):
        sys.exit(__doc__)
    counts = [int(count) for count in sys.argv[2:]]
    for count in counts:
        posts = list(read_posts(count))
        for name, (folder, fence, link) in GENERATORS.items():
            site = f'{sys.argv[1]}/{name}-{count}'
            shutil.copytree(f'{HERE}/sites/{name}', site)
            write_posts(f'{site}/{folder}', posts, fence, link)
    with open(sys.argv[1] + '/counts.json', 'w') as file:
        json.dump(counts, file)
