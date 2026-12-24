# rclone-wunder

One [rclone](https://rclone.org) binary with every stock backend plus:

- [chomikuj](https://github.com/WunderWungiel/rclone-chomikuj)
- [dfiley](https://github.com/WunderWungiel/rclone-dfiley)
- [telegram](https://github.com/WunderWungiel/rclone-telegram)
- [terabox](https://github.com/WunderWungiel/rclone-terabox)

It replaces stock rclone completely. The backends, their tests and their
docs live in the repos above; this one only builds and releases them
together.

## Install or update on a server

Download the build for your architecture (`amd64` or `arm64`) and the
checksums, verify, and install:

```console
arch=amd64
url=https://github.com/WunderWungiel/rclone-wunder/releases/latest/download
curl -fLO "$url/rclone-wunder-linux-$arch" -fLO "$url/SHA256SUMS"
sha256sum --check --ignore-missing SHA256SUMS &&
  sudo install -D -o root -g root -m 0755 "rclone-wunder-linux-$arch" /opt/rclone-wunder/rclone
/opt/rclone-wunder/rclone version
```

For a given release, use `releases/download/v1.76.0-wunder.1` in the URL.

## Backrest in Docker

Mount the directory and put it first in `PATH`. restic then finds this
rclone by itself, so no repository needs an `-o rclone.program` flag:

```yaml
services:
  backrest:
    environment:
      - PATH=/opt/rclone-wunder:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
    volumes:
      - /opt/rclone-wunder:/opt/rclone-wunder:ro
      - ./rclone:/root/.config/rclone
```

Check it with `docker compose exec backrest rclone version`. One
`rclone.conf` holds all the remotes. Keep its directory writable, because
backends save refreshed logins there.

After an update, the next restic run uses the new binary without a
container restart. That is why the *directory* is mounted: a mount of
the single file would keep showing the old binary until the container is
restarted.

Remove any old `-o rclone.program=...` flags from your repositories. To
keep using the flag instead of `PATH`, set it to
`/opt/rclone-wunder/rclone`.

## Backrest without Docker

Install it as `/usr/local/bin/rclone` instead, or anywhere else on
Backrest's `PATH`.

## Build

```console
CGO_ENABLED=0 go build -o rclone .
```

To build against local, unreleased backend changes, check the backend
repos out next to this one and create a workspace (it is git-ignored):

```console
go work init . ../rclone-chomikuj ../rclone-dfiley ../rclone-telegram ../rclone-terabox
```

## Release

1. Tag the changed backend (`vX.Y.Z`) and push the tag.
2. Here, run `go get github.com/WunderWungiel/rclone-<name>@vX.Y.Z` and
   `go mod tidy`, or merge the Dependabot pull request.
3. Tag this repo `<rclone version>-wunder.N`, such as `v1.76.0-wunder.1`,
   and push the tag. CI builds the binaries and publishes them with a
   `SHA256SUMS` file. `rclone version` reports the tag.

When bumping rclone itself, bump it in the four backend repos as well, so
their tests run against the version that ships here.
