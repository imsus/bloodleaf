# Naming

Checked 2026-12-27, and domains and trademarks on 2026-12-28.

**Decision: Bloodleaf**, with the command `bloodleaf`. A leaf is a page, so the name says what the
tool makes, and I found no Blood project using it. A first [trademark search](#trademarks) found nothing either.

| Name | Other Blood projects | npm, crates.io, Homebrew | Verdict |
| --- | --- | --- | --- |
| **Bloodleaf** | None found | Free | **Chosen** |
| Bloodstone | [maxime-filippini/bloodstone](https://github.com/maxime-filippini/bloodstone), a finance app, 0 stars | Free | Usable, already shared |
| Bloodpress | [jpcaparas/bloodpress](https://github.com/jpcaparas/bloodpress), **WordPress in Blood** | Free | Avoid: same ecosystem, same field |
| bsite | None found | Free | Clear, but forgettable |
| Hemoglobin, hemo | [A browser with 63 stars](https://github.com/G-man3207/Hemoglobin), several `hemo` projects | `hemoglobin` taken on crates.io | Avoid |
| Redwood | None found | Taken on npm and crates.io | Avoid: established projects use it |

"Bloodpress" also reads as "blood pressure", which fills its search results.

## Still to check

- **GitHub:** the usernames `bloodleaf`, `bloodstone` and `bloodpress` are all taken. An
  organisation would need a variant.
- **Domains:** `bloodleaf.dev`, `.org`, `.net`, `.io` and `bloodstone.build` had no registration record, which
  suggests they are free. A registrar has the final word. `bloodleaf.com` is for sale by a dealer. `bloodstone.dev`,
  `.com` and `.org` are registered, as are `bloodpress.dev`, `.com` and `.org`.

## Trademarks

A first search on 2026-12-28, not legal advice. "Redleaf", which exists, was found in all three registers, so an empty
answer means something.

| Register | "Bloodleaf" | "Blood Leaf" |
| --- | --- | --- |
| [United States](https://tmsearch.uspto.gov) | None | One for alcoholic drinks, abandoned |
| [TMview](https://www.tmdn.org/tmview/), for Europe and many other countries | None | The same one. Four others only contain both words |
| [Indonesia](https://pdki-indonesia.dgip.go.id) | None | Not searched |

Not covered: names that only look or sound alike, the [international register](https://branddb.wipo.int/), whose page
didn't load, and names in use without being registered. A web search found no software or company called Bloodleaf.

Ask a trademark lawyer before spending real money on the name or selling something under it.

## Identity

- **Tagline:** "Static sites you can trust an agent with." See [AGENTIC.md](AGENTIC.md).
- **Commands:** `bloodleaf new my-site`, `dev`, `build`, `preview`, `check`, `diff`.
- **Package and namespace:** `bloodleaf`. It has no hyphen, so both can be the same.
- **Code:** Blood's own conventions: `snake_case` functions, files and fields, `UpperCamelCase` types
  and variants, `*_tests.blood`.

The folder is now `bloodleaf`.
