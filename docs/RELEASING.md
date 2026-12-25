# Publishing a Linux Mint package

The [GitHub Actions workflow](../.github/workflows/release.yml) builds one
amd64 package for the latest stable, Ubuntu-based Linux Mint release.
Only a tag push can publish a GitHub Release.

## Before the first release

1. Enable GitHub Actions. The release job needs permission
   to write repository contents. It uses the built-in GitHub token.
2. Merge the workflow and its build files into the default branch.
3. Open **Actions → Linux Mint package → Run workflow**. Choose the
   branch you want to test. Pull requests also run the build.
4. Download the **mint-amd64** artifact. After extracting it, run
   `sha256sum --check SHA256SUMS` in the extracted directory.

A manual branch build uses the version in `debian/changelog`. To try a
specific release version before tagging, use the local build below.

## Publish a new version

Choose an unused stable tag of the form `vMAJOR.MINOR.PATCH` and check
that the current commit is the one you want to ship. For example, to
release version 0.0.4 from the default branch, run

```sh
git switch main
git pull --ff-only
git log -1 --oneline
git tag -a v0.0.4 -m "Restore tabs on Linux Mint"
git push origin v0.0.4
```

The tag sets the Debian, Meson and plugin versions in a temporary copy
of the source tree. The build installs the package inside the container
and checks the version, shared libraries and GSettings schema. After a
successful build, the release job verifies the checksum and publishes
the .deb and SHA256SUMS with generated notes and the Mint version.
Check the result under **Releases**. Use a new tag for each release.

## Build locally

Run these commands from the repository root on an amd64 host with
Docker BuildKit, Bash and curl.

```sh
mint=$(.github/latest-mint.sh)
docker build --pull -f .github/Dockerfile --build-arg MINT_VERSION="$mint" \
  --build-arg VERSION=0.0.4 --output type=local,dest=dist .
```

To reproduce the CI packaging step directly on Mint, install the build
dependencies with `sudo apt build-dep ./` and run
`./.github/scripts/build-deb.sh 0.0.4`. The script writes the package to
the parent directory. The upstream `create-deb.sh` remains unchanged
and takes no version argument.

## How the build selects Mint

[The resolver](../.github/latest-mint.sh) reads the version from the
[stable download page](https://linuxmint.com/download.php). It selects
`linuxmintd/mint<VERSION>-amd64:latest` using the same image naming
convention as [Linux Mint's own CI](https://github.com/linuxmint/github-actions/blob/master/.github/workflows/do-builds.yml).
Each image supplies its own APT sources and signing keys.

If the download page changes format or the matching image is not yet
available, the build stops before publication. Check the page and
[available images](https://hub.docker.com/u/linuxmintd) before retrying.
To reproduce an older target locally, set `mint` to its numeric version
before running the Docker command. Future Xed or library API changes
may still require source changes.
