# Upstream follow-up of the kobo chart enhancements

Branch: feature/kobo-chart-upstream-followup
Work item: #727214

## Goal

- PR 134 and PR 136 carry the versions the Kobo maintainer requested, so they can be merged upstream.
- The fork follows Kobo Helm chart `8.2.0`, which ships `commonLabels` (PR 132), so the fork no longer carries it.

## Scope

- In: review changes of [PR 134](https://github.com/kobotoolbox/kobo-helm-chart/pull/134) and [PR 136](https://github.com/kobotoolbox/kobo-helm-chart/pull/136); cleanup of the merged `feature/common-labels` ([PR 132](https://github.com/kobotoolbox/kobo-helm-chart/pull/132)); `main` mirrored and `icrc-base` rebased on Kobo Helm chart `8.2.0`; `release/8.2.0-icrc` with the two pending features.
- Out: upstream merge of PR 134 and PR 136 (next sync); fork tag `8.2.0-icrc.<n>` and its pin in the umbrella chart, not needed: the umbrella stays on `8.1.2-icrc.1` until it can depend on the upstream release carrying both PRs (expected `8.4.0`).

## Context

- State on 2026-12-10: PR 132 merged on 2026-12-08 and released as Kobo Helm chart `8.2.0` (`kobo/main` = tag `8.2.0` = `3970269`); the maintainer answered the Copilot note on subchart labels ("not needed"). PR 134 and PR 136: content approved, changes requested to bump `Chart.yaml` to `8.3.0` and `8.4.0`. Issues 131, 133 and 135: no maintainer reply.
- `icrc/main`, `icrc-base`, `feature/test-connection`, `feature/public-media` and `release/8.1.2-icrc` are based on Kobo Helm chart `8.1.2` (`46cb62e`).
- Procedure: `ICRC.md` "Syncing with Kobo", "Contributing an enhancement", "Applying features".
- The ICRC SSH key and GitHub auth are not reachable from the agent sandbox: the agent commits unsigned; the user re-signs, fetches and pushes `icrc`, and replies on the PRs.

## Steps

- [x] 1 Start the plan
  - Action: branch `feature/kobo-chart-upstream-followup` from `icrc-base`, worktree `.worktrees/kobo-chart-upstream-followup`, this file from #727214
  - Definition: plan committed on its branch
  - Branch from `icrc-base` at `c7aa03f`
- [x] 2 Mirror Kobo Helm chart 8.2.0
  - Action: `git fetch icrc --prune`; fast-forward `main` to `kobo/main` (3 commits, tag `8.2.0`) and push to `icrc`
  - Definition: `icrc/main` equals `kobo/main`, fast-forward only
  - `icrc/main` fast-forwarded `46cb62e..3970269` (tag `8.2.0`) on 2026-12-10
- [x] 3 PR 134 review: version 8.3.0
  - Action: rebase `feature/test-connection` onto `kobo/main`; re-bump `Chart.yaml` `version: 8.3.0` and `CHANGELOG.md` entry `# 8.3.0` above `# 8.2.0`; `helm lint --strict -f tests/values/required.yaml .` and `helm unittest .`; user re-signs, `git push --force-with-lease icrc feature/test-connection`, replies on PR 134
  - Definition: PR 134 based on `8.2.0`, at `8.3.0`, no merge of `main` in the branch
  - `feature/test-connection` = `b0843c9` fix + `af4c1c5` `chore: release 8.3.0` on `kobo/main` `3970269`, signed, force-pushed with lease from `4c6f336`
  - `helm lint --strict` passes; `helm unittest .` 16 suites, 80 tests pass
  - Reply on PR 134 (2026-12-10); PR head `af4c1c5`, mergeable state clean
- [x] 4 PR 136 review: version 8.4.0
  - Action: same as step 3 for `feature/public-media`, `version: 8.4.0`, entry `# 8.4.0` (above `# 8.3.0` if PR 134 is merged first, else above `# 8.2.0`)
  - Definition: PR 136 based on the current `kobo/main`, at `8.4.0`, no merge of `main` in the branch
  - `feature/public-media` = `7abc5a8` feature + `40b32dc` `chore: release 8.4.0` on `kobo/main` `3970269`, signed, force-pushed with lease from `f18faac`; changelog entry above `# 8.2.0` (PR 134 not merged yet)
  - `helm lint --strict` passes; `helm unittest .` 16 suites, 80 tests pass
  - Reply on PR 136 (2026-12-10), noting a rebase if PR 134 merges first; PR head `40b32dc`, mergeable state clean
- [x] 5 PR 132 cleanup
  - Action: `git worktree remove .worktrees/common-labels`, `git branch -D feature/common-labels`, `git push icrc --delete feature/common-labels` (if GitHub did not delete it)
  - Definition: branch absent locally and on `icrc`
  - Worktree `.worktrees/common-labels` removed; `feature/common-labels` (`9cdef7b`) deleted locally and on `icrc`
- [x] 6 Rebase icrc-base
  - Action: `git rebase kobo/main icrc-base`, `git push --force-with-lease icrc icrc-base`, then rebase this plan branch onto it
  - Definition: `icrc-base` contains `kobo/main` and equals `icrc/icrc-base`
  - `icrc-base` `c7aa03f` to `ff07fdd`: same 72 commits, fork-only diff byte-identical; force-pushed with lease; plan branch rebased onto it (`9cd54f6`)
- [x] 7 Release branch for Kobo Helm chart 8.2.0
  - Action: `git switch -C release/8.2.0-icrc icrc-base`, one `--no-ff` merge each of `feature/test-connection` and `feature/public-media`; lint and unit tests; push to `icrc`; delete `release/8.1.2-icrc` locally and on `icrc` (tag `8.1.2-icrc.1` stays)
  - Definition: diff with tag `8.2.0` limited to the two features and fork-only files; lint clean, every unit test passes
  - `release/8.2.0-icrc` at `d16bd72`: `19ba42e` merge of `feature/test-connection` (clean), `d16bd72` merge of `feature/public-media` (`Chart.yaml` `8.4.0`, `CHANGELOG.md` 8.4.0, 8.3.0, 8.2.0); both signed
  - Every file differing from tag `8.2.0` belongs to the two features or to `icrc-base`; no conflict marker
  - `helm lint --strict` passes; `helm unittest .` 17 suites, 84 tests pass
  - Pushed to `icrc`; `release/8.1.2-icrc` (`ad60d35`) deleted locally and on `icrc`, tag `8.1.2-icrc.1` kept

## Done when

- [x] PR 134 is at `8.3.0` and PR 136 at `8.4.0`, rebased on Kobo Helm chart `8.2.0`, with a reply on each PR.
  - Steps 3 and 4
- [x] `feature/common-labels` is deleted locally and on `icrc`.
  - Step 5
- [x] `icrc/main` equals `kobo/main`, and `icrc-base` contains it.
  - Step 2 (`3970269`) and step 6 (`ff07fdd`)
- [x] `release/8.2.0-icrc` is pushed with `helm lint --strict` and `helm unittest .` passing, and `release/8.1.2-icrc` is deleted.
  - Step 7: `d16bd72`, 84 tests pass

## Open decisions

- None.
