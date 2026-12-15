---
name: release-notes
description: Cut an AgroPortal UI release and complete its notes. semantic-release writes one line per Conventional Commit; this rewrites them in the house style, UI PRs only, with their companion backend PRs and every author, original authors of ported work included. Use to release the UI, or after the Release workflow publishes a version.
argument-hint: "[tag, default: latest release]"
allowed-tools:
  - Bash(gh release view:*)
  - Bash(gh release list:*)
  - Bash(gh pr view:*)
  - Bash(gh pr list:*)
  - Bash(gh run list:*)
  - Bash(gh run watch:*)
  - Bash(git fetch:*)
  - Bash(git log:*)
---

# Complete release notes

Release: $ARGUMENTS (the latest published release when empty).

Always pass `-R agroportal/<repo>` to `gh`; without it, `gh` may resolve to
`ontoportal/ontoportal_web_ui`.

## 0. Cut the release

Skip when the release is already published.

- PRs still open in the release's project-management issue stay out; don't
  wait for them.
- A `type!:` subject or a `BREAKING CHANGE` footer makes semantic-release
  bump the major. Check, then pass the planned bump explicitly:

      git log <previous>..origin/master --format='%s%n%b' | grep -E '^[a-z]+(\(.*\))?!:|BREAKING CHANGE'
      gh workflow run release.yml -R agroportal/ontoportal_web_ui --ref master -f bump=minor

- `gh run watch <id> -R agroportal/ontoportal_web_ui --exit-status`. The
  published release starts `docker-image.yml`.

## 1. Find the range

- `gh release list -R agroportal/ontoportal_web_ui --exclude-drafts --exclude-pre-releases --json tagName,publishedAt`
- Target: the release. Previous: the one published right before it.
- `git fetch origin --tags`
- The generated body (`gh release view <tag> --json body`) is a starting
  point only: it drops every commit that isn't a Conventional Commit.

## 2. Collect UI PRs

- `git log <previous>..<target> --format='%H%x09%s'`
- Map each commit to its PR: `(#N)` or `Merge pull request #N` in the
  subject, else `gh pr list --state merged --search <sha>`. If `#N` isn't a
  PR of this repo (e.g. a security advisory fork), ask.
- Leave out commits pushed without a PR.
- Skip release-train PRs (`development` into `master`); their commits are
  already in the log.
- Per PR: `gh pr view <N> --json number,title,author,body,commits`
- Companion PRs: references in the body to other repos
  (`agroportal/<repo>#N`, PR URLs, "Depends on ...").
- Original authors of ported or cherry-picked work: commit authors other
  than the PR author (ignore Claude co-authors and bots), and the author of
  the PR a body names in "Port of <repo>#N".

## 3. Find the other companions

List PRs merged between the previous and the target `publishedAt`, on any
base branch, in `ontologies_linked_data`, `ontologies_api`, `ncbo_cron`,
`goo` and `ontologies_api_ruby_client`:

    gh pr list -R agroportal/<repo> --state merged --search "merged:<from>..<to>" --json number,title,author,url,baseRefName

Attach to a UI PR's line the ones that build or fix its feature without
being referenced (follow-ups, ports). Drop those whose change was reverted
or removed within the range. Leave the rest out: backend-only changes go in
their own repo's release, not in the UI notes.

## 4. Write

```
# AgroPortal v3.7.0

## Added

- WebVOWL tab on the ontology page #1311, https://github.com/agroportal/ontologies_linked_data/pull/267, https://github.com/agroportal/ontologies_api/pull/200, https://github.com/agroportal/ncbo_cron/pull/57 (@WailKouicemm)
- Graph tab on class pages #1300 (@matthewhorridge, @maboukerfa)

## Changed

- Submission form warns that the pull URL is public with the ontology #1323 (@WailKouicemm)

## Fixed

- Relations network leaving full screen after filtering #1371 (@maboukerfa)

## Removed

- $PORTALS_INSTANCES configuration #1269 (@maboukerfa)

## Upgrade notes

- New Flipper flags, off by default: `ENTITY_GRAPH` (Graph tab), `WEBVOWL` (WebVOWL tab)
- `$SENTERY_DSN` renamed `$SENTRY_DSN`
```

- Sections in this order; omit empty ones.
- One line per user-visible change. A UI PR and its companions share a line.
  No line without a UI PR.
- Wording: what users see, short, no type prefix, no period.
  - Added: the new capability.
  - Changed: the new behavior.
  - Fixed: the symptom that is gone ("Ontology page overflowing on phones").
  - Removed: what is gone.
- References: `#N` for this repo first, then full URLs of other repos' PRs,
  comma-separated.
- Authors: `(@login)`; every distinct author of the line's PRs, `(@a, @b)`,
  original authors of ported or cherry-picked work first.
- Leave out ci, docs, test, build, chore, refactor and style changes unless
  users notice them, and fixes of regressions the range itself introduced.
- Upgrade notes: what deployed portals must change (runtime versions, new
  flags, renamed or removed variables).

## 5. Publish

Show the draft and wait for approval. Then write it to a file and run:

    gh release edit <tag> -R agroportal/ontoportal_web_ui --notes-file <file>

Only the body changes; keep the release name `vX.Y.Z`. Editing doesn't
rebuild the Docker image: `docker-image.yml` runs on `published` only.
