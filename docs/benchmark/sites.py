"""Makes the same made-up blog for five site generators. See ../BENCHMARK.md.

    python3 sites.py FOLDER 1000 5000

FOLDER has to be new. In it, each generator gets a folder per number of posts, such as `hugo-1000`.
"""
import json
import os
import random
import re
import sys

WORDS = """pond heron winter frost reed water morning quiet light bird nest garden stone path cloud
early river moss branch wind the a and of in it to was with near under over""".split()

HEAD = ('<!doctype html>\n<html lang="en"><head><title>%s - Bench</title><link rel="stylesheet" '
        'href="/style.css" /></head><body><nav><a href="/">Home</a> <a href="/blog/">Blog</a></nav><main>')
END = '</main></body></html>'


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as file:
        file.write(text)


def make_posts(count):
    """About 650 words each: four parts with a link and a list, then a code block."""
    pick = random.Random(5)

    def sentence(words):
        return ' '.join(pick.choice(WORDS) for _ in range(words)).capitalize() + '.'

    posts = []
    for i in range(count):
        parts = []
        for _ in range(4):
            parts += ['## ' + sentence(4)[:-1], sentence(70),
                      f'{sentence(50)} See [another](LINK{pick.randrange(count)}) and **{sentence(3)}**',
                      '\n'.join('- ' + sentence(8) for _ in range(3))]
        parts.append('```toml\nport = 4000\nname = "x"\n```')
        # Every date is in the past, because Hugo leaves out posts from the future.
        date = f'{2009 + i % 17}-{1 + i % 12:02}-{1 + i % 28:02}'
        posts.append((i, f'Post {i} {sentence(3)[:-1]}', date, '\n\n'.join(parts) + '\n'))
    return posts


def write_posts(folder, posts, fence, link):
    for i, title, date, body in posts:
        settings = f'title = "{title}"\ndate = {date}' if fence == '+++' else f'title: "{title}"\ndate: {date}'
        body = re.sub(r'\(LINK(\d+)\)', lambda found: f'({link % found[1]})', body)
        write(f'{folder}/p{i}.md', f'{fence}\n{settings}\n{fence}\n{body}')


def bloodleaf(site, posts):
    write_posts(site + '/content/blog', posts, '+++', 'p%s.md')
    write(site + '/site.toml', 'title = "Bench"\naddress = "https://example.com"\n')
    write(site + '/static/style.css', 'body{}')
    write(site + '/content/index.md', '+++\ntitle = "Home"\ntemplate = "home"\n+++\nHello.\n')
    write(site + '/content/blog/index.md', '+++\ntitle = "Blog"\n+++\n')
    write(site + '/templates/layouts/base.html', HEAD % '{{ page.title }}' + "@yield('main')" + END)
    write(site + '/templates/home.html',
          "@extends('layouts.base')\n@section('main')\n{{ page.content }}\n@endsection\n")
    write(site + '/templates/page.html', """@extends('layouts.base')
@section('main')
<h1>{{ page.title }}</h1>
{{ page.content }}
@foreach(page.pages as p)<a href="{{ p.url }}">{{ p.title }}</a> {{ p.date }}
@endforeach
@endsection
""")


def hugo(site, posts):
    write_posts(site + '/content/blog', posts, '+++', '/blog/p%s/')
    write(site + '/hugo.toml', """baseURL = "https://example.com/"
title = "Bench"
locale = "en"
disableKinds = ["taxonomy", "term", "rss", "404"]
[markup.highlight]
codeFences = false
""")
    write(site + '/static/style.css', 'body{}')
    write(site + '/content/_index.md', '+++\ntitle = "Home"\n+++\nHello.\n')
    write(site + '/content/blog/_index.md', '+++\ntitle = "Blog"\n+++\n')
    write(site + '/layouts/baseof.html', HEAD % '{{ .Title }}' + '{{ block "main" . }}{{ end }}' + END)
    write(site + '/layouts/home.html', '{{ define "main" }}{{ .Content }}{{ end }}')
    write(site + '/layouts/page.html', '{{ define "main" }}<h1>{{ .Title }}</h1>\n{{ .Content }}{{ end }}')
    write(site + '/layouts/section.html', """{{ define "main" }}<h1>{{ .Title }}</h1>
{{ range .Pages.ByDate.Reverse }}<a href="{{ .RelPermalink }}">{{ .Title }}</a> {{ .Date.Format "2006-01-02" }}
{{ end }}{{ end }}""")


