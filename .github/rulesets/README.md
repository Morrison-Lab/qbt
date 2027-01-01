# Branch rulesets

Each JSON file here is a GitHub branch ruleset matching the template's
canonical configuration, with one deliberate exception recorded under
[Editing the ruleset](#editing-the-ruleset) below.
Apply them to a new repo, after creating it from the template, with:

```sh
.github/scripts/apply-rulesets.sh                 # current repo
.github/scripts/apply-rulesets.sh owner/repo      # explicit target
```

The script is idempotent - re-running it updates a ruleset in place when
one with the same `name` already exists, rather than creating a duplicate.
A ruleset named `protect-default-branch` (the shared base ruleset) counts as the same one.
Updating it in place renames it to the example's `name`.

Before it updates an existing ruleset, the script compares it with the file.
A ruleset that already matches is left alone.
One that differs gets a diff printed and is left unchanged unless you pass `--yes`,
because the update replaces the whole ruleset and would drop any rule or bypass
added in the GitHub UI but never exported here
([Morrison-Lab/rpt#228](https://github.com/Morrison-Lab/rpt/issues/228)).
Run without `--yes`, the script is also the drift check: it exits 0 when every
ruleset matches its file and 1 when one differs.
The comparison ignores an `OrganizationAdmin` bypass, which `main.json` leaves
out on purpose (see [Editing the ruleset](#editing-the-ruleset)).

```sh
.github/scripts/apply-rulesets.sh --yes owner/repo   # overwrite a differing ruleset
```

Requirements:

- `gh` CLI authenticated as a repo admin (org or user). Branch rulesets
  require admin scope to create.
- `jq` available on PATH.

## What's enforced (`main.json`)

Applies to the default branch:

- **Required PR before merging** - no direct pushes to `main`. Note that
  `required_approving_review_count` is `0`: a PR is required, but **zero
  approvals** are needed, so authors can self-merge. This enforces process
  (PR + status checks) but not peer review. Raise this value if you want to
  require approvals before merge.

- **Extra approval for unattributed changes.**
  `require_extra_approval_for_unattributed_changes` is `true`, so the
  zero-approval rule above stops applying to a commit GitHub cannot
  attribute to an account.
  That distinction matters in this repo, which merges agent-authored work:
  an attributed commit can be self-merged, an unattributed one cannot.

- **Required status checks** (not strict - branch does not need to be up
  to date): `check / link-checker`, `Spellcheck`, `check / check-quarto-book`,
  and `build-deploy`.
  The `build-deploy` context is produced by `preview.yml` on PRs
  (publish.yml only runs on push-to-main, so it can't satisfy this).
  If you rename either job, the ruleset gate will hang.
  `preview.yml` renders in a `build` job (a call to gha's shared preview
  workflow), and `preview-deploy.yml`, a separate workflow, writes to
  `gh-pages`.
  `build-deploy` is a small aggregator job in `preview.yml` that reports
  the build under the name the ruleset requires.
  It fails when the build fails or is cancelled, and when the build is
  skipped on anything but a label event or a closed pull request, because
  GitHub counts a *skipped* required check as satisfied.
  The run for a closed pull request reports as `build-deploy (no build)`,
  so its pass can't stand in for a build if the pull request is reopened.
  A label event's run keeps the required name, because GitHub reads a
  required check from the newest run of the workflow.
  A failed deploy no longer fails this check, since it runs after the
  `preview.yml` workflow finishes.

- **`check / link-checker` is required, deliberately.**
  An earlier version of this file recorded it as deliberately *excluded*,
  because it fetches external URLs and so can fail from transient network
  trouble or link rot that has nothing to do with the PR.
  That failure mode is real, but the run history shows it has never blocked
  a merge.
  Of 138 recorded runs, 4 failed.
  Two were scheduled sweeps of `main` (2026-03-30 and 2026-06-29), which is
  link rot surfacing exactly where it should, on a schedule rather than on
  someone's PR.
  The other two were on the branch that built the check itself, in January
  2026.
  So none of the 81 pull-request runs failed for an unrelated reason, and
  nothing has failed since the gate was added on 2026-09-14.
  If that changes, remove the context from the live ruleset and re-export,
  rather than editing this file alone; the role bypass below covers a
  one-off bad run in the meantime.

- **No force-pushes, no branch deletion.**

- **Copilot code review** runs on every push and on draft PRs.

- **Bypass** in `pull_request` mode for repository role id `5`.
  A holder can merge a PR they authored past a failing gate, but still
  cannot push directly to `main`.
  Earlier versions of this file granted bypass to role id `2`, labelled here
  as Maintain, which was broader than what the live ruleset actually grants.
  Role ids are not self-documenting, so confirm the label under
  Settings -> Rules if you are changing who can bypass.

## Editing the ruleset

Edit `main.json` here, then run `apply-rulesets.sh` to push the change to
the live repo.
Or edit in the GitHub UI (Settings -> Rules -> Rulesets) and re-export with:

```sh
# Find the ruleset ID:
RULESET_ID=$(gh api repos/OWNER/REPO/rulesets | jq '.[] | select(.name == "main") | .id')

gh api "repos/OWNER/REPO/rulesets/$RULESET_ID" \
  | jq 'del(.id, .node_id, .source, .source_type, .created_at, .updated_at, ._links, .current_user_can_bypass)
        | .bypass_actors |= map(select(.actor_type != "OrganizationAdmin"))' \
  > .github/rulesets/main.json
```

The fields stripped by `jq del(...)` are server-assigned and would either
be ignored or rejected by the create/update endpoints.

The `bypass_actors` filter is the deliberate exception, and a re-export that
leaves it out will reintroduce a bug.
The live ruleset grants bypass to `OrganizationAdmin`, an actor type that
exists only for an organization-owned repo.
This template is meant to be usable from a personal account, where that
actor has no counterpart, so carrying it in the export would make the
template's own main use case depend on an actor the target repo cannot have.

Because the export is deliberately not a verbatim copy, it can drift from
the live ruleset without anyone noticing.
That is what #67 was: the export had fallen four fields behind, including a
bypass role and a required check, and reading this file gave a weaker
picture of the policy than the one in force.
