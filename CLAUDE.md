# CLAUDE.md

This repo packages the MTConnect Institute agent ([mtconnect/cppagent](https://github.com/mtconnect/cppagent), Docker image `mtconnect/agent`) with HEMsaw styles in `styles/`, and publishes it as `hemsaw/mtconnect`. There is no application code here: the work is almost always **updating to a new cppagent release**. Follow the procedure below exactly, so every update is done the same way.

## Branches and other work

- **`main`** is what is released: it pins the cppagent image of the last release, and its tip is the last `X.X.X.X` tag. Building `main` gives exactly what is on Docker Hub as `hemsaw/mtconnect:latest`.
- **`develop`** is the next version. It can be ahead of `main` (for example, a cppagent bump pushed but not yet released). Check with `git log --oneline main..develop`.

Run the update procedure below only when asked to update to a new cppagent version. For other work, stay on the branch the user is on and do not switch branches without asking.

**New styles or viewer work:** branch off `develop` (as #24 and #25 were), merge back to `develop`, and it ships with the next release.

**Fix to the released version** (something broken in what is deployed): if `develop` is ahead of `main`, start from `main` so the fix does not ship the unreleased bump.

1. Branch off `main`, make the fix, and add it to the current version's ChangeLog entry with a "Re-released on YYYY/MM/DD" line (see 2.8.0.6).
2. Merge it into `main`, then move the tag to re-release the same version (versions track cppagent, so there is no new number to use):
   `git tag -f X.X.X.X && git push --force origin X.X.X.X`
3. Merge `main` into `develop` so the next release keeps the fix: `git switch develop && git merge main`.

Ask before steps 2 and 3: they publish to Docker Hub and rewrite a released tag.

**Testing styles locally:** `docker-compose.yml` runs the upstream image and mounts `/etc/mtconnect/data/` from the host, so it never uses this repo's `styles/`. To try a styles change, either copy it in and restart:

```bash
sudo cp -r styles/. /etc/mtconnect/data/styles/
docker compose restart mtc_agent
```

or build and run the `Dockerfile`, which copies `styles/` into the image. Local Docker may fail with a socket permission error; then the user has to run it, or push to `develop` and test the `experimental` image.

## Updating to a new cppagent version

Versions are `X.X.X.X` and match cppagent's (upstream tags have a `v` prefix, ours do not). In the steps, `NEW` is the target version and `OLD` is the one currently pinned in `Dockerfile`.

### 1. Sync first

```bash
git fetch --tags --force origin
git switch develop && git merge --ff-only origin/develop
git switch main && git merge --ff-only origin/main
git switch develop
```

A version can be re-released with its tag moved (2.8.0.6 was), so `--force` on tags is intentional. If either fast-forward fails, stop and ask.

### 2. Check the release and the image exist

```bash
gh release view vNEW -R mtconnect/cppagent
curl -s "https://hub.docker.com/v2/repositories/mtconnect/agent/tags/NEW" | python3 -I -c "import json,sys; print(json.load(sys.stdin).get('name','MISSING'))"
```

If `mtconnect/agent:NEW` is not on Docker Hub yet, stop: the build would fail.

### 3. Check for upstream viewer changes

```bash
gh api repos/mtconnect/cppagent/compare/vOLD...vNEW --jq '.files[].filename'
```

If anything under `styles/` (or the agent's HTML/XSLT/JS served to the browser) changed, port it into our `styles/` and keep the HEMsaw branding. Missing this caused the 2.8.0.6 re-release (base64-embedded document broke `styles/mtc-transport.js`). Also look at the commit messages in that compare for changes worth noting in the changelog.

### 4. Bump the pins

Replace `mtconnect/agent:OLD` with `mtconnect/agent:NEW` in **both** `Dockerfile` and `docker-compose.yml`. Then `grep -rn OLD --exclude=ChangeLog.md --exclude-dir=.git .` must find nothing.

### 5. Add the ChangeLog entry

Insert directly under `## [Unreleased]` in `ChangeLog.md`, matching earlier entries:

```markdown
## [NEW] - YYYY/MM/DD - Max Harris

### Changed

- Brought to parity with cppagent [vNEW](https://github.com/mtconnect/cppagent/releases/tag/vNEW).
- `Dockerfile` and `docker-compose.yml` pin `mtconnect/agent:NEW`.
```

Add `Added` / `Fixed` / `Security` sections (Keep a Changelog types, listed at the top of the file) from the upstream release notes, rewritten in plain words for someone running the agent. Link security advisories (GHSA) by ID. Leave out upstream changes that do not affect the container (CI, Windows builds, tests).

### 6. Commit straight to develop and push

Version updates go **directly to `develop`**, not through a PR branch. `develop` has no required checks; the push itself runs `Docker Publish Dev` (`.github/workflows/dockertest.yml`), which builds both architectures and publishes `hemsaw/mtconnect:experimental`.

```bash
git commit -am "Update agent to cppagent NEW"   # plus the Co-Authored-By line
git push origin develop
gh run list -b develop -L 1                     # wait for success
```

Local `docker build` usually fails here (no permission on the Docker socket), so the CI run is the build test. If it fails, fix it on `develop` before going on.

### 7. Release: merge to main and tag

Only after the develop build succeeds, and only when the user confirms the release:

```bash
git switch main
git merge --no-ff develop -m "Merge develop into main for NEW"
git push origin main
git tag NEW
git push origin NEW
gh run list -L 2                                # Docker Publish should succeed
```

The tag must be on a commit that is on `main`: the workflow refuses any other tag before it logs in to Docker Hub. Pushing the tag runs `Docker Publish` (`.github/workflows/dockerpublish.yml`, triggered by `*.*.*.*` tags), which publishes `hemsaw/mtconnect:latest`, `:NEW` and `:X.X`. Then `git switch develop`.

## Rules

- Ask before pushing to `main`, pushing a tag, moving an existing tag, or changing GitHub settings. A pushed tag is a public release on Docker Hub.
- Do not change `styles/` branding or attribution except to port an upstream viewer fix.
- Commit messages: short imperative subject; body says what changed and why.