def zola(site, posts):
    write_posts(site + '/content/blog', posts, '+++', '/blog/p%s/')
    write(site + '/config.toml', """base_url = "https://example.com"
title = "Bench"
compile_sass = false
build_search_index = false
""")
    write(site + '/static/style.css', 'body{}')
    write(site + '/content/_index.md', '+++\ntitle = "Home"\n+++\nHello.\n')
    write(site + '/content/blog/_index.md', '+++\ntitle = "Blog"\nsort_by = "date"\n+++\n')
    write(site + '/templates/base.html', HEAD % '{% block title %}{% endblock title %}'
          + '{% block main %}{% endblock main %}' + END)
    page = '{%% extends "base.html" %%}{%% block title %%}{{ %s.title }}{%% endblock title %%}{%% block main %%}'
    write(site + '/templates/index.html', page % 'section' + '{{ section.content | safe }}{% endblock main %}')
    write(site + '/templates/page.html', page % 'page'
          + '<h1>{{ page.title }}</h1>\n{{ page.content | safe }}{% endblock main %}')
    write(site + '/templates/section.html', page % 'section' + """<h1>{{ section.title }}</h1>
{% for p in section.pages %}<a href="{{ p.path }}">{{ p.title }}</a> {{ p.date }}
{% endfor %}{% endblock main %}""")


def eleventy(site, posts):
    write_posts(site + '/src/blog', posts, '---', '/blog/p%s/')
    write(site + '/package.json', '{"private": true, "type": "module"}')
    write(site + '/eleventy.config.js', """export default function (config) {
  config.addPassthroughCopy({ "src/static": "/" });
  config.setQuietMode(true);
  return { dir: { input: "src", output: "_site" }, markdownTemplateEngine: false };
}
""")
    write(site + '/src/static/style.css', 'body{}')
    write(site + '/src/index.md', '---\ntitle: Home\nlayout: home.njk\n---\nHello.\n')
    write(site + '/src/blog/blog.json', '{"layout": "page.njk", "tags": "post"}')
    write(site + '/src/blog/index.njk', """---
title: Blog
layout: base.njk
tags: []
eleventyExcludeFromCollections: true
---
<h1>{{ title }}</h1>
{% for p in collections.post | reverse %}<a href="{{ p.url }}">{{ p.data.title }}</a> {{ p.date.toISOString().slice(0, 10) }}
{% endfor %}""")
    write(site + '/src/_includes/base.njk', HEAD % '{{ title }}' + '{{ content | safe }}' + END)
    write(site + '/src/_includes/home.njk', '---\nlayout: base.njk\n---\n{{ content | safe }}')
    write(site + '/src/_includes/page.njk',
          '---\nlayout: base.njk\n---\n<h1>{{ title }}</h1>\n{{ content | safe }}')


def astro(site, posts):
    write_posts(site + '/src/content/blog', posts, '---', '/blog/p%s/')
    write(site + '/package.json', '{"private": true, "type": "module"}')
    write(site + '/astro.config.mjs', """import { defineConfig } from "astro/config";
export default defineConfig({ site: "https://example.com", markdown: { syntaxHighlight: false } });
""")
    write(site + '/public/style.css', 'body{}')
    write(site + '/src/content.config.ts', """import { defineCollection } from "astro:content";
import { glob } from "astro/loaders";
import { z } from "astro/zod";
export const collections = {
  blog: defineCollection({
    loader: glob({ pattern: "*.md", base: "./src/content/blog" }),
    schema: z.object({ title: z.string(), date: z.coerce.date() }),
  }),
};
""")
    write(site + '/src/layouts/Base.astro', '---\nconst { title } = Astro.props;\n---\n'
          + HEAD.replace('%s - Bench', '{`${title} - Bench`}') + '<slot />' + END)
    write(site + '/src/pages/index.astro', """---
import Base from "../layouts/Base.astro";
---
<Base title="Home"><p>Hello.</p></Base>
""")
    write(site + '/src/pages/blog/index.astro', """---
import Base from "../../layouts/Base.astro";
import { getCollection } from "astro:content";
const posts = (await getCollection("blog")).sort((a, b) => b.data.date.valueOf() - a.data.date.valueOf());
---
<Base title="Blog"><h1>Blog</h1>
{posts.map((p) => <><a href={`/blog/${p.id}/`}>{p.data.title}</a> {p.data.date.toISOString().slice(0, 10)}{"\\n"}</>)}</Base>
""")
    write(site + '/src/pages/blog/[id].astro', """---
import Base from "../../layouts/Base.astro";
import { getCollection, render } from "astro:content";
export async function getStaticPaths() {
  return (await getCollection("blog")).map((post) => ({ params: { id: post.id }, props: { post } }));
}
const { post } = Astro.props;
const { Content } = await render(post);
---
<Base title={post.data.title}><h1>{post.data.title}</h1>
<Content /></Base>
""")


if __name__ == '__main__':
    if len(sys.argv) < 3 or os.path.exists(sys.argv[1]):
        sys.exit(__doc__)
    counts = [int(count) for count in sys.argv[2:]]
    for count in counts:
        posts = make_posts(count)
        for make in bloodleaf, hugo, zola, eleventy, astro:
            make(f'{sys.argv[1]}/{make.__name__}-{count}', posts)
    write(sys.argv[1] + '/counts.json', json.dumps(counts))
