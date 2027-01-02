+++
title = "GitLab Pages"

# So that a release can't change the version there and forget it here.
[[evidence]]
claim = 'BLOODLEAF_VERSION: "1.0.1"'
file = "content/start.md"
has = "BLOODLEAF_VERSION=1.0.1"

[extra]
description = "Publish your site with GitLab Pages, again on each push."
search_title = "Publish a static site on GitLab Pages"
+++

## Introduction

If your site is on GitLab, you can publish it there too, without another account. GitLab builds it each time you push, and serves
the finished pages.

## 1. Adding the pipeline

A pipeline tells GitLab what to do after each push. Create `.gitlab-ci.yml` next to `site.toml`:

```yaml
create-pages:
  image: ubuntu:24.04
  variables:
    BLOODLEAF_VERSION: "1.0.1"
  script:
    - apt-get update && apt-get install -y curl
    - curl -fsSL https://bloodleaf.imsus.dev/install.sh | sh
    - ~/.local/bin/bloodleaf build
  pages: true
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

With `pages: true`, GitLab publishes what is in `public/`.

Fill in the version that `bloodleaf --version` shows, so that your site looks the same on GitLab as on your own computer.

## 2. Pushing your changes

Commit the file and push it. Under **Build**, then **Pipelines**, you can see the progress. When it is done, **Deploy**, then **Pages** shows the
address of your site.

## 3. Setting the address

By default, a new project gets an address of its own, with a few characters after its name. Put it in `site.toml`, above the first
line that starts with `[`, and push:

```toml
address = "https://pond-123456.gitlab.io"
```

If you turn off **Use unique domain** on the same page, the site is in a folder instead. Bloodleaf handles that too:

```toml
address = "https://me.gitlab.io/pond"
```

## Using your own domain

Follow these steps in this order:

1. Open **Deploy**, then **Pages**, choose **Add domain**, and fill it in.
2. At the company where you manage the domain, add the `TXT` record that GitLab shows. It proves that the domain is yours.
3. For a name such as `www.example.com`, add a `CNAME` record that points to `me.gitlab.io`, without the name of the project.
4. In `site.toml`, change `address` to the domain, and push.

For `example.com` itself, you need other records, which
[GitLab lists](https://docs.gitlab.com/user/project/pages/custom_domains_ssl_tls_certification/).
