# rclone-wunder

One [rclone](https://rclone.org) binary with every stock backend plus:

- [chomikuj](https://github.com/WunderWungiel/rclone-chomikuj)
- [dfiley](https://github.com/WunderWungiel/rclone-dfiley)
- [telegram](https://github.com/WunderWungiel/rclone-telegram)
- [terabox](https://github.com/WunderWungiel/rclone-terabox)

It replaces stock rclone completely. The backends, their tests and their
docs live in the repos above; this one only builds and releases them
together.

## Backrest in Docker

Keep the binary next to your compose file and mount it over the rclone
that comes with the image:

```yaml
services:
  backrest:
    volumes:
      - ./rclone-wunder:/usr/bin/rclone:ro
      - ./rclone:/root/.config/rclone
```

restic then uses it by itself, so remove any old `-o rclone.program=...`
flags from your repositories. One `rclone.conf` holds all the remotes.
Keep its directory writable, because backends save refreshed logins
there.

### Download or update

In the compose file's folder, with `arch` set to `amd64` or `arm64`:

```console
arch=amd64
url=https://github.com/WunderWungiel/rclone-wunder/releases/latest/download
curl -fLO "$url/rclone-wunder-linux-$arch" -fLO "$url/SHA256SUMS"
sha256sum --check --ignore-missing SHA256SUMS &&
  chmod 755 "rclone-wunder-linux-$arch" &&
  mv "rclone-wunder-linux-$arch" rclone-wunder
```

For a given release, use `releases/download/v1.76.0-wunder.1` in the URL.

The first time, download the binary before you start the container, or
Docker may create an empty folder in its place. Then run:

```console
docker compose up -d
```

After an update, restart the container while no backup is running. Until
then it keeps using the old binary:

```console
docker compose restart backrest
docker compose exec backrest rclone version
```

## Without Docker

Download the binary the same way and put it on the `PATH` of restic or
Backrest as `rclone`, or point restic at it with
`-o rclone.program=/path/to/rclone-wunder`.

## Build

```console
CGO_ENABLED=0 go build -o rclone .
```

To build against local, unreleased backend changes, check the backend
repos out next to this one and create a workspace (it is git-ignored):

```console
go work init . ../rclone-chomikuj ../rclone-dfiley ../rclone-telegram ../rclone-terabox
```

## Update a backend and release

The backend repos need no tags or releases; `go.mod` pins a commit of
each one.

1. Push the change to the backend's `main`.
2. Here, pull it in, test and push:

   ```console
   GOPRIVATE='github.com/WunderWungiel/*' go get github.com/WunderWungiel/rclone-<name>@main
   go mod tidy
   go test ./...
   git commit -am "Update <name>"
   git push
   ```

   `GOPRIVATE` fetches the backends straight from GitHub, because the Go
   module proxy can take a while to notice a new commit.
3. Tag `<rclone version>-wunder.N`, counting N up, and push the tag:

   ```console
   git tag v1.76.0-wunder.2
   git push origin v1.76.0-wunder.2
   ```

   CI builds the binaries and publishes them with a `SHA256SUMS` file.
   `rclone version` reports the tag.

Dependabot opens pull requests for new rclone versions. When bumping
rclone, bump it in the four backend repos as well, so their tests run
against the version that ships here.
