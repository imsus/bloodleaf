"""Copies the posts and pages of a Jekyll site to Bloodleaf: python3 jekyll.py OLD_SITE NEW_SITE/content
It only reads the old site, and never replaces a file in the new one. See https://bloodleaf.imsus.dev/jekyll/"""
import json, pathlib, re, sys

if len(sys.argv) != 3: sys.exit("usage: python3 jekyll.py OLD_SITE NEW_SITE/content")
old, new = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
if not (old / "_config.yml").exists(): sys.exit(f"{old} has no _config.yml, so it isn't a Jekyll site")
STYLES = {"date": "/:categories/:year/:month/:day/:title.html", "pretty": "/:categories/:year/:month/:day/:title/",
          "none": "/:categories/:title.html"}


def plain(text): return re.sub(r"\s+#.*$", "", text.strip()).strip().strip("\"'")


def listed(value):
    """`a b`, `[a, b]` and lines with `- a` all become a list."""
    value = value.strip()
    if value.startswith("["): parts = value.strip("[]").split(",")
    elif re.match(r"- ", value): parts = re.findall(r"^\s*- (.*)$", value, flags=re.M)
    else: parts = plain(value).split()
    return [plain(p) for p in parts if plain(p)]


def as_list(items): return json.dumps(items, ensure_ascii=False)


def read(file, is_post):
    text = file.read_text(encoding="utf-8-sig").replace("\r\n", "\n")
    m = re.match(r"---[ \t]*\n(.*?)^---[ \t]*(?:\n|\Z)", text, flags=re.S | re.M)
    if not m: return None
    found = re.findall(r"^([\w-]+)[ \t]*:(.*(?:\n(?:[ \t]+.*|- .*|[ \t]*(?=\n[ \t])))*)", m[1], flags=re.M)
    settings, name = dict(found), file.stem
    day = re.match(r"(\d{4})-(\d{1,2})-(\d{1,2})-(.+)", name) if is_post else None
    if day:
        name = day[4]
        settings.setdefault("date", f" {day[1]}-{int(day[2]):02}-{int(day[3]):02}")
    groups = listed(settings.pop("categories", "")) or ([plain(settings["category"])] if settings.get("category", "").strip() else [])
    settings.pop("category", None)
    return {"file": file, "post": is_post, "name": name, "settings": settings, "groups": groups, "body": text[m.end():]}


def address(page, style):
    """Where the page was on the old site."""
    own = plain(page["settings"].get("permalink", ""))
    if not page["post"] and not own:
        path = page["file"].relative_to(old).with_suffix("").as_posix()
        if path == "index" or path.endswith("/index"): return "/" + path[:-5]
        return f"/{path}/" if style.endswith("/") else f"/{path}.html"
    date = (re.findall(r"\d+", page["settings"].get("date", "")) + ["", "", ""])[:3]
    values = {"categories": "/".join(g.lower().replace(" ", "-") for g in page["groups"]), "year": date[0], "month": date[1], "day": date[2],
              "title": plain(page["settings"].get("slug", "")) or page["name"], "slug": page["name"].lower(), "output_ext": ".html"}
    url = re.sub(r":(\w+)", lambda m: values.get(m[1], m[0]), STYLES.get(own, own) or style)
    return re.sub(r"/index\.html$", "/", re.sub(r"/+", "/", "/" + url))


def main():
    line = re.search(r"^permalink:(.*)$", (old / "_config.yml").read_text(encoding="utf-8"), flags=re.M)
    style = plain(line[1]) if line else "date"
    style = STYLES.get(style, style)
    posts = [f for d in ("_posts", "_drafts") for f in sorted((old / d).rglob("*")) if f.suffix in (".md", ".markdown")]
    pages = [f for f in sorted(old.rglob("*")) if f.suffix in (".md", ".markdown")
             and not any(p[0] in "_." or p in ("node_modules", "vendor") for p in f.relative_to(old).parts)]
    all_pages = [p for p in [read(f, True) for f in posts] + [read(f, False) for f in pages] if p]
    moved, copied, skipped = {}, 0, 0
    for p in all_pages:
        p["old"] = address(p, style)
        # An address that ends in .html can't stay, so it will lead to the new one.
        p["new"] = p["old"] if not p["old"].endswith(".html") else f"/blog/{p['name']}/" if p["post"] else p["old"][:-5] + "/"
        moved[p["file"].stem] = p["new"]
    for p in all_pages:
        s = p["settings"]
        out = [f"title:{s.pop('title')}" if s.get("title", "").strip() else "title: " + json.dumps(p["name"].replace("-", " ").capitalize())]
        s.pop("title", None)
        if s.get("date", "").strip(): out.append("date: " + plain(s["date"]))
        if p["post"]: out.append("template: post")
        if plain(s.get("published", "")) == "false" or "_drafts" in p["file"].parts: out.append("draft: true")
        if listed(s.get("tags", "")): out.append("tags: " + as_list(listed(s["tags"])))
        before = listed(s.get("redirect_from", "")) + ([p["old"]] if p["old"] != p["new"] else [])
        if before: out.append("aliases: " + as_list(before))
        extra = ["  categories: " + as_list(p["groups"])] if p["groups"] else []
        for name, value in s.items():
            if name not in ("date", "published", "tags", "redirect_from", "permalink", "layout", "slug") and value.strip():
                extra.append(f"  {name}:" + value.rstrip().replace("\n", "\n  "))
        if extra: out += ["extra:"] + extra
        body = re.sub(r"\{%-? *highlight +(\w+).*?%\}", r"```\1", p["body"])
        body = re.sub(r"\{%-? *endhighlight *-?%\}", "```", body)
        body = re.sub(r"\{%-? *post_url +(?:\S*/)?(\S+) *-?%\}", lambda m: moved.get(m[1], m[0]), body)
        body = re.sub(r"\{\{-? *[\"']([^\"']*)[\"'] *\| *(?:relative|absolute)_url *-?\}\}", r"\1", body)
        body = re.sub(r"\{\{-? *site\.(?:baseurl|url)[^}]*\}\}", "", body)
        to = new / ((p["new"].strip("/") or "index") + ".md")
        if to.exists():
            print(f"left out {p['file']}: {to} is there already"); skipped += 1; continue
        to.parent.mkdir(parents=True, exist_ok=True)
        to.write_text("---\n" + "\n".join(out) + "\n---\n" + body, encoding="utf-8")
        copied += 1
    print(f"Copied {copied} files" + (f", and left out {skipped}." if skipped else "."))


main()
