"""Checks that the generators make the same blog, then measures them. See ../BENCHMARK.md.

    python3 compare.py FOLDER bloodleaf=PROGRAM hugo=PROGRAM zola=PROGRAM eleventy=PACKAGES astro=PACKAGES

FOLDER comes from sites.py. PROGRAM is the path of a program, and PACKAGES the folder that has
`node_modules`. Leave out the ones that you don't have. It measures one at a time, in turns.
"""
import glob
import html
import json
import os
import re
import shutil
import statistics
import subprocess
import sys
import time

# The folder of the finished site, then the folders and files that a generator remembers things in.
OUTPUT = {
    'bloodleaf': ['public'],
    'hugo': ['public', 'resources', '.hugo_build.lock'],
    'zola': ['public'],
    'eleventy': ['_site', '.cache'],
    'astro': ['dist', '.astro', 'node_modules/.astro', 'node_modules/.vite'],
}


def command(name, path):
    if name == 'eleventy':
        return ['node', path + '/node_modules/@11ty/eleventy/cmd.cjs']
    if name == 'astro':
        package = path + '/node_modules/astro/'
        with open(package + 'package.json') as file:
            programs = json.load(file)['bin']
        return ['node', package + (programs if isinstance(programs, str) else programs['astro']), 'build', '--silent']
    return [path] + {'bloodleaf': ['build', '.'], 'hugo': ['--quiet'], 'zola': ['build', '--force']}[name]


def link_packages(site, path):
    """The two that run on Node look for their packages in the folder of the site."""
    os.makedirs(site + '/node_modules', exist_ok=True)
    for package in os.listdir(path + '/node_modules'):
        if package not in ('.astro', '.vite') and not os.path.lexists(f'{site}/node_modules/{package}'):
            os.symlink(f'{path}/node_modules/{package}', f'{site}/node_modules/{package}')


def forget(site, name):
    for part in OUTPUT[name]:
        path = f'{site}/{part}'
        if os.path.isdir(path):
            shutil.rmtree(path)
        elif os.path.exists(path):
            os.remove(path)


def text_of(path):
    """What a reader sees in the main part of a page."""
    with open(path) as file:
        page = file.read()
    words = html.unescape(re.sub(r'<[^>]+>', ' ', page[page.index('<main'):]))
    return ' '.join(words.replace('’', "'").split())


def check_same(folder, programs, count):
    first = None
    for name in programs:
        site = f'{folder}/{name}-{count}'
        forget(site, name)
        subprocess.run(command(name, programs[name]), cwd=site, stdout=subprocess.DEVNULL, check=True)
        out = f'{site}/{OUTPUT[name][0]}'
        posts = [text_of(f'{out}/blog/p{i}/index.html') for i in range(count)]
        dates = re.findall(r'\d{4}-\d\d-\d\d', text_of(out + '/blog/index.html'))
        if first is None:
            first = posts
        if posts != first or len(dates) != count or dates != sorted(dates, reverse=True):
            sys.exit(f"{name} doesn't make the same blog as {list(programs)[0]}")
    print(f'All make the same {count} posts.', flush=True)


def measure(folder, programs, name, count):
    start = time.perf_counter()
    process = subprocess.Popen(command(name, programs[name]), cwd=f'{folder}/{name}-{count}',
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    _, status, used = os.wait4(process.pid, 0)
    seconds = time.perf_counter() - start
    process.returncode = status
    if status != 0:
        sys.exit(f'{name} failed with {count} posts')
    # macOS counts memory in bytes, Linux in kilobytes.
    memory = used.ru_maxrss / (1e6 if sys.platform == 'darwin' else 1e3)
    return seconds, used.ru_utime + used.ru_stime, memory


def edit(folder, name, count):
    """Adds a line to the post in the middle. Answers with its path and its old text."""
    site = f'{folder}/{name}-{count}'
    found = [p for p in glob.glob(f'{site}/**/p{count // 2}.md', recursive=True)
             if not os.path.relpath(p, site).startswith(('node_modules', *OUTPUT[name]))]
    if len(found) != 1:
        sys.exit(f"can't find the post to edit for {name}")
    with open(found[0]) as file:
        text = file.read()
    with open(found[0], 'a') as file:
        file.write('\n\nAn edited line.\n')
    return found[0], text


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    folder = os.path.abspath(sys.argv[1])
    programs = {}
    for argument in sys.argv[2:]:
        name, _, path = argument.partition('=')
        if name not in OUTPUT or not os.path.exists(path):
            sys.exit(f"`{argument}` isn't one of {', '.join(OUTPUT)} with a path that exists")
        programs[name] = os.path.abspath(path)
    os.environ['ASTRO_TELEMETRY_DISABLED'] = '1'
    with open(folder + '/counts.json') as file:
        counts = json.load(file)
    names = list(programs)
    for count in counts:
        for name in names:
            if name in ('eleventy', 'astro'):
                link_packages(f'{folder}/{name}-{count}', programs[name])
        check_same(folder, programs, count)
        results = {}
        for turn in range(5 if count < 5000 else 3):
            for i in range(len(names)):
                name = names[(turn + i) % len(names)]
                forget(f'{folder}/{name}-{count}', name)
                for kind in 'new', 'again', 'edited':
                    if kind == 'edited':
                        post, text = edit(folder, name, count)
                    results.setdefault((name, kind), []).append(measure(folder, programs, name, count))
                page = f'{folder}/{name}-{count}/{OUTPUT[name][0]}/blog/p{count // 2}/index.html'
                shown = 'An edited line.' in text_of(page)
                with open(post, 'w') as file:
                    file.write(text)
                if not shown:
                    sys.exit(f"{name} doesn't show the edited line")
        for name in names:
            pages = len(glob.glob(f'{folder}/{name}-{count}/{OUTPUT[name][0]}/**/*.html', recursive=True))
            line = f'{count} posts  {name:10}{pages} pages'
            for kind in 'new', 'again', 'edited':
                times, work, memory = zip(*results[name, kind])
                line += (f' | {kind} {statistics.median(times):.2f} s ({min(times):.2f} to {max(times):.2f}),'
                         f' processor {statistics.median(work):.2f} s, {statistics.median(memory):.0f} MB')
            print(line, flush=True)


if __name__ == '__main__':
    main()
