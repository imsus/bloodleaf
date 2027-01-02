"""Copies the pages of a Hugo site to Bloodleaf: python3 hugo.py OLD_SITE NEW_SITE
It asks your own `hugo` for the address and the settings of each page, only reads the old site, and never replaces a file in
the new one. See https://bloodleaf.imsus.dev/hugo/"""
import csv, datetime, io, json, pathlib, re, shutil, subprocess, sys, tempfile, urllib.parse

if len(sys.argv) != 3: sys.exit("usage: python3 hugo.py OLD_SITE NEW_SITE")
old, new = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
if not (new / "site.toml").exists(): sys.exit(f"{new} has no site.toml, so it isn't a Bloodleaf site")
if not shutil.which("hugo"): sys.exit("this needs the program `hugo`, in the version that builds your old site")
# Hugo's own settings that mean nothing here, or that this script has used.
DONE = {"title", "date", "draft", "tags", "aliases", "slug", "url", "layout", "type", "publishdate", "pubdate", "published", "expirydate",
        "unpublishdate", "sitemap", "outputs", "build", "_build", "cascade", "markup", "params"}


def hugo(*what):
    run = subprocess.run(["hugo", *what], cwd=old, capture_output=True, text=True, encoding="utf-8")
    if run.returncode != 0: sys.exit(f"`hugo {' '.join(what)}` stopped, so nothing was copied:\n{run.stderr or run.stdout}")
    return run.stdout


def text_of(value): return json.dumps(value, ensure_ascii=False)


def split(text):
    """The settings of a page, as Hugo wrote them in JSON, and the rest."""
    if not text.startswith("{"): return {}, text
    settings, end = json.JSONDecoder().raw_decode(text)
    return settings, text[end:]


def body_of(file):
    text = file.read_text(encoding="utf-8-sig").replace("\r\n", "\n")
    m = re.match(r"(---|\+\+\+)[ \t]*\n.*?^\1[ \t]*(?:\n|\Z)", text, flags=re.S | re.M)
    return text[m.end():] if m else split(text)[1].lstrip("\n")


def day(date):
    """`2026-05-31T00:00:00Z` is only a day."""
    return date[:10] if re.search(r"T00:00:00(Z|[+-]\d\d:\d\d)$", date) else date


def rewritten(body, page, pages):
    def link(m):
        name, _, part = m[1].partition("#")
        found = find(name, page, pages)
        return found + (f"#{part}" if part else "") if found else m[0]
    body = re.sub(r"\{\{[<%]\s*(?:rel)?ref\s+[\"`]([^\"`]+)[\"`]\s*[>%]\}\}", link, body)

    def figure(m):
        has = {k.lower(): re.sub(r"\\(.)", r"\1", a) or b for k, a, b in re.findall(r"(\w+)=(?:\"((?:[^\"\\]|\\.)*)\"|`([^`]*)`)", m[1])}
        if not has.get("src") or set(has) - {"src", "alt", "caption", "title", "class", "width", "height", "loading"}: return m[0]
        words = has.get("caption") or has.get("title") or ""
        image = f"![{has.get('alt') or words}]({has['src']}" + (" " + text_of(words) if words else "") + ")"
        return f"\n{image}\n"
    body = re.sub(r"\{\{[<%]\s*figure\s+([^}]*?)\s*/?[>%]\}\}", figure, body)
    body = re.sub(r"\{\{<\s*highlight\s+(\w+)[^}]*>\}\}", r"```\1", body)
    return re.sub(r"\{\{<\s*/\s*highlight\s*>\}\}", "```", body)


def find(name, page, pages):
    """Where `relref` leads. Like Hugo: from this page, from the top, and then any page with that name."""
    name = re.sub(r"(/_?index)?(\.md)?/?$", "", name)
    here = pathlib.PurePosixPath(page["key"]).parent.as_posix()
    for key in (f"{here}/{name}".removeprefix("./"), name.strip("/")):
        if key in pages: return pages[key]["url"]
    same = {p["url"] for k, p in pages.items() if k.rpartition("/")[2] == name.strip("/")}
    return same.pop() if len(same) == 1 else None


