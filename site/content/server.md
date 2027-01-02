+++
title = "Your own server"

[extra]
description = "Copy your site to a server, and serve it with Caddy or nginx."
search_title = "Host a static site with Caddy or nginx"
+++

## Introduction

A finished site is a folder with plain files. If you have a server, you only need a web server such as Caddy or nginx to show it.
Bloodleaf itself doesn't have to be on the server, because you build the site on your own computer and copy the result.

## Building the site

[Set the address](settings.md#the-address) of your site first, then build it:

```sh
bloodleaf build
```

## Copying the files

`rsync` only copies what changed, so it is fast after the first time. In this example, the site goes to the folder `/srv/pond`:

```sh
rsync -az --delete public/ me@pond.example:/srv/pond/
```

Keep the `/` after `public`. Without it, you get a folder `public` inside `/srv/pond`.

> [!WARNING]
> `--delete` removes every file on the server that isn't in your site. Give the site a folder of its own, and add
> `--dry-run` the first time to see what would happen.

## Serving with Caddy

Caddy also takes care of HTTPS. This is a complete `Caddyfile`. The last part shows your
[page for missing addresses](pages.md#the-page-for-missing-addresses):

```text
pond.example {
	root /srv/pond
	file_server

	handle_errors 404 {
		rewrite /404.html
		file_server
	}
}
```

## Serving with nginx

With nginx, use this `server` block. You set up HTTPS yourself, for example with Certbot:

```text
server {
	listen 80;
	server_name pond.example;
	root /srv/pond;

	location / {
		try_files $uri $uri/ =404;
	}

	error_page 404 /404.html;
}
```

## Publishing with one command

To never forget a step, put them in a script. Because of `set -e`, it stops when the build finds a problem, and nothing is copied:

```sh
#!/bin/sh
set -e
bloodleaf build
rsync -az --delete public/ me@pond.example:/srv/pond/
```
