# Phase 3c: Kobo chart enhancements for the umbrella chart

Branch: feature/icrc-helm-phase3c-chart-enhancements
Work item: #741231
Depends on: kobo-sync-2026-12-01

## Goal

- The kobo chart gains the three generic enhancements the umbrella chart `icrc-diop-mdc` (`icrc-kobo-toolbox`) needs, released in the signed fork tag `8.1.2-icrc.1` and proposed upstream.

## Scope

- In: `commonLabels` (gap W17), configurable test Pod image and target (gap W22), public media location (gap W20); each with helm-unittest cases, `Chart.yaml` bump, `CHANGELOG.md` entry, upstream issue and PR, `--no-ff` merge into `release/8.1.2-icrc`; tag `8.1.2-icrc.1`.
- Out: upstream review and merge (kobo-sync follow-up, as phase 2); pinning the tag and enabling the values in the umbrella chart (`icrc-kobo-toolbox` plan `icrc-helm-phase3-umbrella`, step fork-chart-updates, #727211).

## Context

- Procedure per enhancement in `ICRC.md` ("Contributing an enhancement", "Applying features", "Tagging a release"). Branches `feature/common-labels`, `feature/test-connection`, `feature/public-media` exist from `kobo/main` (`46cb62e`, Kobo chart 8.1.2), each with a worktree under `.worktrees/`, no commits.
- Gap IDs refer to the gap items of `icrc-kobo-toolbox` `docs/plans/ongoing/icrc-helm-phase3-umbrella.md`.
- The ICRC SSH key and GitHub are not reachable from the agent sandbox: the agent commits unsigned; the user re-signs before pushing (`git rebase --exec 'git commit --amend --no-edit -S' kobo/main`), pushes, opens the issues and PRs from drafted texts, and creates the signed tag.
- Default output unchanged: each enhancement keeps the default render byte-identical to `kobo/main`, except the test Pod target of step 2, a fix (it targeted no Service).

## Steps

- [x] 1 common-labels: `commonLabels` value merged into `kobo.labels`, on every resource (gap W17)
  - Action: `feature/common-labels`; tests in `tests/common_labels_test.yaml`
  - Definition: every rendered resource carries the given labels; default render unchanged
  - `feature/common-labels`: `1e3061a feat: commonLabels on every resource and pod`, `30ed17a chore: release 8.2.0` (unsigned, unpushed); `commonLabels` in `kobo.labels` (metadata of every resource), new `kobo.podLabels` (selector labels + `commonLabels`) in the 11 pod templates, added directly to `kpi-metrics` metadata (no `kobo.labels` there); selectors unchanged
  - Default render byte-identical to `kobo/main` for the required values and with every optional resource enabled (21 and 31 resources); with `commonLabels` set, all 31 resources and 11 pod templates carry it, no selector does
  - `tests/common_labels_test.yaml`: 5 tests, the 2 feature tests fail on the old templates; `helm unittest .` 15 suites, 76 tests pass; `helm lint --strict` passes
  - Tooling: helm-unittest 1.3.0 run from `HELM_PLUGINS=$TMPDIR/helm-plugins` (release binary, checksum verified)
- [x] 2 test-connection: configurable test Pod image, the test targeting the kpi Service (gap W22)
  - Action: `feature/test-connection`; `templates/tests/test-connection.yaml` hardcodes `busybox` and `wget kobo:80`, which matches no Service
  - Definition: the image is a value (default `busybox`); the test reaches the kpi Service
  - `feature/test-connection`: `d1b5839 fix(tests): test Pod targets the kpi Service, image configurable`, `9d7a564 chore: release 8.2.0` (unsigned, unpushed); `testConnection.image` (default `busybox`); `wget http://<fullname>-kpi:<kpi.service.port>/service_health/minimal/`, the kpi probe path, which ignores `ALLOWED_HOSTS`
  - Default render: only the test Pod `args` change (`kobo:80` to `http://kobo-kpi:80/service_health/minimal/`), the intended fix; every other line byte-identical to `kobo/main`, also with every optional resource enabled
  - `tests/test_connection_test.yaml`: 4 tests, 3 fail on the old templates; `helm unittest .` 15 suites, 75 tests pass; `helm lint --strict` passes; the test Pod is checked against a running release at the umbrella install
- [x] 3 public-media: optional `location /media/__public/` for filesystem storage, for the custom logo and branding (gap W20)
  - Action: `feature/public-media`; alias kpi `MEDIA_ROOT` + `PUBLIC_MEDIA_PATH`, as the kustomize `kobo-frontend`
  - Definition: the location renders only when set; default render unchanged
  - `feature/public-media`: `8b7c667 feat(kpi): serve public media from the nginx sidecar`, `a4c9529 chore: release 8.2.0` (unsigned, unpushed); `kpi.nginx.publicMediaPath` renders `location /media/__public/ { alias <path>/; expires 1d; }`, as the kustomize `kobo-frontend` (`alias /srv/media/kpi/__public`); kpi links these files as `MEDIA_URL` (`/media/`) + `PUBLIC_MEDIA_PATH` (`__public/`)
  - Default render byte-identical to `kobo/main` for the required values, with every optional resource enabled, and with `protectedMediaPath` set
  - `tests/kpi_nginx_public_media_test.yaml`: 4 tests, the 2 feature tests fail on the old templates; `helm unittest .` 15 suites, 75 tests pass; `helm lint --strict` passes; serving a file is checked at the umbrella install
- [x] 4 upstream: one issue and one PR per enhancement against `kobotoolbox/kobo-helm-chart:main`
  - Action: the agent drafts the texts; the user re-signs, pushes the branches, opens the issues and PRs with `scripts/open-upstream-pr.sh`
  - Definition: 3 PRs open
  - Feature branches re-signed and pushed to `icrc` on 2026-12-03; opened with `scripts/open-upstream-pr.sh`: common-labels [issue 131](https://github.com/kobotoolbox/kobo-helm-chart/issues/131), [PR 132](https://github.com/kobotoolbox/kobo-helm-chart/pull/132); test-connection [issue 133](https://github.com/kobotoolbox/kobo-helm-chart/issues/133), [PR 134](https://github.com/kobotoolbox/kobo-helm-chart/pull/134); public-media [issue 135](https://github.com/kobotoolbox/kobo-helm-chart/issues/135), [PR 136](https://github.com/kobotoolbox/kobo-helm-chart/pull/136)
- [x] 5 release: `release/8.1.2-icrc` rebuilt with the three `--no-ff` merges, signed tag `8.1.2-icrc.1`
  - Action: rebuild per `ICRC.md`; the user creates and pushes the tag
  - Definition: `helm lint --strict` and `helm unittest .` pass; `git tag -v 8.1.2-icrc.1` verifies
  - `release/8.1.2-icrc` rebuilt from `icrc-base` (`b151a71`) with the merges of `feature/common-labels`, `feature/test-connection`, `feature/public-media`; `CHANGELOG.md` conflicts resolved to one `8.2.0` entry listing the three changes; `kobo/main` equals tag `8.1.2`, so no Kobo commit past the release
  - Against the previous `icrc/release/8.1.2-icrc` (`28f2356`): the three features and the `icrc-base` docs commit only; default and full renders differ only by the test Pod target (chart version and derived checksums aside)
  - `helm unittest .` 17 suites, 84 tests pass; `helm lint --strict` passes
  - Tag `8.1.2-icrc.1` on `ad60d35` (`chore: release 8.1.2-icrc.1`, `Chart.yaml` `version: 8.1.2-icrc.1`), pushed to `icrc` with the branch on 2026-12-03; tag and tagged commit verify ("Good" ED25519 signature); the three merge commits are unsigned (first push refused by the ruleset GH013, tag pushed by the user afterwards)

## Done when

- [x] Each enhancement has a `feature/<name>` branch from `kobo/main` with helm-unittest cases, a `Chart.yaml` bump and a `CHANGELOG.md` entry; its default render is byte-identical to `kobo/main`, except the test Pod target fixed by step 2.
  - Steps 1 to 3: `tests/common_labels_test.yaml`, `tests/test_connection_test.yaml`, `tests/kpi_nginx_public_media_test.yaml`; each branch `chore: release 8.2.0` with its `CHANGELOG.md` entry; render comparisons in each step
- [x] The three upstream PRs are open.
  - PRs 132, 134, 136 on `kobotoolbox/kobo-helm-chart` (step 4)
- [x] `release/8.1.2-icrc` merges the three branches; `helm lint --strict` and `helm unittest .` pass on it.
  - Step 5: 84 tests pass, lint passes
- [x] The signed tag `8.1.2-icrc.1` is pushed to `icrc` and verifies.
  - Step 5: `git tag -v 8.1.2-icrc.1` reports a good signature

## Open decisions

- None.