def main():
    base = json.loads(hugo("config", "--format", "json"))["baseurl"]
    folder = urllib.parse.urlsplit(base).path.rstrip("/")
    pages, copied, files, skipped, other = {}, 0, 0, 0, 0
    for row in csv.DictReader(io.StringIO(hugo("list", "all"))):
        path = pathlib.PurePosixPath(row["path"])
        if path.suffix not in (".md", ".markdown"): other += 1; continue
        # A file in a bundle goes by the name of its folder.
        short = path.relative_to("content") if path.parts[0] == "content" else path
        key = (short.parent if short.stem in ("index", "_index") else short.with_suffix("")).as_posix()
        url = urllib.parse.unquote(urllib.parse.urlsplit(row["permalink"]).path).removeprefix(folder)
        pages[key] = {**row, "file": old / row["path"], "key": key, "url": url, "list": short.stem == "_index", "bundle": short.stem == "index"}
    today = datetime.date.today().isoformat()
    with tempfile.TemporaryDirectory() as made:
        hugo("convert", "toJSON", "-o", made)
        for p in pages.values():
            s = split((pathlib.Path(made) / p["path"]).read_text(encoding="utf-8"))[0]
            params = s.get("params") if isinstance(s.get("params"), dict) else {}
            s = {k.lower() if k.lower() in DONE else k: v for k, v in s.items()}
            # An address that ends in .html can't stay, so it will lead to the new one.
            was, p["url"] = p["url"], re.sub(r"(/index)?\.html$", "/", p["url"])
            out = ["title: " + text_of(s.get("title") or p["title"] or p["key"].rpartition("/")[2].replace("-", " ").capitalize())]
            # Hugo gives a list the date of its newest page.
            dated = not p["date"].startswith("0001") and (p["kind"] == "page" or "date" in s)
            if dated: out.append("date: " + day(p["date"]))
            if p["section"] and p["kind"] == "page" and dated: out.append("template: post")
            if p["draft"] == "true" or p["publishDate"][:10] > today or "0001" < p["expiryDate"][:4] and p["expiryDate"][:10] <= today: out.append("draft: true")
            tags = s.get("tags") or []
            if tags: out.append("tags: " + text_of([str(t) for t in (tags if isinstance(tags, list) else [tags])]))
            # Hugo reads one without a `/` from the folder of the page.
            above = p["url"].rstrip("/").rpartition("/")[0]
            before = [a if a.startswith("/") else f"{above}/{a}" for a in s.get("aliases") or []] + ([was] if was != p["url"] else [])
            if before: out.append("aliases: " + text_of(before))
            extra = {**params, **{k: v for k, v in s.items() if k not in DONE and v not in (None, "", [], {})}}
            if extra: out += ["extra:"] + [f"  {text_of(k) if re.search(r'[^A-Za-z0-9_-]', k) else k}: {text_of(v)}" for k, v in extra.items()]
            p["settings"] = "\n".join(out)
    for p in pages.values():
        place = p["url"].strip("/")
        to = new / "content" / ((f"{place}/index.md" if place else "index.md") if p["list"] else f"{place or 'index'}.md")
        if to.exists():
            print(f"left out {p['file']}: {to} is there already"); skipped += 1; continue
        to.parent.mkdir(parents=True, exist_ok=True)
        to.write_text(f"---\n{p['settings']}\n---\n" + rewritten(body_of(p["file"]), p, pages), encoding="utf-8")
        copied += 1
        if not p["bundle"]: continue
        # Images next to the page get the same address, so links to them stay as they are.
        for f in sorted(p["file"].parent.rglob("*")):
            if not f.is_file() or f.suffix in (".md", ".markdown"): continue
            there = new / "static" / place / f.relative_to(p["file"].parent)
            if there.exists(): skipped += 1; print(f"left out {f}: {there} is there already"); continue
            there.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(f, there); files += 1
    print(f"Copied {copied} pages and {files} files next to them" + (f", and left out {skipped}." if skipped else "."))
    if other: print(f"{other} pages aren't Markdown, so they weren't copied.")


main()
