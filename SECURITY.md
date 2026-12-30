# Security

## Report a security hole

Please don't open an issue for something that others could misuse, because everyone can read issues. Instead,
[report it privately](https://github.com/imsus/bloodleaf/security/advisories/new): only you and the maintainers can see that.

Tell us what someone could do with it, the smallest site or command that shows it, and what `bloodleaf --version` says.

## Which versions get a fix

Only the newest one. Bloodleaf is young, so a fix comes in a new release and not in older ones.

## What counts

For example:

- Text from a page or a setting becomes HTML or a script on the site, although Bloodleaf should have escaped it.
- A site makes Bloodleaf read, write or delete files outside its own folder.
- The preview of `bloodleaf dev` gives out files that aren't part of the site.
- The install command installs something else than the release.

HTML and scripts that you allow yourself, with `{!! … !!}` or in `site.toml`, are shown as you wrote them. So only do that with
text from people you trust.
