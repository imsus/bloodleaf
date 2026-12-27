# Naming

Checked 2026-12-27.

**Decision: Bloodleaf**, with the command `bloodleaf`. A leaf is a page, so the name says what the
tool makes, and I found no Blood project using it. The trademark check below is still open.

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
- **Domains:** `bloodleaf.dev` and `bloodstone.build` had no registration record, which suggests they
  are free. A registrar has the final word. `bloodstone.dev`, `.com` and `.org` are registered, as
  are `bloodpress.dev`, `.com` and `.org`.
- **Trademarks:** not searched. Do this before spending money on the name.

## Identity

- **Tagline:** "Static sites you can trust an agent with." See [AGENTIC.md](AGENTIC.md).
- **Commands:** `bloodleaf new my-site`, `dev`, `build`, `preview`, `check`, `diff`.
- **Package and namespace:** `bloodleaf`. It has no hyphen, so both can be the same.
- **Code:** Blood's own conventions: `snake_case` functions, files and fields, `UpperCamelCase` types
  and variants, `*_tests.blood`.

The folder is now `bloodleaf`.
