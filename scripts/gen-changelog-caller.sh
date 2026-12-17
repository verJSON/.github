#!/usr/bin/env bash
# Generate a consumer's changelog contract adoption files.
#
# Generated, not hand-written, because the two halves must agree on one commit
# and nothing fails loudly when they don't: the renderer keeps rendering, the
# workflow keeps validating, and local output silently stops predicting CI.
# Hand-writing this three times already produced three shapes.
#
# Usage:
#   scripts/gen-changelog-caller.sh workflow <sha> > .github/workflows/changelog.yml  # canonical compatibility alias
#   scripts/gen-changelog-caller.sh generated-artifacts <sha> > .github/workflows/changelog.yml
#   scripts/gen-changelog-caller.sh generated-artifacts-with-adr-index <sha> > .github/workflows/changelog.yml
#   scripts/gen-changelog-caller.sh adr-index-generator <sha> > scripts/gen-adr-index.sh
#   scripts/gen-changelog-caller.sh adr-index-test <sha> > scripts/gen-adr-index.test.sh
#   scripts/gen-changelog-caller.sh renderer <sha> > scripts/render-next.sh
#   scripts/gen-changelog-caller.sh contract-test <sha> [--codeowners-org <org> --codeowners-team <team>] [--scope <scope>] [--node-version <version>] [--release-caller-package-dirs <workflow-path>=<dir>[,<dir>...]]... > scripts/changelog-contract.test.sh
#   scripts/gen-changelog-caller.sh codeowners <sha> [--codeowners-org <org> --codeowners-team <team>] > .github/CODEOWNERS
#   scripts/gen-changelog-caller.sh pr-gate <sha> [--untrusted-runner <label>[,<label>...]] > .github/workflows/changelog-contract.yml
#   scripts/gen-changelog-caller.sh release-node <sha> [--scope <scope>] [--node-version <version>] [--default-prefix <prefix> --default-component <component>] [--release-asset <path>]... > .github/workflows/release.yml
#   scripts/gen-changelog-caller.sh release-artifact <sha> --build-runner <selector>... [--approved-internal-package <@verjson/name>]... [--scope <scope>] [--node-version <version>] [--default-prefix <prefix> --default-component <component>] > .github/workflows/release.yml
#   scripts/gen-changelog-caller.sh release-snapshot <sha> [--require-downstream-completion] [--scope <scope>] [--node-version <version>] [--default-prefix <prefix> --default-component <component>] [--package-dir <relative-dir>]... [--only-package-dir <relative-dir>]... > .github/workflows/release.yml
#   scripts/gen-changelog-caller.sh release-propose <sha> --autonomy {propose|dispatch} > .github/workflows/release-propose.yml
#
# Every changelog-enabled workflow mode publishes the organization ruleset's
# required check: changelog / validate.
#
# `pr-gate` is generated separately from repository-specific CI so the required
# changelog-contract job cannot miss runner-safety fixes when adopters repin.
# It defaults to GitHub-hosted `ubuntu-24.04`: the job runs `pull_request`,
# so `actions/checkout` resolves the PR's own ref and the job then executes
# PR-authored `scripts/changelog-contract.test.sh` from that checkout. A
# persistent self-hosted runner turns that into arbitrary code execution from
# any PR author; an ephemeral hosted runner does not. Adopters with a genuinely
# isolated, ephemeral, per-job untrusted-PR lane may opt into it explicitly
# with `--untrusted-runner` (#935) — never default to self-hosted here.
# `release-node` is the fifth output. It was added because the
# release caller was the one adopter file still hand-copied from a sibling, and
# every defect in the copied shape propagated to every migrated repository at
# once: verification running after the irreversible snapshot (#463, #464),
# `npm ci` installing with GITHUB_TOKEN (#465), and the two halves of one release
# landing on two runner pools (#465). Adopters with nothing to publish keep
# having no release caller at all; that is still a supported shape.
#
# `release-artifact` (#975) is for an adopter with nothing to publish to a
# registry but that does ship GitHub Release assets — an Electron desktop app's
# OS installers, concretely. It shares release-node's immutable
# verify -> snapshot boundary unchanged and replaces publish's delegation to
# node-release.yml with a caller-declared --build-runner matrix plus an inlined,
# restart-safe GitHub Release publication step.
#
# `release-snapshot` (#1206) is for an adopter that publishes NOTHING from the
# release workflow — a repository whose container images ship from a separate,
# independently triggered workflow — but that still cuts versioned releases and
# therefore still accumulates NEXT/ fragments needing a snapshot. "No release
# caller at all" is correct only for an adopter that cuts no releases; for this
# one it means NEXT/ is never consumed, because changelog-release.yml is
# workflow_call and both other callers bolt on a publication stage it cannot
# satisfy. It keeps verify -> snapshot unchanged and reduces publish to the tag's
# GitHub Release, created from the immutable snapshot with no artifacts attached.
#
# Consumers pin an immutable commit (docs/changelog/README.md) rather than a
# branch: the contract defines their release history's shape, so it must not
# move under them between a local render and the CI run that gates the PR.
#
# The contract test is generated for a second reason on top of pin agreement: it
# is the only adopter file that encodes assumptions about repository *state*, and
# every hand-copied version so far asserted a pre-release tree — named fragment
# titles, hashed released entries, "no CHANGELOG.md yet" — which the first real
# release deletes. Consumers wire it into `npm test`, which release workflows run
# before publishing, so that shape aborts the release it is supposed to protect.
# See #309.
set -euo pipefail

usage() {
  echo "usage: $(basename "$0") {workflow|generated-artifacts|generated-artifacts-with-adr-index|adr-index-generator|adr-index-test|codeowners|renderer|contract-test|pr-gate|release-node|release-artifact|release-snapshot|release-propose} <40-hex-commit> [--require-downstream-completion] [--codeowners-org <org> --codeowners-team <team>] [--scope <npm-scope>] [--node-version <version>] [--default-prefix <prefix> --default-component <component>] [--package-dir <relative-dir>]... [--only-package-dir <relative-dir>]... [--release-caller-package-dirs <workflow-path>=<dir>[,<dir>...]]... [--release-asset <path>]... [--build-runner <selector>]... [--approved-internal-package <@verjson/name>]... [--autonomy {propose|dispatch}] [--untrusted-runner <label>[,<label>...]] [--require-ci-context <check-name>]..." >&2
  echo "required check: changelog / validate" >&2
  exit 2
}

[ "$#" -ge 2 ] || usage
mode="$1"
ref="$2"
shift 2

release_scope="@verjson"
release_node_version="24"
release_scope_set=false
release_node_version_set=false
release_default_prefix="v"
release_default_component=""
release_default_prefix_set=false
release_default_component_set=false
release_package_dirs=(".")
release_package_dirs_set=false
release_package_dirs_exact=false
release_caller_package_dir_specs=()
release_assets=()
release_build_runners=()
release_approved_internal_packages=()
release_require_ci_contexts=()
release_autonomy=""
pr_gate_untrusted_runner=""
pr_gate_untrusted_runner_set=false
codeowners_org=""
codeowners_team=""
codeowners_org_set=false
codeowners_team_set=false
require_downstream_completion=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    --require-downstream-completion)
      [ "$require_downstream_completion" = false ] || usage
      require_downstream_completion=true; shift ;;
    --codeowners-org)
      [ "$#" -ge 2 ] && [ "$codeowners_org_set" = false ] || usage
      codeowners_org="$2"; codeowners_org_set=true; shift 2 ;;
    --codeowners-team)
      [ "$#" -ge 2 ] && [ "$codeowners_team_set" = false ] || usage
      codeowners_team="$2"; codeowners_team_set=true; shift 2 ;;
    --scope)
      [ "$#" -ge 2 ] || usage
      [ "$release_scope_set" = false ] || {
        echo "$(basename "$0"): --scope was repeated" >&2
        usage
      }
      release_scope="$2"
      release_scope_set=true
      shift 2
      ;;
    --node-version)
      [ "$#" -ge 2 ] || usage
      [ "$release_node_version_set" = false ] || {
        echo "$(basename "$0"): --node-version was repeated" >&2
        usage
      }
      release_node_version="$2"
      release_node_version_set=true
      shift 2
      ;;
    --default-prefix)
      [ "$#" -ge 2 ] || usage
      [ "$release_default_prefix_set" = false ] || {
        echo "$(basename "$0"): --default-prefix was repeated" >&2
        usage
      }
      release_default_prefix="$2"
      release_default_prefix_set=true
      shift 2
      ;;
    --default-component)
      [ "$#" -ge 2 ] || usage
      [ "$release_default_component_set" = false ] || {
        echo "$(basename "$0"): --default-component was repeated" >&2
        usage
      }
      release_default_component="$2"
      release_default_component_set=true
      shift 2
      ;;
    --package-dir)
      [ "$#" -ge 2 ] || usage
      [ "$release_package_dirs_exact" = false ] || {
        echo "$(basename "$0"): --package-dir cannot follow --only-package-dir" >&2
        usage
      }
      release_package_dirs+=("$2")
      release_package_dirs_set=true
      shift 2
      ;;
    --only-package-dir)
      [ "$#" -ge 2 ] || {
        echo "$(basename "$0"): --only-package-dir requires a repository-relative directory" >&2
        usage
      }
      if [ "$release_package_dirs_exact" = false ]; then
        [ "$release_package_dirs_set" = false ] || {
          echo "$(basename "$0"): --only-package-dir cannot follow --package-dir" >&2
          usage
        }
        release_package_dirs=()
        release_package_dirs_exact=true
      fi
      release_package_dirs+=("$2")
      release_package_dirs_set=true
      shift 2
      ;;
    --release-caller-package-dirs)
      [ "$#" -ge 2 ] && [ "$mode" = contract-test ] || usage
      release_caller_package_dir_specs+=("$2")
      shift 2
      ;;
    --release-asset)
      [ "$#" -ge 2 ] || usage
      release_assets+=("$2")
      shift 2
      ;;
    --build-runner)
      [ "$#" -ge 2 ] || usage
      release_build_runners+=("$2")
      shift 2
      ;;
    --approved-internal-package)
      [ "$#" -ge 2 ] || usage
      release_approved_internal_packages+=("$2")
      shift 2
      ;;
    --require-ci-context)
      [ "$#" -ge 2 ] || usage
      release_require_ci_contexts+=("$2")
      shift 2
      ;;
    --autonomy)
      [ "$#" -ge 2 ] && [ -z "$release_autonomy" ] || usage
      release_autonomy="$2"
      shift 2
      ;;
    --untrusted-runner)
      [ "$#" -ge 2 ] && [ "$pr_gate_untrusted_runner_set" = false ] || usage
      pr_gate_untrusted_runner="$2"
      pr_gate_untrusted_runner_set=true
      shift 2
      ;;
    *)
      usage
      ;;
  esac
done

if [ "$require_downstream_completion" = true ] && [ "$mode" != release-snapshot ] && [ "$mode" != contract-test ]; then
  echo "$(basename "$0"): --require-downstream-completion is accepted only by release-snapshot and contract-test" >&2
  exit 2
fi
if [ "$codeowners_org_set" = true ] || [ "$codeowners_team_set" = true ]; then
  if { [ "$mode" != codeowners ] && [ "$mode" != contract-test ]; } ||
     ! [[ "$codeowners_org" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789]([ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-]{0,37}[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789])?$ ]] ||
     ! [[ "$codeowners_team" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789]([ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-]{0,98}[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789])?$ ]]; then
    echo "$(basename "$0"): --codeowners-org and --codeowners-team require valid GitHub names and are accepted together only for codeowners or contract-test" >&2
    exit 2
  fi
fi
if { [ "$release_scope_set" = true ] || [ "$release_node_version_set" = true ] \
  || [ "$release_package_dirs_set" = true ]; } \
  && [ "$mode" != release-node ] && [ "$mode" != release-artifact ] \
  && [ "$mode" != release-snapshot ] && [ "$mode" != contract-test ]; then
  echo "$(basename "$0"): release parameters are accepted only by release-node, release-artifact, release-snapshot and contract-test" >&2
  exit 2
fi
if { [ "$release_default_prefix_set" = true ] || [ "$release_default_component_set" = true ]; } \
  && [ "$mode" != release-node ] && [ "$mode" != release-artifact ] \
  && [ "$mode" != release-snapshot ]; then
  echo "$(basename "$0"): release defaults are accepted only by release-node, release-artifact and release-snapshot" >&2
  exit 2
fi
if [ "${#release_build_runners[@]}" -gt 0 ] \
  && [ "$mode" != release-artifact ] && [ "$mode" != contract-test ]; then
  echo "$(basename "$0"): --build-runner is accepted only by release-artifact and contract-test" >&2
  exit 2
fi
if [ "${#release_approved_internal_packages[@]}" -gt 0 ] \
  && [ "$mode" != release-artifact ] && [ "$mode" != contract-test ]; then
  echo "$(basename "$0"): --approved-internal-package is accepted only by release-artifact and contract-test" >&2
  exit 2
fi
if [ "${#release_require_ci_contexts[@]}" -gt 0 ]; then
  if [ "$mode" != release-node ] && [ "$mode" != release-artifact ] \
    && [ "$mode" != release-snapshot ]; then
    echo "$(basename "$0"): --require-ci-context is accepted only by release-node, release-artifact and release-snapshot" >&2
    exit 2
  fi
  for release_ci_context in "${release_require_ci_contexts[@]}"; do
    if ! [[ "$release_ci_context" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._/-]{0,99}$ ]]; then
      echo "$(basename "$0"): --require-ci-context must be a check name (letters, digits, . _ / -), got '$release_ci_context'" >&2
      exit 2
    fi
  done
fi
if [ "${#release_assets[@]}" -gt 0 ] && [ "$mode" != release-node ] && [ "$mode" != contract-test ]; then
  echo "$(basename "$0"): --release-asset is accepted only by release-node and contract-test" >&2
  exit 2
fi
if [ "${#release_assets[@]}" -gt 16 ]; then
  echo "$(basename "$0"): at most 16 --release-asset paths are accepted" >&2
  exit 2
fi
release_asset_names=()
release_assets_seen=()
for release_asset in "${release_assets[@]}"; do
  [[ "$release_asset" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*(/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*)*$ ]] \
    && [[ "/$release_asset/" != */./* ]] && [[ "/$release_asset/" != */../* ]] || {
    echo "$(basename "$0"): --release-asset must be a normalized repository-relative path" >&2
    exit 2
  }
  release_asset_name="${release_asset##*/}"
  for existing_asset in "${release_assets_seen[@]}"; do
    [ "$existing_asset" != "$release_asset" ] || {
      echo "$(basename "$0"): release asset paths must be unique" >&2
      exit 2
    }
  done
  release_assets_seen+=("$release_asset")
  for existing_name in "${release_asset_names[@]}"; do
    [ "$existing_name" != "$release_asset_name" ] || {
      echo "$(basename "$0"): release asset basenames must be unique" >&2
      exit 2
    }
  done
  release_asset_names+=("$release_asset_name")
done
if [ "$mode" = release-artifact ] && [ "${#release_build_runners[@]}" -eq 0 ]; then
  echo "$(basename "$0"): release-artifact requires at least one --build-runner" >&2
  exit 2
fi
for release_build_runner in "${release_build_runners[@]}"; do
  [[ "$release_build_runner" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*$ ]] \
    && [[ ! "$release_build_runner" =~ ^(vars|inputs|matrix|needs|github|env|secrets)\. ]] \
    && [[ ! "$release_build_runner" =~ ^(macos|windows)- ]] \
    || [[ "$release_build_runner" =~ ^\$\{\{[[:space:]]fromJSON\(vars\.CI_LANE_TRUSTED_(MACOS|WINDOWS)\)[[:space:]]\}\}$ ]] || {
    echo "$(basename "$0"): --build-runner must be a literal label or an exact ADR 0103 fromJSON(vars.CI_LANE_TRUSTED_MACOS|WINDOWS) expression" >&2
    exit 2
  }
done
release_approved_packages_seen=()
for release_approved_package in "${release_approved_internal_packages[@]}"; do
  [[ "$release_approved_package" =~ ^@verjson/[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789._-]*$ ]] || {
    echo "$(basename "$0"): --approved-internal-package must be an exact lowercase @verjson package name" >&2
    exit 2
  }
  for existing_package in "${release_approved_packages_seen[@]}"; do
    [ "$existing_package" != "$release_approved_package" ] || {
      echo "$(basename "$0"): approved internal packages must be unique" >&2
      exit 2
    }
  done
  release_approved_packages_seen+=("$release_approved_package")
done
if [ -n "$release_autonomy" ] && [ "$mode" != release-propose ]; then
  echo "$(basename "$0"): --autonomy is accepted only by release-propose" >&2
  exit 2
fi
if [ "$pr_gate_untrusted_runner_set" = true ] && [ "$mode" != pr-gate ]; then
  echo "$(basename "$0"): --untrusted-runner is accepted only by pr-gate" >&2
  exit 2
fi
pr_gate_runs_on="ubuntu-24.04"
if [ "$pr_gate_untrusted_runner_set" = true ]; then
  [[ "$pr_gate_untrusted_runner" =~ ^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789_.-]*(,[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789_.-]*)*$ ]] || {
    echo "$(basename "$0"): --untrusted-runner must be a comma-separated list of runner labels" >&2
    exit 2
  }
  IFS=',' read -ra _pr_gate_labels <<<"$pr_gate_untrusted_runner"
  _pr_gate_joined=""
  for _pr_gate_label in "${_pr_gate_labels[@]}"; do
    _pr_gate_joined="${_pr_gate_joined:+$_pr_gate_joined, }$_pr_gate_label"
  done
  pr_gate_runs_on="[$_pr_gate_joined]"
fi
if [ "$mode" = release-propose ]; then
  [ "$release_autonomy" = propose ] || [ "$release_autonomy" = dispatch ] || {
    echo "$(basename "$0"): release-propose requires --autonomy propose or --autonomy dispatch" >&2
    exit 2
  }
elif [ -n "$release_autonomy" ]; then
  usage
fi
[[ "$release_scope" =~ ^@[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789._~-]*$ ]] \
  && [ "${#release_scope}" -le 214 ] || {
  echo "$(basename "$0"): scope must be a lowercase npm scope such as @verjson" >&2
  exit 2
}
[[ "$release_node_version" =~ ^(0|[123456789][0123456789]*)(\.(0|[123456789][0123456789]*)){0,2}$ ]] || {
  echo "$(basename "$0"): node version must be a numeric major, major.minor, or major.minor.patch" >&2
  exit 2
}
if [ "$release_default_prefix_set" != "$release_default_component_set" ]; then
  echo "$(basename "$0"): --default-prefix and --default-component must be provided together" >&2
  exit 2
fi
if [ "$release_default_prefix_set" = true ]; then
  [[ "$release_default_prefix" =~ ^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789._-]*-v$ ]] || {
    echo "$(basename "$0"): --default-prefix must be a lowercase stream name followed by -v" >&2
    exit 2
  }
  [[ "$release_default_component" =~ ^[abcdefghijklmnopqrstuvwxyz0123456789]$|^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789._-]{0,62}[abcdefghijklmnopqrstuvwxyz0123456789]$ ]] || {
    echo "$(basename "$0"): --default-component must be a 1-64 character lowercase component identifier" >&2
    exit 2
  }
fi
release_default_prefix_yaml="$release_default_prefix"
release_default_component_yaml="''"
if [ "$release_default_prefix_set" = true ]; then
  release_default_prefix_yaml="'$release_default_prefix'"
  release_default_component_yaml="'$release_default_component'"
fi
seen_package_dirs=()
for package_dir in "${release_package_dirs[@]}"; do
  for seen_package_dir in "${seen_package_dirs[@]}"; do
    [ "$seen_package_dir" != "$package_dir" ] || {
      echo "$(basename "$0"): duplicate package dir: $package_dir" >&2
      exit 2
    }
  done
  seen_package_dirs+=("$package_dir")
  [ "$package_dir" = . ] && continue
  [[ "$package_dir" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*(/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*)*$ ]] || {
    echo "$(basename "$0"): package dir must be a normalized repository-relative path" >&2
    exit 2
  }
  IFS=/ read -r -a package_dir_segments <<<"$package_dir"
  for segment in "${package_dir_segments[@]}"; do
    [ "$segment" != . ] && [ "$segment" != .. ] || {
      echo "$(basename "$0"): package dir may not contain . or .. segments" >&2
      exit 2
    }
  done
done

# One validated selection drives stamping, publication and contract expectations.
selected_package_dirs_json='['
selected_package_dir_args=''
package_dir_separator=''
for package_dir in "${release_package_dirs[@]}"; do
  selected_package_dirs_json="$selected_package_dirs_json$package_dir_separator\"$package_dir\""
  package_dir_separator=,
  if [ "$release_package_dirs_exact" = true ]; then
    selected_package_dir_args="$selected_package_dir_args --only-package-dir $package_dir"
  elif [ "$package_dir" != . ]; then
    selected_package_dir_args="$selected_package_dir_args --package-dir $package_dir"
  fi
done
selected_package_dirs_json="$selected_package_dirs_json]"

# The `# Generated by` header is how an adopter regenerates a member, so it states
# every option that changed the output, in one canonical order, and no default:
# a default invocation keeps its bare `<mode> <sha>` header. Every value here
# passed a strict character-set check above except a build runner, which is
# shell-quoted, so the line splits back into exactly these arguments.
# Only the top-level mode calls this. An emitter nested in another mode (the ADR
# index members inside `contract-test`) takes no options and states its own mode.
generation_command() {
  local command="$mode $ref" release_caller_spec release_asset build_runner quoted_build_runner approved_package
  [ "$require_downstream_completion" = false ] || command="$command --require-downstream-completion"
  [ -z "$codeowners_org" ] || command="$command --codeowners-org $codeowners_org --codeowners-team $codeowners_team"
  [ "$release_scope" = "@verjson" ] \
    || command="$command --scope $release_scope"
  [ "$release_node_version" = "24" ] \
    || command="$command --node-version $release_node_version"
  [ "$release_default_prefix_set" = false ] \
    || command="$command --default-prefix $release_default_prefix --default-component $release_default_component"
  command="$command$selected_package_dir_args"
  for release_caller_spec in "${release_caller_package_dir_specs[@]}"; do
    command="$command --release-caller-package-dirs $release_caller_spec"
  done
  for release_asset in "${release_assets[@]}"; do
    command="$command --release-asset $release_asset"
  done
  for build_runner in "${release_build_runners[@]}"; do
    printf -v quoted_build_runner '%q' "$build_runner"
    command="$command --build-runner $quoted_build_runner"
  done
  for approved_package in "${release_approved_internal_packages[@]}"; do
    command="$command --approved-internal-package $approved_package"
  done
  [ -z "$release_autonomy" ] \
    || command="$command --autonomy $release_autonomy"
  [ "$pr_gate_untrusted_runner_set" = false ] \
    || command="$command --untrusted-runner $pr_gate_untrusted_runner"
  local release_ci_context
  for release_ci_context in "${release_require_ci_contexts[@]}"; do
    command="$command --require-ci-context $release_ci_context"
  done
  printf '%s' "$command"
}

# Strictly validated, not merely quoted. Both outputs interpolate this value —
# one into YAML, one into a shell assignment — so anything other than a bare
# commit is an injection vector. The sibling gen-privileged-merge-caller.sh
# documents a live instance of exactly that class.
[[ "$ref" =~ ^[0123456789abcdef]{40}$ ]] || {
  echo "$(basename "$0"): ref must be a 40-character lowercase commit SHA" >&2
  exit 2
}

# The digest of the engine at the pinned commit. Resolved here, once, so every
# generated script can verify what it is about to execute instead of trusting a
# path. Local object first (the usual case: generating from a checkout that has
# the ref), then the same URL the generated scripts use. No digest, no output —
# emitting an unverifiable contract would be worse than emitting nothing.
# Piped, never captured. `$(...)` strips trailing newlines, so hashing a captured
# copy digests content the file does not have — every honest override would then
# be rejected as divergent. Caught by the byte-identical-copy case in
# changelog-contract-resolution.test.sh, which is why that case exists.
resolve_contract_digest() {
  local out
  if out="$(git -C "$(dirname "$0")/.." show "$ref:scripts/changelog.py" 2>/dev/null | digest_of)" \
    && [ -n "$out" ]; then
    printf '%s' "$out"
    return 0
  fi
  if out="$(curl -fsSL "https://raw.githubusercontent.com/verJSON/.github/$ref/scripts/changelog.py" 2>/dev/null | digest_of)" \
    && [ -n "$out" ]; then
    printf '%s' "$out"
    return 0
  fi
  return 1
}

# sha256sum on Linux, shasum on macOS. A host with neither cannot verify, and an
# unverified contract is not a contract.
digest_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 | cut -d' ' -f1
  else
    return 1
  fi
}

contract_sha256="$(resolve_contract_digest)" || {
  echo "$(basename "$0"): cannot resolve the contract digest at $ref" >&2
  exit 1
}
[[ "$contract_sha256" =~ ^[0123456789abcdef]{64}$ ]] || {
  echo "$(basename "$0"): resolved digest is not a sha256: $contract_sha256" >&2
  exit 1
}

# The one place that decides which implementation runs. Emitted verbatim into
# both the renderer and the contract test: two copies of this logic is the drift
# #304 was filed about, one level down.
#
# Callers define contract_fail() and have $CONTRACT_REF and $CONTRACT_SHA256 in
# scope; this sets $contract.
emit_contract_resolution() {
  cat <<'EOF'

contract_digest_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum <"$1" | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 <"$1" | cut -d' ' -f1
  else
    return 1
  fi
}

# Identity, not existence. The cache path is keyed by commit, which reads as
# content-addressed but is not: nothing stops another tool, a restored CI cache,
# or an interrupted write from leaving different bytes there, and they would then
# be executed as the contract on every run.
contract_is_pinned() {
  [ -f "$1" ] || return 1
  local got
  got="$(contract_digest_of "$1")" || return 1
  [ "$got" = "$CONTRACT_SHA256" ]
}

# CHANGELOG_CONTRACT_PATH selects WHERE the engine comes from — a vendored copy,
# an offline mirror, a warmed CI cache — and cannot select WHAT runs, because the
# override is held to the digest pinned at $CONTRACT_REF. So it stays useful to
# an air-gapped or cache-restoring consumer while the guarantee the renderer is
# sold on ("the same code CI validates with") holds unconditionally (#304).
if [ -n "${CHANGELOG_CONTRACT_PATH:-}" ]; then
  contract="$CHANGELOG_CONTRACT_PATH"
  [ -e "$contract" ] \
    || contract_fail "CHANGELOG_CONTRACT_PATH is $contract, which does not exist"
  contract_is_pinned "$contract" \
    || contract_fail "CHANGELOG_CONTRACT_PATH ($contract) is not the contract pinned at $CONTRACT_REF"
else
  # Stable runner/bootstrap contract: preload
  #   $VERJSON_CHANGELOG_TOOL_CACHE/<commit>/changelog.py
  # or leave the variable unset for the per-user cache. The commit selects the
  # location; CONTRACT_SHA256 still decides whether those bytes may execute.
  cache_root="${VERJSON_CHANGELOG_TOOL_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/verjson-changelog}"
  cache_dir="$cache_root/$CONTRACT_REF"
  contract="$cache_dir/changelog.py"
  if ! contract_is_pinned "$contract"; then
    mkdir -p "$cache_dir" \
      || contract_fail "cannot create changelog tool cache directory $cache_dir"
    # mktemp, not a fixed name: concurrent runs share this cache directory.
    tmp="$(mktemp "$cache_dir/.changelog.XXXXXX")" \
      || contract_fail "cannot create a temporary changelog contract in $cache_dir"
    if ! curl -fsSL \
      "https://raw.githubusercontent.com/verJSON/.github/$CONTRACT_REF/scripts/changelog.py" \
      -o "$tmp"; then
      rm -f "$tmp"
      contract_fail "cannot fetch the changelog contract at $CONTRACT_REF and no verified cache entry is available at $contract; preload SHA-256 $CONTRACT_SHA256 and set VERJSON_CHANGELOG_TOOL_CACHE=$cache_root"
    fi
    # Verify before publishing into the cache, so a bad fetch is never persisted
    # for the next run to trust.
    if ! contract_is_pinned "$tmp"; then
      rm -f "$tmp"
      contract_fail "fetched contract does not match the digest pinned at $CONTRACT_REF"
    fi
    mv "$tmp" "$contract" \
      || contract_fail "cannot publish the verified changelog contract to $contract"
  fi
fi
EOF
}

emit_workflow() {
  emit_generated_artifacts false
}

emit_generated_artifacts() {
  local with_adr_index="$1" adr_input=""
  if [ "$with_adr_index" = true ]; then
    adr_input="      adr-index: true"
  fi
  cat <<EOF
name: generated artifacts

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${mode} ${ref}
# — do not edit by hand. Regenerate it with the renderer and contract test when
# the pinned contract moves.
on:
  pull_request:

permissions:
  contents: read

jobs:
  changelog:
    uses: verJSON/.github/.github/workflows/generated-artifacts.yml@${ref}
    with:
      changelog: true
      contract_ref: ${ref}
${adr_input}
EOF
}

emit_pr_gate() {
  emit_pr_gate_document "$(generation_command)" "$pr_gate_runs_on"
}

# One definition of the PR gate's bytes. `pr-gate` fills it from its own options;
# `contract-test` carries it with placeholders and rebuilds the exact file an
# adopter's header claims, so the two cannot drift.
emit_pr_gate_document() { # emit_pr_gate_document <header command> <runs-on value>
  local generation_command="$1" pr_gate_runs_on="$2"
  cat <<EOF
name: changelog contract

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. Regenerate all changelog contract artifacts together.
on:
  pull_request:

permissions:
  contents: read

jobs:
  changelog-contract:
    runs-on: ${pr_gate_runs_on}
    timeout-minutes: 10
    steps:
      - name: Check out the pull request under validation
        uses: ${release_checkout%% #*}
        with:
          # The next step runs PR-authored scripts/changelog-contract.test.sh out
          # of this workspace, and nothing here fetches or pushes afterwards — so
          # leaving actions/checkout's default on would hand the job's
          # GITHUB_TOKEN to arbitrary PR code in .git/config for no gain (#959).
          persist-credentials: false
      - name: Prepare job-scoped changelog tool cache
        run: echo "VERJSON_CHANGELOG_TOOL_CACHE=\$RUNNER_TEMP/verjson-changelog-tools" >> "\$GITHUB_ENV"
      - name: Validate the changelog contract
        run: bash scripts/changelog-contract.test.sh
EOF
}

resolve_adr_index_generator() {
  git -C "$(dirname "$0")/.." show "$ref:scripts/gen-adr-index.sh" 2>/dev/null \
    || curl -fsSL \
      "https://raw.githubusercontent.com/verJSON/.github/$ref/scripts/gen-adr-index.sh"
}

# The canonical .github/CODEOWNERS bytes. They are embedded here rather than
# resolved at $ref because the required-checks audit materializes ONLY this
# generator at a pin (no checkout, no network, no interpreter) and must still
# emit the same contract test; the generator itself is the pinned artifact, so
# its embedded copy IS the bytes at $ref. config/codeowners/CODEOWNERS is the
# reviewed source of truth and scripts/codeowners_test.py refuses drift between
# the two (ADR 0210).
codeowners_bytes() {
  local regenerate='scripts/gen-changelog-caller.sh codeowners <contract-sha>' owner='@verJSON/devs'
  if [ -n "$codeowners_org" ]; then
    regenerate="$regenerate --codeowners-org $codeowners_org --codeowners-team $codeowners_team"
    owner="@$codeowners_org/$codeowners_team"
  fi
  printf '%s\n' '# Generated by verJSON/.github; do not edit by hand.' \
    '# Regenerate from a reviewed immutable contract checkout:' \
    "# $regenerate > .github/CODEOWNERS" \
    "* $owner"
}
codeowners_digest_at_ref() {
  codeowners_bytes | digest_of
}
resolve_adr_index_test() {
  git -C "$(dirname "$0")/.." show "$ref:scripts/ci-gate/gen-adr-index.test.sh" 2>/dev/null \
    || curl -fsSL \
      "https://raw.githubusercontent.com/verJSON/.github/$ref/scripts/ci-gate/gen-adr-index.test.sh"
}

# The hub keeps its suite at scripts/ci-gate/gen-adr-index.test.sh and never
# distributed it, so ~95 adopters each re-derived one for a file the contract
# generates for them. A test whose fixtures the generator rejects passes
# indefinitely as long as every case ahead of the first one asserts a rejection,
# which is how one stayed green for months (#1380). Ship the canonical suite
# instead of asking each repository to reinvent it.
#
# One line differs: the canonical copy walks two directories back to the
# repository root because it sits in scripts/ci-gate/, and an adopter's copy
# sits in scripts/. Rewriting exactly that line keeps a single source of truth —
# maintaining a second adopter-shaped body here is the drift this fixes. If the
# canonical suite ever computes its root differently, refuse to emit rather than
# ship a test that silently looks for the generator outside the repository.
# Both ADR-index modes normalize the canonical bytes to exactly one trailing
# newline on the way out, so the pin has to be taken from that same emitted form.
# Digesting the resolver's raw bytes instead would agree only as long as the
# canonical file happens to end in exactly one newline — and the day it did not,
# every adopter's contract test would fail at once against a file it had just
# regenerated correctly.
emit_adr_index_generator() {
  local canonical
  canonical="$(resolve_adr_index_generator)" || return 1
  # A resolver can succeed and still yield nothing — an empty blob at the ref, or
  # a 200 with an empty body. `printf` would turn that into a single newline,
  # which is non-empty enough to satisfy every downstream guard and would pin a
  # real-looking digest over a one-byte generator. The diagnostic is distinct
  # from the resolver's own failure so that "resolved, but empty" can never be
  # mistaken for "never resolved" — by a reader or by a test.
  [ -n "$canonical" ] || {
    echo "$(basename "$0"): the canonical scripts/gen-adr-index.sh is empty at $ref" >&2
    return 1
  }
  printf '%s\n' "${canonical%%$'\n'*}"
  printf '# Generated by verJSON/.github scripts/gen-changelog-caller.sh adr-index-generator %s\n' "$ref"
  printf '%s\n' "${canonical#*$'\n'}"
}

adr_index_test_hub_root='repo_root="$(cd "$here/../.." && pwd)"'
adr_index_test_adopter_root='repo_root="$(cd "$here/.." && pwd)"'

emit_adr_index_test() {
  local canonical rewritten
  canonical="$(resolve_adr_index_test)" || return 1
  rewritten="$(printf '%s\n' "$canonical" | tail -n +2 | awk \
    -v hub="$adr_index_test_hub_root" -v adopter="$adr_index_test_adopter_root" '
      $0 == hub { print adopter; found = 1; next }
      { print }
      END { exit(found ? 0 : 1) }
    ')" || {
    echo "internal error: the canonical gen-adr-index.test.sh at $ref no longer resolves its repository root as expected; refusing to emit a test that would look for the generator in the wrong place" >&2
    return 3
  }
  cat <<EOF
#!/usr/bin/env bash
# Fixture-based unit tests for scripts/gen-adr-index.sh.
#
# Generated by verJSON/.github scripts/gen-changelog-caller.sh adr-index-test ${ref}
# — do not edit by hand. Regenerate it whenever the pinned contract
# commit moves, together with
# .github/workflows/changelog.yml, scripts/render-next.sh,
# scripts/gen-adr-index.sh and scripts/changelog-contract.test.sh.
# scripts/changelog-contract.test.sh asserts this file's digest at the pin, so a
# partial regeneration fails there rather than drifting quietly.
#
# CONTRACT_REF=${ref}
EOF
  printf '%s\n' "$rewritten"
}

# One runner expression, emitted verbatim into every position that routes a job
# in the release caller. #465(2): a caller that omits the optional `runner:`
# input lets changelog-release.yml route the snapshot through
# CI_RUNNER_OVERFLOW (hosted for a private verJSON repository) while the
# caller's own jobs hardcode an expression resolving to CI_RUNNER_DEFAULT
# (self-hosted). One release then runs its two halves on two pools, and on a
# private repository without hosted minutes the snapshot half — the half that
# mutates ruleset-protected `main` — queues silently: no check run, no error, no
# signal. Substituted from a single variable so the three occurrences cannot
# drift; the generated contract test asserts they are still identical.
# Part of #1831 / ADR 0235: public repositories take the literal hosted image
# before the private Verjson CI_RUNNER_DEFAULT tail, so release verify (and the
# matching snapshot runner input) cannot land public dispatch on the persistent
# pool. Private Verjson keeps the shared self-hosted pool (#465).
release_runner_expr="github.event.repository.private != true && '[\"ubuntu-24.04\"]' || github.repository_owner == 'verJSON' && (vars.CI_RUNNER_DEFAULT || '[\"self-hosted\",\"general\"]') || '[\"ubuntu-24.04\"]'"

# The whole snapshot job of every release caller mode, and nothing in it is
# adopter-authored. The generated contract test pins it against this function
# (#784, ADR 0099). It is the only job that reaches the release App: the suite
# also pins the caller's job set and refuses a job-level environment.
release_snapshot_job() {
  local ref="$1" workflow=changelog-release.yml oidc_permission="" resume_only=""
  if [ "${2:-false}" = true ]; then
    workflow=changelog-snapshot-policy.yml
    oidc_permission="      id-token: write"
    if [ "$require_downstream_completion" = true ]; then
      resume_only=" && false"
    fi
  fi
  # Computed before the here-document: a command substitution inside one
  # cannot fail the generator, and a caller rendered from a failed one is
  # truncated in silence.
  local snapshot_with
  snapshot_with="$(release_snapshot_with "$ref")" || return
  cat <<EOF
  snapshot:
    # The irreversible act, and the only job that may not run first.
    needs: verify
    if: needs.verify.outputs.selected == 'true' && needs.verify.outputs.snapshot-exists != 'true'${resume_only}
    uses: verJSON/.github/.github/workflows/${workflow}@${ref}
    secrets: inherit
    permissions:
      actions: read
      # The reusable workflow pushes with its separately minted release App
      # token. This caller grant caps only its read-only GITHUB_TOKEN (#784).
      contents: read
${oidc_permission:+${oidc_permission}
}${snapshot_with}
EOF
}

# The release-artifact build job. Its only generator inputs are the runner
# matrix and whether approved private dependencies are restored; the contract
# test renders this same function as its expectation and pins the job whole
# (YAML comments, blank lines and one uniform reindent aside), with only the
# grammar-checked matrix substituted (#975, ADR 0099).
release_artifact_build_job() {
  local needs="$1" condition="$2" matrix="$3" restore_step="$4"
  cat <<EOF
  build:
    name: Build release artifacts (\${{ matrix.os }})
    needs: ${needs}
    if: ${condition}
    strategy:
      fail-fast: false
      matrix:
        include:
${matrix}
    runs-on: \${{ matrix.os }}
    timeout-minutes: 45
    permissions:
      contents: read
    steps:
      - name: Check out the tagged release tree
        uses: ${release_checkout}
        with:
          ref: \${{ needs.verify.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
${restore_step}
      - name: Require the release build hook
        shell: bash
        run: |
          if [ -e scripts/release-build.sh ] && [ ! -x scripts/release-build.sh ]; then
            echo "::error::scripts/release-build.sh exists but is not executable. Run: chmod +x scripts/release-build.sh && git update-index --chmod=+x scripts/release-build.sh"
            exit 1
          fi
          if [ ! -x scripts/release-build.sh ]; then
            echo "::error::release-artifact requires an executable scripts/release-build.sh. It receives the released version and an empty output directory and must leave every artifact for this runner inside that directory, or exit non-zero."
            exit 1
          fi
      - name: Build this runner's release artifacts
        shell: bash
        env:
          ACTIONS_ID_TOKEN_REQUEST_TOKEN: ''
          ACTIONS_ID_TOKEN_REQUEST_URL: ''
          AWS_ACCESS_KEY_ID: ''
          AWS_SECRET_ACCESS_KEY: ''
          AWS_SESSION_TOKEN: ''
          AZURE_CREDENTIALS: ''
          GH_TOKEN: ''
          GITHUB_TOKEN: ''
          GOOGLE_APPLICATION_CREDENTIALS: ''
          NODE_AUTH_TOKEN: ''
          NPM_TOKEN: ''
          RELEASE_VERSION: \${{ needs.verify.outputs.version }}
        run: |
          mkdir -p release-artifacts
          scripts/release-build.sh "\$RELEASE_VERSION" release-artifacts
          if [ -z "\$(find release-artifacts -type f -print -quit)" ]; then
            echo "::error::scripts/release-build.sh produced no files in release-artifacts/"
            exit 1
          fi
      - name: Record digests for every produced artifact
        shell: bash
        env:
          RUN_ID: \${{ github.run_id }}
          RUN_ATTEMPT: \${{ github.run_attempt }}
          JOB_INDEX: \${{ strategy.job-index }}
        run: |
          set -euo pipefail
          [[ "\$RUN_ID" =~ ^[123456789][0123456789]*$ ]]
          [[ "\$RUN_ATTEMPT" =~ ^[123456789][0123456789]*$ ]]
          [[ "\$JOB_INDEX" =~ ^[0123456789]+$ ]]
          mkdir -p release-artifact-digests
          {
            printf 'run_id=%s\n' "\$RUN_ID"
            printf 'run_attempt=%s\n' "\$RUN_ATTEMPT"
            printf 'job_index=%s\n' "\$JOB_INDEX"
            printf '%s\n' '---'
            # path<TAB>sha256; relative paths under release-artifacts/
            find release-artifacts -type f -print0 \
              | sort -z \
              | while IFS= read -r -d '' path; do
                  rel="\${path#release-artifacts/}"
                  digest="\$(sha256sum -- "\$path" | cut -d' ' -f1)"
                  [[ "\$digest" =~ ^[0123456789abcdef]{64}$ ]]
                  printf '%s\t%s\n' "\$rel" "\$digest"
                done
          } >"release-artifact-digests/digests-\${JOB_INDEX}.tsv"
      - name: Upload this runner's release artifacts
        uses: ${release_upload_artifact}
        with:
          name: release-artifacts-\${{ strategy.job-index }}
          path: release-artifacts/*
          if-no-files-found: error
          retention-days: 1
      - name: Upload this runner's release artifact digests
        uses: ${release_upload_artifact}
        with:
          name: release-artifact-digests-\${{ strategy.job-index }}
          path: release-artifact-digests/*
          if-no-files-found: error
          retention-days: 1
      - name: Remove restored dependencies and build outputs
        if: always()
        shell: bash
        run: rm -rf node_modules release-artifacts release-artifact-digests
EOF
}

# The build job's gate and dependency restore follow from one generator input:
# whether approved private dependencies were acquired for it.
release_artifact_build_job_for() {
  local private_dependencies="$1" matrix="$2"
  local needs='[verify, snapshot]' restore_step=''
  local condition="always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')"
  if [ "$private_dependencies" = true ]; then
    needs='[verify, snapshot, acquire-private-dependencies]'
    condition="$condition && needs.acquire-private-dependencies.result == 'success'"
    restore_step="$(cat <<EOF
      - name: Restore exact-attempt credentialless dependencies
        uses: ${release_cache_restore}
        with:
          path: node_modules
          key: release-dependencies-\${{ github.run_id }}-\${{ github.run_attempt }}-\${{ matrix.dependency-index }}
          fail-on-cache-miss: true
EOF
)"
  fi
  release_artifact_build_job "$needs" "$condition" "$matrix" "$restore_step"
}

# The publish job of each release caller mode, generator-determined like the
# snapshot and build jobs. The contract test renders these same functions as
# its expectations and pins the job whole (YAML comments, blank lines and one
# uniform reindent aside). release-node's package-dirs input is per caller, so
# the contract test substitutes the caller's pinned selection (ADR 0099).
release_node_publish_job() {
  local ref="$1" release_node_version="$2" release_scope="$3" package_dirs_json="$4" release_assets_json="$5"
  cat <<EOF
  publish:
    name: Publish the released snapshot
    needs: [verify, snapshot]
    if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')
    uses: verJSON/.github/.github/workflows/node-release.yml@${ref}
    permissions:
      actions: read
      contents: write
      packages: write
    with:
      version: \${{ needs.verify.outputs.version }}
      prefix: \${{ inputs.prefix }}
      contract-ref: ${ref}
      # Legacy compatibility input; all Node release jobs use fresh ubuntu-24.04 runners.
      runner: \${{ ${release_runner_expr} }}
      # Keep this byte-coupled input Renovate-inert for the same reason as the
      # setup-node input in verify (#700).
      node-version: \${{ '${release_node_version}' }}
      scope: '${release_scope}'
      package-dirs: '${package_dirs_json}'
      release-assets: '${release_assets_json}'
    secrets:
      NODE_AUTH_TOKEN: \${{ secrets.NODE_AUTH_TOKEN }}
EOF
}

release_artifact_publish_job() {
  cat <<EOF
  publish:
    name: Publish the released snapshot
    needs: [verify, snapshot, build]
    if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped') && needs.build.result == 'success'
    runs-on: \${{ fromJSON(${release_runner_expr}) }}
    timeout-minutes: 15
    permissions:
      contents: write
    steps:
      - uses: ${release_checkout}
        with:
          ref: \${{ needs.verify.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
      - name: Verify the checked-out tag and immutable release note
        env:
          VERSION: \${{ needs.verify.outputs.version }}
        run: |
          test "\$(git describe --tags --exact-match HEAD)" = "\$VERSION"
          test -f "CHANGELOG/\$VERSION.md"
      - name: Download every runner's release artifacts
        uses: ${release_download_artifact}
        with:
          pattern: release-artifacts-*
          path: release-artifacts
          merge-multiple: true
      - name: Download every runner's release artifact digests
        uses: ${release_download_artifact}
        with:
          pattern: release-artifact-digests-*
          path: release-artifact-digests
          merge-multiple: true
      - name: Re-verify each downloaded artifact against the build digests
        env:
          RUN_ID: \${{ github.run_id }}
          RUN_ATTEMPT: \${{ github.run_attempt }}
        run: |
          set -euo pipefail
          [[ "\$RUN_ID" =~ ^[123456789][0123456789]*$ ]]
          [[ "\$RUN_ATTEMPT" =~ ^[123456789][0123456789]*$ ]]
          [ -n "\$(find release-artifacts -type f -print -quit)" ] \\
            || { echo "::error::no release artifacts were produced by the build matrix"; exit 1; }
          [ -n "\$(find release-artifact-digests -type f -name 'digests-*.tsv' -print -quit)" ] \\
            || { echo "::error::no build-leg digest manifests were downloaded"; exit 1; }
          expected="\$(mktemp)"
          trap 'rm -f -- "\$expected"' EXIT
          : >"\$expected"
          for manifest in release-artifact-digests/digests-*.tsv; do
            [ -f "\$manifest" ] || continue
            header="\$(sed -n '1,3p' "\$manifest")"
            printf '%s\n' "\$header" | grep -qxF "run_id=\$RUN_ID" \\
              || { echo "::error::digest manifest \$manifest is not bound to run \$RUN_ID"; exit 1; }
            printf '%s\n' "\$header" | grep -qxF "run_attempt=\$RUN_ATTEMPT" \\
              || { echo "::error::digest manifest \$manifest is not bound to attempt \$RUN_ATTEMPT"; exit 1; }
            printf '%s\n' "\$header" | grep -qE '^job_index=[0123456789]+$' \\
              || { echo "::error::digest manifest \$manifest lacks a numeric job_index"; exit 1; }
            # Body after the --- separator.
            awk 'found { print } /^---$/ { found=1 }' "\$manifest" >>"\$expected"
          done
          [ -s "\$expected" ] \\
            || { echo "::error::build-leg digest manifests carried no artifact digests"; exit 1; }
          while IFS=\$'\t' read -r rel want; do
            [ -n "\$rel" ] && [ -n "\$want" ] \\
              || { echo "::error::digest manifest row is malformed"; exit 1; }
            [[ "\$want" =~ ^[0123456789abcdef]{64}$ ]] \\
              || { echo "::error::digest for \$rel is not a 64-hex SHA-256"; exit 1; }
            path="release-artifacts/\$rel"
            [ -f "\$path" ] \\
              || { echo "::error::build recorded digest for missing artifact \$rel"; exit 1; }
            got="\$(sha256sum -- "\$path" | cut -d' ' -f1)"
            [ "\$got" = "\$want" ] \\
              || { echo "::error::artifact \$rel digest mismatch: expected \$want got \$got"; exit 1; }
          done <"\$expected"
          # Every downloaded file must appear in the digest inventory.
          while IFS= read -r -d '' path; do
            rel="\${path#release-artifacts/}"
            grep -qxF "\$rel" <(cut -f1 "\$expected") \\
              || { echo "::error::downloaded artifact \$rel has no build-leg digest"; exit 1; }
          done < <(find release-artifacts -type f -print0 | sort -z)
      - name: Publish the snapshot release and artifacts
        env:
          GH_TOKEN: \${{ secrets.GITHUB_TOKEN }}
          VERSION: \${{ needs.verify.outputs.version }}
        run: |
          # RESTART_SAFE_GH_RELEASE_BEGIN
          snapshot="CHANGELOG/\$VERSION.md"
          notes="\$snapshot"
          notes_limit=125000
          if [ "\$(wc -c <"\$snapshot")" -gt "\$notes_limit" ]; then
            temp_root="\${RUNNER_TEMP:-/tmp}"
            notes="\$(mktemp "\$temp_root/release-notes.XXXXXX")"
            cleanup_release_notes() { rm -f -- "\$notes"; }
            trap cleanup_release_notes EXIT
            head -c 120000 "\$snapshot" | sed '\$d' >"\$notes"
            {
              printf "\n\n---\n\n"
              printf "_These notes were truncated at GitHub's 125,000-character limit. "
              printf "The complete and immutable snapshot for this release is "
              printf "[\\\`%s\\\`](%s/%s/blob/%s/%s)._\n" \\
                "\$snapshot" "\$GITHUB_SERVER_URL" "\$GITHUB_REPOSITORY" "\$VERSION" "\$snapshot"
            } >>"\$notes"
            [ "\$(wc -c <"\$notes")" -le "\$notes_limit" ] \\
              || { echo "::error::Bounded GitHub Release notes exceed \$notes_limit bytes."; exit 1; }
            echo "::notice::Release notes were truncated by bytes; the full immutable snapshot is \$snapshot."
          fi
          existing_tag="\$(gh release view "\$VERSION" --json tagName --jq .tagName 2>/dev/null || true)"
          if [ -n "\$existing_tag" ]; then
            [ "\$existing_tag" = "\$VERSION" ] \\
              || { echo "::error::GitHub Release lookup returned unexpected tag '\$existing_tag'."; exit 1; }
            gh release edit "\$VERSION" --notes-file "\$notes"
          else
            gh release create "\$VERSION" --verify-tag --notes-file "\$notes"
          fi
          gh release upload "\$VERSION" release-artifacts/* --clobber
          # RESTART_SAFE_GH_RELEASE_END
EOF
}

snapshot_completion_binding_step() {
  local phase="$1" version='${{ needs.verify.outputs.version }}' condition=""
  if [ "$phase" = preflight ]; then
    version='${{ steps.release-version.outputs.version }}'
    condition="        if: steps.release-version.outputs.selected == 'true'"
  fi
  cat <<EOF
      - name: Bind the release to the authenticated gateway completion
${condition:+${condition}
}        env:
          VERSION: ${version}
          TAG_OBJECT: \${{ needs.policy-${phase}.outputs.tag_object }}
          SNAPSHOT_COMMIT: \${{ needs.policy-${phase}.outputs.snapshot_commit }}
          COMPLETION_EXPIRES: \${{ needs.policy-${phase}.outputs.completion_expires }}
EOF
  cat <<'EOF'
        run: |
          test -n "$TAG_OBJECT"
          test -n "$SNAPSHOT_COMMIT"
          test "$(git rev-parse --verify "refs/tags/$VERSION")" = "$TAG_OBJECT"
          test "$(git rev-parse --verify HEAD)" = "$SNAPSHOT_COMMIT"
          test "$(date +%s)" -lt "$COMPLETION_EXPIRES"
EOF
}

snapshot_release_policy_job() {
  local dependencies="" completion="" version='${{ inputs.version }}'
  if [ "$2" = publish ]; then
    dependencies="$(cat <<'EOF'
    needs: [verify, snapshot]
    if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || (needs.snapshot.result == 'skipped' && needs.verify.outputs.snapshot-exists == 'true'))
EOF
)"
    version='${{ needs.verify.outputs.version }}'
  fi
  if [ "$require_downstream_completion" = true ]; then
    completion="$(cat <<EOF
      require_completion: true
      gateway_completion: \${{ inputs.gateway_completion }}
      release_version: ${version}
EOF
)"
  fi
  cat <<EOF
  policy-${2}:
${dependencies:+${dependencies}
}    uses: verJSON/.github/.github/workflows/snapshot-release-policy.yml@${1}
    permissions:
      id-token: write
    with:
      contract_ref: ${1}
      phase: ${2}${completion:+
${completion}}
EOF
}

snapshot_policy_attempt_step() {
  cat <<EOF
      - name: Require snapshot policy from this attempt
        if: needs.policy-${1}.outputs.checked_attempt != github.run_attempt
        run: |
          echo '::error::Snapshot policy must be checked again. Re-run all jobs or dispatch a new release.'
          exit 1
EOF
}

release_snapshot_publish_job() {
  local completion="" checkout_ref="" write_env="" write_deadline="" policy_attempt
  policy_attempt="$(snapshot_policy_attempt_step publish)" || return
  if [ "$require_downstream_completion" = true ]; then
    completion="$(snapshot_completion_binding_step publish)"
    checkout_ref=refs/tags/
    write_env='          COMPLETION_EXPIRES: ${{ needs.policy-publish.outputs.completion_expires }}'
    write_deadline='            test "$(date +%s)" -lt "$COMPLETION_EXPIRES" || { echo "::error::Gateway completion expired before the GitHub Release write."; exit 1; }'
  fi
  cat <<EOF
  publish:
    name: Publish the released snapshot
    needs: [verify, snapshot, policy-publish]
    if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || (needs.snapshot.result == 'skipped' && needs.verify.outputs.snapshot-exists == 'true')) && needs.policy-publish.result == 'success'
    runs-on: \${{ fromJSON(${release_runner_expr}) }}
    timeout-minutes: 15
    permissions:
      contents: write
    steps:
${policy_attempt}
      - uses: ${release_checkout}
        with:
          ref: ${checkout_ref}\${{ needs.verify.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
      - name: Verify the checked-out tag and immutable release note
        env:
          VERSION: \${{ needs.verify.outputs.version }}
        run: |
          test "\$(git describe --tags --exact-match HEAD)" = "\$VERSION"
          test -f "CHANGELOG/\$VERSION.md"
${completion:+${completion}
}      - name: Publish the snapshot release notes
        env:
          GH_TOKEN: \${{ secrets.GITHUB_TOKEN }}
          VERSION: \${{ needs.verify.outputs.version }}
${write_env:+${write_env}
}        run: |
          # RESTART_SAFE_GH_RELEASE_BEGIN
          snapshot="CHANGELOG/\$VERSION.md"
          notes="\$snapshot"
          notes_limit=125000
          if [ "\$(wc -c <"\$snapshot")" -gt "\$notes_limit" ]; then
            temp_root="\${RUNNER_TEMP:-/tmp}"
            notes="\$(mktemp "\$temp_root/release-notes.XXXXXX")"
            cleanup_release_notes() { rm -f -- "\$notes"; }
            trap cleanup_release_notes EXIT
            head -c 120000 "\$snapshot" | sed '\$d' >"\$notes"
            {
              printf "\n\n---\n\n"
              printf "_These notes were truncated at GitHub's 125,000-character limit. "
              printf "The complete and immutable snapshot for this release is "
              printf "[\\\`%s\\\`](%s/%s/blob/%s/%s)._\n" \\
                "\$snapshot" "\$GITHUB_SERVER_URL" "\$GITHUB_REPOSITORY" "\$VERSION" "\$snapshot"
            } >>"\$notes"
            [ "\$(wc -c <"\$notes")" -le "\$notes_limit" ] \\
              || { echo "::error::Bounded GitHub Release notes exceed \$notes_limit bytes."; exit 1; }
            echo "::notice::Release notes were truncated by bytes; the full immutable snapshot is \$snapshot."
          fi
          existing_tag="\$(gh release view "\$VERSION" --json tagName --jq .tagName 2>/dev/null || true)"
          if [ -n "\$existing_tag" ]; then
            [ "\$existing_tag" = "\$VERSION" ] \\
              || { echo "::error::GitHub Release lookup returned unexpected tag '\$existing_tag'."; exit 1; }
${write_deadline:+${write_deadline}
}            gh release edit "\$VERSION" --notes-file "\$notes"
          else
${write_deadline:+${write_deadline}
}            gh release create "\$VERSION" --verify-tag --notes-file "\$notes"
          fi
          # RESTART_SAFE_GH_RELEASE_END
EOF
}

# The snapshot job's inputs to changelog-release.yml. An input value the
# generator did not write is either a forwarded credential or an unverified
# selection, so the contract test pins them as part of release_snapshot_job:
# the snapshot receives its credential only through `secrets: inherit` and the
# release-app environment (#784, ADR 0099).
release_snapshot_with() {
  local ref="$1"
  cat <<EOF
    with:
      contract_ref: ${ref}
      version: \${{ needs.verify.outputs.version }}
      fragments: \${{ inputs.fragments }}
      component: \${{ inputs.component }}
      prefix: \${{ inputs.prefix }}
      selection_digest: \${{ needs.verify.outputs.selection-digest }}
      # v3 recommends the App client ID and deprecates its legacy numeric ID.
      release_app_client_id: \${{ vars.RELEASE_APP_CLIENT_ID }}
      release_environment: release-app
      # Explicit, so both halves of one release share one pool (#465).
      runner: \${{ ${release_runner_expr} }}
EOF
}

# The package retention window, exactly as the post-publish retention jobs in
# node-release.yml and container-release.yml read it. A release verification
# hook that holds back a still-consumed version (verjson-ci#298) must protect
# against the window those jobs will actually delete against, so it reads the
# same organization variable through the same expression; a reusable workflow's
# `vars` context is the caller's, so both halves resolve one value.
# scripts/ci-gate/release-verify-retention-keep.test.py fails if either drifts.
package_retention_keep_expr="vars.CI_PACKAGE_RETENTION_KEEP || '3'"

# The audited action commits this repository pins everywhere else
# (scripts/node-workflow-pins.test.sh).
release_checkout='actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7'
release_setup_node='actions/setup-node@949feb2413d6458794dcd2491c4babbbce0c15c1 # v7'
release_upload_artifact='actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2'
release_download_artifact='actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2'
release_cache_save='actions/cache/save@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0'
release_cache_restore='actions/cache/restore@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0'

release_head_binding_step=$(cat <<'EOF'
      - name: Bind a proposer dispatch to its exact derived head
        env:
          COMPONENT: ${{ inputs.component }}
          CONTRACT_REF: __VERJSON_CONTRACT_REF__
          DEFAULT_BRANCH: ${{ github.event.repository.default_branch }}
          EXPECTED_HEAD: ${{ inputs.expected_head }}
          FRAGMENTS: ${{ inputs.fragments }}
          INPUT_VERSION: ${{ inputs.version }}
          PREFIX: ${{ inputs.prefix }}
          SELECTOR_DIGEST: ${{ inputs.selector_digest }}
        run: |
          # A blank version is derived from the dispatched tree, so the operator
          # must state that exact commit (#1939); an explicit version keeps the
          # proposer receipt both-or-neither.
          if [ -z "$INPUT_VERSION" ]; then
            if [[ ! "$EXPECTED_HEAD" =~ ^[0123456789abcdef]{40}$ ]]; then
              preview_script="$(cat <<'PREVIEW_SCRIPT'
              set -euo pipefail
              preview_dir="$(mktemp -d)"
              trap 'rm -rf -- "$preview_dir"' EXIT
              repo_root="$(git rev-parse --show-toplevel)"
              current_sha="$(git -C "$repo_root" rev-parse HEAD)"
              if [ "$current_sha" != "$1" ]; then
                printf 'Preview requires a full local checkout at %s; current checkout is %s.\n' "$1" "$current_sha" >&2
                exit 2
              fi
              if [ "$(git -C "$repo_root" rev-parse --is-shallow-repository)" = true ]; then
                echo "Preview requires complete history so prior release tags are available." >&2
                exit 2
              fi
              if [ -n "$(git -C "$repo_root" status --porcelain --untracked-files=all)" ]; then
                echo "Preview requires a clean checkout of the dispatched commit." >&2
                exit 2
              fi
              gh api "repos/VerJSON/.github/contents/scripts/changelog.py?ref=$2" --jq .content |
                python3 -I -c 'import base64,sys; sys.stdout.buffer.write(base64.b64decode(sys.stdin.buffer.read()))' \
                  >"$preview_dir/changelog.py"
              shift 2
              python3 -I "$preview_dir/changelog.py" release-plan \
                --repo-root "$repo_root" "$@"
          PREVIEW_SCRIPT
              )"
              preview_args=(bash -euo pipefail -c "$preview_script" _ "$GITHUB_SHA" "$CONTRACT_REF" --prefix "$PREFIX" --version "$INPUT_VERSION")
              [ -z "$COMPONENT" ] || preview_args+=(--component "$COMPONENT")
              while IFS= read -r fragment; do
                [ -z "$fragment" ] || preview_args+=(--fragment "$fragment")
              done <<<"$FRAGMENTS"
              printf -v preview_command '%q ' "${preview_args[@]}"
              workflow_file="${GITHUB_WORKFLOW_REF#*/.github/workflows/}"
              workflow_file="${workflow_file%@*}"
              dispatch_args=(
                gh workflow run "$workflow_file"
                --repo "$GITHUB_REPOSITORY"
                --ref "$DEFAULT_BRANCH"
                -f "version=$INPUT_VERSION"
                -f "prefix=$PREFIX"
                -f "component=$COMPONENT"
                -f "fragments=$FRAGMENTS"
                -f "selector_digest=$SELECTOR_DIGEST"
                -f "expected_head=$GITHUB_SHA"
              )
              printf -v dispatch_command '%q ' "${dispatch_args[@]}"
              echo "::error title=Release head required::Blank-version release dispatched at commit $GITHUB_SHA needs expected_head set to that exact default-branch SHA."
              printf 'Preview locally (full, clean checkout at the dispatched SHA required): %s\n' "$preview_command"
              printf 'Re-dispatch from %s: %s\n' "$DEFAULT_BRANCH" "$dispatch_command"
              exit 1
            fi
            if [ -n "$SELECTOR_DIGEST" ] && [[ ! "$SELECTOR_DIGEST" =~ ^[0123456789abcdef]{64}$ ]]; then
              echo "::error::selector_digest must be empty or a canonical lowercase 64-hex digest."
              exit 1
            fi
          elif [ -z "$EXPECTED_HEAD" ] && [ -z "$SELECTOR_DIGEST" ]; then
            echo "Explicit-version dispatch has no proposer receipt to bind."
            exit 0
          elif [[ ! "$EXPECTED_HEAD" =~ ^[0123456789abcdef]{40}$ ]] ||
            [[ ! "$SELECTOR_DIGEST" =~ ^[0123456789abcdef]{64}$ ]]; then
            echo "::error::expected_head and selector_digest must either both be empty or both be canonical lowercase digests."
            exit 1
          fi
          if [ "$GITHUB_SHA" != "$EXPECTED_HEAD" ]; then
            echo "::error::The default branch moved from stated head $EXPECTED_HEAD to dispatch head $GITHUB_SHA. Derive the release again at the current head; this run will not verify, snapshot, or publish."
            exit 1
          fi
          echo "Dispatch is bound to head $EXPECTED_HEAD and selector ${SELECTOR_DIGEST:-none}."
EOF
)

release_head_binding_step="${release_head_binding_step//__VERJSON_CONTRACT_REF__/$ref}"

release_plan_step=$(cat <<'EOF'
      - name: Resolve the release selection and version
        id: release-version
        env:
          COMPONENT: ${{ inputs.component }}
          EXPECTED_SELECTOR_DIGEST: ${{ inputs.selector_digest }}
          FRAGMENTS: ${{ inputs.fragments }}
          INPUT_VERSION: ${{ inputs.version }}
          PREFIX: ${{ inputs.prefix }}
        run: |
          set -euo pipefail
          args=(release-plan --repo-root "$GITHUB_WORKSPACE" --prefix "$PREFIX" --version "$INPUT_VERSION")
          [ -z "$COMPONENT" ] || args+=(--component "$COMPONENT")
          while IFS= read -r fragment; do
            [ -z "$fragment" ] || args+=(--fragment "$fragment")
          done <<<"$FRAGMENTS"
          plan_file="$RUNNER_TEMP/verjson-release-plan.json"
          python3 -I .changelog-contract/scripts/changelog.py "${args[@]}" >"$plan_file"
          actual_selector_digest="$(python3 -I - "$plan_file" <<'PY'
          import json
          import sys

          with open(sys.argv[1], encoding="utf-8") as plan_file:
              print(json.load(plan_file).get("selection_digest") or "")
          PY
          )"
          if [ -n "$EXPECTED_SELECTOR_DIGEST" ] &&
            [ "$actual_selector_digest" != "$EXPECTED_SELECTOR_DIGEST" ]; then
            echo "::error::Selected fragments resolve to $actual_selector_digest, not proposer receipt $EXPECTED_SELECTOR_DIGEST."
            exit 1
          fi
          python3 -I - "$plan_file" "$GITHUB_OUTPUT" "$GITHUB_STEP_SUMMARY" "$GITHUB_SHA" <<'PY'
          import json
          import sys
          from pathlib import Path

          plan_path, output_path, summary_path, source_sha = sys.argv[1:]
          plan = json.loads(Path(plan_path).read_text(encoding="utf-8"))
          selected = bool(plan["selected"])
          version = str(plan["version"] or "") if selected else ""
          prefix = str(plan["prefix"])
          package_version = version[len(prefix):] if version else ""

          with open(output_path, "a", encoding="utf-8") as output:
              for name, value in {
                  "selected": "true" if selected else "false",
                  "version": version,
                  "package-version": package_version,
                  "selection-digest": plan.get("selection_digest") or "",
              }.items():
                  output.write(f"{name}={value}\n")

          summary = [
              "## Release resolution",
              "",
              f"- Component stream: `{plan['component'] or 'unscoped'}`",
              f"- Source commit: `{source_sha}`",
          ]
          if not selected:
              summary.append("No unreleased fragments are selected; no release, tag, snapshot, or publication will occur.")
          else:
              previous = plan.get("previous_release") or "none (bootstrap)"
              summary.extend(
                  [
                      f"- Resolved version: `{version}`",
                      f"- Previous release: `{previous}`",
                      f"- Bump rationale: {plan['bump_rationale']}",
                      f"- Selection digest: `{plan['selection_digest']}`",
                      "- Selected fragments:",
                  ]
              )
              summary.extend(f"  - `{name}`" for name in plan["fragments"])
              summary.extend(["", "### Assembled release notes", "", plan["preview"].rstrip(), ""])
          with open(summary_path, "a", encoding="utf-8") as summary_file:
              summary_file.write("\n".join(summary) + "\n")
          PY
EOF
)

# The verify job's dependency installation, one emitter for every release mode.
# The package token reaches only `npm cache add` for the exact locked GitHub
# Packages downloads, through the contract's scripts/npm-private-acquisition.sh,
# which node-release.yml runs too. `npm ci --ignore-scripts` is not a credential
# boundary: npm 10 runs `prepare` for linked and directory dependencies, and npm
# 10 and 11 prepare a git dependency through a child `npm install` that inherits
# the token and reads the dependency's own .npmrc (ADR 0220, 2026-10-18).
emit_verify_dependency_steps() {
  local condition="$1"
  cat <<EOF
      # The acquisition contract is checked out after any resumed-snapshot
      # checkout has cleaned the workspace, and removed before any other step.
      # actions/checkout follows a committed symlink at its path and empties the
      # target, so the release tree may not carry that path at all.
      - name: Refuse a repository-controlled dependency acquisition contract path
        if: ${condition}
        run: |
          if [ -e .verjson-npm-acquisition-contract ] || [ -L .verjson-npm-acquisition-contract ]; then echo "::error::.verjson-npm-acquisition-contract is reserved for the canonical dependency acquisition contract"; exit 1; fi
      - name: Check out the canonical dependency acquisition contract
        if: ${condition}
        uses: ${release_checkout}
        with:
          repository: verJSON/.github
          ref: ${ref}
          path: .verjson-npm-acquisition-contract
          persist-credentials: false
      - name: Acquire private registry packages with credentials
        if: ${condition}
        run: |
          workspace_root="\$(git rev-parse --show-toplevel)"
          if [ -e "\$workspace_root/.npmrc" ] || [ -L "\$workspace_root/.npmrc" ]; then
            echo "::error::repository-controlled .npmrc is not allowed during credentialed release installation"
            exit 1
          fi
          bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh
          rm -rf .verjson-npm-acquisition-contract
        env:
          # NOT GITHUB_TOKEN (#465). A repository-scoped GITHUB_TOKEN cannot read
          # a private GitHub Packages package owned by a DIFFERENT repository, so
          # an adopter with a private @verjson devDependency 401s here. Canonical
          # node-ci.yml states the same requirement for the same reason.
          NODE_AUTH_TOKEN: \${{ secrets.NODE_AUTH_TOKEN }}
          PRIVATE_PACKAGE_REGISTRY: https://npm.pkg.github.com
          npm_config_cache: \${{ runner.temp }}/verjson-npm-cache
      - name: Install dependencies without credentials
        if: ${condition}
        run: npm ci --ignore-scripts --prefer-offline
        env:
          NODE_AUTH_TOKEN: ''
          npm_config_cache: \${{ runner.temp }}/verjson-npm-cache
      - name: Run dependency lifecycle scripts without credentials
        if: ${condition}
        run: npm rebuild
        env:
          NODE_AUTH_TOKEN: ''
EOF
}


# ADR 0291: optional exact-head CI trust. Empty by default so existing digests
# stay stable; --require-ci-context fills these before each release emitter.
release_ci_permission_lines() {
  if [ "${#release_require_ci_contexts[@]}" -eq 0 ]; then
    printf '%s\n' '  contents: read'
  else
    printf '%s\n' '  contents: read' '  checks: read'
  fi
}

release_ci_verify_permission_lines() {
  if [ "${#release_require_ci_contexts[@]}" -eq 0 ]; then
    printf '%s\n' '      contents: read'
  else
    printf '%s\n' '      contents: read' '      checks: read'
  fi
}

emit_release_ci_assert_step() {
  if [ "${#release_require_ci_contexts[@]}" -eq 0 ]; then
    return 0
  fi
  local contexts_csv=''
  local context
  for context in "${release_require_ci_contexts[@]}"; do
    contexts_csv+="${contexts_csv:+,}$context"
  done
  cat <<EOF
      - name: Assert required CI on the release head
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        env:
          GH_TOKEN: \${{ github.token }}
          GITHUB_REPOSITORY: \${{ github.repository }}
          GITHUB_SHA: \${{ github.sha }}
          RELEASE_REQUIRED_CI_CONTEXTS: ${contexts_csv}
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          IFS=, read -r -a contexts <<< "\$RELEASE_REQUIRED_CI_CONTEXTS"
          if [ "\${#contexts[@]}" -eq 0 ] || [ -z "\${contexts[0]-}" ]; then
            echo "::error::RELEASE_REQUIRED_CI_CONTEXTS is empty"
            exit 1
          fi
          if [ ! -f .changelog-contract/scripts/assert-release-head-ci.sh ]; then
            echo "::error::selection contract is missing scripts/assert-release-head-ci.sh; regenerate against a contract revision that includes ADR 0291."
            exit 1
          fi
          chmod +x .changelog-contract/scripts/assert-release-head-ci.sh
          .changelog-contract/scripts/assert-release-head-ci.sh \\
            "\$GITHUB_REPOSITORY" "\$GITHUB_SHA" "\${contexts[@]}"
          unset GH_TOKEN GITHUB_TOKEN
EOF
}

emit_release_node() {
  local generation_command
  generation_command="$(generation_command)"
  local package_dirs_json="$selected_package_dirs_json"
  local package_dirs_shell=''
  local release_assets_json='[' release_asset_sep=''
  for release_asset in "${release_assets[@]}"; do
    release_assets_json="$release_assets_json$release_asset_sep\"$release_asset\""
    release_asset_sep=,
  done
  release_assets_json="$release_assets_json]"
  printf -v package_dirs_shell '%q ' "${release_package_dirs[@]}"
  package_dirs_shell="${package_dirs_shell% }"
  # Computed before the here-document: a command substitution inside one
  # cannot fail the generator, and a caller rendered from a failed one is
  # truncated in silence.
  local verify_dependency_steps snapshot_job
  verify_dependency_steps="$(emit_verify_dependency_steps "steps.release-version.outputs.selected == 'true'")" || return
  snapshot_job="$(release_snapshot_job "$ref")" || return
  local publish_job
  publish_job="$(release_node_publish_job "$ref" "$release_node_version" "$release_scope" "$package_dirs_json" "$release_assets_json")" || return
  local release_workflow_permissions release_verify_permissions release_ci_assert_step
  release_workflow_permissions="$(release_ci_permission_lines)"
  release_verify_permissions="$(release_ci_verify_permission_lines)"
  # $(...) strips trailing newlines; preserve them so the next YAML key stays on its own line.
  release_ci_assert_step="$(emit_release_ci_assert_step; printf x)"
  release_ci_assert_step="${release_ci_assert_step%x}"
  cat <<EOF
name: Release
run-name: Release \${{ inputs.version || 'auto' }} \${{ inputs.selector_digest || 'manual' }}

concurrency:
  group: release-\${{ github.repository }}
  cancel-in-progress: false

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. Regenerate it whenever the pinned contract commit moves,
# together with .github/workflows/changelog.yml, scripts/render-next.sh and
# scripts/changelog-contract.test.sh. A partial regeneration is the divergence
# the generator exists to prevent.
#
# WHY THE JOB ORDER IS THE POINT OF THIS FILE (verJSON/.github #463, #464, #465)
#
# \`snapshot\` calls changelog-release.yml, which consumes the NEXT/ fragments,
# writes an immutable CHANGELOG/<version>.md, commits, tags, and pushes all of it
# to the default branch in ONE atomic push. Nothing after that push can be undone
# by re-running: the same version is refused because the tag exists, and a higher
# version is refused with "release selected no fragments" because NEXT/ was
# already consumed. Recovery is manual surgery on a ruleset-protected branch.
#
# So every check that can say "no" runs in \`verify\`, which \`snapshot\` declares in
# \`needs:\` — dispatched-from-the-default-branch, version format, tag absence, and
# the repository's full suite.
#
# \`verify\` checks out \`github.sha\` — the dispatch commit — and
# changelog-release.yml checks out that same commit instead of re-resolving the
# branch name at snapshot time. Both halves must pin it: pinning only one leaves
# the window in which anything merged mid-run is tagged without ever being
# verified. Because the snapshot is taken from the dispatch commit, its final
# --atomic push is non-fast-forward if the default branch has moved since, so a
# concurrent merge fails the release with no tag pushed and every NEXT/ fragment
# still unconsumed — re-dispatch from the new head.
#
# What \`verify\` cannot check is the snapshot commit itself: it does not exist
# yet. Verifying the dispatch commit stands in for it because of what that commit
# contains — a clean-checkout run of the pinned scripts/changelog.py release
# produces a commit whose diff is exactly CHANGELOG.md, CHANGELOG/<version>.md
# and the consumed NEXT/ fragments, touching no source, no config and no
# dependency. So the tree \`publish\` builds from the tag is byte-for-byte the tree
# \`verify\` proved, minus the changelog.
#
# HOW TO CONFIGURE THE SUITE WITHOUT EDITING THIS FILE
#
# If your suite is not \`npm test\`, commit an executable \`scripts/release-verify.sh\`
# and \`verify\` runs it instead of the default Node sequence. The escape hatch is a
# separate file you own precisely so that no adopter has to edit a generated
# artifact — an artifact adopters must edit is the defect this generator removes,
# not a compromise it makes.
#
# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship.
#
# The operator explicitly dispatches publication. A blank version is derived
# by the canonical release plan from selected fragments on this exact source
# commit; no push trigger infers a version from commit subjects.
# An explicit version is validated against the same release plan.

on:
  workflow_dispatch:
    inputs:
      version:
        description: Optional exact SemVer tag; blank derives the next version and requires expected_head
        required: false
        type: string
        default: ''
      prefix:
        description: Exact version namespace prefix; independent from component
        required: false
        type: string
        default: ${release_default_prefix_yaml}
      expected_head:
        description: Required when version is blank; exact default-branch commit you previewed (40 lowercase hex)
        required: false
        type: string
        default: ''
      selector_digest:
        description: Canonical selection digest; optional for a blank version, otherwise paired with expected_head
        required: false
        type: string
        default: ''
      fragments:
        description: Newline-separated NEXT fragment filenames; empty selects the requested component stream
        required: false
        type: string
        default: ''
      component:
        description: Optional component stream; empty selects only unscoped fragments
        required: false
        type: string
        default: ${release_default_component_yaml}

permissions:
${release_workflow_permissions}

jobs:
  verify:
    name: Verify the tree the snapshot will tag
    runs-on: \${{ fromJSON(${release_runner_expr}) }}
    timeout-minutes: 30
    permissions:
${release_verify_permissions}
    outputs:
      selected: \${{ steps.release-version.outputs.selected }}
      version: \${{ steps.release-version.outputs.version }}
      selection-digest: \${{ steps.release-version.outputs.selection-digest }}
      snapshot-exists: \${{ steps.release-state.outputs.snapshot-exists }}
    steps:
      - name: Prepare job-scoped changelog tool cache
        run: echo "VERJSON_CHANGELOG_TOOL_CACHE=\$RUNNER_TEMP/verjson-changelog-tools" >> "\$GITHUB_ENV"
      # changelog-release.yml carries this guard too, but there it fires inside
      # \`snapshot\` — after \`verify\` has already spent a full suite run on a ref
      # whose tree will never be tagged. It is asserted here first because
      # verifying any ref other than the default branch proves nothing about the
      # content the snapshot takes (#466).
      - name: Release only from the default branch
        env:
          DISPATCH_REF: \${{ github.ref }}
          DEFAULT_BRANCH: \${{ github.event.repository.default_branch }}
        run: |
          if [ "\$DISPATCH_REF" != "refs/heads/\$DEFAULT_BRANCH" ]; then
            echo "::error::A release must be dispatched from \$DEFAULT_BRANCH, but this run was dispatched from '\$DISPATCH_REF'. The snapshot is always taken from \$DEFAULT_BRANCH, so verifying any other ref proves nothing about the tree that would be tagged."
            exit 1
          fi
          echo "Dispatched from \$DEFAULT_BRANCH; verifying its head."
${release_head_binding_step}
      - name: Check out the tree that will be released
        uses: ${release_checkout}
        with:
          # github.sha is the default branch head at dispatch time, and
          # changelog-release.yml checks out that same commit rather than
          # re-resolving the branch name at snapshot time — so the tree verified
          # here is the tree that gets tagged, even if something merges to the
          # default branch while this job is running. Both halves must agree:
          # pinning only one of them reintroduces the window (#463, #464).
          ref: \${{ github.sha }}
          fetch-depth: 0
          persist-credentials: false
      # actions/checkout follows a link at its path and empties the target, and
      # this job later holds the package token, so the release tree may not
      # carry the selection contract's checkout path (ADR 0220, 2026-10-18).
      - name: Refuse a repository-controlled selection contract path
        run: |
          if [ -e .changelog-contract ] || [ -L .changelog-contract ]; then echo "::error::.changelog-contract is reserved for the canonical selection contract"; exit 1; fi
      - name: Check out the canonical selection contract
        uses: ${release_checkout}
        with:
          repository: verJSON/.github
          ref: ${ref}
          path: .changelog-contract
          persist-credentials: false
${release_plan_step}
      - name: Resolve restart-safe release state
        id: release-state
        if: steps.release-version.outputs.selected == 'true'
        # The step clears shell startup, loader, and Git settings that could alter this lookup.
        # Run Git with env -i and send its auth header over stdin; do not export it.
        env:
          VERSION: \${{ steps.release-version.outputs.version }}
          GITHUB_TOKEN: \${{ github.token }}
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          git_auth_header="\$(builtin printf 'x-access-token:%s' "\$GITHUB_TOKEN" | GITHUB_TOKEN='' /usr/bin/base64 | GITHUB_TOKEN='' /usr/bin/tr -d '\n')"
          export -n git_auth_header
          unset GITHUB_TOKEN
          git_with_release_token() {
          # shellcheck disable=SC2016 # This literal is executed by the isolated child Bash.
          builtin printf '%s\n' "\$git_auth_header" | /usr/bin/env -i /bin/bash --noprofile --norc -c '
          IFS= read -r git_auth_header
          GIT_CONFIG_VALUE_0="AUTHORIZATION: basic \$git_auth_header"
          export GIT_CONFIG_COUNT=1
          export GIT_CONFIG_KEY_0=http.https://github.com/.extraheader
          export GIT_CONFIG_GLOBAL=/dev/null
          export GIT_CONFIG_SYSTEM=/dev/null
          export GIT_CONFIG_PARAMETERS=''
          export GIT_CONFIG_VALUE_0
          exec /usr/bin/git "\$@"
          ' release-state-git "\$@"
          }
          if git_with_release_token ls-remote --exit-code --tags origin "refs/tags/\$VERSION" >/dev/null; then
            release_tag_lookup_status=0
          else
            release_tag_lookup_status=\$?
          fi
          if [ "\$release_tag_lookup_status" -eq 0 ]; then
            git_with_release_token fetch --force origin "refs/tags/\$VERSION:refs/tags/\$VERSION"
            if [ ! -f "CHANGELOG/\$VERSION.md" ] ||
              ! /usr/bin/git cat-file -e "\$VERSION:CHANGELOG/\$VERSION.md" ||
              ! /usr/bin/git merge-base --is-ancestor "\$VERSION" HEAD ||
              ! /usr/bin/git diff --quiet "\$VERSION" HEAD -- "CHANGELOG/\$VERSION.md"; then
              echo "::error::Tag \$VERSION exists but is not the immutable release snapshot reachable from this default-branch head. Refusing to resume a conflicting release."
              exit 1
            fi
            echo "snapshot-exists=true" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION already has its immutable snapshot; verifying current release inputs before resuming publication."
          elif [ -e "CHANGELOG/\$VERSION.md" ]; then
            echo "::error::CHANGELOG/\$VERSION.md already exists, and a released snapshot is immutable (ADR 0059). Cut the next version instead."
            exit 1
          elif [ "\$release_tag_lookup_status" -ne 2 ]; then
            echo "::error::Unable to resolve remote release tag state (git ls-remote exited \$release_tag_lookup_status)." >&2
            exit "\$release_tag_lookup_status"
          else
            echo "snapshot-exists=false" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION is unused."
          fi
      - name: Check out the existing snapshot for resumed verification
        if: steps.release-version.outputs.selected == 'true' && steps.release-state.outputs.snapshot-exists == 'true'
        uses: ${release_checkout}
        with:
          ref: \${{ steps.release-version.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
      - uses: ${release_setup_node}
        if: steps.release-version.outputs.selected == 'true'
        with:
          # Keep the literal inside an expression so Renovate's uses-with
          # extractor leaves it alone while setup-node receives the same value.
          node-version: \${{ '${release_node_version}' }}
          registry-url: https://npm.pkg.github.com
          scope: '${release_scope}'
          package-manager-cache: false
      - name: Capture trusted release verification runtime
        id: release-verification-runtime
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        run: |
          /usr/bin/python3 -I - <<'PY'
          import os

          path = os.environ["PATH"]
          cache = os.environ["VERJSON_CHANGELOG_TOOL_CACHE"]
          expected_cache = os.path.join(
              os.environ["RUNNER_TEMP"], "verjson-changelog-tools"
          )
          if chr(10) in path or chr(13) in path:
              raise SystemExit("release verification PATH must be a single line")
          if cache != expected_cache or chr(10) in cache or chr(13) in cache:
              raise SystemExit("release verification cache must be job-scoped")
          with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
              output.write("path=" + path + chr(10))
              output.write("cache=" + cache + chr(10))
          PY
      # \`publish\` delegates to node-release.yml, which runs npm publish — but it
      # only ever runs AFTER \`snapshot\` has consumed NEXT/, written the immutable
      # CHANGELOG/<version>.md, committed, tagged and pushed. A package npm can
      # never publish therefore fails over a release that already completed and
      # cannot be re-cut, so the refusal is asserted here, while it is still a
      # no-op (#1206).
      - name: Refuse a package this release can never publish
        if: steps.release-version.outputs.selected == 'true'
        run: |
          package_dirs=(${package_dirs_shell})
          for package_dir in "\${package_dirs[@]}"; do
            # A directory with no package.json publishes nothing, and the
            # install and version-stamping steps below fail on it regardless.
            [ -f "\$package_dir/package.json" ] || continue
            is_private="\$(node -p 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).private === true' "\$package_dir/package.json")"
            if [ "\$is_private" = true ]; then
              echo "::error::package.json in '\$package_dir' is marked \"private\": true, so npm publish can never succeed and this release would fail after its snapshot is already tagged. To publish nothing from the release workflow, regenerate this caller as scripts/gen-changelog-caller.sh release-snapshot ${ref} > .github/workflows/release.yml"
              exit 1
            fi
          done
${verify_dependency_steps}
      - name: Prepare release package metadata
        if: steps.release-version.outputs.selected == 'true'
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [ -e scripts/release-prepare-packages.sh ] && [ ! -x scripts/release-prepare-packages.sh ]; then
            echo "::error::scripts/release-prepare-packages.sh exists but is not executable."
            exit 1
          fi
          if [ -x scripts/release-prepare-packages.sh ]; then
            scripts/release-prepare-packages.sh "\$PACKAGE_VERSION"
          fi
      - name: Stamp the dispatched package versions
        if: steps.release-version.outputs.selected == 'true'
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [[ "\$PACKAGE_VERSION" == *+* ]]; then
            echo "::error::npm strips build metadata from package versions; release a version without build metadata."
            exit 1
          fi
          package_dirs=(${package_dirs_shell})
          for package_dir in "\${package_dirs[@]}"; do
            npm version --prefix "\$package_dir" "\$PACKAGE_VERSION" --no-git-tag-version --ignore-scripts --allow-same-version
          done
${release_ci_assert_step}
      - name: Run the release verification suite
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        env:
          NODE_AUTH_TOKEN: ''
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          RELEASE_VERIFICATION_PATH: \${{ steps.release-verification-runtime.outputs.path }}
          VERJSON_CHANGELOG_TOOL_CACHE: \${{ steps.release-verification-runtime.outputs.cache }}
          CI_PACKAGE_RETENTION_KEEP: \${{ ${package_retention_keep_expr} }}
          CI: 'true'
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          NODE_OPTIONS: ''
          NODE_PATH: ''
          npm_config_script_shell: /bin/sh
          npm_config_ignore_scripts: 'false'
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          # Selection and the optional exact-head CI assertion are complete.
          # Workspace-wide adopter tools must inspect only the release tree.
          /usr/bin/rm -rf -- .changelog-contract
          if [[ ! "\$CI_PACKAGE_RETENTION_KEEP" =~ ^(all|[123456789][0123456789]{0,2})\$ ]]; then
            echo "::error::CI_PACKAGE_RETENTION_KEEP must be an integer from 1 to 999 or 'all', got '\$CI_PACKAGE_RETENTION_KEEP'."
            exit 1
          fi
          verification_home="\$(/usr/bin/mktemp -d "\$RUNNER_TEMP/verjson-release-verification.XXXXXX")"
          trap '/usr/bin/rm -rf -- "\$verification_home"' EXIT
          umask 077
          : > "\$verification_home/npm-userconfig"
          : > "\$verification_home/npm-globalconfig"
          run_clean() {
            /usr/bin/env -i \\
              PATH="\$RELEASE_VERIFICATION_PATH" \\
              HOME="\$verification_home" \\
              CI=true \\
              GITHUB_ACTIONS="\$GITHUB_ACTIONS" \\
              GITHUB_WORKFLOW="\$GITHUB_WORKFLOW" \\
              GITHUB_JOB="\$GITHUB_JOB" \\
              GITHUB_RUN_ID="\$GITHUB_RUN_ID" \\
              GITHUB_RUN_NUMBER="\$GITHUB_RUN_NUMBER" \\
              GITHUB_REPOSITORY="\$GITHUB_REPOSITORY" \\
              GITHUB_REPOSITORY_OWNER="\$GITHUB_REPOSITORY_OWNER" \\
              GITHUB_REF="\$GITHUB_REF" \\
              GITHUB_REF_NAME="\$GITHUB_REF_NAME" \\
              GITHUB_REF_TYPE="\$GITHUB_REF_TYPE" \\
              GITHUB_SHA="\$GITHUB_SHA" \\
              GITHUB_EVENT_NAME="\$GITHUB_EVENT_NAME" \\
              GITHUB_EVENT_PATH="\$GITHUB_EVENT_PATH" \\
              GITHUB_WORKSPACE="\$GITHUB_WORKSPACE" \\
              GITHUB_STEP_SUMMARY="\$GITHUB_STEP_SUMMARY" \\
              RUNNER_OS="\$RUNNER_OS" \\
              RUNNER_ARCH="\$RUNNER_ARCH" \\
              RUNNER_TEMP="\$RUNNER_TEMP" \\
              RUNNER_TOOL_CACHE="\$RUNNER_TOOL_CACHE" \\
              PACKAGE_VERSION="\$PACKAGE_VERSION" \\
              RELEASE_VERIFICATION_PATH="\$RELEASE_VERIFICATION_PATH" \\
              VERJSON_CHANGELOG_TOOL_CACHE="\$VERJSON_CHANGELOG_TOOL_CACHE" \\
              CI_PACKAGE_RETENTION_KEEP="\$CI_PACKAGE_RETENTION_KEEP" \\
              NODE_AUTH_TOKEN='' \\
              GIT_TERMINAL_PROMPT=0 \\
              npm_config_script_shell=/bin/sh \\
              npm_config_ignore_scripts=false \\
              npm_config_userconfig="\$verification_home/npm-userconfig" \\
              npm_config_globalconfig="\$verification_home/npm-globalconfig" \\
              "\$@"
          }
          # Existence and executability are checked separately on purpose. A
          # single \`-x\` test reads a hook committed without the executable bit
          # as "no hook here" and quietly runs the Node default instead — so an
          # adopter who deliberately replaced their suite watches a green
          # release verified by the suite they replaced.
          if [ -e scripts/release-verify.sh ] && [ ! -x scripts/release-verify.sh ]; then
            echo "::error::scripts/release-verify.sh exists but is not executable, so this release would silently fall back to the default Node suite. Run: chmod +x scripts/release-verify.sh && git update-index --chmod=+x scripts/release-verify.sh"
            exit 1
          fi
          if [ -x scripts/release-verify.sh ]; then
            echo "Running this repository's scripts/release-verify.sh"
            verification_status=0
            run_clean scripts/release-verify.sh || verification_status=\$?
          else
            verification_status=0
            run_clean npm run build --if-present &&
              run_clean npm run typecheck --if-present &&
              run_clean npm run lint --if-present &&
              run_clean npm test || verification_status=\$?
          fi
          if [ "\$verification_status" -ne 0 ]; then
            echo "::error::Release verification failed against stamped dispatch version \$PACKAGE_VERSION. Check for the hardcoded-version footgun: version assertions can pass in pull requests and local runs, then fail only here; read the expected version dynamically from package.json."
            exit "\$verification_status"
          fi

${snapshot_job}

${publish_job}
EOF
}

emit_release_lane_preflight() {
  local lane_names="$1" lane_env="$2"
  cat <<EOF
      - name: Validate required OS-scoped build lanes
        if: steps.release-version.outputs.selected == 'true'
        shell: bash
        env:
          REQUIRED_BUILD_LANES: '${lane_names}'
${lane_env%$'\n'}
        run: |
          set -euo pipefail
          IFS=',' read -ra lane_names <<<"\$REQUIRED_BUILD_LANES"
          for lane_name in "\${lane_names[@]}"; do
            lane_value="\${!lane_name:-}"
            LANE_NAME="\$lane_name" LANE_VALUE="\$lane_value" node <<'NODE'
          const name = process.env.LANE_NAME;
          let value;
          try { value = JSON.parse(process.env.LANE_VALUE); } catch { throw new Error(name + ' must be a non-empty JSON runner-label array'); }
          if (!Array.isArray(value) || value.length === 0 || value.some(label => typeof label !== 'string' || !label)) throw new Error(name + ' must be a non-empty JSON runner-label array');
          const isMacOS = name.endsWith('_MACOS');
          const pinnedLabel = isMacOS ? /^macos-[0-9]+(?:-[a-z0-9]+)*$/i : /^windows-[0-9]+(?:-[a-z0-9]+)*$/i;
          if (value.some(label => label.trim() !== label || !pinnedLabel.test(label) || /(?:^|-)latest(?:-|$)/i.test(label))) {
            const laneFamily = isMacOS ? 'macOS' : 'Windows';
            throw new Error(name + ' must contain pinned ' + laneFamily + ' labels without padding or latest segments');
          }
          NODE
          done
EOF
}

emit_release_artifact() {
  local generation_command
  generation_command="$(generation_command)"
  local package_dirs_shell=''
  local build_runners_yaml='' approved_packages_csv='' private_acquisition_job='' private_dependencies=false
  local required_lane_names='' required_lane_env='' required_lane_validation_step='' runner_index=0
  for build_runner in "${release_build_runners[@]}"; do
    if [[ "$build_runner" == \$\{\{* ]]; then
      yaml_build_runner="$build_runner"
      lane_name="${build_runner#*vars.}"
      lane_name="${lane_name%%)*}"
      if [[ ",$required_lane_names," != *",$lane_name,"* ]]; then
        required_lane_names="${required_lane_names:+$required_lane_names,}$lane_name"
        required_lane_env="${required_lane_env}          $lane_name: \${{ vars.$lane_name }}
"
      fi
    else
      yaml_build_runner="'$build_runner'"
    fi
    build_runners_yaml="${build_runners_yaml}          - os: ${yaml_build_runner}
            dependency-index: ${runner_index}
"
    runner_index=$((runner_index + 1))
  done
  for approved_package in "${release_approved_internal_packages[@]}"; do
    approved_packages_csv="${approved_packages_csv:+$approved_packages_csv,}$approved_package"
  done
  printf -v package_dirs_shell '%q ' "${release_package_dirs[@]}"
  package_dirs_shell="${package_dirs_shell% }"
  if [ -n "$required_lane_names" ]; then
    required_lane_validation_step="$(emit_release_lane_preflight "$required_lane_names" "$required_lane_env")"
  fi
  if [ "${#release_approved_internal_packages[@]}" -gt 0 ]; then
    private_dependencies=true
    private_acquisition_job="$(cat <<EOF
  acquire-private-dependencies:
    name: Acquire approved private dependencies (\${{ matrix.os }})
    needs: [verify, snapshot]
    if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')
    strategy:
      fail-fast: false
      matrix:
        include:
${build_runners_yaml%$'\n'}
    runs-on: \${{ matrix.os }}
    timeout-minutes: 45
    permissions:
      contents: read
      packages: read
    steps:
      - name: Check out the tagged release tree without credentials
        uses: ${release_checkout}
        with:
          ref: \${{ needs.verify.outputs.version }}
          persist-credentials: false
      - uses: ${release_setup_node}
        with:
          node-version: '${release_node_version}'
          package-manager-cache: false
      # npm ci and the acquisition script both prefer npm-shrinkwrap.json, so the
      # lock validated here must be the only lock either one can read.
      - name: Validate the approved private dependency lock
        shell: bash
        env:
          APPROVED_INTERNAL_PACKAGES: '${approved_packages_csv}'
        run: |
          set -euo pipefail
          [ -f package-lock.json ] || { echo "::error::private release acquisition requires package-lock.json"; exit 1; }
          if [ -e npm-shrinkwrap.json ] || [ -L npm-shrinkwrap.json ]; then echo "::error::private release acquisition requires package-lock.json without npm-shrinkwrap.json"; exit 1; fi
          [ -z "\$(find . -name .npmrc -print -quit)" ] || { echo "::error::private release acquisition rejects repository-controlled npm configuration"; exit 1; }
          if [ -e .verjson-npm-acquisition-contract ] || [ -L .verjson-npm-acquisition-contract ]; then echo "::error::.verjson-npm-acquisition-contract is reserved for the canonical dependency acquisition contract"; exit 1; fi
          node <<'NODE'
          const fs = require('fs');
          const approved = new Set(process.env.APPROVED_INTERNAL_PACKAGES.split(',').filter(Boolean));
          const lock = JSON.parse(fs.readFileSync('package-lock.json', 'utf8'));
          if (![2, 3].includes(lock.lockfileVersion) || !lock.packages || Array.isArray(lock.packages)) throw new Error('private release acquisition requires package-lock lockfileVersion 2 or 3');
          const found = new Set();
          for (const [path, entry] of Object.entries(lock.packages)) {
            // Workspace members are local, never fetched, and carry no resolved URL.
            if (!path && typeof entry.resolved === 'string') throw new Error('private release acquisition rejects a resolved root lock entry');
            if (!path || (!path.includes('node_modules/') && typeof entry.resolved !== 'string')) continue;
            let host = '';
            try { host = new URL(entry.resolved).hostname.replace(/\\.+\$/, ''); } catch {}
            const installed = path.includes('node_modules/');
            const name = installed ? path.slice(path.lastIndexOf('node_modules/') + 13) : path;
            // An npm alias installs a GitHub Packages package under another name,
            // and acquisition fetches every locked GitHub Packages download, so
            // neither the install path nor the scope decides what is checked.
            if (!name.startsWith('@verjson/') && !String(entry.name ?? '').startsWith('@verjson/') && host !== 'npm.pkg.github.com') continue;
            if (!installed) throw new Error('private release acquisition rejects a private package download outside node_modules: ' + path);
            if (!approved.has(name)) throw new Error('unapproved internal dependency: ' + name);
            if (entry.name && entry.name !== name) throw new Error('internal dependency aliases unexpected package: ' + name);
            const url = new URL(entry.resolved);
            const parts = url.pathname.split('/');
            if (entry.resolved !== url.origin + url.pathname || url.protocol !== 'https:' || url.host !== 'npm.pkg.github.com' || url.username || url.password || url.search || url.hash || url.pathname.includes('\\\\') || decodeURIComponent(url.pathname) !== url.pathname || parts.length !== 6 || parts[1] !== 'download' || parts[2].toLowerCase() + '/' + parts[3] !== name || !parts[4] || !parts[5]) throw new Error('internal dependency is not pinned to its exact GitHub Packages download URL: ' + name);
            if (typeof entry.integrity !== 'string' || !/^sha512-[A-Za-z0-9+/]{86}==$/.test(entry.integrity)) throw new Error('internal dependency requires exact sha512 integrity: ' + name);
            found.add(name);
          }
          for (const name of approved) if (!found.has(name)) throw new Error('approved internal dependency absent from lock: ' + name);
          NODE
      # The token reaches only \`npm cache add\` for the exact locked GitHub
      # Packages downloads (ADR 0220, 2026-10-18): \`npm ci --ignore-scripts\`
      # still prepares git dependencies through a child \`npm install\` that
      # inherits the token and reads the dependency's own .npmrc. The tree is
      # then installed from that cache by a step that holds no credential.
      - name: Check out the canonical dependency acquisition contract
        uses: ${release_checkout}
        with:
          repository: verJSON/.github
          ref: ${ref}
          path: .verjson-npm-acquisition-contract
          persist-credentials: false
      - name: Acquire private registry packages with credentials
        shell: bash
        env:
          NODE_AUTH_TOKEN: \${{ secrets.NODE_AUTH_TOKEN }}
          PRIVATE_PACKAGE_REGISTRY: https://npm.pkg.github.com
          # The script refuses any other private download before any npm call.
          APPROVED_PRIVATE_PACKAGES: '${approved_packages_csv}'
          NPM_CONFIG_GLOBALCONFIG: \${{ runner.temp }}/release-empty-global.npmrc
          NPM_CONFIG_USERCONFIG: \${{ runner.temp }}/release-acquisition.npmrc
          npm_config_cache: \${{ runner.temp }}/verjson-npm-cache
        run: |
          set -euo pipefail
          umask 077
          [ -n "\$NODE_AUTH_TOKEN" ] || { echo "::error::private release acquisition requires NODE_AUTH_TOKEN"; exit 1; }
          : > "\$NPM_CONFIG_GLOBALCONFIG"
          printf '%s\n' 'registry=https://registry.npmjs.org/' '//npm.pkg.github.com/:_authToken=\${NODE_AUTH_TOKEN}' > "\$NPM_CONFIG_USERCONFIG"
          bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh
          rm -rf .verjson-npm-acquisition-contract
          rm -f "\$NPM_CONFIG_USERCONFIG"
      # The @verjson scope stays mapped to GitHub Packages so an unlocked
      # internal package fails closed instead of resolving from the public registry.
      - name: Install dependencies without lifecycle execution or credentials
        shell: bash
        env:
          NODE_AUTH_TOKEN: ''
          NPM_CONFIG_GLOBALCONFIG: \${{ runner.temp }}/release-empty-global.npmrc
          NPM_CONFIG_USERCONFIG: \${{ runner.temp }}/release-install.npmrc
          npm_config_cache: \${{ runner.temp }}/verjson-npm-cache
        run: |
          set -euo pipefail
          printf '%s\n' 'registry=https://registry.npmjs.org/' '@verjson:registry=https://npm.pkg.github.com/' > "\$NPM_CONFIG_USERCONFIG"
          npm ci --ignore-scripts --prefer-offline --audit=false --fund=false
          [ -d node_modules ] || { echo "::error::npm produced no dependency tree"; exit 1; }
          [ "\$(du -sk node_modules | awk '{print \$1}')" -le 2097152 ] || { echo "::error::dependency transfer exceeds 2 GiB"; exit 1; }
          rm -f "\$NPM_CONFIG_USERCONFIG" "\$NPM_CONFIG_GLOBALCONFIG"
      - name: Save exact-attempt credentialless dependencies
        uses: ${release_cache_save}
        with:
          path: node_modules
          key: release-dependencies-\${{ github.run_id }}-\${{ github.run_attempt }}-\${{ matrix.dependency-index }}
      - name: Remove acquisition state
        if: always()
        shell: bash
        run: rm -rf node_modules .verjson-npm-acquisition-contract "\$RUNNER_TEMP/release-acquisition.npmrc" "\$RUNNER_TEMP/release-install.npmrc" "\$RUNNER_TEMP/release-empty-global.npmrc" "\$RUNNER_TEMP/verjson-npm-cache"

EOF
)"
  fi
  # Computed before the here-document: a command substitution inside one
  # cannot fail the generator, and a caller rendered from a failed one is
  # truncated in silence.
  local verify_dependency_steps snapshot_job build_job
  verify_dependency_steps="$(emit_verify_dependency_steps "steps.release-version.outputs.selected == 'true'")" || return
  snapshot_job="$(release_snapshot_job "$ref")" || return
  local publish_job
  publish_job="$(release_artifact_publish_job)" || return
  build_job="$(release_artifact_build_job_for "$private_dependencies" "${build_runners_yaml%$'\n'}")" || return
  local release_workflow_permissions release_verify_permissions release_ci_assert_step
  release_workflow_permissions="$(release_ci_permission_lines)"
  release_verify_permissions="$(release_ci_verify_permission_lines)"
  # $(...) strips trailing newlines; preserve them so the next YAML key stays on its own line.
  release_ci_assert_step="$(emit_release_ci_assert_step; printf x)"
  release_ci_assert_step="${release_ci_assert_step%x}"
  cat <<EOF
name: Release
run-name: Release \${{ inputs.version || 'auto' }} \${{ inputs.selector_digest || 'manual' }}

concurrency:
  group: release-\${{ github.repository }}
  cancel-in-progress: false

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. Regenerate it whenever the pinned contract commit moves,
# together with .github/workflows/changelog.yml, scripts/render-next.sh and
# scripts/changelog-contract.test.sh. A partial regeneration is the divergence
# the generator exists to prevent.
#
# WHY THE JOB ORDER IS THE POINT OF THIS FILE (verJSON/.github #463, #464, #465, #975)
#
# \`verify\` and \`snapshot\` are byte-identical in spirit to release-node's: the
# irreversible changelog-release.yml snapshot may never be the first job to run,
# and \`verify\`/\`snapshot\` must share one runner pool (see release-node's header
# for the full rationale — it applies unchanged here).
#
# This mode exists for adopters with nothing to publish to a package registry —
# concretely, an Electron desktop app that ships OS installers as GitHub Release
# assets (#975). \`build\` replaces \`publish\`'s call to node-release.yml: it is a
# caller-declared matrix of runner selectors (one per --build-runner passed at
# generation time), each running an adopter-owned, fail-closed
# \`scripts/release-build.sh <version> <output-dir>\` hook that must leave every
# artifact for that runner inside the given directory. \`publish\` downloads every
# runner's artifacts and attaches them to the tag's GitHub Release, using the
# immutable CHANGELOG/<version>.md as the release notes — the same restart-safe
# release-notes logic node-release.yml uses, inlined here because there is no
# separate reusable publication workflow for artifact releases.
#
# HOW TO CONFIGURE THE SUITE WITHOUT EDITING THIS FILE
#
# If your suite is not \`npm test\`, commit an executable \`scripts/release-verify.sh\`
# and \`verify\` runs it instead of the default Node sequence. The escape hatch is a
# separate file you own precisely so that no adopter has to edit a generated
# artifact — an artifact adopters must edit is the defect this generator removes,
# not a compromise it makes. Each build leg requires its own executable
# \`scripts/release-build.sh\`; it receives the exact dispatched version and an
# empty output directory and must exit non-zero on failure.
# Callers with private @verjson dependencies name each package through
# --approved-internal-package. A lifecycle-disabled acquisition matrix receives
# the package credential and hands an exact-attempt dependency tree to the
# credentialless build matrix; the build hook never receives that credential.
#
# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship.
#
# The operator explicitly dispatches publication. A blank version is derived
# by the canonical release plan from selected fragments on this exact source
# commit; no push trigger infers a version from commit subjects.
# An explicit version is validated against the same release plan.

on:
  workflow_dispatch:
    inputs:
      version:
        description: Optional exact SemVer tag; blank derives the next version and requires expected_head
        required: false
        type: string
        default: ''
      prefix:
        description: Exact version namespace prefix; independent from component
        required: false
        type: string
        default: ${release_default_prefix_yaml}
      expected_head:
        description: Required when version is blank; exact default-branch commit you previewed (40 lowercase hex)
        required: false
        type: string
        default: ''
      selector_digest:
        description: Canonical selection digest; optional for a blank version, otherwise paired with expected_head
        required: false
        type: string
        default: ''
      fragments:
        description: Newline-separated NEXT fragment filenames; empty selects the requested component stream
        required: false
        type: string
        default: ''
      component:
        description: Optional component stream; empty selects only unscoped fragments
        required: false
        type: string
        default: ${release_default_component_yaml}

permissions:
${release_workflow_permissions}

jobs:
  verify:
    name: Verify the tree the snapshot will tag
    runs-on: \${{ fromJSON(${release_runner_expr}) }}
    timeout-minutes: 30
    permissions:
${release_verify_permissions}
    outputs:
      selected: \${{ steps.release-version.outputs.selected }}
      version: \${{ steps.release-version.outputs.version }}
      selection-digest: \${{ steps.release-version.outputs.selection-digest }}
      snapshot-exists: \${{ steps.release-state.outputs.snapshot-exists }}
    steps:
      - name: Prepare job-scoped changelog tool cache
        run: echo "VERJSON_CHANGELOG_TOOL_CACHE=\$RUNNER_TEMP/verjson-changelog-tools" >> "\$GITHUB_ENV"
      # changelog-release.yml carries this guard too, but there it fires inside
      # \`snapshot\` — after \`verify\` has already spent a full suite run on a ref
      # whose tree will never be tagged. It is asserted here first because
      # verifying any ref other than the default branch proves nothing about the
      # content the snapshot takes (#466).
      - name: Release only from the default branch
        env:
          DISPATCH_REF: \${{ github.ref }}
          DEFAULT_BRANCH: \${{ github.event.repository.default_branch }}
        run: |
          if [ "\$DISPATCH_REF" != "refs/heads/\$DEFAULT_BRANCH" ]; then
            echo "::error::A release must be dispatched from \$DEFAULT_BRANCH, but this run was dispatched from '\$DISPATCH_REF'. The snapshot is always taken from \$DEFAULT_BRANCH, so verifying any other ref proves nothing about the tree that would be tagged."
            exit 1
          fi
          echo "Dispatched from \$DEFAULT_BRANCH; verifying its head."
${release_head_binding_step}
      - name: Check out the tree that will be released
        uses: ${release_checkout}
        with:
          # github.sha is the default branch head at dispatch time, and
          # changelog-release.yml checks out that same commit rather than
          # re-resolving the branch name at snapshot time — so the tree verified
          # here is the tree that gets tagged, even if something merges to the
          # default branch while this job is running. Both halves must agree:
          # pinning only one of them reintroduces the window (#463, #464).
          ref: \${{ github.sha }}
          fetch-depth: 0
          persist-credentials: false
      # actions/checkout follows a link at its path and empties the target, and
      # this job later holds the package token, so the release tree may not
      # carry the selection contract's checkout path (ADR 0220, 2026-10-18).
      - name: Refuse a repository-controlled selection contract path
        run: |
          if [ -e .changelog-contract ] || [ -L .changelog-contract ]; then echo "::error::.changelog-contract is reserved for the canonical selection contract"; exit 1; fi
      - name: Check out the canonical selection contract
        uses: ${release_checkout}
        with:
          repository: verJSON/.github
          ref: ${ref}
          path: .changelog-contract
          persist-credentials: false
${release_plan_step}
${required_lane_validation_step}
      - name: Resolve restart-safe release state
        id: release-state
        # The step clears shell startup, loader, and Git settings that could alter this lookup.
        # Run Git with env -i and send its auth header over stdin; do not export it.
        env:
          VERSION: \${{ steps.release-version.outputs.version }}
          GITHUB_TOKEN: \${{ github.token }}
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          git_auth_header="\$(builtin printf 'x-access-token:%s' "\$GITHUB_TOKEN" | GITHUB_TOKEN='' /usr/bin/base64 | GITHUB_TOKEN='' /usr/bin/tr -d '\n')"
          export -n git_auth_header
          unset GITHUB_TOKEN
          git_with_release_token() {
          # shellcheck disable=SC2016 # This literal is executed by the isolated child Bash.
          builtin printf '%s\n' "\$git_auth_header" | /usr/bin/env -i /bin/bash --noprofile --norc -c '
          IFS= read -r git_auth_header
          GIT_CONFIG_VALUE_0="AUTHORIZATION: basic \$git_auth_header"
          export GIT_CONFIG_COUNT=1
          export GIT_CONFIG_KEY_0=http.https://github.com/.extraheader
          export GIT_CONFIG_GLOBAL=/dev/null
          export GIT_CONFIG_SYSTEM=/dev/null
          export GIT_CONFIG_PARAMETERS=''
          export GIT_CONFIG_VALUE_0
          exec /usr/bin/git "\$@"
          ' release-state-git "\$@"
          }
          if git_with_release_token ls-remote --exit-code --tags origin "refs/tags/\$VERSION" >/dev/null; then
            release_tag_lookup_status=0
          else
            release_tag_lookup_status=\$?
          fi
          if [ "\$release_tag_lookup_status" -eq 0 ]; then
            git_with_release_token fetch --force origin "refs/tags/\$VERSION:refs/tags/\$VERSION"
            if [ ! -f "CHANGELOG/\$VERSION.md" ] ||
              ! /usr/bin/git cat-file -e "\$VERSION:CHANGELOG/\$VERSION.md" ||
              ! /usr/bin/git merge-base --is-ancestor "\$VERSION" HEAD ||
              ! /usr/bin/git diff --quiet "\$VERSION" HEAD -- "CHANGELOG/\$VERSION.md"; then
              echo "::error::Tag \$VERSION exists but is not the immutable release snapshot reachable from this default-branch head. Refusing to resume a conflicting release."
              exit 1
            fi
            echo "snapshot-exists=true" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION already has its immutable snapshot; verifying current release inputs before resuming publication."
          elif [ -e "CHANGELOG/\$VERSION.md" ]; then
            echo "::error::CHANGELOG/\$VERSION.md already exists, and a released snapshot is immutable (ADR 0059). Cut the next version instead."
            exit 1
          elif [ "\$release_tag_lookup_status" -ne 2 ]; then
            echo "::error::Unable to resolve remote release tag state (git ls-remote exited \$release_tag_lookup_status)." >&2
            exit "\$release_tag_lookup_status"
          else
            echo "snapshot-exists=false" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION is unused."
          fi
      - name: Check out the existing snapshot for resumed verification
        if: steps.release-version.outputs.selected == 'true' && steps.release-state.outputs.snapshot-exists == 'true'
        uses: ${release_checkout}
        with:
          ref: \${{ steps.release-version.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
      - uses: ${release_setup_node}
        if: steps.release-version.outputs.selected == 'true'
        with:
          # Keep the literal inside an expression so Renovate's uses-with
          # extractor leaves it alone while setup-node receives the same value.
          node-version: \${{ '${release_node_version}' }}
          registry-url: https://npm.pkg.github.com
          scope: '${release_scope}'
          package-manager-cache: false
      - name: Capture trusted release verification runtime
        id: release-verification-runtime
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        run: |
          /usr/bin/python3 -I - <<'PY'
          import os

          path = os.environ["PATH"]
          cache = os.environ["VERJSON_CHANGELOG_TOOL_CACHE"]
          expected_cache = os.path.join(
              os.environ["RUNNER_TEMP"], "verjson-changelog-tools"
          )
          if chr(10) in path or chr(13) in path:
              raise SystemExit("release verification PATH must be a single line")
          if cache != expected_cache or chr(10) in cache or chr(13) in cache:
              raise SystemExit("release verification cache must be job-scoped")
          with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
              output.write("path=" + path + chr(10))
              output.write("cache=" + cache + chr(10))
          PY
${verify_dependency_steps}
      - name: Prepare release package metadata
        if: steps.release-version.outputs.selected == 'true'
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [ -e scripts/release-prepare-packages.sh ] && [ ! -x scripts/release-prepare-packages.sh ]; then
            echo "::error::scripts/release-prepare-packages.sh exists but is not executable."
            exit 1
          fi
          if [ -x scripts/release-prepare-packages.sh ]; then
            scripts/release-prepare-packages.sh "\$PACKAGE_VERSION"
          fi
      - name: Stamp the dispatched package versions
        if: steps.release-version.outputs.selected == 'true'
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [[ "\$PACKAGE_VERSION" == *+* ]]; then
            echo "::error::npm strips build metadata from package versions; release a version without build metadata."
            exit 1
          fi
          package_dirs=(${package_dirs_shell})
          for package_dir in "\${package_dirs[@]}"; do
            npm version --prefix "\$package_dir" "\$PACKAGE_VERSION" --no-git-tag-version --ignore-scripts --allow-same-version
          done
${release_ci_assert_step}
      - name: Run the release verification suite
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        env:
          NODE_AUTH_TOKEN: ''
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          RELEASE_VERIFICATION_PATH: \${{ steps.release-verification-runtime.outputs.path }}
          VERJSON_CHANGELOG_TOOL_CACHE: \${{ steps.release-verification-runtime.outputs.cache }}
          CI_PACKAGE_RETENTION_KEEP: \${{ ${package_retention_keep_expr} }}
          CI: 'true'
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          NODE_OPTIONS: ''
          NODE_PATH: ''
          npm_config_script_shell: /bin/sh
          npm_config_ignore_scripts: 'false'
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          # Selection and the optional exact-head CI assertion are complete.
          # Workspace-wide adopter tools must inspect only the release tree.
          /usr/bin/rm -rf -- .changelog-contract
          if [[ ! "\$CI_PACKAGE_RETENTION_KEEP" =~ ^(all|[123456789][0123456789]{0,2})\$ ]]; then
            echo "::error::CI_PACKAGE_RETENTION_KEEP must be an integer from 1 to 999 or 'all', got '\$CI_PACKAGE_RETENTION_KEEP'."
            exit 1
          fi
          verification_home="\$(/usr/bin/mktemp -d "\$RUNNER_TEMP/verjson-release-verification.XXXXXX")"
          trap '/usr/bin/rm -rf -- "\$verification_home"' EXIT
          umask 077
          : > "\$verification_home/npm-userconfig"
          : > "\$verification_home/npm-globalconfig"
          run_clean() {
            /usr/bin/env -i \\
              PATH="\$RELEASE_VERIFICATION_PATH" \\
              HOME="\$verification_home" \\
              CI=true \\
              GITHUB_ACTIONS="\$GITHUB_ACTIONS" \\
              GITHUB_WORKFLOW="\$GITHUB_WORKFLOW" \\
              GITHUB_JOB="\$GITHUB_JOB" \\
              GITHUB_RUN_ID="\$GITHUB_RUN_ID" \\
              GITHUB_RUN_NUMBER="\$GITHUB_RUN_NUMBER" \\
              GITHUB_REPOSITORY="\$GITHUB_REPOSITORY" \\
              GITHUB_REPOSITORY_OWNER="\$GITHUB_REPOSITORY_OWNER" \\
              GITHUB_REF="\$GITHUB_REF" \\
              GITHUB_REF_NAME="\$GITHUB_REF_NAME" \\
              GITHUB_REF_TYPE="\$GITHUB_REF_TYPE" \\
              GITHUB_SHA="\$GITHUB_SHA" \\
              GITHUB_EVENT_NAME="\$GITHUB_EVENT_NAME" \\
              GITHUB_EVENT_PATH="\$GITHUB_EVENT_PATH" \\
              GITHUB_WORKSPACE="\$GITHUB_WORKSPACE" \\
              GITHUB_STEP_SUMMARY="\$GITHUB_STEP_SUMMARY" \\
              RUNNER_OS="\$RUNNER_OS" \\
              RUNNER_ARCH="\$RUNNER_ARCH" \\
              RUNNER_TEMP="\$RUNNER_TEMP" \\
              RUNNER_TOOL_CACHE="\$RUNNER_TOOL_CACHE" \\
              PACKAGE_VERSION="\$PACKAGE_VERSION" \\
              VERJSON_CHANGELOG_TOOL_CACHE="\$VERJSON_CHANGELOG_TOOL_CACHE" \\
              CI_PACKAGE_RETENTION_KEEP="\$CI_PACKAGE_RETENTION_KEEP" \\
              NODE_AUTH_TOKEN='' \\
              GIT_TERMINAL_PROMPT=0 \\
              npm_config_script_shell=/bin/sh \\
              npm_config_ignore_scripts=false \\
              npm_config_userconfig="\$verification_home/npm-userconfig" \\
              npm_config_globalconfig="\$verification_home/npm-globalconfig" \\
              "\$@"
          }
          # Existence and executability are checked separately on purpose. A
          # single \`-x\` test reads a hook committed without the executable bit
          # as "no hook here" and quietly runs the Node default instead — so an
          # adopter who deliberately replaced their suite watches a green
          # release verified by the suite they replaced.
          if [ -e scripts/release-verify.sh ] && [ ! -x scripts/release-verify.sh ]; then
            echo "::error::scripts/release-verify.sh exists but is not executable, so this release would silently fall back to the default Node suite. Run: chmod +x scripts/release-verify.sh && git update-index --chmod=+x scripts/release-verify.sh"
            exit 1
          fi
          if [ -x scripts/release-verify.sh ]; then
            echo "Running this repository's scripts/release-verify.sh"
            verification_status=0
            run_clean scripts/release-verify.sh || verification_status=\$?
          else
            verification_status=0
            run_clean npm run build --if-present &&
              run_clean npm run typecheck --if-present &&
              run_clean npm run lint --if-present &&
              run_clean npm test || verification_status=\$?
          fi
          if [ "\$verification_status" -ne 0 ]; then
            echo "::error::Release verification failed against stamped dispatch version \$PACKAGE_VERSION. Check for the hardcoded-version footgun: version assertions can pass in pull requests and local runs, then fail only here; read the expected version dynamically from package.json."
            exit "\$verification_status"
          fi

${snapshot_job}

${private_acquisition_job}
${build_job}

${publish_job}
EOF
}

emit_release_snapshot() {
  local generation_command
  generation_command="$(generation_command)"
  local package_dirs_shell=''
  printf -v package_dirs_shell '%q ' "${release_package_dirs[@]}"
  package_dirs_shell="${package_dirs_shell% }"
  # Computed before the here-document: a command substitution inside one
  # cannot fail the generator, and a caller rendered from a failed one is
  # truncated in silence.
  local verify_dependency_steps snapshot_job preflight_policy publish_policy preflight_attempt
  local completion_input="" historical_ref="" historical_binding=""
  local plan_step="$release_plan_step"
  if [ "$require_downstream_completion" = true ]; then
    historical_ref=refs/tags/
    plan_step="${plan_step/release-plan --repo-root/release-plan --resume-existing --repo-root}"
    historical_binding="$(snapshot_completion_binding_step preflight)"
    completion_input="$(cat <<'EOF'
      gateway_completion:
        description: Signed completion for the explicit protected release version
        required: true
        type: string
EOF
)"
  fi
  verify_dependency_steps="$(emit_verify_dependency_steps "steps.release-version.outputs.selected == 'true' && hashFiles('package.json') != ''")" || return
  snapshot_job="$(release_snapshot_job "$ref" true)" || return
  preflight_policy="$(snapshot_release_policy_job "$ref" preflight)" || return
  preflight_attempt="$(snapshot_policy_attempt_step preflight)" || return
  publish_policy="$(snapshot_release_policy_job "$ref" publish)" || return
  local publish_job
  publish_job="$(release_snapshot_publish_job "$ref")" || return
  local release_workflow_permissions release_verify_permissions release_ci_assert_step
  release_workflow_permissions="$(release_ci_permission_lines)"
  release_verify_permissions="$(release_ci_verify_permission_lines)"
  # $(...) strips trailing newlines; preserve them so the next YAML key stays on its own line.
  release_ci_assert_step="$(emit_release_ci_assert_step; printf x)"
  release_ci_assert_step="${release_ci_assert_step%x}"
  cat <<EOF
name: Release
run-name: Release \${{ inputs.version || 'auto' }} \${{ inputs.selector_digest || 'manual' }}

concurrency:
  group: release-\${{ github.repository }}
  cancel-in-progress: false

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. Regenerate it whenever the pinned contract commit moves,
# together with .github/workflows/changelog.yml, scripts/render-next.sh and
# scripts/changelog-contract.test.sh. A partial regeneration is the divergence
# the generator exists to prevent.
#
# WHY THE JOB ORDER IS THE POINT OF THIS FILE (verJSON/.github #463, #464, #465, #1206)
#
# \`verify\` and \`snapshot\` are byte-identical in spirit to release-node's: the
# irreversible changelog-release.yml snapshot may never be the first job to run,
# and \`verify\`/\`snapshot\` must share one runner pool (see release-node's header
# for the full rationale — it applies unchanged here).
#
# This mode exists for adopters that publish NOTHING from the release workflow —
# concretely, a repository whose container images are published by a separate,
# already-working workflow triggered independently of the release (#1206). They
# still cut versioned releases, so their NEXT/ fragments still have to be
# consumed into an immutable CHANGELOG/<version>.md; before this mode their only
# supported shape was "no release caller at all", which left NEXT/ permanently
# unconsumed. \`publish\` therefore carries no build matrix, no package
# publication and no artifact upload: it creates or updates the tag's GitHub
# Release from the immutable snapshot alone, using the same restart-safe
# release-notes logic release-node and release-artifact use.
#
# Nothing here may grow a publication stage. An adopter that gains something to
# publish regenerates as release-node (a package registry) or release-artifact
# (GitHub Release assets) instead; bolting a stage onto this mode by hand is the
# hand-edited divergence this generator exists to prevent.
#
# HOW TO CONFIGURE THE SUITE WITHOUT EDITING THIS FILE
#
# If your suite is not \`npm test\`, commit an executable \`scripts/release-verify.sh\`
# and \`verify\` runs it instead of the default Node sequence. The escape hatch is a
# separate file you own precisely so that no adopter has to edit a generated
# artifact — an artifact adopters must edit is the defect this generator removes,
# not a compromise it makes.
#
# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship.
#
# The operator explicitly dispatches publication. A blank version is derived
# by the canonical release plan from selected fragments on this exact source
# commit; no push trigger infers a version from commit subjects.
# An explicit version is validated against the same release plan.

on:
  workflow_dispatch:
    inputs:
      version:
        description: Optional exact SemVer tag; blank derives the next version and requires expected_head
        required: false
        type: string
        default: ''
      prefix:
        description: Exact version namespace prefix; independent from component
        required: false
        type: string
        default: ${release_default_prefix_yaml}
      expected_head:
        description: Required when version is blank; exact default-branch commit you previewed (40 lowercase hex)
        required: false
        type: string
        default: ''
      selector_digest:
        description: Canonical selection digest; optional for a blank version, otherwise paired with expected_head
        required: false
        type: string
        default: ''
      fragments:
        description: Newline-separated NEXT fragment filenames; empty selects the requested component stream
        required: false
        type: string
        default: ''
      component:
        description: Optional component stream; empty selects only unscoped fragments
        required: false
        type: string
        default: ${release_default_component_yaml}

${completion_input:+${completion_input}
}
permissions:
${release_workflow_permissions}

jobs:
${preflight_policy}

  verify:
    name: Verify the tree the snapshot will tag
    needs: policy-preflight
    runs-on: \${{ fromJSON(${release_runner_expr}) }}
    timeout-minutes: 30
    permissions:
${release_verify_permissions}
    outputs:
      selected: \${{ steps.release-version.outputs.selected }}
      version: \${{ steps.release-version.outputs.version }}
      selection-digest: \${{ steps.release-version.outputs.selection-digest }}
      snapshot-exists: \${{ steps.release-state.outputs.snapshot-exists }}
    steps:
${preflight_attempt}
      - name: Prepare job-scoped changelog tool cache
        run: echo "VERJSON_CHANGELOG_TOOL_CACHE=\$RUNNER_TEMP/verjson-changelog-tools" >> "\$GITHUB_ENV"
      # changelog-release.yml carries this guard too, but there it fires inside
      # \`snapshot\` — after \`verify\` has already spent a full suite run on a ref
      # whose tree will never be tagged. It is asserted here first because
      # verifying any ref other than the default branch proves nothing about the
      # content the snapshot takes (#466).
      - name: Release only from the default branch
        env:
          DISPATCH_REF: \${{ github.ref }}
          DEFAULT_BRANCH: \${{ github.event.repository.default_branch }}
        run: |
          if [ "\$DISPATCH_REF" != "refs/heads/\$DEFAULT_BRANCH" ]; then
            echo "::error::A release must be dispatched from \$DEFAULT_BRANCH, but this run was dispatched from '\$DISPATCH_REF'. The snapshot is always taken from \$DEFAULT_BRANCH, so verifying any other ref proves nothing about the tree that would be tagged."
            exit 1
          fi
          echo "Dispatched from \$DEFAULT_BRANCH; verifying its head."
${release_head_binding_step}
      - name: Check out the tree that will be released
        uses: ${release_checkout}
        with:
          # github.sha is the default branch head at dispatch time, and
          # changelog-release.yml checks out that same commit rather than
          # re-resolving the branch name at snapshot time — so the tree verified
          # here is the tree that gets tagged, even if something merges to the
          # default branch while this job is running. Both halves must agree:
          # pinning only one of them reintroduces the window (#463, #464).
          ref: \${{ github.sha }}
          fetch-depth: 0
          persist-credentials: false
      # actions/checkout follows a link at its path and empties the target, and
      # this job later holds the package token, so the release tree may not
      # carry the selection contract's checkout path (ADR 0220, 2026-10-18).
      - name: Refuse a repository-controlled selection contract path
        run: |
          if [ -e .changelog-contract ] || [ -L .changelog-contract ]; then echo "::error::.changelog-contract is reserved for the canonical selection contract"; exit 1; fi
      - name: Check out the canonical selection contract
        uses: ${release_checkout}
        with:
          repository: verJSON/.github
          ref: ${ref}
          path: .changelog-contract
          persist-credentials: false
${plan_step}
      - name: Resolve restart-safe release state
        id: release-state
        # The step clears shell startup, loader, and Git settings that could alter this lookup.
        # Run Git with env -i and send its auth header over stdin; do not export it.
        env:
          VERSION: \${{ steps.release-version.outputs.version }}
          GITHUB_TOKEN: \${{ github.token }}
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          git_auth_header="\$(builtin printf 'x-access-token:%s' "\$GITHUB_TOKEN" | GITHUB_TOKEN='' /usr/bin/base64 | GITHUB_TOKEN='' /usr/bin/tr -d '\n')"
          export -n git_auth_header
          unset GITHUB_TOKEN
          git_with_release_token() {
          # shellcheck disable=SC2016 # This literal is executed by the isolated child Bash.
          builtin printf '%s\n' "\$git_auth_header" | /usr/bin/env -i /bin/bash --noprofile --norc -c '
          IFS= read -r git_auth_header
          GIT_CONFIG_VALUE_0="AUTHORIZATION: basic \$git_auth_header"
          export GIT_CONFIG_COUNT=1
          export GIT_CONFIG_KEY_0=http.https://github.com/.extraheader
          export GIT_CONFIG_GLOBAL=/dev/null
          export GIT_CONFIG_SYSTEM=/dev/null
          export GIT_CONFIG_PARAMETERS=''
          export GIT_CONFIG_VALUE_0
          exec /usr/bin/git "\$@"
          ' release-state-git "\$@"
          }
          if git_with_release_token ls-remote --exit-code --tags origin "refs/tags/\$VERSION" >/dev/null; then
            release_tag_lookup_status=0
          else
            release_tag_lookup_status=\$?
          fi
          if [ "\$release_tag_lookup_status" -eq 0 ]; then
            git_with_release_token fetch --force origin "refs/tags/\$VERSION:refs/tags/\$VERSION"
            if [ ! -f "CHANGELOG/\$VERSION.md" ] ||
              ! /usr/bin/git cat-file -e "\$VERSION:CHANGELOG/\$VERSION.md" ||
              ! /usr/bin/git merge-base --is-ancestor "\$VERSION" HEAD ||
              ! /usr/bin/git diff --quiet "\$VERSION" HEAD -- "CHANGELOG/\$VERSION.md"; then
              echo "::error::Tag \$VERSION exists but is not the immutable release snapshot reachable from this default-branch head. Refusing to resume a conflicting release."
              exit 1
            fi
            echo "snapshot-exists=true" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION already has its immutable snapshot; verifying current release inputs before resuming publication."
          elif [ -e "CHANGELOG/\$VERSION.md" ]; then
            echo "::error::CHANGELOG/\$VERSION.md already exists, and a released snapshot is immutable (ADR 0059). Cut the next version instead."
            exit 1
          elif [ "\$release_tag_lookup_status" -ne 2 ]; then
            echo "::error::Unable to resolve remote release tag state (git ls-remote exited \$release_tag_lookup_status)." >&2
            exit "\$release_tag_lookup_status"
          else
            echo "snapshot-exists=false" >> "\$GITHUB_OUTPUT"
            echo "\$VERSION is unused."
          fi
      - name: Check out the existing snapshot for resumed verification
        if: steps.release-version.outputs.selected == 'true' && steps.release-state.outputs.snapshot-exists == 'true'
        uses: ${release_checkout}
        with:
          ref: ${historical_ref}\${{ steps.release-version.outputs.version }}
          fetch-depth: 0
          persist-credentials: false
${historical_binding:+${historical_binding}
}      # A snapshot-only adopter publishes nothing and need not be a Node project
      # (#1206): its package steps run only when a package.json exists, and a
      # repository without one must verify through its own verify hook below.
      # Node itself is installed either way, because that hook may run on Node
      # and package metadata cannot say so (#1906).
      - uses: ${release_setup_node}
        if: steps.release-version.outputs.selected == 'true'
        with:
          # Keep the literal inside an expression so Renovate's uses-with
          # extractor leaves it alone while setup-node receives the same value.
          node-version: \${{ '${release_node_version}' }}
          registry-url: https://npm.pkg.github.com
          scope: '${release_scope}'
          package-manager-cache: false
      - name: Capture trusted release verification runtime
        id: release-verification-runtime
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        run: |
          /usr/bin/python3 -I - <<'PY'
          import os

          path = os.environ["PATH"]
          cache = os.environ["VERJSON_CHANGELOG_TOOL_CACHE"]
          expected_cache = os.path.join(
              os.environ["RUNNER_TEMP"], "verjson-changelog-tools"
          )
          if chr(10) in path or chr(13) in path:
              raise SystemExit("release verification PATH must be a single line")
          if cache != expected_cache or chr(10) in cache or chr(13) in cache:
              raise SystemExit("release verification cache must be job-scoped")
          with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
              output.write("path=" + path + chr(10))
              output.write("cache=" + cache + chr(10))
          PY
${verify_dependency_steps}
      - name: Prepare release package metadata
        if: steps.release-version.outputs.selected == 'true'
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [ -e scripts/release-prepare-packages.sh ] && [ ! -x scripts/release-prepare-packages.sh ]; then
            echo "::error::scripts/release-prepare-packages.sh exists but is not executable."
            exit 1
          fi
          if [ -x scripts/release-prepare-packages.sh ]; then
            scripts/release-prepare-packages.sh "\$PACKAGE_VERSION"
          fi
      - name: Stamp the dispatched package versions
        if: steps.release-version.outputs.selected == 'true' && hashFiles('package.json') != ''
        env:
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          NODE_AUTH_TOKEN: ''
        run: |
          if [[ "\$PACKAGE_VERSION" == *+* ]]; then
            echo "::error::npm strips build metadata from package versions; release a version without build metadata."
            exit 1
          fi
          package_dirs=(${package_dirs_shell})
          for package_dir in "\${package_dirs[@]}"; do
            npm version --prefix "\$package_dir" "\$PACKAGE_VERSION" --no-git-tag-version --ignore-scripts --allow-same-version
          done
${release_ci_assert_step}
      - name: Run the release verification suite
        if: steps.release-version.outputs.selected == 'true'
        shell: /bin/bash --noprofile --norc -e -o pipefail {0}
        env:
          NODE_AUTH_TOKEN: ''
          PACKAGE_VERSION: \${{ steps.release-version.outputs.package-version }}
          RELEASE_VERIFICATION_PATH: \${{ steps.release-verification-runtime.outputs.path }}
          VERJSON_CHANGELOG_TOOL_CACHE: \${{ steps.release-verification-runtime.outputs.cache }}
          CI_PACKAGE_RETENTION_KEEP: \${{ ${package_retention_keep_expr} }}
          CI: 'true'
          BASH_ENV: ''
          ENV: ''
          SHELLOPTS: ''
          BASHOPTS: ''
          BASH_XTRACEFD: ''
          PS4: ''
          LD_PRELOAD: ''
          LD_AUDIT: ''
          LD_LIBRARY_PATH: ''
          NODE_OPTIONS: ''
          NODE_PATH: ''
          npm_config_script_shell: /bin/sh
          npm_config_ignore_scripts: 'false'
          GIT_TRACE_CURL: ''
          GIT_TRACE_REDACT: ''
          GIT_EXEC_PATH: ''
          GIT_CURL_VERBOSE: ''
          GIT_CONFIG_GLOBAL: /dev/null
          GIT_CONFIG_SYSTEM: /dev/null
          GIT_CONFIG_PARAMETERS: ''
          GIT_TRACE2: ''
          GIT_TRACE2_EVENT: ''
          GIT_TRACE2_PERF: ''
          GIT_TRACE2_ENV_VARS: ''
          GIT_TRACE2_CONFIG_PARAMS: ''
        run: |
          # Selection and the optional exact-head CI assertion are complete.
          # Workspace-wide adopter tools must inspect only the release tree.
          /usr/bin/rm -rf -- .changelog-contract
          if [[ ! "\$CI_PACKAGE_RETENTION_KEEP" =~ ^(all|[123456789][0123456789]{0,2})\$ ]]; then
            echo "::error::CI_PACKAGE_RETENTION_KEEP must be an integer from 1 to 999 or 'all', got '\$CI_PACKAGE_RETENTION_KEEP'."
            exit 1
          fi
          verification_home="\$(/usr/bin/mktemp -d "\$RUNNER_TEMP/verjson-release-verification.XXXXXX")"
          trap '/usr/bin/rm -rf -- "\$verification_home"' EXIT
          umask 077
          : > "\$verification_home/npm-userconfig"
          : > "\$verification_home/npm-globalconfig"
          run_clean() {
            /usr/bin/env -i \\
              PATH="\$RELEASE_VERIFICATION_PATH" \\
              HOME="\$verification_home" \\
              CI=true \\
              GITHUB_ACTIONS="\$GITHUB_ACTIONS" \\
              GITHUB_WORKFLOW="\$GITHUB_WORKFLOW" \\
              GITHUB_JOB="\$GITHUB_JOB" \\
              GITHUB_RUN_ID="\$GITHUB_RUN_ID" \\
              GITHUB_RUN_NUMBER="\$GITHUB_RUN_NUMBER" \\
              GITHUB_REPOSITORY="\$GITHUB_REPOSITORY" \\
              GITHUB_REPOSITORY_OWNER="\$GITHUB_REPOSITORY_OWNER" \\
              GITHUB_REF="\$GITHUB_REF" \\
              GITHUB_REF_NAME="\$GITHUB_REF_NAME" \\
              GITHUB_REF_TYPE="\$GITHUB_REF_TYPE" \\
              GITHUB_SHA="\$GITHUB_SHA" \\
              GITHUB_EVENT_NAME="\$GITHUB_EVENT_NAME" \\
              GITHUB_EVENT_PATH="\$GITHUB_EVENT_PATH" \\
              GITHUB_WORKSPACE="\$GITHUB_WORKSPACE" \\
              GITHUB_STEP_SUMMARY="\$GITHUB_STEP_SUMMARY" \\
              RUNNER_OS="\$RUNNER_OS" \\
              RUNNER_ARCH="\$RUNNER_ARCH" \\
              RUNNER_TEMP="\$RUNNER_TEMP" \\
              RUNNER_TOOL_CACHE="\$RUNNER_TOOL_CACHE" \\
              PACKAGE_VERSION="\$PACKAGE_VERSION" \\
              VERJSON_CHANGELOG_TOOL_CACHE="\$VERJSON_CHANGELOG_TOOL_CACHE" \\
              CI_PACKAGE_RETENTION_KEEP="\$CI_PACKAGE_RETENTION_KEEP" \\
              NODE_AUTH_TOKEN='' \\
              GIT_TERMINAL_PROMPT=0 \\
              npm_config_script_shell=/bin/sh \\
              npm_config_ignore_scripts=false \\
              npm_config_userconfig="\$verification_home/npm-userconfig" \\
              npm_config_globalconfig="\$verification_home/npm-globalconfig" \\
              "\$@"
          }
          # Existence and executability are checked separately on purpose. A
          # single \`-x\` test reads a hook committed without the executable bit
          # as "no hook here" and quietly runs the Node default instead — so an
          # adopter who deliberately replaced their suite watches a green
          # release verified by the suite they replaced.
          if [ -e scripts/release-verify.sh ] && [ ! -x scripts/release-verify.sh ]; then
            echo "::error::scripts/release-verify.sh exists but is not executable, so this release would silently fall back to the default Node suite. Run: chmod +x scripts/release-verify.sh && git update-index --chmod=+x scripts/release-verify.sh"
            exit 1
          fi
          if [ -x scripts/release-verify.sh ]; then
            echo "Running this repository's scripts/release-verify.sh"
            verification_status=0
            run_clean scripts/release-verify.sh || verification_status=\$?
          elif [ ! -f package.json ]; then
            echo "::error::No package.json and no executable scripts/release-verify.sh: nothing verifies this tree before the snapshot. Commit scripts/release-verify.sh (#1206)."
            exit 1
          else
            verification_status=0
            run_clean npm run build --if-present &&
              run_clean npm run typecheck --if-present &&
              run_clean npm run lint --if-present &&
              run_clean npm test || verification_status=\$?
          fi
          if [ "\$verification_status" -ne 0 ]; then
            echo "::error::Release verification failed against stamped dispatch version \$PACKAGE_VERSION. Check for the hardcoded-version footgun: version assertions can pass in pull requests and local runs, then fail only here; read the expected version dynamically from package.json."
            exit "\$verification_status"
          fi

${snapshot_job}

${publish_policy}

${publish_job}
EOF
}

emit_release_propose() {
  local write_permission reusable_workflow generation_command schedule_trigger
  generation_command="$(generation_command)"
  if [ "$release_autonomy" = propose ]; then
    write_permission="      issues: write"
    reusable_workflow="release-propose.yml"
    schedule_trigger=$'  schedule:\n    - cron: \'17 9 * * *\'\n'
  else
    write_permission="      actions: write"
    reusable_workflow="release-dispatch.yml"
    schedule_trigger=''
  fi
  cat <<EOF
name: Release proposal

# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. The autonomy is fixed in source; dispatch mode
# requires explicit initiation while proposal-only mode may be scheduled.
on:
${schedule_trigger}  workflow_dispatch:
    inputs:
      fragments:
        description: Newline-separated NEXT fragment filenames; empty selects the component stream
        required: false
        type: string
        default: ''
      component:
        description: Optional component stream; empty selects only unscoped fragments
        required: false
        type: string
        default: ''
      prefix:
        description: Release tag prefix used by next-version
        required: false
        type: string
        default: v

permissions:
  contents: read

jobs:
  release-propose:
    permissions:
      contents: read
${write_permission}
    uses: verJSON/.github/.github/workflows/${reusable_workflow}@${ref}
    with:
      contract_ref: ${ref}
      fragments: \${{ inputs.fragments }}
      component: \${{ inputs.component }}
      prefix: \${{ inputs.prefix || 'v' }}
      runner: \${{ github.event.repository.private != true && '["ubuntu-24.04"]' || github.repository_owner == 'verJSON' && (vars.CI_RUNNER_DEFAULT || '["self-hosted","general"]') || '["ubuntu-24.04"]' }}
EOF
}

emit_renderer() {
  cat <<EOF
#!/usr/bin/env bash
# Prints the running log from the NEXT/ changelog fragments, newest first.
#
# Generated by verJSON/.github scripts/gen-changelog-caller.sh renderer ${ref}
# — do not edit by hand. Rendering is not implemented here: the canonical
# changelog contract
# lives in verJSON/.github (ADR 0038) and this repository pins one immutable
# commit of it, shared with .github/workflows/changelog.yml so that what you
# render locally is what CI validates.
set -euo pipefail

CONTRACT_REF="${ref}"
CONTRACT_SHA256="${contract_sha256}"

# --as-released is the only flag that passes through. It shows what a release
# would write into CHANGELOG/<version>.md, which under ADR 0059 can never be
# edited afterwards — so reading it before merge is the one review step the
# contract asks of a fragment author, and it has to be reachable from the tool
# they are given (#443). Everything else is still refused: this is a renderer,
# not a general front end to a pinned engine.
as_released=
component=
while [ "\$#" -gt 0 ]; do
  case "\$1" in
    --as-released)
      [ -z "\$as_released" ] || { echo "render-next: --as-released was repeated" >&2; exit 2; }
      as_released=--as-released
      shift
      ;;
    --component)
      [ "\$#" -ge 2 ] && [ -n "\$2" ] \
        || { echo "render-next: --component requires a value" >&2; exit 2; }
      [ -z "\$component" ] \
        || { echo "render-next: --component was repeated" >&2; exit 2; }
      component="\$2"
      shift 2
      ;;
    *)
      echo "render-next: unexpected argument '\$1'" >&2
      exit 2
      ;;
  esac
done

root="\$(cd "\$(dirname "\$0")/.." && pwd)"

contract_fail() { echo "render-next: \$1" >&2; exit 1; }
EOF
  emit_contract_resolution
  cat <<EOF

args=(render-next --repo-root "\$root")
[ -z "\$component" ] || args+=(--component "\$component")
[ -z "\$as_released" ] || args+=(--as-released)
exec python3 "\$contract" "\${args[@]}"
EOF
}

# Digests what a resolver actually produced, or nothing at all.
#
# `sha256sum` will happily digest an empty stream, and the empty-string digest
# is a real-looking pin that no adopter file can ever match — so a resolver that
# failed used to yield a contract test which was unsatisfiable rather than one
# that reported the missing canonical source. That also made the `[ -n ... ]`
# guards in the emitted `validate_adr_generator` vacuously true. A temp file,
# rather than a pipeline, because command substitution strips trailing newlines
# and the pin has to match the bytes the adopter writes to disk.
digest_of_resolved() { # "$@" = the resolver command
  local tmp err digest=''
  tmp="$(mktemp)" || {
    echo "$(basename "$0"): cannot create a temporary file to digest $1" >&2
    return 1
  }
  err="$(mktemp)" || {
    echo "$(basename "$0"): cannot create a temporary file to capture $1's diagnostics" >&2
    rm -f "$tmp"
    return 1
  }
  # `-s` is unreachable from the callers this function has today: both emit_*
  # resolvers already refuse an empty canonical file with their own diagnostic,
  # so nothing reaches here having exited zero with nothing written. It is kept
  # deliberately, as the last line of defense rather than a covered branch --
  # removing it alone leaves the suite green, but removing it together with the
  # pin-source unification reproduces the original defect exactly, pinning the
  # empty-string hash. Read it as belt-and-braces for a future resolver that
  # does not carry its own guard, not as a claim the suite is asserting.
  if "$@" >"$tmp" 2>"$err" && [ -s "$tmp" ]; then
    digest="$(digest_of <"$tmp")" || digest=''
  fi
  if [ -z "$digest" ]; then
    # The resolver's own explanation, not a silent empty pin: without it the
    # adopter-side message blames the pin for a hub-side resolution failure.
    echo "$(basename "$0"): $1 produced no digestible output at $ref; the emitted contract test will report the missing canonical source" >&2
    [ -s "$err" ] && sed 's/^/  /' "$err" >&2
  fi
  rm -f "$tmp" "$err"
  [ -n "$digest" ] || return 1
  printf '%s' "$digest"
}

emit_contract_test() {
  local adr_index_sha256="" adr_index_test_sha256="" codeowners_sha256="" codeowners_assignments=""
  if [ -n "$codeowners_org" ]; then
    printf -v codeowners_assignments 'EXPECTED_CODEOWNERS_ORG="%s"\nEXPECTED_CODEOWNERS_TEAM="%s"' "$codeowners_org" "$codeowners_team"
  fi
  codeowners_sha256="$(codeowners_digest_at_ref)" || {
    echo "$(basename "$0"): cannot digest the embedded CODEOWNERS member" >&2
    return 1
  }
  adr_index_sha256="$(digest_of_resolved emit_adr_index_generator)" || adr_index_sha256=""
  # The adopter's copy of the suite is the rewritten form, not the canonical
  # bytes, so its digest has to be taken from what `adr-index-test` emits.
  adr_index_test_sha256="$(digest_of_resolved emit_adr_index_test)" || adr_index_test_sha256=""
  # The interpolated preamble is kept deliberately small: everything below it is
  # a quoted heredoc, so the body cannot accidentally expand a generator-side
  # variable into an adopter's test.
  local release_assets_json='[' release_asset_sep=''
  local generator_release_package_dirs_json="$selected_package_dirs_json"
  local generator_release_package_dirs_shell=''
  local generator_release_package_dir_flag=--package-dir
  local expected_release_caller_package_dirs_json
  local release_caller_spec release_caller_path release_caller_dirs
  local release_caller_dir
  local release_caller_dirs_json release_caller_dirs_separator
  local -a expected_release_caller_paths=(".github/workflows/release.yml")
  local -a expected_release_caller_dirs=()
  local -a expected_release_caller_dirs_seen=()
  local release_approved_packages_csv='' release_approved_package=''
  local release_lane_names='' release_lane_env='' release_lane_preflight='' release_lane_preflight_sha256=''
  [ "$release_package_dirs_exact" = true ] \
    && generator_release_package_dir_flag=--only-package-dir
  expected_release_caller_package_dirs_json="{\".github/workflows/release.yml\":$selected_package_dirs_json"
  for release_caller_spec in "${release_caller_package_dir_specs[@]}"; do
    [[ "$release_caller_spec" == *=* ]] || {
      echo "$(basename "$0"): --release-caller-package-dirs must be <workflow-path>=<dir>[,<dir>...]" >&2
      return 2
    }
    release_caller_path="${release_caller_spec%%=*}"
    release_caller_dirs="${release_caller_spec#*=}"
    [[ "$release_caller_path" =~ ^\.github/workflows/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]+\.ya?ml$ ]] \
      && [ -n "$release_caller_dirs" ] || {
      echo "$(basename "$0"): invalid --release-caller-package-dirs value '$release_caller_spec'" >&2
      return 2
    }
    for expected_release_caller_path in "${expected_release_caller_paths[@]}"; do
      [ "$expected_release_caller_path" != "$release_caller_path" ] || {
        echo "$(basename "$0"): duplicate expected release caller '$release_caller_path'" >&2
        return 2
      }
    done
    IFS=',' read -r -a expected_release_caller_dirs <<<"$release_caller_dirs"
    release_caller_dirs_json='['
    release_caller_dirs_separator=''
    expected_release_caller_dirs_seen=()
    for release_caller_dir in "${expected_release_caller_dirs[@]}"; do
      [[ "$release_caller_dir" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*(/[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*)*$ ]] \
        && { [ "$release_caller_dir" = . ] \
          || { [[ "/$release_caller_dir/" != */./* ]] \
            && [[ "/$release_caller_dir/" != */../* ]]; }; } || {
        echo "$(basename "$0"): invalid expected package directory '$release_caller_dir'" >&2
        return 2
      }
      for earlier_release_caller_dir in "${expected_release_caller_dirs_seen[@]}"; do
        [ "$earlier_release_caller_dir" != "$release_caller_dir" ] || {
          echo "$(basename "$0"): duplicate expected package directory '$release_caller_dir'" >&2
          return 2
        }
      done
      expected_release_caller_dirs_seen+=("$release_caller_dir")
      release_caller_dirs_json="$release_caller_dirs_json$release_caller_dirs_separator\"$release_caller_dir\""
      release_caller_dirs_separator=,
    done
    release_caller_dirs_json="$release_caller_dirs_json]"
    expected_release_caller_package_dirs_json="$expected_release_caller_package_dirs_json,\"$release_caller_path\":$release_caller_dirs_json"
    expected_release_caller_paths+=("$release_caller_path")
  done
  expected_release_caller_package_dirs_json="$expected_release_caller_package_dirs_json}"
  printf -v generator_release_package_dirs_shell '%q ' "${release_package_dirs[@]}"
  generator_release_package_dirs_shell="${generator_release_package_dirs_shell% }"
  for release_asset in "${release_assets[@]}"; do
    release_assets_json="$release_assets_json$release_asset_sep\"$release_asset\""
    release_asset_sep=,
  done
  release_assets_json="$release_assets_json]"
  for release_approved_package in "${release_approved_internal_packages[@]}"; do
    release_approved_packages_csv="${release_approved_packages_csv:+$release_approved_packages_csv,}$release_approved_package"
  done
  for release_build_runner in "${release_build_runners[@]}"; do
    if [[ "$release_build_runner" =~ vars\.(CI_LANE_TRUSTED_(MACOS|WINDOWS)) ]]; then
      release_lane_name="${BASH_REMATCH[1]}"
      if [[ ",$release_lane_names," != *",$release_lane_name,"* ]]; then
        release_lane_names="${release_lane_names:+$release_lane_names,}$release_lane_name"
        release_lane_env="${release_lane_env}          $release_lane_name: \${{ vars.$release_lane_name }}
"
      fi
    fi
  done
  if [ -n "$release_lane_names" ]; then
    release_lane_preflight="$(emit_release_lane_preflight "$release_lane_names" "$release_lane_env")"
    release_lane_preflight_sha256="$(printf '%s' "$release_lane_preflight" | digest_of)"
  fi
  # Computed before the here-document: a command substitution inside one
  # cannot fail the generator, and a caller rendered from a failed one is
  # truncated in silence.
  local carried_snapshot_job carried_policy_snapshot_job carried_build_job carried_private_build_job
  local carried_policy_preflight_job carried_policy_publish_job
  carried_snapshot_job="$(release_snapshot_job "$ref" | sed 's/^/|/')" || return
  carried_policy_snapshot_job="$(release_snapshot_job "$ref" true | sed 's/^/|/')" || return
  carried_policy_preflight_job="$(snapshot_release_policy_job "$ref" preflight | sed 's/^/|/')" || return
  carried_policy_publish_job="$(snapshot_release_policy_job "$ref" publish | sed 's/^/|/')" || return
  carried_build_job="$(release_artifact_build_job_for false '@@BUILD_MATRIX@@' | sed 's/^/|/')" || return
  carried_private_build_job="$(release_artifact_build_job_for true '@@BUILD_MATRIX@@' | sed 's/^/|/')" || return
  local carried_node_publish_job carried_artifact_publish_job carried_snapshot_publish_job
  carried_node_publish_job="$(release_node_publish_job "$ref" "$release_node_version" "$release_scope" '@@PACKAGE_DIRS@@' "$release_assets_json" | sed 's/^/|/')" || return
  carried_artifact_publish_job="$(release_artifact_publish_job | sed 's/^/|/')" || return
  carried_snapshot_publish_job="$(release_snapshot_publish_job "$ref" | sed 's/^/|/')" || return
  local carried_pr_gate
  carried_pr_gate="$(emit_pr_gate_document "pr-gate ${ref}@@PR_GATE_RUNNER_OPTION@@" '@@PR_GATE_RUNS_ON@@' | sed 's/^/|/')" || return
  local generation_command
  generation_command="$(generation_command)"
  cat <<EOF
#!/usr/bin/env bash
# Asserts that this repository still satisfies the canonical verJSON changelog
# contract (verJSON/.github ADR 0038) rather than a local re-implementation of it.
#
# Generated by verJSON/.github scripts/gen-changelog-caller.sh ${generation_command}
# — do not edit by hand. Regenerate it whenever the pinned contract
# commit moves, together with
# .github/workflows/changelog.yml, scripts/render-next.sh and — wherever
# \`adr-index: true\` is in effect — scripts/gen-adr-index.sh and
# scripts/gen-adr-index.test.sh. A partial regeneration is the divergence this
# generator exists to prevent.
#
# Every assertion here holds both BEFORE and AFTER a release. \`release\` consumes
# NEXT/, writes CHANGELOG/<version>.md and generates the root CHANGELOG.md, so an
# assertion phrased as "nothing has been released yet" is a time bomb: consumers
# wire this suite into \`npm test\`, which release workflows run before publishing,
# so it would abort the release it exists to protect. Assertions about repository
# content are therefore derived from the tree, never named inline.
set -euo pipefail

CONTRACT_REF="${ref}"
CONTRACT_SHA256="${contract_sha256}"
ADR_INDEX_SHA256="${adr_index_sha256}"
ADR_INDEX_TEST_SHA256="${adr_index_test_sha256}"
EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED="${require_downstream_completion}"
EXPECTED_CODEOWNERS_SHA256="${codeowners_sha256}"
${codeowners_assignments}
EXPECTED_RELEASE_SCOPE="${release_scope}"
EXPECTED_RELEASE_NODE_VERSION="${release_node_version}"
# Generator parameters and expected per-caller package selections.
GENERATOR_RELEASE_PACKAGE_DIRS_JSON='${generator_release_package_dirs_json}'
GENERATOR_RELEASE_PACKAGE_DIRS_SHELL='${generator_release_package_dirs_shell}'
GENERATOR_RELEASE_PACKAGE_DIR_FLAG='${generator_release_package_dir_flag}'
EXPECTED_RELEASE_CALLER_PACKAGE_DIRS_JSON='${expected_release_caller_package_dirs_json}'
EXPECTED_RELEASE_ASSETS_JSON='${release_assets_json}'
EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES='${release_approved_packages_csv}'
EXPECTED_RELEASE_LANE_PREFLIGHT_SHA256='${release_lane_preflight_sha256}'
EXPECTED_RELEASE_CHECKOUT='${release_checkout}'
EXPECTED_RELEASE_SETUP_NODE='${release_setup_node}'
EXPECTED_RELEASE_UPLOAD_ARTIFACT='${release_upload_artifact}'
EXPECTED_RELEASE_DOWNLOAD_ARTIFACT='${release_download_artifact}'
EXPECTED_RELEASE_CACHE_SAVE='${release_cache_save}'
EXPECTED_RELEASE_CACHE_RESTORE='${release_cache_restore}'
# Whole jobs the release caller modes write from one definition, pinned (ADR
# 0099). The build job's runner matrix is the one substituted part. Every line
# carries a leading pipe character so no dependency manager reads these copies
# as workflow steps: they move only when this suite is regenerated.
EXPECTED_RELEASE_SNAPSHOT_JOB="\$(cat <<'SNAPSHOT_JOB'
${carried_snapshot_job}
SNAPSHOT_JOB
)"
EXPECTED_RELEASE_POLICY_SNAPSHOT_JOB="\$(cat <<'POLICY_SNAPSHOT_JOB'
${carried_policy_snapshot_job}
POLICY_SNAPSHOT_JOB
)"
EXPECTED_RELEASE_POLICY_PREFLIGHT_JOB="\$(cat <<'POLICY_PREFLIGHT_JOB'
${carried_policy_preflight_job}
POLICY_PREFLIGHT_JOB
)"
EXPECTED_RELEASE_POLICY_PUBLISH_JOB="\$(cat <<'POLICY_PUBLISH_JOB'
${carried_policy_publish_job}
POLICY_PUBLISH_JOB
)"
EXPECTED_RELEASE_BUILD_JOB="\$(cat <<'BUILD_JOB'
${carried_build_job}
BUILD_JOB
)"
EXPECTED_RELEASE_PRIVATE_BUILD_JOB="\$(cat <<'PRIVATE_BUILD_JOB'
${carried_private_build_job}
PRIVATE_BUILD_JOB
)"
# The publish job of each mode. release-node's package-dirs input is the one
# substituted part: the caller's pinned package-directory selection.
EXPECTED_RELEASE_NODE_PUBLISH_JOB="\$(cat <<'NODE_PUBLISH_JOB'
${carried_node_publish_job}
NODE_PUBLISH_JOB
)"
EXPECTED_RELEASE_ARTIFACT_PUBLISH_JOB="\$(cat <<'ARTIFACT_PUBLISH_JOB'
${carried_artifact_publish_job}
ARTIFACT_PUBLISH_JOB
)"
EXPECTED_RELEASE_SNAPSHOT_PUBLISH_JOB="\$(cat <<'SNAPSHOT_PUBLISH_JOB'
${carried_snapshot_publish_job}
SNAPSHOT_PUBLISH_JOB
)"
# The whole PR gate pr-gate writes at this pin. Its runner and the header option
# that records it are the two substituted parts.
EXPECTED_PR_GATE="\$(cat <<'PR_GATE'
${carried_pr_gate}
PR_GATE
)"
EOF
  cat <<'EOF'

root="$(cd "$(dirname "$0")/.." && pwd)"
renderer="$root/scripts/render-next.sh"
validation_workflow="$root/.github/workflows/changelog.yml"
release_propose_workflow="$root/.github/workflows/release-propose.yml"
pr_gate_workflow="$root/.github/workflows/changelog-contract.yml"

fail() { echo "FAIL - $1" >&2; exit 1; }

contract_fail() { fail "$1"; }

EOF
  cat <<'EOF'
scan_retired_callers() {
if ! python3 -I - "$root/.github/workflows" <<'PY'
import os
import re
import stat
import sys
from pathlib import Path

MAX_FILE_BYTES = 2 * 1024 * 1024
MAX_TOTAL_BYTES = 16 * 1024 * 1024
MAX_WORKFLOW_FILES = 256
RETIRED_PATH = "verjson/.github/.github/workflows/renovate-changelog.yml"
ESCAPE = re.compile(r"\\(/|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|U[0-9a-fA-F]{8})")
CONTINUATION = re.compile(r"\\(?:\r\n|\n|\r|\x85|\u2028|\u2029)[ \t]*")


class ScanError(ValueError):
    pass


class RetiredPathFound(Exception):
    pass


def decode_escape(match):
    token = match.group(1)
    if token == "/":
        return "/"
    codepoint = int(token[1:], 16)
    if codepoint > 0x10FFFF or 0xD800 <= codepoint <= 0xDFFF:
        return match.group(0)
    return chr(codepoint)


def normalized_source(text):
    continued = CONTINUATION.sub("", text)
    decoded = ESCAPE.sub(decode_escape, continued)
    return re.sub(r"\s+", "", decoded).casefold()


def read_workflow(path, expected_stat, remaining_total):
    flags = os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0)
    try:
        descriptor = os.open(path, flags)
    except OSError as error:
        raise ScanError(f"{path}: cannot open workflow file: {error}") from error
    try:
        opened = os.fstat(descriptor)
        if not stat.S_ISREG(opened.st_mode) or (opened.st_dev, opened.st_ino) != (
            expected_stat.st_dev,
            expected_stat.st_ino,
        ):
            raise ScanError(f"{path}: workflow file changed during inspection")
        if opened.st_size > MAX_FILE_BYTES:
            raise ScanError(f"{path}: workflow exceeds per-file byte limit")
        if opened.st_size > remaining_total:
            raise ScanError(f"{path}: workflows exceed aggregate byte limit")
        chunks = []
        size = 0
        while True:
            chunk = os.read(descriptor, min(65536, MAX_FILE_BYTES + 1 - size))
            if not chunk:
                break
            chunks.append(chunk)
            size += len(chunk)
            if size > MAX_FILE_BYTES:
                raise ScanError(f"{path}: workflow exceeds per-file byte limit")
            if size > remaining_total:
                raise ScanError(f"{path}: workflows exceed aggregate byte limit")
    finally:
        os.close(descriptor)
    try:
        return b"".join(chunks).decode("utf-8", errors="strict"), size
    except UnicodeDecodeError as error:
        raise ScanError(f"{path}: workflow is not valid UTF-8") from error


def main(root):
    root = Path(root)
    for directory in (root.parent, root):
        try:
            details = directory.lstat()
        except OSError as error:
            raise ScanError(f"{directory}: cannot inspect workflow directory: {error}") from error
        if stat.S_ISLNK(details.st_mode) or not stat.S_ISDIR(details.st_mode):
            raise ScanError(f"{directory}: workflow directory is not a real directory")

    try:
        with os.scandir(root) as entries:
            workflows = []
            for entry in entries:
                if entry.is_symlink():
                    raise ScanError(f"{entry.path}: symlink in workflow directory")
                if entry.name.lower().endswith((".yml", ".yaml")):
                    if len(workflows) >= MAX_WORKFLOW_FILES:
                        raise ScanError(f"{root}: workflow file count exceeds inspection limit")
                    details = entry.stat(follow_symlinks=False)
                    if not stat.S_ISREG(details.st_mode):
                        raise ScanError(f"{entry.path}: workflow entry is not a regular file")
                    workflows.append((Path(entry.path), details))
    except OSError as error:
        raise ScanError(f"{root}: cannot enumerate workflow directory: {error}") from error

    workflows.sort(key=lambda item: item[0].name.casefold())
    total = 0
    for path, details in workflows:
        if details.st_size > MAX_FILE_BYTES:
            raise ScanError(f"{path}: workflow exceeds per-file byte limit")
        if total + details.st_size > MAX_TOTAL_BYTES:
            raise ScanError(f"{root}: workflows exceed aggregate byte limit")
        text, size = read_workflow(path, details, MAX_TOTAL_BYTES - total)
        total += size
        if RETIRED_PATH in text.casefold() or RETIRED_PATH in normalized_source(text):
            raise RetiredPathFound(f"{path}: retired workflow path is present")


try:
    main(sys.argv[1])
except RetiredPathFound as error:
    print(error, file=sys.stderr)
    raise SystemExit(1)
except (OSError, ScanError) as error:
    print(f"cannot safely inspect workflows: {error}", file=sys.stderr)
    raise SystemExit(2)
PY
then
  fail "a workflow references the retired Renovate changelog caller; remove it and regenerate the complete caller set at one immutable contract SHA"
fi
}

EOF
  emit_contract_resolution
  cat <<'EOF' 

work="$(mktemp -d)"
fixture_root="$(mktemp -d)"
trap 'rm -rf "$work" "$fixture_root"' EXIT

python3 "$contract" validate --repo-root "$root"
echo "ok - canonical validation accepts this repository"

# --- the generated set moves as one commit (verJSON/.github #1369) ---------
#
# This suite, the renderer, the changelog caller, the PR gate and the release
# callers are one artifact spread across several files, all generated at one
# contract commit. Regenerating a strict subset leaves the rest behind. Until
# #1369 that invariant was carried only by prose in the generated headers and
# by a Renovate grouping rule; neither reddens when a human regenerates half
# the set by hand, and the per-member assertions further down stop at whichever
# divergence they reach first.
#
# SECURITY BOUNDARY: a member's header is adopter-controlled text. It is read
# here as a CLAIM about which commit produced the file, constrained by these
# patterns to 40 lowercase hex characters, and compared as a string. It is
# never evaluated, sourced, expanded, or used to build a command. The remedy
# printed below is composed from this file's own constants only. ~95 adopter
# repositories call into the hub with this suite; letting an adopter's header
# name what the checker runs would be a privilege escalation across all of them.
#
# Every arm reports POSITIVE evidence. Missing, unreadable, unparsable and
# empty extractions are all divergence findings, never a silent skip: a check
# that reads a malformed member as conformance is the defect class this exists
# to close.
#
# The header states which generator MODE produced the file, and that is part of
# the claim, not decoration: a changelog.yml carrying a `pr-gate` header at the
# right commit is not the changelog caller. Each member below names the modes
# that write its path, so this verdict -- which is advertised as authoritative
# and printed before every per-member assertion -- never agrees with a file it
# has not identified. The declared mode is constrained to lowercase letters and
# hyphens and is PRINTED in a finding; like the pin, it is never evaluated,
# sourced, expanded, or used to build a command.
generated_set_header_pin='^# Generated by verJSON/\.github scripts/gen-changelog-caller\.sh [a-z][a-z-]* ([0-9a-f]{40})( .*)?$'
generated_set_header_mode='^# Generated by verJSON/\.github scripts/gen-changelog-caller\.sh ([a-z][a-z-]*) [0-9a-f]{40}( .*)?$'
generated_set_assign_pin='^CONTRACT_REF="([0-9a-f]{40})"$'
generated_set_comment_pin='^# CONTRACT_REF=([0-9a-f]{40})$'

generated_set_problems=''
generated_set_note() {
  generated_set_problems="$generated_set_problems
  - $1"
}

generated_set_symlink_component() { # generated_set_symlink_component <relative-path>
  local current="$root" part
  local -a parts
  IFS='/' read -ra parts <<< "$1"
  for part in "${parts[@]}"; do
    current="$current/$part"
    if [ -L "$current" ]; then
      printf '%s' "${current#"$root"/}"
      return 0
    fi
  done
  return 1
}

# The remedy in every finding is composed from $mode, a literal in THIS file,
# and $CONTRACT_REF, this file's own constant. Nothing in it is derived from the
# member being reported on: $declared is used only after grep -qxE has matched it
# EXACTLY against $accepted, an alternation that is itself a literal here, so the
# value substituted is one of this file's own constants and not adopter text.
#
# Repair guidance is deliberately prose, never a shell command. The checker
# cannot recover every caller-specific option from a workflow, and a direct `>`
# redirection truncates its target before generation succeeds. The guidance
# names a mode hint when available, asks the operator to inspect the
# existing artifacts for the full mode and options, and directs a complete
# regeneration into a temporary checkout for review before replacing the set.
generated_set_remedy() { # generated_set_remedy <one-mode|alternation> <rel> <note>
  local mode_hint
  case "$1" in
    *[\|{}]*)
      mode_hint="its mode cannot be established by this check; possible modes are $(printf '%s' "$1" | tr -d '{}' | sed 's/|/, /g')"
      ;;
    *)
      mode_hint="mode hint: $1; verify it against existing artifacts"
      ;;
  esac
  printf '%s' "Regenerate the complete generated set at one immutable contract commit. Affected member: $2; $mode_hint. Inspect the existing caller and related generated artifacts to derive the exact mode and all custom generator options; preserve them. Generate into a clean temporary checkout, review the full diff, then replace the committed set together. This diagnostic intentionally prints no single-file command.$3"
}

# The INTERNAL SHAPE of this function is pinned by the hub's
# scripts/ci-gate/changelog-caller-contract.test.sh: $remedy is assigned only by
# the two generated_set_remedy compositions below, and the remedy-safety cases
# drive one arm per member rather than every arm, standing in for the rest
# only while that holds. Any line here that *names* $remedy and is not one of
# those two compositions reddens that pin -- a third composition, an append, a
# rewrite at a use site. Its reach is the name: an indirect write that never
# spells `remedy` (building the variable name in another parameter and using
# `printf -v`, `eval`, `declare -g` or a `local -n` alias) is classified as a
# read and passes. That is a known limit, not a guarantee.
generated_set_check() { # generated_set_check <relative-path> <required|optional> <pin-pattern> <remedy-mode> <accepted-modes|''> [remedy-note]
  local rel="$1" required="$2" pattern="$3" mode="$4" accepted="$5" note="${6:-}"
  local abs="$root/$rel" claims claim count remedy modes mode_count declared symlink_component repair_command quoted_path parent_dir quoted_parent
  remedy="$(generated_set_remedy "$mode" "$rel" "$note")"
  if symlink_component="$(generated_set_symlink_component "$rel")"; then
    printf -v quoted_path '%q' "$symlink_component"
    parent_dir="${rel%/*}"
    printf -v quoted_parent '%q' "$parent_dir"
    repair_command="if [ -L $quoted_path ]; then rm -f -- $quoted_path; else printf '%s\\n' 'Refusing to remove a path that is no longer a symlink: $quoted_path' >&2; exit 1; fi && mkdir -p -- $quoted_parent"
    generated_set_note "$rel traverses symlinked path component $symlink_component, so its pin cannot be compared with $CONTRACT_REF. Safe path repair preserves the symlink target: \`$repair_command\`. Run it before regenerating the whole set; do not redirect into a symlink. $remedy"
    return 0
  fi
  if [ ! -e "$abs" ]; then
    if [ "$required" = required ]; then
      generated_set_note "$rel is absent, so nothing establishes that member at $CONTRACT_REF. $remedy"
    fi
    return 0
  fi
  if [ ! -f "$abs" ] || [ ! -r "$abs" ]; then
    generated_set_note "$rel is present but not a readable regular file, so its pin cannot be compared with $CONTRACT_REF. $remedy"
    return 0
  fi
  if [ -n "$accepted" ]; then
    modes="$(sed -nE "s|$generated_set_header_mode|\1|p" "$abs" 2>/dev/null)" || modes=''
    mode_count=0
    if [ -n "$modes" ]; then
      mode_count="$(printf '%s\n' "$modes" | wc -l | tr -d ' ')"
    fi
    if [ "$mode_count" -ne 1 ]; then
      generated_set_note "$rel declares $mode_count generator-mode headers; a member states exactly one, so nothing in it identifies which mode produced it and its pin claims nothing about this member. $remedy"
      return 0
    fi
    declared="$modes"
    if ! printf '%s\n' "$declared" | grep -qxE "$accepted"; then
      generated_set_note "$rel declares generator mode '$declared', which does not write this path, so its pin claims nothing about this member. $remedy"
      return 0
    fi
    # $declared matched $accepted exactly, so it is one of this file's own mode
    # literals. Passing it through makes the prose identify the mode declared by
    # this member; custom generator options still have to be inspected in the
    # existing artifacts before regeneration.
    remedy="$(generated_set_remedy "$declared" "$rel" "$note")"
  fi
  if ! claims="$(sed -nE "s|$pattern|\1|p" "$abs" 2>/dev/null)"; then
    generated_set_note "$rel could not be scanned for a pin declaration, so it cannot be compared with $CONTRACT_REF. $remedy"
    return 0
  fi
  count=0
  if [ -n "$claims" ]; then
    count="$(printf '%s\n' "$claims" | wc -l | tr -d ' ')"
  fi
  if [ "$count" -eq 0 ]; then
    generated_set_note "$rel declares no contract pin this suite can read, so nothing in it claims $CONTRACT_REF. $remedy"
    return 0
  fi
  if [ "$count" -gt 1 ]; then
    generated_set_note "$rel declares $count contract pins ($(printf '%s' "$claims" | tr '\n' ' ')); a member states exactly one, and $CONTRACT_REF cannot be matched against several. $remedy"
    return 0
  fi
  claim="$claims"
  if [ "$claim" != "$CONTRACT_REF" ]; then
    generated_set_note "$rel is still at $claim while this suite was generated at $CONTRACT_REF. $remedy"
  fi
  return 0
}

# Where several modes write one path, the remedy names all of them and says how
# they differ. A remedy hardcoded to one mode is worse than no remedy on ~95
# repositories: following `generated-artifacts` on a repository that adopted
# `generated-artifacts-with-adr-index` silently drops `adr-index: true`, the
# pinned scripts/gen-adr-index.sh, and the validate_adr_generator path with it.
generated_set_check .github/workflows/changelog.yml           required "$generated_set_header_pin" \
  '{generated-artifacts|generated-artifacts-with-adr-index|workflow}' \
  'generated-artifacts|generated-artifacts-with-adr-index|workflow' \
  " Name the mode this repository already adopted: generated-artifacts-with-adr-index also wires adr-index: true and the pinned scripts/gen-adr-index.sh, and workflow is the compatibility alias."
generated_set_check .github/workflows/changelog-contract.yml  required "$generated_set_header_pin" pr-gate pr-gate
generated_set_check scripts/render-next.sh                    required "$generated_set_assign_pin" renderer renderer
# This suite is itself a member of the set it checks, so its pin claim is read
# out of the file the comparison value was assigned from and the "still at" arm
# cannot fire for it. It stays enumerated because SOMETHING has to fire for it:
# repinning the suite by adding a second CONTRACT_REF line rather than
# regenerating leaves a file that is half-old and half-new, which is precisely
# the partial regeneration this check exists to catch, and dropping the member
# from the enumeration loses that entirely.
#
# What fires is a narrower claim than it looks. The multiplicity arm below is
# not load-bearing for DETECTION here: with two CONTRACT_REF lines the extracted
# claim is a two-line string, so the trailing mismatch arm reports the member in
# any case. The multiplicity arm decides only which MESSAGE the reader gets --
# "declares 2 contract pins", naming the actual fault, rather than a mismatch
# against a value that is itself one of the two. The covering suite therefore
# asserts that wording, because an assertion on the member alone stays green
# with the arm deleted.
generated_set_check scripts/changelog-contract.test.sh        required "$generated_set_assign_pin" contract-test contract-test
# Optional members: a release caller, release proposer or the ADR index
# legitimately does not carry the file. Once present, it is held to the same
# pin as everything else.
generated_set_check .github/workflows/release.yml             optional "$generated_set_header_pin" \
  '{release-node|release-artifact|release-snapshot}' \
  'release-node|release-artifact|release-snapshot' \
  " Name the mode this repository already adopted: release-artifact publishes GitHub Release assets, and release-snapshot publishes nothing from the release workflow."
generated_set_check .github/workflows/release-propose.yml     optional "$generated_set_header_pin" release-propose release-propose
# The ADR index test is held to the pin here even when the caller does not set
# `adr-index: true`. validate_adr_generator's stronger digest comparison runs
# only under that key, so a repository that regenerated changelog.yml WITHOUT
# adr-index and left these files behind -- a partial regeneration -- has no
# other check on them.
generated_set_check scripts/gen-adr-index.sh                  optional "$generated_set_header_pin" adr-index-generator adr-index-generator
generated_set_check scripts/gen-adr-index.test.sh             optional "$generated_set_comment_pin" adr-index-test adr-index-test

if [ -n "$generated_set_problems" ]; then
  fail "the generated adopter set is not atomic. Regenerating a subset is the divergence scripts/gen-changelog-caller.sh exists to prevent: regenerate every member at one commit. This suite is pinned at $CONTRACT_REF and these members disagree:$generated_set_problems"
fi
echo "ok - every generated member of the adopter set pins $CONTRACT_REF"
# .github/CODEOWNERS is a required member of the adopter set (ADR 0210): the
# organization ruleset main-protection requires code-owner review, and that
# rule asks for nothing in a repository without a CODEOWNERS file. The file is
# generated, so it is held to the exact bytes the contract renders at
# $CONTRACT_REF; a competing CODEOWNERS location would take precedence over the
# canonical one and is refused as well.
codeowners_org="${EXPECTED_CODEOWNERS_ORG:-verJSON}"
if [ -n "${GITHUB_REPOSITORY_OWNER:-}" ] &&
   [ "${codeowners_org,,}" != "${GITHUB_REPOSITORY_OWNER,,}" ]; then
  fail "CODEOWNERS organization does not match this repository owner"
fi
codeowners_remedy="Generate it with: scripts/gen-changelog-caller.sh codeowners $CONTRACT_REF ${EXPECTED_CODEOWNERS_ORG:+--codeowners-org $EXPECTED_CODEOWNERS_ORG --codeowners-team $EXPECTED_CODEOWNERS_TEAM } > .github/CODEOWNERS (regenerate the whole adopter set at one commit)"
[ -n "$EXPECTED_CODEOWNERS_SHA256" ] \
  || fail "this suite carries no CODEOWNERS pin; regenerate it with scripts/gen-changelog-caller.sh contract-test $CONTRACT_REF"
[ ! -L "$root/.github" ] && [ ! -L "$root/.github/CODEOWNERS" ] \
  || fail ".github/CODEOWNERS must be a regular repository file, not reached through a symlink. $codeowners_remedy"
[ -f "$root/.github/CODEOWNERS" ] \
  || fail ".github/CODEOWNERS is absent, so main-protection's code-owner review requirement asks for nothing here. $codeowners_remedy"
[ "$(contract_digest_of "$root/.github/CODEOWNERS")" = "$EXPECTED_CODEOWNERS_SHA256" ] \
  || fail ".github/CODEOWNERS is not the generated artifact at $CONTRACT_REF (hand-edited, stale, or from another pin). $codeowners_remedy"
for competing in CODEOWNERS docs/CODEOWNERS; do
  [ ! -e "$root/$competing" ] && [ ! -L "$root/$competing" ] \
    || fail "$competing competes with .github/CODEOWNERS; GitHub reads only the first location it finds, so remove it after preserving its ownership intent in the canonical file"
done
echo "ok - .github/CODEOWNERS is the generated artifact at $CONTRACT_REF"

# Fail closed on a retired privileged Renovate writer path after generated-set
# and CODEOWNERS layout checks, before the expensive workflow-shape and fixture
# loops. Dual-fault adopters with a retired writer still see that diagnostic
# before fixture noise; CODEOWNERS symlink refusals keep precedence (ADR 0224
# amendment 2026-11-17, #1977 A-3).
# BEGIN early-retired-caller-scan
scan_retired_callers
echo "ok - no retired Renovate fragment-writer path remains in workflows"
# END early-retired-caller-scan

[ -f "$pr_gate_workflow" ] \
  || fail "$pr_gate_workflow is missing. Generate it with: scripts/gen-changelog-caller.sh pr-gate $CONTRACT_REF > .github/workflows/changelog-contract.yml"
# The gate runs pull-request code, so its whole file is the isolation boundary
# (ADR 0165, ADR 0235), not a few lines of it. Its header records the one option
# pr-gate takes; the file must equal, byte for byte, what pr-gate writes at this
# pin for that option. A hand-edited runner or trigger, a header over a different
# body, another job (with or without `runs-on`, however its keys are spelled) and
# a YAML merge key are all differences from that file.
pr_gate_header="$(grep -m1 '^# Generated by verJSON/\.github scripts/gen-changelog-caller\.sh ' "$pr_gate_workflow" || true)"
pr_gate_runner_labels=''
case "$pr_gate_header" in
  "# Generated by verJSON/.github scripts/gen-changelog-caller.sh pr-gate $CONTRACT_REF")
    pr_gate_option=''
    pr_gate_runs_on=ubuntu-24.04
    ;;
  "# Generated by verJSON/.github scripts/gen-changelog-caller.sh pr-gate $CONTRACT_REF --untrusted-runner "*)
    pr_gate_runner_labels="${pr_gate_header##* --untrusted-runner }"
    [[ "$pr_gate_runner_labels" =~ ^[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789_.-]*(,[abcdefghijklmnopqrstuvwxyz0123456789][abcdefghijklmnopqrstuvwxyz0123456789_.-]*)*$ ]] \
      || fail "$pr_gate_workflow records an --untrusted-runner value pr-gate does not accept"
    pr_gate_option=" --untrusted-runner $pr_gate_runner_labels"
    pr_gate_runs_on="[${pr_gate_runner_labels//,/, }]"
    ;;
  *)
    fail "$pr_gate_workflow is not the generated PR gate at $CONTRACT_REF"
    ;;
esac
pr_gate_expected="$(sed 's/^|//' <<<"$EXPECTED_PR_GATE")"
pr_gate_expected="${pr_gate_expected//@@PR_GATE_RUNNER_OPTION@@/$pr_gate_option}"
pr_gate_expected="${pr_gate_expected//@@PR_GATE_RUNS_ON@@/$pr_gate_runs_on}"
cmp -s "$pr_gate_workflow" <(printf '%s\n' "$pr_gate_expected") \
  || fail "$pr_gate_workflow differs from the PR gate pr-gate writes at $CONTRACT_REF for its recorded options; regenerate it rather than editing it"
echo "ok - $pr_gate_workflow is the generated PR gate at $CONTRACT_REF"

# One pin, shared by every generated artifact: local rendering must predict the
# CI run that gates the PR, and the release must write the shape both assumed.
[ "$(grep -Ec '^  changelog:$' "$validation_workflow")" = 1 ] \
  || fail "$validation_workflow does not publish the required changelog / validate context"
validation_job="$(awk '
  /^jobs:$/ { in_jobs = 1; next }
  in_jobs && /^[^ ]/ { exit }
  in_jobs && /^  changelog:$/ { capture = 1; print; next }
  capture && /^  [^ ]/ { exit }
  capture { print }
' "$validation_workflow")"
[ "$(grep -Ec '^    [^[:space:]#]' <<<"$validation_job")" = 2 ] \
  || fail "$validation_workflow changelog job may contain only the canonical uses and with fields; name, strategy, matrix, and other check-shaping fields are forbidden"
[ "$(grep -Ec '^    with:$' <<<"$validation_job")" = 1 ] \
  || fail "$validation_workflow changelog inputs must be nested under exactly one canonical with mapping"
[ "$(grep -Ec '^    uses: verJSON/\.github/\.github/workflows/generated-artifacts\.yml@[0123456789abcdef]{40}$' <<<"$validation_job")" = 1 ] \
  && grep -qE "^    uses: verJSON/\\.github/\\.github/workflows/generated-artifacts\\.yml@$CONTRACT_REF$" <<<"$validation_job" \
  || fail "$validation_workflow does not call generated-artifacts.yml at the shared pin"
[ "$(grep -Ec '^      changelog: true$' <<<"$validation_job")" = 1 ] \
  || fail "$validation_workflow does not enable changelog validation"
[ "$(grep -Ec '^      contract_ref: [0123456789abcdef]{40}$' <<<"$validation_job")" = 1 ] \
  && grep -qE "^      contract_ref: $CONTRACT_REF$" <<<"$validation_job" \
  || fail "$validation_workflow does not pass the pinned contract_ref"
expected_input_count=2
if grep -qE '^      adr-index: true$' <<<"$validation_job"; then
  expected_input_count=3
fi
[ "$(grep -Ec '^      [^[:space:]#][^:]*:' <<<"$validation_job")" = "$expected_input_count" ] \
  || fail "$validation_workflow changelog inputs must be exactly changelog and contract_ref, plus optional canonical adr-index"
validate_optional_adr_artifacts() {
  local adr_generator="$root/scripts/gen-adr-index.sh"
  local adr_generator_test="$root/scripts/gen-adr-index.test.sh"
  if [ -L "$adr_generator" ]; then
    fail "$adr_generator must be a regular file, not a symlink"
  elif [ -e "$adr_generator" ]; then
    [ -n "$ADR_INDEX_SHA256" ] \
      || fail "$adr_generator is present but there is no canonical generator at $CONTRACT_REF"
    [ -f "$adr_generator" ] && [ -r "$adr_generator" ] \
      || fail "$adr_generator is present but is not a readable regular file"
    [ "$(contract_digest_of "$adr_generator")" = "$ADR_INDEX_SHA256" ] \
      || fail "$adr_generator is not the generator pinned at $CONTRACT_REF. Regenerate the canonical ADR-index generator at $CONTRACT_REF in a clean temporary checkout, review it, and replace this file only after generation succeeds."
  fi
  if [ -e "$adr_generator_test" ] || [ -L "$adr_generator_test" ]; then
    [ ! -L "$adr_generator_test" ] \
      || fail "$adr_generator_test must be a regular file, not a symlink"
    [ -n "$ADR_INDEX_TEST_SHA256" ] \
      || fail "$adr_generator_test is present but there is no canonical test at $CONTRACT_REF"
    [ -f "$adr_generator_test" ] && [ -r "$adr_generator_test" ] \
      || fail "$adr_generator_test is present but is not a readable regular file"
    [ "$(contract_digest_of "$adr_generator_test")" = "$ADR_INDEX_TEST_SHA256" ] \
      || fail "$adr_generator_test is not the test pinned at $CONTRACT_REF. Replace it with the canonical ADR-index test generated at $CONTRACT_REF in a clean temporary checkout after reviewing it."
  fi
}

validate_adr_generator() {
  adr_generator="$root/scripts/gen-adr-index.sh"
  [ -n "$ADR_INDEX_SHA256" ] \
    || fail "adr-index: true has no canonical generator at $CONTRACT_REF"
  [ -x "$adr_generator" ] \
    || fail "adr-index: true requires the pinned scripts/gen-adr-index.sh. Generate the canonical ADR-index generator at $CONTRACT_REF in a clean temporary checkout, review it, then add it and mark it executable only after generation succeeds."
  # The generator ships with the suite that covers it. A hand-written local copy
  # is not equivalent: one asserted only rejections, so every fixture being
  # malformed kept it green for months (#1380). Executability is deliberately
  # not required — adopters invoke it as `bash scripts/gen-adr-index.test.sh`.
  adr_generator_test="$root/scripts/gen-adr-index.test.sh"
  [ -f "$adr_generator_test" ] \
    || fail "adr-index: true requires the pinned scripts/gen-adr-index.test.sh. Generate the canonical ADR-index test at $CONTRACT_REF in a clean temporary checkout, review it, then add it only after generation succeeds."
}
validate_optional_adr_artifacts
if grep -qE '^ +adr-index: true$' "$validation_workflow"; then
  validate_adr_generator
fi
changelog_caller_count=0
for candidate in "$root"/.github/workflows/*.yml "$root"/.github/workflows/*.yaml; do
  [ -f "$candidate" ] || continue
  capable_calls="$(grep -Ec "^    uses:[[:space:]]*['\"]?(verJSON/\.github/\.github/workflows/(generated-artifacts|changelog-validate)\.yml@|\./\.github/workflows/changelog-validate\.yml)" "$candidate" || true)"
  changelog_caller_count=$((changelog_caller_count + capable_calls))
done
[ "$changelog_caller_count" -eq 1 ] \
  || fail "workflow set contains $changelog_caller_count reusable callers capable of publishing changelog / validate; keep only .github/workflows/changelog.yml"
if [ -e "$release_propose_workflow" ]; then
  [ -f "$root/.github/workflows/release.yml" ] \
    || fail "$release_propose_workflow requires the generated .github/workflows/release.yml dispatch target"
  provenance="$(grep -E "^# Generated by verJSON/\.github scripts/gen-changelog-caller\.sh release-propose $CONTRACT_REF --autonomy (propose|dispatch)$" "$release_propose_workflow" || true)"
  [ "$(printf '%s\n' "$provenance" | grep -c .)" -eq 1 ] \
    || fail "$release_propose_workflow is not the generated release-propose caller at $CONTRACT_REF"
  autonomy="${provenance##*--autonomy }"
  if [ "$autonomy" = propose ]; then
    reusable_workflow="release-propose.yml"
  else
    reusable_workflow="release-dispatch.yml"
  fi
  [ "$(grep -Ec '^ +uses: verJSON/\.github/\.github/workflows/release-(propose|dispatch)\.yml@[0123456789abcdef]{40}$' "$release_propose_workflow")" -eq 1 ] \
    && grep -qE "^ +uses: verJSON/\.github/\.github/workflows/$reusable_workflow@$CONTRACT_REF$" "$release_propose_workflow" \
    || fail "$release_propose_workflow does not call $reusable_workflow at the shared pin"
  [ "$(grep -Ec '^ +contract_ref: [0123456789abcdef]{40}$' "$release_propose_workflow")" -eq 1 ] \
    && grep -qE "^ +contract_ref: $CONTRACT_REF$" "$release_propose_workflow" \
    || fail "$release_propose_workflow does not pass the shared pinned contract_ref"
  ! grep -qE '^ +autonomy:' "$release_propose_workflow" \
    || fail "$release_propose_workflow must select autonomy through its reusable workflow path"
  grep -qE '^  workflow_dispatch:$' "$release_propose_workflow" \
    && ! grep -qE '^  (push|pull_request|pull_request_target):' "$release_propose_workflow" \
    || fail "$release_propose_workflow must be operator triggered, never release-on-merge"
  if [ "$autonomy" = dispatch ]; then
    ! grep -qE '^  schedule:$' "$release_propose_workflow" \
      || fail "$release_propose_workflow dispatch cannot be scheduled"
  else
    grep -qE '^  schedule:$' "$release_propose_workflow" \
      || fail "$release_propose_workflow proposal must include its schedule"
  fi
  proposer_job="$(awk '
    /^  release-propose:[[:space:]]*$/ { capture = 1 }
    capture && /^  [A-Za-z0-9_.-]+:[[:space:]]*$/ && $0 !~ /^  release-propose:/ { exit }
    capture { print }
  ' "$release_propose_workflow")"
  grep -qE '^ +contents: read$' <<<"$proposer_job" \
    || fail "$release_propose_workflow proposer job lacks contents-read"
  if [ "$autonomy" = propose ]; then
    grep -qE '^ +issues: write$' <<<"$proposer_job" \
      && ! grep -qE '^ +actions: write$' <<<"$proposer_job" \
      || fail "$release_propose_workflow propose mode must grant issues-write and not actions-write"
  else
    grep -qE '^ +actions: write$' <<<"$proposer_job" \
      && ! grep -qE '^ +issues: write$' <<<"$proposer_job" \
      || fail "$release_propose_workflow dispatch mode must grant actions-write and not issues-write"
  fi
fi
grep -q "CONTRACT_REF=\"$CONTRACT_REF\"" "$renderer" \
  || fail "$renderer does not pin the same contract commit"
cat >"$work/release-shape.py" <<'RELEASE_SHAPE_PY'
"""Structural checks on a release caller, on a bare python3.

Only two properties live here, both of which a line-oriented grep gets wrong in
ways that report green:

  * the trigger set must be EXACTLY {workflow_dispatch}. A blocklist accepts
    every trigger nobody listed, and an anchor on a bare `on:` line never sees
    the flow spelling `on: {workflow_dispatch: {...}, push: {...}}`.
  * package credentials belong only in the scriptless dependency acquisition
    step. Lifecycle and verification code must run after that step has ended.
  * actions/checkout must not persist Git credentials into repository code.
  * a package-less tree's Node-based verification hook runs on the
    configured Node version (#1906).

Anything this parser cannot read confidently is an error, never a pass.
"""
import hashlib
import json
import os
import re
import shlex
import subprocess
import sys
import tempfile

path = sys.argv[1]
problems = []


def pinned_action(variable, action):
    """The generator's one declaration of an action pin, without its tag comment."""
    uses = os.environ.get(variable, "").split(" #", 1)[0]
    if not re.fullmatch(re.escape(action) + r"@[0-9a-f]{40}", uses):
        sys.stderr.write("FAIL - %s %s does not name a pinned %s\n" % (path, variable, action))
        raise SystemExit(1)
    return uses


RELEASE_CHECKOUT = pinned_action("EXPECTED_RELEASE_CHECKOUT", "actions/checkout")
RELEASE_SETUP_NODE = pinned_action("EXPECTED_RELEASE_SETUP_NODE", "actions/setup-node")
RELEASE_CACHE_SAVE = pinned_action("EXPECTED_RELEASE_CACHE_SAVE", "actions/cache/save")

with open(path, encoding="utf-8") as handle:
    raw_text = handle.read()
# str.splitlines() breaks lines at characters a YAML 1.2 parser reads as
# content (NEL, LS, PS, and C0/C1 controls), so the lines below would not be
# the lines Actions parses. None appears in a generated caller (ADR 0099).
LINE_BREAK_DISAGREEMENT = re.compile("[\x00-\x08\x0b-\x1f\x7f-\x9f\u2028\u2029\ufeff]")
line_break_disagreement = LINE_BREAK_DISAGREEMENT.search(raw_text)
raw_lines = raw_text.splitlines()


def strip_comment(line):
    """Drop a trailing comment without touching a `#` inside a quoted scalar."""
    out = []
    quote = None
    for index, char in enumerate(line):
        if quote:
            out.append(char)
            if char == quote:
                quote = None
            continue
        if char in "'\"":
            quote = char
            out.append(char)
            continue
        if char == "#" and (index == 0 or line[index - 1] in " \t"):
            break
        out.append(char)
    return "".join(out).rstrip()


lines = [strip_comment(line) for line in raw_lines]

# The emitted suite runs on a bare python3 with no YAML parser (see the
# release-shape docstring), so it cannot decode the caller the way Actions
# does. Instead it reads the file with this scanner, which follows YAML's
# node structure line by line, and refuses every construct after which its
# reading could part from the parser's: a YAML escape (any backslash outside
# block scalar bodies and comments), a quoted scalar or flow collection left
# open at the end of a line, an escaped quote inside a single-quoted scalar, a
# tag, anchor or alias, a document marker or directive, a tab in indentation, a
# block scalar indentation indicator, a block scalar header with no key or
# sequence entry on its line (its parent column is on an earlier line), a block
# scalar line indented less than its first line, and (above) any character
# splitlines() and YAML disagree on. A block scalar body is the lines indented
# past the node the header follows on its line, quoted and flow keys included.
# No generated caller uses any of them. In what remains, a decoded scalar
# differs from its raw text only by its quote delimiters, its indentation, and
# line folding, which replaces a line break and the whitespace around it with a
# space or a newline and so never joins text across a break. Every `${{`, `}}`,
# quote and context name a decoded value holds is therefore in the raw text
# the context scan reads. This is not "decoded equals raw": folding and
# indentation still differ, and the scan's patterns allow whitespace for that
# reason (ADR 0099, 2026-10-19).
PROPERTY_OR_ALIAS = "!&*"


def scan_yaml_lines(source_lines):
    """Read lines as YAML structure; refuse what this reading cannot follow.

    Returns (full-line comment indices, refusals as (line number, reason),
    the lines with every YAML comment blanked to spaces so offsets hold, and
    the indices of block scalar body lines, which are content and stay raw).
    """
    comments = set()
    refusals = []
    blanked = list(source_lines)
    block_lines = set()
    block_parent = None
    block_content = None
    for number, line in enumerate(source_lines):
        indentation = len(line) - len(line.lstrip(" "))
        if block_parent is not None:
            if not line.strip():
                block_lines.add(number)
                continue
            if indentation > block_parent:
                block_lines.add(number)
                if block_content is None:
                    block_content = indentation
                elif indentation < block_content:
                    refusals.append((number + 1, "a block scalar line indented less than its first line"))
                continue
            block_parent = None
            block_content = None
        if not line.strip():
            continue
        if line[indentation:indentation + 1] == "\t":
            refusals.append((number + 1, "a tab in indentation"))
            continue
        if line.lstrip().startswith("#"):
            comments.add(number)
            blanked[number] = " " * len(line)
            continue
        if line.startswith("%") or (
            line[:3] in ("---", "...") and line[3:4] in ("", " ", "\t")
        ):
            refusals.append((number + 1, "a YAML document marker or directive"))
            continue
        if "\\" in line:
            refusals.append((number + 1, "a backslash, which YAML may decode as an escape"))
        position = indentation
        node_start = True
        key_column = indentation
        # A block scalar's body indents past its parent node. Only a key or
        # sequence entry on the header's own line shows that parent's column.
        parent_on_line = False
        scalar_start = None
        flow_depth = 0
        length = len(line)
        while position < length:
            char = line[position]
            if char in " \t":
                position += 1
                continue
            if char == "#" and position > 0 and line[position - 1] in " \t":
                blanked[number] = line[:position] + " " * (length - position)
                break
            if flow_depth and line.startswith("${{", position):
                refusals.append((number + 1, "an expression inside a flow collection"))
                break
            if node_start:
                scalar_start = position
                following = line[position + 1:position + 2]
                if flow_depth == 0 and char not in "|>":
                    # Every block node, quoted and flow keys included, is the
                    # parent a block scalar header after it indents past.
                    key_column = position
                if flow_depth == 0 and char in "-?:" and following in ("", " ", "\t"):
                    parent_on_line = True
                    position += 1
                    continue
                if char in PROPERTY_OR_ALIAS:
                    refusals.append((number + 1, "a YAML tag, anchor or alias"))
                    break
                if char in "'\"":
                    close = position + 1
                    while close < length and line[close] != char:
                        close += 1
                    if close >= length:
                        refusals.append((number + 1, "a quoted scalar left open at the end of a line"))
                        break
                    if char == "'" and line[close + 1:close + 2] == "'":
                        refusals.append((number + 1, "an escaped quote inside a single-quoted scalar"))
                        break
                    if flow_depth and "${{" in line[position:close]:
                        refusals.append((number + 1, "an expression inside a flow collection"))
                        break
                    position = close + 1
                    node_start = False
                    continue
                if char in "[{":
                    flow_depth += 1
                    position += 1
                    continue
                if flow_depth == 0 and char in "|>":
                    header, comment, _ = line[position + 1:].partition(" #")
                    if not parent_on_line:
                        refusals.append((number + 1, "a block scalar header with no key or sequence entry on its line"))
                    elif header.rstrip() not in ("", "+", "-"):
                        refusals.append((number + 1, "a block scalar indentation indicator"))
                    else:
                        block_parent = key_column
                        if comment:
                            comment_start = position + 1 + len(header)
                            blanked[number] = line[:comment_start] + " " * (length - comment_start)
                    break
                node_start = False
            if flow_depth and char in ",[{":
                flow_depth += char in "[{"
                node_start = True
                position += 1
                continue
            if flow_depth and char in "]}":
                flow_depth -= 1
                position += 1
                continue
            if char == ":" and (flow_depth or line[position + 1:position + 2] in ("", " ", "\t")):
                if scalar_start is not None and "${{" in line[scalar_start:position]:
                    refusals.append((number + 1, "an expression in a mapping key"))
                    break
                parent_on_line = parent_on_line or flow_depth == 0
                node_start = True
                position += 1
                continue
            position += 1
        if flow_depth > 0:
            refusals.append((number + 1, "a flow collection left open at the end of a line"))
    return comments, refusals, blanked, block_lines


def yaml_comment_indices(source_lines):
    """Indices of full-line YAML comments; a `#` line inside a block scalar is content."""
    return scan_yaml_lines(source_lines)[0]


_, unreadable_yaml, BLANKED_LINES, BLOCK_SCALAR_LINES = scan_yaml_lines(raw_lines)
if line_break_disagreement is not None:
    unreadable_yaml.insert(0, (
        raw_text.count("\n", 0, line_break_disagreement.start()) + 1,
        "a control, line-separator or byte-order-mark character",
    ))
if unreadable_yaml:
    line_number, refusal = unreadable_yaml[0]
    problems.append(
        "uses YAML the release-shape check cannot read: %s at line %d (#1712)"
        % (refusal, line_number)
    )


def mapping_entry(text):
    """Return a strict scalar mapping key/value; reject YAML ambiguity."""
    quote = None
    colon = None
    for index, char in enumerate(text):
        if quote:
            if char == quote:
                quote = None
            continue
        if char in "'\"":
            quote = char
        elif char == ":":
            colon = index
            break
        elif char in "{}[]&*!":
            raise ValueError("flow collections, tags, and aliases are unsupported")
    if quote or colon is None:
        raise ValueError("malformed mapping entry")
    raw_key = text[:colon].strip()
    if not raw_key or raw_key == "<<":
        raise ValueError("empty or merged mapping key")
    quoted = len(raw_key) >= 2 and raw_key[0] == raw_key[-1] and raw_key[0] in "'\""
    if quoted:
        key = raw_key[1:-1]
        if raw_key[0] in key or "\\" in key:
            raise ValueError("escaped mapping keys are unsupported")
    else:
        if not re.fullmatch(r"[A-Za-z0-9_.-]+", raw_key):
            raise ValueError("non-plain mapping key")
        key = raw_key
    return key, quoted, text[colon + 1:].strip()


def yaml_mapping_keys(source_lines):
    """Read mapping keys including quoted keys; unsupported escaped keys fail closed."""
    keys = []
    for line in source_lines:
        text = line.strip()
        if text.startswith("-"):
            text = text[1:].lstrip()
        if not text or ":" not in text:
            continue
        raw_key = text.split(":", 1)[0].strip()
        if raw_key[:1] in ("'", '"') and "\\" in raw_key:
            return None
        try:
            key, _, _ = mapping_entry(text)
        except ValueError:
            continue
        keys.append(key)
    return keys


def trigger_identity(key, quoted):
    if quoted:
        return "on" if key == "on" else None
    return "on" if key.casefold() in {"y", "yes", "true", "on"} else None


def release_mode_and_defaults():
    provenance_prefix = (
        "# Generated by verJSON/.github scripts/gen-changelog-caller.sh "
    )
    provenance = [line for line in raw_lines if line.startswith(provenance_prefix)]
    if len(provenance) != 1:
        problems.append("requires exactly one canonical generator provenance line")
        return "", "v", ""
    try:
        tokens = shlex.split(provenance[0][len(provenance_prefix):])
    except ValueError as error:
        problems.append(f"has malformed generator provenance: {error}")
        return "", "v", ""
    mode = tokens[0] if tokens else ""

    def values(name):
        found = []
        for index, token in enumerate(tokens):
            if token != name:
                continue
            if index + 1 >= len(tokens):
                problems.append(f"has {name} without a value in generator provenance")
                continue
            found.append(tokens[index + 1])
        return found

    prefixes = values("--default-prefix")
    components = values("--default-component")
    if not prefixes and not components:
        return mode, "v", ""
    if len(prefixes) != 1 or len(components) != 1:
        problems.append(
            "must declare --default-prefix and --default-component exactly once together"
        )
        return mode, "v", ""
    prefix = prefixes[0]
    component = components[0]
    if re.fullmatch(r"[a-z0-9][a-z0-9._-]*-v", prefix) is None:
        problems.append("has an invalid component release default prefix")
    if re.fullmatch(r"[a-z0-9](?:[a-z0-9._-]{0,62}[a-z0-9])?", component) is None:
        problems.append("has an invalid component release default component")
    return mode, prefix, component


def generator_provenance_tokens():
    provenance_prefix = (
        "# Generated by verJSON/.github scripts/gen-changelog-caller.sh "
    )
    provenance = [line for line in raw_lines if line.startswith(provenance_prefix)]
    if len(provenance) != 1:
        return None
    try:
        return shlex.split(provenance[0][len(provenance_prefix):])
    except ValueError:
        return None


def expected_package_directories_assignment():
    tokens = generator_provenance_tokens()
    if tokens is None:
        return None
    try:
        caller_package_directories = json.loads(
            os.environ.get("RELEASE_CALLER_PACKAGE_DIRS_JSON", "")
        )
    except ValueError:
        return None
    if (
        not isinstance(caller_package_directories, list)
        or not caller_package_directories
        or any(
            not isinstance(directory, str)
            or re.fullmatch(
                r"[A-Za-z0-9._][A-Za-z0-9._-]*(/[A-Za-z0-9._][A-Za-z0-9._-]*)*",
                directory,
            ) is None
            or (directory != "." and any(
                segment in (".", "..") for segment in directory.split("/")
            ))
            for directory in caller_package_directories
        )
        or len(set(caller_package_directories)) != len(caller_package_directories)
    ):
        return None
    package_directories = ["."]
    package_directory_mode = None
    index = 2
    while index < len(tokens):
        option = tokens[index]
        if option not in ("--package-dir", "--only-package-dir"):
            index += 1
            continue
        if index + 1 >= len(tokens):
            return None
        directory = tokens[index + 1]
        if not re.fullmatch(
            r"[A-Za-z0-9._][A-Za-z0-9._-]*(/[A-Za-z0-9._][A-Za-z0-9._-]*)*",
            directory,
        ):
            return None
        if directory != "." and any(
            segment in (".", "..") for segment in directory.split("/")
        ):
            return None
        if package_directory_mode is not None and option != package_directory_mode:
            return None
        if package_directory_mode is None and option == "--only-package-dir":
            package_directories = []
        package_directory_mode = option
        if directory in package_directories:
            return None
        package_directories.append(directory)
        index += 2
    if package_directories != caller_package_directories:
        return None
    package_directories_shell = " ".join(
        shlex.quote(directory) for directory in package_directories
    )
    return "package_dirs=(" + package_directories_shell + ")"


def expected_setup_node_inputs():
    tokens = generator_provenance_tokens()
    if tokens is None:
        return None
    values = {"--scope": "@verjson", "--node-version": "24"}
    for option in values:
        found = [
            tokens[index + 1]
            for index, token in enumerate(tokens[:-1])
            if token == option
        ]
        if len(found) > 1:
            return None
        if found:
            values[option] = found[0]
    scope = values["--scope"]
    node_version = values["--node-version"]
    if (
        re.fullmatch(r"@[a-z0-9][a-z0-9._~-]*", scope) is None
        or len(scope) > 214
        or re.fullmatch(r"(0|[1-9][0-9]*)(\.(0|[1-9][0-9]*)){0,2}", node_version) is None
    ):
        return None
    return {
        "node-version": "${{ '" + node_version + "' }}",
        "registry-url": "https://npm.pkg.github.com",
        "scope": "'" + scope + "'",
        "package-manager-cache": "false",
    }


release_mode, release_default_prefix, release_default_component = release_mode_and_defaults()
completion_required = os.environ.get("EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED") == "true"
release_default_prefix_yaml = (
    "v" if release_default_prefix == "v" else f"'{release_default_prefix}'"
)
release_default_component_yaml = (
    "''" if not release_default_component else f"'{release_default_component}'"
)


EXPECTED_TRIGGER_BLOCK = (
    (2, "workflow_dispatch:"),
    (4, "inputs:"),
    (6, "version:"),
    (8, "description: Optional exact SemVer tag; blank derives the next version and requires expected_head"),
    (8, "required: false"),
    (8, "type: string"),
    (8, "default: ''"),
    (6, "prefix:"),
    (8, "description: Exact version namespace prefix; independent from component"),
    (8, "required: false"),
    (8, "type: string"),
    (8, f"default: {release_default_prefix_yaml}"),
    (6, "expected_head:"),
    (8, "description: Required when version is blank; exact default-branch commit you previewed (40 lowercase hex)"),
    (8, "required: false"),
    (8, "type: string"),
    (8, "default: ''"),
    (6, "selector_digest:"),
    (8, "description: Canonical selection digest; optional for a blank version, otherwise paired with expected_head"),
    (8, "required: false"),
    (8, "type: string"),
    (8, "default: ''"),
    (6, "fragments:"),
    (8, "description: Newline-separated NEXT fragment filenames; empty selects the requested component stream"),
    (8, "required: false"),
    (8, "type: string"),
    (8, "default: ''"),
    (6, "component:"),
    (8, "description: Optional component stream; empty selects only unscoped fragments"),
    (8, "required: false"),
    (8, "type: string"),
    (8, f"default: {release_default_component_yaml}"),
)
if completion_required:
    EXPECTED_TRIGGER_BLOCK += (
        (6, "gateway_completion:"),
        (8, "description: Signed completion for the explicit protected release version"),
        (8, "required: true"),
        (8, "type: string"),
    )


def trigger_names():
    top_keys = set()
    trigger_entries = []
    try:
        for index, line in enumerate(lines):
            if not line.strip():
                continue
            if "\t" in line[: len(line) - len(line.lstrip())]:
                raise ValueError("tab indentation")
            if line[:1].isspace():
                continue
            if line.startswith(("---", "...", "%", "- ")):
                raise ValueError("unsupported top-level YAML form")
            key, quoted, value = mapping_entry(line)
            identity = trigger_identity(key, quoted) or key
            if identity in top_keys:
                raise ValueError("duplicate YAML-equivalent top-level key")
            top_keys.add(identity)
            if trigger_identity(key, quoted):
                trigger_entries.append((index, value))
        if len(trigger_entries) != 1:
            raise ValueError("missing or duplicate YAML-equivalent trigger key")
        index, inline = trigger_entries[0]
        if inline:
            raise ValueError("trigger mapping must use canonical block form")
        block = []
        for following in raw_lines[index + 1:]:
            if not following.strip():
                continue
            indent = len(following) - len(following.lstrip())
            if indent == 0:
                break
            block.append((indent, following.strip()))
        if tuple(block) != EXPECTED_TRIGGER_BLOCK:
            raise ValueError("workflow_dispatch input schema differs from the generated contract")
        return ["workflow_dispatch"]
    except ValueError as error:
        problems.append("has an ambiguous or malformed top-level trigger mapping: %s" % error)
        return None


triggers = trigger_names()
if triggers is None:
    problems.append(
        "declares no readable top-level `on:` trigger. A release states the "
        "version it cuts, so it must be a workflow_dispatch and nothing else "
        "(ADR 0038, ADR 0060)"
    )
elif set(triggers) != {"workflow_dispatch"}:
    problems.append(
        "is triggered by %s. A release is dispatched with the version it cuts, "
        "never derived from repository activity, and never exposed as a "
        "reusable workflow another caller can fire (ADR 0038, ADR 0060)"
        % ", ".join(sorted(set(triggers)) or ["nothing"])
    )

raw = "\n".join(raw_lines)
header, trigger_separator, _ = raw.partition("\non:")
header_warning = """# The verification suite runs after package.json has been stamped to the
# dispatched version. Its expected version must be read dynamically from
# package.json; never assert a hardcoded version literal. This order is
# intentional: the suite verifies the exact package metadata that will ship."""
if not trigger_separator or header_warning not in header:
    problems.append(
        "does not carry the stamped-version warning inside the generated header "
        "before `on:` (#862)"
    )

GITHUB_TOKEN = re.compile(
    r"\b(?:github\s*(?:\.|\[\s*['\"]?)\s*token|"
    r"secrets\s*(?:\.|\[\s*['\"]?)\s*GITHUB_TOKEN)\b",
    re.IGNORECASE,
)
# The bare context object, an index into it, or an object filter over it
# (`github.*`): anything but a named property read.
GITHUB_CONTEXT_OBJECT = re.compile(r"(?<![\w.])github\b(?!\s*\.\s*[A-Za-z_])", re.IGNORECASE)
PRIVATE_NODE_TOKEN = re.compile(
    r"\bsecrets\s*(?:\.|\[\s*['\"]?)\s*NODE_AUTH_TOKEN\b",
    re.IGNORECASE,
)
SECRETS_CONTEXT = re.compile(r"\bsecrets\b", re.IGNORECASE)
LIST_ITEM = re.compile(r"^(\s*)-(?:\s+|$)")
YAML_ANCHOR_ALIAS = re.compile(
    r"(?m)(?:^|[\s,:{\[])(?:&(?!&)|\*(?=\S))[^\s,\[\]{}]+"
)


def yaml_structure_text(source_lines):
    """Remove block-scalar bodies before looking for YAML references."""
    output = []
    block_scalar_indent = None
    for line in source_lines:
        indentation = len(line) - len(line.lstrip())
        if block_scalar_indent is not None:
            if not line.strip() or indentation > block_scalar_indent:
                output.append("")
                continue
            block_scalar_indent = None
        output.append(line)
        if re.match(r"^\s*[^#].*:\s*[|>][+-]?\s*$", line):
            block_scalar_indent = indentation
    return "\n".join(output)


if YAML_ANCHOR_ALIAS.search(yaml_structure_text(lines)):
    problems.append("uses YAML anchors or aliases in a release workflow (#1712)")
workflow_structure = yaml_structure_text(lines)
if re.search(r"(?m)(?:^|[,{])[ \t]*\?(?:[ \t]+|$)", workflow_structure):
    problems.append("uses unsupported explicit YAML mapping keys (#1717)")
workflow_keys = yaml_mapping_keys(workflow_structure.splitlines())
if (
    workflow_keys is None
    or "defaults" in workflow_keys
    or re.search(r"\bdefaults\b", workflow_structure)
):
    problems.append("configures run defaults (#1712)")


def enclosing_step(index):
    """The list-item block containing `index`, or None if it is not in one."""
    cursor = index
    while cursor >= 0:
        match = LIST_ITEM.match(lines[cursor])
        if match:
            indent = len(match.group(1))
            end = cursor + 1
            while end < len(lines):
                current = lines[end]
                if current.strip() and len(current) - len(current.lstrip()) <= indent:
                    break
                end += 1
            if cursor <= index < end:
                return lines[cursor:end]
            return None
        cursor -= 1
    return None


def step_mapping_entries(step):
    """Read one step's top-level fields, including inline sequence mappings."""
    if not step:
        return None
    item = LIST_ITEM.match(step[0])
    if item is None:
        return None
    list_indent = len(item.group(1))
    entries = []
    first_entry = step[0][item.end():].strip()
    if first_entry:
        entries.append(first_entry)
    for line in step[1:]:
        if not line.strip():
            continue
        indentation = len(line) - len(line.lstrip())
        if indentation <= list_indent:
            break
        if indentation == list_indent + 2:
            entries.append(line.strip())
    fields = {}
    for entry in entries:
        try:
            key, _, value = mapping_entry(entry)
        except ValueError:
            return None
        if key in fields:
            return None
        fields[key] = value
    return fields


UNSUPPORTED_STEP_COLLECTIONS = set()


def workflow_step_blocks(job_name=None):
    """Yield step mappings from every top-level job, at any valid indentation."""
    structure_lines = workflow_structure.splitlines()
    jobs_headers = []
    for index, line in enumerate(structure_lines):
        if not line.strip() or len(line) != len(line.lstrip()):
            continue
        try:
            key, _, inline_value = mapping_entry(line.strip())
        except ValueError:
            continue
        if key == "jobs":
            jobs_headers.append((index, inline_value))
    if len(jobs_headers) != 1 or jobs_headers[0][1]:
        UNSUPPORTED_STEP_COLLECTIONS.add(-1)
        return

    jobs_start = jobs_headers[0][0]
    jobs_end = len(structure_lines)
    for index in range(jobs_start + 1, len(structure_lines)):
        line = structure_lines[index]
        if line.strip() and len(line) == len(line.lstrip()):
            jobs_end = index
            break

    job_headers = []
    for index in range(jobs_start + 1, jobs_end):
        line = structure_lines[index]
        if not line.strip():
            continue
        indentation = len(line) - len(line.lstrip())
        if indentation <= 0:
            continue
        try:
            key, _, inline_value = mapping_entry(line.strip())
        except ValueError:
            continue
        if indentation == min(
            (len(candidate) - len(candidate.lstrip())
             for candidate in structure_lines[jobs_start + 1:jobs_end]
             if candidate.strip()
             and len(candidate) - len(candidate.lstrip()) > 0),
            default=indentation,
        ):
            job_headers.append((index, key, inline_value, indentation))

    if not job_headers:
        UNSUPPORTED_STEP_COLLECTIONS.add(jobs_start)
        return

    jobs_indent = job_headers[0][3]
    for job_number, (job_start, current_job_name, job_value, job_indent) in enumerate(job_headers):
        if job_name is not None and current_job_name != job_name:
            continue
        if job_indent != jobs_indent or job_value:
            UNSUPPORTED_STEP_COLLECTIONS.add(job_start)
            continue
        job_end = job_headers[job_number + 1][0] if job_number + 1 < len(job_headers) else jobs_end
        child_indent = None
        for index in range(job_start + 1, job_end):
            line = structure_lines[index]
            if not line.strip():
                continue
            indentation = len(line) - len(line.lstrip())
            if indentation <= job_indent:
                continue
            try:
                mapping_entry(line.strip())
            except ValueError:
                continue
            child_indent = indentation
            break
        if child_indent is None:
            UNSUPPORTED_STEP_COLLECTIONS.add(job_start)
            continue

        for index in range(job_start + 1, job_end):
            line = structure_lines[index]
            if not line.strip():
                continue
            indentation = len(line) - len(line.lstrip())
            try:
                key, _, inline_value = mapping_entry(line.strip())
            except ValueError:
                continue
            if key != "steps":
                continue
            if indentation != child_indent or inline_value:
                UNSUPPORTED_STEP_COLLECTIONS.add(index)
                yield None
                continue
            cursor = index + 1
            step_count = 0
            while cursor < job_end:
                current = structure_lines[cursor]
                if current.strip() and len(current) - len(current.lstrip()) <= indentation:
                    break
                item = LIST_ITEM.match(current)
                if item is not None:
                    if len(item.group(1)) != indentation + 2:
                        UNSUPPORTED_STEP_COLLECTIONS.add(cursor)
                        yield None
                    else:
                        step_count += 1
                        yield enclosing_step(cursor)
                cursor += 1
            if not step_count:
                UNSUPPORTED_STEP_COLLECTIONS.add(index)


def mapping_key_counts(source_lines):
    """Count structural mapping keys without counting comments or scalar text."""
    counts = {}
    environment_indent = None
    for line in source_lines:
        indentation = len(line) - len(line.lstrip())
        text = line.strip()
        if not text:
            continue
        if environment_indent is not None:
            if indentation <= environment_indent:
                environment_indent = None
            else:
                environment_entry = text
                list_item = LIST_ITEM.match(environment_entry)
                if list_item is not None:
                    environment_entry = environment_entry[len(list_item.group(1)):].lstrip()
                try:
                    environment_key, _, environment_value = mapping_entry(environment_entry)
                except ValueError:
                    counts["__unsupported_flow_environment_mapping__"] = 1
                    continue
                if indentation != environment_indent + 2:
                    counts["__unsupported_flow_environment_mapping__"] = 1
                counts[environment_key] = counts.get(environment_key, 0) + 1
                if environment_value.lstrip().startswith(("{", "[")):
                    for protected_key in CREDENTIAL_PROCESS_ENV_KEYS + ("PATH",):
                        if re.search(rf"\b{re.escape(protected_key)}\b", environment_value):
                            counts[protected_key] = counts.get(protected_key, 0) + 1
                continue
        list_item = LIST_ITEM.match(text)
        if list_item is not None:
            text = text[len(list_item.group(1)):].lstrip()
        try:
            key, _, value = mapping_entry(text)
        except ValueError:
            continue
        counts[key] = counts.get(key, 0) + 1
        if key == "env" and value.lstrip().startswith(("!", "&", "*", "{", "[")):
            counts["__unsupported_flow_environment_mapping__"] = 1
        elif key == "env" and value:
            counts["__unsupported_flow_environment_mapping__"] = 1
        elif key == "env":
            environment_indent = indentation
        if value.lstrip().startswith(("{", "[")):
            for protected_key in CREDENTIAL_PROCESS_ENV_KEYS + ("PATH",):
                if re.search(rf"\b{re.escape(protected_key)}\b", value):
                    counts[protected_key] = counts.get(protected_key, 0) + 1
    return counts


def mapping_keys_at_indent(source_lines, start, end, indentation):
    """Read one mapping level and refuse duplicate or ambiguous keys."""
    keys = set()
    for line in source_lines[start:end]:
        if not line.strip() or len(line) - len(line.lstrip()) != indentation:
            continue
        try:
            key, _, _ = mapping_entry(line.strip())
        except ValueError:
            return None
        if key in keys:
            return None
        keys.add(key)
    return keys


def yaml_scalar_value(value):
    """Read the simple quoted scalar forms accepted in generated callers."""
    value = value.strip()
    if not value or value[0] not in "'\"":
        return value
    if len(value) < 2 or value[-1] != value[0]:
        return None
    if value[0] == "'":
        return value[1:-1].replace("''", "'")
    try:
        return json.loads(value)
    except ValueError:
        return None


def action_expression_spans(text):
    """Yield (offset, expression, closed), respecting braces inside quoted strings.

    An expression still open at the end of the text runs to that end, and is
    not closed even when the text ends in `}}` inside one of its strings.
    """
    cursor = 0
    while True:
        start = text.find("${{", cursor)
        if start < 0:
            return
        position = start + 3
        in_string = False
        while position < len(text):
            if text[position] == "'":
                if in_string and text.startswith("''", position):
                    position += 2
                    continue
                in_string = not in_string
            elif not in_string and text.startswith("}}", position):
                end = position + 2
                yield start, text[start:end], True
                cursor = end
                break
            position += 1
        else:
            yield start, text[start:], False
            return


def action_expressions(text):
    """Yield GitHub expressions, respecting braces inside quoted strings."""
    for start, expression, _ in action_expression_spans(text):
        yield start, expression


def expression_code(expression):
    """Blank single-quoted literals so text inside them is not a context read."""
    output = []
    position = 0
    in_string = False
    while position < len(expression):
        character = expression[position]
        if character == "'":
            output.append(" ")
            if in_string and expression.startswith("''", position):
                output.append(" ")
                position += 2
                continue
            in_string = not in_string
        else:
            output.append(" " if in_string else character)
        position += 1
    return "".join(output)


def context_match_lines(pattern, start, end):
    """Find source lines for sensitive contexts, including folded scalars.

    Reads the scanner's copy of the lines: YAML comments blanked to spaces,
    block scalar bodies raw. A line-wise comment strip cannot know when a `#`
    is inside a block scalar or a quoted scalar, and a comment read as text
    can open an expression string that hides the next line's value. With
    comments blanked and every scalar closing the expressions it opens
    (below), no text outside a value carries state into one.
    """
    block = "\n".join(BLANKED_LINES[start:end])
    matched_lines = set()
    for offset, expression in action_expressions(block):
        if pattern.search(expression_code(expression)):
            matched_lines.add(start + block.count("\n", 0, offset))
    for index, condition in if_conditions(start, end):
        if pattern.search(expression_code(condition)):
            matched_lines.add(index)
    return matched_lines


# A tab separates a value as a space does, and any case variant of the key is
# read as a condition: refusing to recognize one would fail open.
IF_KEY = re.compile(
    r"^((?:[ ]*-[ \t]+)*[ ]*)(?:if|\"if\"|'if')[ \t]*:(?=[ \t]|$)", re.IGNORECASE
)


def if_conditions(start, end):
    """Yield (key line, value) for every `if:` in [start, end).

    Actions evaluates a job or step `if:` as an expression whether or not it
    is wrapped in `${{ }}`, so its whole value is expression code. The value
    is the rest of the key's line plus every following line indented past the
    key: a plain continuation or a block scalar body. The scanner has already
    refused quoted scalars left open and escapes, so stripping a quoted
    value's delimiters leaves the text Actions evaluates, folding aside.
    """
    for index in range(start, end):
        if index in BLOCK_SCALAR_LINES:
            continue
        line = BLANKED_LINES[index]
        match = IF_KEY.match(line)
        if match is None:
            continue
        key_column = len(match.group(1))
        parts = [line[match.end():]]
        following = index + 1
        while following < end and (
            not BLANKED_LINES[following].strip()
            or len(BLANKED_LINES[following]) - len(BLANKED_LINES[following].lstrip(" ")) > key_column
        ):
            parts.append(BLANKED_LINES[following])
            following += 1
        value = "\n".join(parts).strip()
        if value[:1] in ("|", ">"):
            value = value[1:].lstrip("+-")
        elif len(value) >= 2 and value[0] == value[-1] and value[0] in "'\"":
            value = value[1:-1]
        yield index, value


def expression_left_open(text):
    """True if an expression, or a string inside one, is still open at the end."""
    return any(not closed for _, _, closed in action_expression_spans(text))


# Outside block scalars a line holds at most one value scalar (a mapping key
# holding `${{` and an expression inside a flow collection are refused above),
# and a block scalar body is one scalar. Actions evaluates each scalar on its
# own, so an expression or expression string a scalar leaves open would let the
# scan's reading run into the next value while Actions' does not.
open_expression_line = None
segment_start = None
for index in range(len(BLANKED_LINES) + 1):
    in_block = index in BLOCK_SCALAR_LINES
    if segment_start is not None and (not in_block or index == len(BLANKED_LINES)):
        if expression_left_open("\n".join(BLANKED_LINES[segment_start:index])):
            open_expression_line = segment_start + 1
            break
        segment_start = None
    if index == len(BLANKED_LINES):
        break
    if in_block:
        if segment_start is None:
            segment_start = index
        continue
    if expression_left_open(BLANKED_LINES[index]):
        open_expression_line = index + 1
        break
if open_expression_line is not None:
    problems.append(
        "uses YAML the release-shape check cannot read: an expression left open "
        "at the end of its scalar at line %d (#1712)" % open_expression_line
    )


def named_step(name, job_name=None):
    matches = []
    for step in workflow_step_blocks(job_name):
        fields = step_mapping_entries(step)
        if fields is not None and yaml_scalar_value(fields.get("name", "")) == name:
            matches.append(step)
    if len(matches) != 1:
        return None
    return matches[0]


def run_body(step):
    """Read one run command without accepting a second hidden command field."""
    if step is None:
        return None
    run_entries = [
        (index, line) for index, line in enumerate(step)
        if re.match(r"^\s*run\s*:", line)
    ]
    if len(run_entries) != 1:
        return None
    index, declaration = run_entries[0]
    value = declaration.split(":", 1)[1].strip()
    if value != "|":
        return value
    indentation = len(declaration) - len(declaration.lstrip())
    body = []
    for line in step[index + 1:]:
        if line.strip() and len(line) - len(line.lstrip()) <= indentation:
            break
        if not line.strip():
            body.append("")
            continue
        if len(line) - len(line.lstrip()) <= indentation:
            return None
        body.append(line[indentation + 2:])
    while body and not body[-1]:
        body.pop()
    return "\n".join(body)


def step_mapping_values(step, name):
    """Read one plain mapping from a step, refusing duplicates or nesting."""
    if step is None:
        return None
    item = LIST_ITEM.match(step[0])
    if item is None:
        return None
    list_indent = len(item.group(1))
    matches = []
    for index, line in enumerate(step):
        if index == 0:
            entry = line[item.end():].strip()
            indentation = list_indent + 2
        else:
            if not line.strip() or len(line) - len(line.lstrip()) != list_indent + 2:
                continue
            entry = line.strip()
            indentation = list_indent + 2
        if not entry:
            continue
        try:
            key, _, value = mapping_entry(entry)
        except ValueError:
            return None
        if key == name:
            matches.append((index, indentation, value))
    if len(matches) != 1:
        return None
    index, indentation, value = matches[0]
    if value:
        return None
    values = {}
    for line in step[index + 1:]:
        if not line.strip():
            continue
        current_indentation = len(line) - len(line.lstrip())
        if current_indentation <= indentation:
            break
        if current_indentation != indentation + 2:
            return None
        try:
            key, quoted, value = mapping_entry(line.strip())
        except ValueError:
            return None
        if quoted or key in values:
            return None
        values[key] = value
    return values


# Restart-safe release state (and ADR 0291 CI assert, when emitted) receive github.token. Pin their scripts
# per mode so additional shell commands cannot forward or persist that token.
APPROVED_RELEASE_STATE_SCRIPT_SHA256 = {
    "release-node": "0860f7c804f4e5111e9461230e9e999ac3b1a0761a54ea57488c9772854ce22c",
    "release-artifact": "0860f7c804f4e5111e9461230e9e999ac3b1a0761a54ea57488c9772854ce22c",
    "release-snapshot": "0860f7c804f4e5111e9461230e9e999ac3b1a0761a54ea57488c9772854ce22c",
}
APPROVED_RELEASE_VERIFICATION_SCRIPT_SHA256 = {
    "release-node": "bb0fed554217d2a95a3987e6f002ef5b0086ab5af857f857bb979ffb2ac723e2",
    "release-artifact": "548e54136014fb12c7563fab1f0214d188c560d3e05e63abc5534b914c150e7b",
    "release-snapshot": "0acbae23d6a7b2c8227722e2a4cb868714f2ea3ad5db7d540edab376feb31b22",
}
APPROVED_RELEASE_CI_ASSERT_SCRIPT_SHA256 = {
    "release-node": "cb30156194a8100add76a74d40b41436508fd6641d116f3c4cfd7254f37b4370",
    "release-artifact": "cb30156194a8100add76a74d40b41436508fd6641d116f3c4cfd7254f37b4370",
    "release-snapshot": "cb30156194a8100add76a74d40b41436508fd6641d116f3c4cfd7254f37b4370",
}
APPROVED_RELEASE_VERIFICATION_RUNTIME_SCRIPT_SHA256 = {
    "release-node": "0caf167486937a2def16a5223fcb64b1a4a737447d424c83a891c2aac4e3b3a2",
    "release-artifact": "0caf167486937a2def16a5223fcb64b1a4a737447d424c83a891c2aac4e3b3a2",
    "release-snapshot": "0caf167486937a2def16a5223fcb64b1a4a737447d424c83a891c2aac4e3b3a2",
}
APPROVED_RELEASE_PREACQUISITION_STEPS_SHA256 = {
    "release-node": "a7ec0ee88d55aa76b082522e210a5faa9eeab3aeaa101af6a984c5e50eb0bfe7",
    "release-artifact": "e00e288ecc4cd105b62d676db86ea13f19a91c7ed30bfd5b8be496a9b7cef6ee",
    "release-snapshot": "e00e288ecc4cd105b62d676db86ea13f19a91c7ed30bfd5b8be496a9b7cef6ee",
    "release-snapshot-resume": "3729056169e776a651564ba2f0b9e032a9ffbe398858fa71006b3401e26afc64",
}
EXPECTED_RELEASE_STATE_ENV = {
    "VERSION": "${{ steps.release-version.outputs.version }}",
    "GITHUB_TOKEN": "${{ github.token }}",
    "BASH_ENV": "''",
    "ENV": "''",
    "SHELLOPTS": "''",
    "BASHOPTS": "''",
    "BASH_XTRACEFD": "''",
    "PS4": "''",
    "LD_PRELOAD": "''",
    "LD_AUDIT": "''",
    "LD_LIBRARY_PATH": "''",
    "GIT_TRACE_CURL": "''",
    "GIT_TRACE_REDACT": "''",
    "GIT_EXEC_PATH": "''",
    "GIT_CURL_VERBOSE": "''",
    "GIT_CONFIG_GLOBAL": "/dev/null",
    "GIT_CONFIG_SYSTEM": "/dev/null",
    "GIT_CONFIG_PARAMETERS": "''",
    "GIT_TRACE2": "''",
    "GIT_TRACE2_EVENT": "''",
    "GIT_TRACE2_PERF": "''",
    "GIT_TRACE2_ENV_VARS": "''",
    "GIT_TRACE2_CONFIG_PARAMS": "''",
}
EXPECTED_RELEASE_VERIFICATION_ENV = {
    "NODE_AUTH_TOKEN": "''",
    "PACKAGE_VERSION": "${{ steps.release-version.outputs.package-version }}",
    "RELEASE_VERIFICATION_PATH": "${{ steps.release-verification-runtime.outputs.path }}",
    "CI": "'true'",
    "VERJSON_CHANGELOG_TOOL_CACHE": "${{ steps.release-verification-runtime.outputs.cache }}",
    "CI_PACKAGE_RETENTION_KEEP": "${{ vars.CI_PACKAGE_RETENTION_KEEP || '3' }}",
    "BASH_ENV": "''",
    "ENV": "''",
    "SHELLOPTS": "''",
    "BASHOPTS": "''",
    "BASH_XTRACEFD": "''",
    "PS4": "''",
    "LD_PRELOAD": "''",
    "LD_AUDIT": "''",
    "LD_LIBRARY_PATH": "''",
    "NODE_OPTIONS": "''",
    "NODE_PATH": "''",
    "npm_config_script_shell": "/bin/sh",
    "npm_config_ignore_scripts": "'false'",
    "GIT_TRACE_CURL": "''",
    "GIT_TRACE_REDACT": "''",
    "GIT_EXEC_PATH": "''",
    "GIT_CURL_VERBOSE": "''",
    "GIT_CONFIG_GLOBAL": "/dev/null",
    "GIT_CONFIG_SYSTEM": "/dev/null",
    "GIT_CONFIG_PARAMETERS": "''",
    "GIT_TRACE2": "''",
    "GIT_TRACE2_EVENT": "''",
    "GIT_TRACE2_PERF": "''",
    "GIT_TRACE2_ENV_VARS": "''",
    "GIT_TRACE2_CONFIG_PARAMS": "''",
}

EXPECTED_RELEASE_CI_ASSERT_SCRUB_ENV = {
    "BASH_ENV": "''",
    "ENV": "''",
    "SHELLOPTS": "''",
    "BASHOPTS": "''",
    "BASH_XTRACEFD": "''",
    "PS4": "''",
    "LD_PRELOAD": "''",
    "LD_AUDIT": "''",
    "LD_LIBRARY_PATH": "''",
    "GIT_TRACE_CURL": "''",
    "GIT_TRACE_REDACT": "''",
    "GIT_EXEC_PATH": "''",
    "GIT_CURL_VERBOSE": "''",
    "GIT_CONFIG_GLOBAL": "/dev/null",
    "GIT_CONFIG_SYSTEM": "/dev/null",
    "GIT_CONFIG_PARAMETERS": "''",
    "GIT_TRACE2": "''",
    "GIT_TRACE2_EVENT": "''",
    "GIT_TRACE2_PERF": "''",
    "GIT_TRACE2_ENV_VARS": "''",
    "GIT_TRACE2_CONFIG_PARAMS": "''",
}
CREDENTIAL_PROCESS_ENV_KEYS = (
    "BASH_ENV", "ENV", "SHELLOPTS", "BASHOPTS", "BASH_XTRACEFD", "PS4",
    "LD_PRELOAD", "LD_AUDIT", "LD_LIBRARY_PATH",
    "NODE_OPTIONS", "NODE_PATH", "PYTHONPATH", "PYTHONHOME",
    "NPM_CONFIG_USERCONFIG", "NPM_CONFIG_GLOBALCONFIG",
    "npm_config_userconfig", "npm_config_globalconfig",
    "npm_config_script_shell", "npm_config_ignore_scripts",
    "GIT_TRACE_CURL", "GIT_TRACE_REDACT",
    "GIT_EXEC_PATH",
    "GIT_CURL_VERBOSE", "GIT_CONFIG_GLOBAL", "GIT_CONFIG_SYSTEM",
    "GIT_CONFIG_PARAMETERS",
    "GIT_TRACE2", "GIT_TRACE2_EVENT", "GIT_TRACE2_PERF",
    "GIT_TRACE2_ENV_VARS", "GIT_TRACE2_CONFIG_PARAMS",
)


def permission_values(start, end, indentation):
    """Read one plain permission map, refusing duplicate or expanded entries."""
    heading = " " * indentation + "permissions:"
    matches = [index for index in range(start, end) if lines[index] == heading]
    if len(matches) != 1:
        return None
    values = {}
    for line in lines[matches[0] + 1:end]:
        if not line.strip():
            continue
        current_indentation = len(line) - len(line.lstrip())
        if current_indentation <= indentation:
            break
        if current_indentation != indentation + 2:
            return None
        try:
            key, quoted, value = mapping_entry(line.strip())
        except ValueError:
            return None
        if quoted or key in values or value not in ("read", "write", "none"):
            return None
        values[key] = value
    return values


for checkout_step in workflow_step_blocks():
    if checkout_step is None:
        continue
    fields = step_mapping_entries(checkout_step)
    if fields is None:
        problems.append("cannot safely inspect a release workflow step (#1717)")
        continue
    raw_uses = fields.get("uses")
    uses = yaml_scalar_value(raw_uses) if raw_uses is not None else None
    unsupported_uses_scalar = (
        raw_uses is not None
        and (
            uses is None
            or not uses
            or raw_uses.lstrip().startswith((">", "|", "!", "&", "*", "[", "{"))
        )
    )
    if unsupported_uses_scalar:
        problems.append("cannot safely inspect a release workflow action reference (#1717)")
    elif uses is not None and uses.casefold().startswith("actions/checkout@"):
        with_values = step_mapping_values(checkout_step, "with")
        raw_persist_credentials = (
            with_values.get("persist-credentials")
            if with_values is not None
            else None
        )
        persist_credentials = (
            yaml_scalar_value(raw_persist_credentials)
            if raw_persist_credentials is not None
            else None
        )
        if persist_credentials is None or persist_credentials.lower() != "false":
            problems.append(
                "persists checkout credentials into release repository code (#1712)"
            )
if UNSUPPORTED_STEP_COLLECTIONS:
    problems.append("cannot safely inspect flow-style release workflow steps (#1717)")

private_acquisition_steps = list(workflow_step_blocks("acquire-private-dependencies"))
expected_private_acquisition_env = {}
expected_private_install_env = {}
if private_acquisition_steps:
    def private_acquisition_steps_named(name):
        return [
            step for step in private_acquisition_steps
            if (fields := step_mapping_entries(step)) is not None
            and yaml_scalar_value(fields.get("name", "")) == name
        ]
    acquisition_steps = private_acquisition_steps_named(
        "Acquire private registry packages with credentials"
    )
    install_steps = private_acquisition_steps_named(
        "Install dependencies without lifecycle execution or credentials"
    )
    # The allowlist value is held to the generated contract by the shell checks.
    expected_acquisition_env = {
        "NODE_AUTH_TOKEN": "${{ secrets.NODE_AUTH_TOKEN }}",
        "PRIVATE_PACKAGE_REGISTRY": "https://npm.pkg.github.com",
        "APPROVED_PRIVATE_PACKAGES": "<generated allowlist>",
        "NPM_CONFIG_GLOBALCONFIG": "${{ runner.temp }}/release-empty-global.npmrc",
        "NPM_CONFIG_USERCONFIG": "${{ runner.temp }}/release-acquisition.npmrc",
        "npm_config_cache": "${{ runner.temp }}/verjson-npm-cache",
    }
    expected_install_env = {
        "NODE_AUTH_TOKEN": "''",
        "NPM_CONFIG_GLOBALCONFIG": "${{ runner.temp }}/release-empty-global.npmrc",
        "NPM_CONFIG_USERCONFIG": "${{ runner.temp }}/release-install.npmrc",
        "npm_config_cache": "${{ runner.temp }}/verjson-npm-cache",
    }
    # Both allowlists are compared as parsed values against the generated
    # list. A grep of the job text also matched a comment holding that text
    # beside a widened value.
    expected_allowlist = os.environ.get("EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES", "")
    validation_steps = private_acquisition_steps_named("Validate the approved private dependency lock")
    parsed_allowlists = (
        [step_mapping_values(step, "env") or {} for step in validation_steps],
        [step_mapping_values(step, "env") or {} for step in acquisition_steps],
    )
    if (
        not expected_allowlist
        or len(validation_steps) != 1
        or len(acquisition_steps) != 1
        or yaml_scalar_value(parsed_allowlists[0][0].get("APPROVED_INTERNAL_PACKAGES", "")) != expected_allowlist
        or yaml_scalar_value(parsed_allowlists[1][0].get("APPROVED_PRIVATE_PACKAGES", "")) != expected_allowlist
    ):
        problems.append(
            "does not pin the private dependency allowlists to the generated contract (#1712)"
        )

    def with_generated_allowlist(environment):
        if environment is None or "APPROVED_PRIVATE_PACKAGES" not in environment:
            return environment
        return environment | {"APPROVED_PRIVATE_PACKAGES": "<generated allowlist>"}

    if (
        len(acquisition_steps) != 1
        or with_generated_allowlist(step_mapping_values(acquisition_steps[0], "env"))
        != expected_acquisition_env
        or len(install_steps) != 1
        or step_mapping_values(install_steps[0], "env")
        != expected_install_env
    ):
        problems.append(
            "does not allowlist the private dependency acquisition environment (#1712)"
        )
    else:
        expected_private_acquisition_env = expected_acquisition_env
        expected_private_install_env = expected_install_env
    # ADR 0220 (2026-10-18): this job holds the package token and hands a
    # node_modules tree to every build runner, so its settings, step sequence,
    # actions, and every run body are pinned exactly; a grep for the install
    # command accepted an extra command or a dropped scope mapping beside it.
    PRIVATE_LOCK_VALIDATION_RUN = "\n".join((
        'set -euo pipefail',
        '[ -f package-lock.json ] || { echo "::error::private release acquisition requires package-lock.json"; exit 1; }',
        'if [ -e npm-shrinkwrap.json ] || [ -L npm-shrinkwrap.json ]; then echo "::error::private release acquisition requires package-lock.json without npm-shrinkwrap.json"; exit 1; fi',
        '[ -z "$(find . -name .npmrc -print -quit)" ] || { echo "::error::private release acquisition rejects repository-controlled npm configuration"; exit 1; }',
        'if [ -e .verjson-npm-acquisition-contract ] || [ -L .verjson-npm-acquisition-contract ]; then echo "::error::.verjson-npm-acquisition-contract is reserved for the canonical dependency acquisition contract"; exit 1; fi',
        "node <<'NODE'",
        "const fs = require('fs');",
        "const approved = new Set(process.env.APPROVED_INTERNAL_PACKAGES.split(',').filter(Boolean));",
        "const lock = JSON.parse(fs.readFileSync('package-lock.json', 'utf8'));",
        "if (![2, 3].includes(lock.lockfileVersion) || !lock.packages || Array.isArray(lock.packages)) throw new Error('private release acquisition requires package-lock lockfileVersion 2 or 3');",
        'const found = new Set();',
        'for (const [path, entry] of Object.entries(lock.packages)) {',
        '  // Workspace members are local, never fetched, and carry no resolved URL.',
        "  if (!path && typeof entry.resolved === 'string') throw new Error('private release acquisition rejects a resolved root lock entry');",
        "  if (!path || (!path.includes('node_modules/') && typeof entry.resolved !== 'string')) continue;",
        "  let host = '';",
        "  try { host = new URL(entry.resolved).hostname.replace(/\\.+$/, ''); } catch {}",
        "  const installed = path.includes('node_modules/');",
        "  const name = installed ? path.slice(path.lastIndexOf('node_modules/') + 13) : path;",
        '  // An npm alias installs a GitHub Packages package under another name,',
        '  // and acquisition fetches every locked GitHub Packages download, so',
        '  // neither the install path nor the scope decides what is checked.',
        "  if (!name.startsWith('@verjson/') && !String(entry.name ?? '').startsWith('@verjson/') && host !== 'npm.pkg.github.com') continue;",
        "  if (!installed) throw new Error('private release acquisition rejects a private package download outside node_modules: ' + path);",
        "  if (!approved.has(name)) throw new Error('unapproved internal dependency: ' + name);",
        "  if (entry.name && entry.name !== name) throw new Error('internal dependency aliases unexpected package: ' + name);",
        '  const url = new URL(entry.resolved);',
        "  const parts = url.pathname.split('/');",
        "  if (entry.resolved !== url.origin + url.pathname || url.protocol !== 'https:' || url.host !== 'npm.pkg.github.com' || url.username || url.password || url.search || url.hash || url.pathname.includes('\\\\') || decodeURIComponent(url.pathname) !== url.pathname || parts.length !== 6 || parts[1] !== 'download' || parts[2].toLowerCase() + '/' + parts[3] !== name || !parts[4] || !parts[5]) throw new Error('internal dependency is not pinned to its exact GitHub Packages download URL: ' + name);",
        "  if (typeof entry.integrity !== 'string' || !/^sha512-[A-Za-z0-9+/]{86}==$/.test(entry.integrity)) throw new Error('internal dependency requires exact sha512 integrity: ' + name);",
        '  found.add(name);',
        '}',
        "for (const name of approved) if (!found.has(name)) throw new Error('approved internal dependency absent from lock: ' + name);",
        'NODE',
    ))
    PRIVATE_ACQUISITION_RUN = "\n".join((
        'set -euo pipefail',
        'umask 077',
        '[ -n "$NODE_AUTH_TOKEN" ] || { echo "::error::private release acquisition requires NODE_AUTH_TOKEN"; exit 1; }',
        ': > "$NPM_CONFIG_GLOBALCONFIG"',
        'printf \'%s\\n\' \'registry=https://registry.npmjs.org/\' \'//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}\' > "$NPM_CONFIG_USERCONFIG"',
        'bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh',
        'rm -rf .verjson-npm-acquisition-contract',
        'rm -f "$NPM_CONFIG_USERCONFIG"',
    ))
    PRIVATE_INSTALL_RUN = "\n".join((
        'set -euo pipefail',
        'printf \'%s\\n\' \'registry=https://registry.npmjs.org/\' \'@verjson:registry=https://npm.pkg.github.com/\' > "$NPM_CONFIG_USERCONFIG"',
        'npm ci --ignore-scripts --prefer-offline --audit=false --fund=false',
        '[ -d node_modules ] || { echo "::error::npm produced no dependency tree"; exit 1; }',
        '[ "$(du -sk node_modules | awk \'{print $1}\')" -le 2097152 ] || { echo "::error::dependency transfer exceeds 2 GiB"; exit 1; }',
        'rm -f "$NPM_CONFIG_USERCONFIG" "$NPM_CONFIG_GLOBALCONFIG"',
    ))
    PRIVATE_ACQUISITION_CLEANUP_RUN = "\n".join((
        'rm -rf node_modules .verjson-npm-acquisition-contract "$RUNNER_TEMP/release-acquisition.npmrc" "$RUNNER_TEMP/release-install.npmrc" "$RUNNER_TEMP/release-empty-global.npmrc" "$RUNNER_TEMP/verjson-npm-cache"',
    ))
    acquisition_job_bounds = next(
        (
            index for index, line in enumerate(lines)
            if line == "  acquire-private-dependencies:"
        ),
        None,
    )
    acquisition_job_keys = None
    if acquisition_job_bounds is not None:
        acquisition_job_keys = mapping_keys_at_indent(
            lines,
            acquisition_job_bounds + 1,
            next(
                (
                    index for index in range(acquisition_job_bounds + 1, len(lines))
                    if re.match(r"^  [A-Za-z0-9_.-]+:\s*$", lines[index])
                ),
                len(lines),
            ),
            4,
        )
    acquisition_job_values = {}
    if acquisition_job_bounds is not None:
        for line in lines[acquisition_job_bounds + 1:]:
            if re.match(r"^  [A-Za-z0-9_.-]+:\s*$", line):
                break
            if len(line) - len(line.lstrip()) == 4 and line.strip():
                key, _, value = line.strip().partition(":")
                acquisition_job_values[key] = value.strip()
    gated = "always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')"
    if acquisition_job_keys != {
        "name", "needs", "if", "strategy", "runs-on", "timeout-minutes", "permissions", "steps",
    } or {
        key: acquisition_job_values.get(key)
        for key in ("name", "needs", "if", "runs-on", "timeout-minutes")
    } != {
        "name": "Acquire approved private dependencies (${{ matrix.os }})",
        "needs": "[verify, snapshot]",
        "if": gated,
        "runs-on": "${{ matrix.os }}",
        "timeout-minutes": "45",
    }:
        problems.append(
            "configures unapproved private dependency acquisition job settings (#1712)"
        )
    setup_node = expected_setup_node_inputs()
    acquisition_node_version = (
        setup_node["node-version"][len("${{ '"):-len("' }}")] if setup_node else None
    )
    expected_private_job = [
        {
            "fields": {"name": "Check out the tagged release tree without credentials",
                       "uses": RELEASE_CHECKOUT, "with": ""},
            "with": {"ref": "${{ needs.verify.outputs.version }}", "persist-credentials": "false"},
        },
        {
            "fields": {"uses": RELEASE_SETUP_NODE, "with": ""},
            "with": {"node-version": f"'{acquisition_node_version}'", "package-manager-cache": "false"},
        },
        {
            "fields": {"name": "Validate the approved private dependency lock",
                       "shell": "bash", "env": "", "run": "|"},
            # The allowlist value is held to the generated contract below.
            "env": {"APPROVED_INTERNAL_PACKAGES": "<generated allowlist>"},
            "run": PRIVATE_LOCK_VALIDATION_RUN,
        },
        {
            "fields": {"name": "Check out the canonical dependency acquisition contract",
                       "uses": RELEASE_CHECKOUT, "with": ""},
            "with": {"repository": "verJSON/.github", "ref": os.environ.get("CONTRACT_REF", ""),
                     "path": ".verjson-npm-acquisition-contract", "persist-credentials": "false"},
        },
        {
            "fields": {"name": "Acquire private registry packages with credentials",
                       "shell": "bash", "env": "", "run": "|"},
            "env": expected_acquisition_env,
            "run": PRIVATE_ACQUISITION_RUN,
        },
        {
            "fields": {"name": "Install dependencies without lifecycle execution or credentials",
                       "shell": "bash", "env": "", "run": "|"},
            "env": expected_install_env,
            "run": PRIVATE_INSTALL_RUN,
        },
        {
            "fields": {"name": "Save exact-attempt credentialless dependencies",
                       "uses": RELEASE_CACHE_SAVE, "with": ""},
            "with": {"path": "node_modules",
                     "key": "release-dependencies-${{ github.run_id }}-${{ github.run_attempt }}-${{ matrix.dependency-index }}"},
        },
        {
            "fields": {"name": "Remove acquisition state", "if": "always()", "shell": "bash",
                       "run": PRIVATE_ACQUISITION_CLEANUP_RUN},
            "run": PRIVATE_ACQUISITION_CLEANUP_RUN,
        },
    ]
    actual_private_job = []
    for step in private_acquisition_steps:
        fields = step_mapping_entries(step)
        if fields is None:
            actual_private_job.append(None)
            continue
        normalized = {
            "fields": {
                key: (yaml_scalar_value(value) if key in ("name", "uses", "if", "shell") else value)
                for key, value in fields.items()
            },
        }
        if "with" in fields:
            normalized["with"] = step_mapping_values(step, "with")
        if "env" in fields:
            environment = step_mapping_values(step, "env")
            if (
                environment is not None
                and normalized["fields"].get("name") == "Validate the approved private dependency lock"
                and set(environment) == {"APPROVED_INTERNAL_PACKAGES"}
            ):
                environment = {"APPROVED_INTERNAL_PACKAGES": "<generated allowlist>"}
            if (
                normalized["fields"].get("name") == "Acquire private registry packages with credentials"
            ):
                environment = with_generated_allowlist(environment)
            normalized["env"] = environment
        if "run" in fields:
            normalized["run"] = run_body(step)
        actual_private_job.append(normalized)
    if setup_node is None or actual_private_job != expected_private_job:
        problems.append(
            "does not match the approved private dependency acquisition job (#1712)"
        )

has_ci_assert = any(
    line.strip() == "- name: Assert required CI on the release head" for line in lines
)
release_state_step = named_step("Resolve restart-safe release state")
if release_state_step is None or not any(
    entry.strip() == "GITHUB_TOKEN: ${{ github.token }}" for entry in release_state_step
):
    problems.append(
        "does not scope the read token to restart-safe release state resolution (#1712)"
    )
elif not any("GIT_CONFIG_COUNT=1" in entry for entry in release_state_step) or not any(
    "GIT_CONFIG_VALUE_0" in entry for entry in release_state_step
):
    problems.append(
        "does not confine remote Git authorization to the release-state process (#1712)"
    )
elif step_mapping_values(release_state_step, "env") != EXPECTED_RELEASE_STATE_ENV:
    problems.append(
        "does not restrict the restart-safe release-state environment (#1712)"
    )
elif any(
    mapping_key_counts(workflow_structure.splitlines()).get(key, 0)
    != (
        (key in EXPECTED_RELEASE_STATE_ENV)
        + (key in EXPECTED_RELEASE_VERIFICATION_ENV)
        + (key in EXPECTED_RELEASE_CI_ASSERT_SCRUB_ENV if has_ci_assert else 0)
        + (key in expected_private_acquisition_env)
        + (key in expected_private_install_env)
    )
    for key in CREDENTIAL_PROCESS_ENV_KEYS
):
    problems.append("configures credential-sensitive environment outside the credentialed step (#1712)")
elif any(re.match(r"^\s*(?:shell|uses)\s*:", entry) for entry in release_state_step):
    problems.append(
        "configures a custom shell or action in the credentialed release-state step (#1712)"
    )
elif (
    release_mode not in APPROVED_RELEASE_STATE_SCRIPT_SHA256
    or run_body(release_state_step) is None
    or hashlib.sha256(run_body(release_state_step).encode()).hexdigest()
    != APPROVED_RELEASE_STATE_SCRIPT_SHA256.get(release_mode)
):
    problems.append(
        "does not match the approved restart-safe release-state script (#1712)"
    )

jobs_index = next(
    (index for index, line in enumerate(lines) if line == "jobs:"),
    len(lines),
)
# split, not splitlines: a file that ends inside a block scalar ends in blanked
# lines, and splitlines() would drop them and end the last job early.
workflow_structure_lines = workflow_structure.split("\n")
jobs_end = len(workflow_structure_lines)
for index in range(jobs_index + 1, len(workflow_structure_lines)):
    line = workflow_structure_lines[index]
    if line.strip() and len(line) == len(line.lstrip()):
        jobs_end = index
        break

# Workflow scope is every line outside the jobs block, before `jobs:` and
# after it: a top-level key placed after the jobs is still workflow-level.
workflow_scope_segments = ((0, jobs_index), (jobs_end, len(lines)))
workflow_scope = "\n".join(
    "\n".join(lines[start:end]) for start, end in workflow_scope_segments
)
if re.search(r"(?m)^env\s*:", workflow_scope):
    problems.append("uses unapproved workflow-level environment (#1717)")
if (
    re.search(r"(?m)^\s*(?:GITHUB_TOKEN|GH_TOKEN)\s*:", workflow_scope)
    or any(
        GITHUB_TOKEN.search(expression_code(expression))
        or GITHUB_CONTEXT_OBJECT.search(expression_code(expression))
        or SECRETS_CONTEXT.search(expression_code(expression))
        for start, end in workflow_scope_segments
        for _, expression in action_expressions("\n".join(BLANKED_LINES[start:end]))
    )
):
    problems.append("exposes a GitHub token at workflow scope (#1712)")
job_headers = []
for index in range(jobs_index + 1, jobs_end):
    line = workflow_structure_lines[index]
    if not line.strip():
        continue
    indentation = len(line) - len(line.lstrip())
    if indentation <= 0:
        continue
    try:
        key, _, value = mapping_entry(line.strip())
    except ValueError:
        continue
    job_headers.append((index, indentation, key, value))
jobs_indent = min((entry[1] for entry in job_headers), default=None)

# The release caller is generated whole and never hand-edited
# (docs/changelog/README.md), so its job set is the generator's for its mode:
# an extra job could select the release environment or read any secret, and a
# duplicate key is resolved differently by different YAML parsers (ADR 0099).
# Every generated release mode passes this check unmodified, which the caller
# contract suite asserts, so a generator that adds a job must update this table.
RELEASE_JOB_IDS = {
    "release-node": ["verify", "snapshot", "publish"],
    "release-snapshot": ["policy-preflight", "verify", "snapshot", "policy-publish", "publish"],
    "release-artifact": ["verify", "snapshot", "build", "publish"],
}
expected_job_ids = list(RELEASE_JOB_IDS.get(release_mode, []))
if release_mode == "release-artifact" and os.environ.get("EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES", ""):
    expected_job_ids.insert(2, "acquire-private-dependencies")
top_level_keys = []
for line in workflow_structure_lines:
    if line.strip() and len(line) == len(line.lstrip()):
        try:
            top_level_keys.append(mapping_entry(line.strip())[0])
        except ValueError:
            top_level_keys.append(None)
job_ids = [entry[2] for entry in job_headers if entry[1] == jobs_indent]
if len(set(top_level_keys)) != len(top_level_keys) or len(set(job_ids)) != len(job_ids):
    problems.append("declares a duplicate job or top-level key (ADR 0099)")
# Every release mode writes these workflow keys and no others. A key read with
# mapping_entry is compared decoded, so a quoted or spaced `env` is still env,
# and one that cannot be read is refused rather than skipped. Every generated
# release mode passes this check unmodified, which the caller contract suite
# asserts, so a generator that adds a workflow key must update this list.
RELEASE_WORKFLOW_KEYS = ("name", "run-name", "concurrency", "on", "permissions", "jobs")
if set(top_level_keys) != set(RELEASE_WORKFLOW_KEYS):
    problems.append(
        "declares workflow keys other than the generated %s (ADR 0099)"
        % ", ".join(RELEASE_WORKFLOW_KEYS)
    )
if not expected_job_ids:
    problems.append("has no generated job set for its declared mode (ADR 0099)")
elif sorted(job_ids) != sorted(expected_job_ids):
    problems.append(
        "declares jobs other than the generated %s jobs (%s) (ADR 0099)"
        % (release_mode, ", ".join(expected_job_ids))
    )
for job_position, (job_start, job_indent, _key, _value) in enumerate(job_headers):
    if job_indent != jobs_indent:
        continue
    job_end = next(
        (entry[0] for entry in job_headers[job_position + 1:] if entry[1] == jobs_indent),
        jobs_end,
    )
    field_indent = min(
        (
            len(line) - len(line.lstrip())
            for line in workflow_structure_lines[job_start + 1:job_end]
            if line.strip()
        ),
        default=None,
    )
    if field_indent is None:
        continue
    fields = mapping_keys_at_indent(workflow_structure_lines, job_start + 1, job_end, field_indent)
    if fields is None or "environment" in fields:
        # changelog-release.yml selects the release-app environment itself; a
        # caller job that names one could receive its App credential.
        problems.append("declares a job environment or an unreadable job mapping (ADR 0099)")
        break

verify_job_header = next(
    (entry for entry in job_headers if entry[1] == jobs_indent and entry[2] == "verify"),
    None,
)
verify_job_start = verify_job_header[0] if verify_job_header is not None else None
verify_job_fields_indent = None
snapshot_attempt_step = None
if verify_job_start is None:
    problems.append("has no readable verify job for credential checks (#1712)")
else:
    verify_job_end = next(
        (entry[0] for entry in job_headers if entry[1] == jobs_indent and entry[0] > verify_job_start),
        jobs_end,
    )
    verify_job_fields_indent = min(
        (
            len(line) - len(line.lstrip())
            for line in workflow_structure_lines[verify_job_start + 1:verify_job_end]
            if line.strip()
            and len(line) - len(line.lstrip()) > jobs_indent
            and re.fullmatch(r"[A-Za-z0-9_.-]+:", line.strip())
        ),
        default=None,
    )
    verify_job_keys = mapping_keys_at_indent(
        lines, verify_job_start + 1, verify_job_end, verify_job_fields_indent
    )
    if verify_job_keys is None:
        problems.append("cannot safely inspect release verification job settings (#1717)")
    elif "continue-on-error" in verify_job_keys:
        problems.append("allows the release verification job to continue after failure (#1717)")
    elif "env" in verify_job_keys:
        problems.append("inherits unapproved job-level environment in release verification (#1717)")
    elif verify_job_keys != ({
        "name", "runs-on", "timeout-minutes", "permissions", "outputs", "steps",
    } | ({"needs"} if release_mode == "release-snapshot" else set())):
        # The verify job holds the package token in its acquisition step, so a
        # caller-chosen container, service, or default would run beside it
        # (ADR 0220, 2026-10-18).
        problems.append("configures unapproved release verification job settings (#1712)")
    if release_mode == "release-snapshot":
        needs = [line.strip() for line in lines[verify_job_start + 1:verify_job_end]
                 if len(line) - len(line.lstrip()) == verify_job_fields_indent
                 and line.strip().startswith("needs:")]
        if needs != ["needs: policy-preflight"]:
            problems.append("snapshot verification must require successful protected preflight")
        verify_steps = list(workflow_step_blocks("verify"))
        attempt = verify_steps[0] if verify_steps else None
        if (attempt is None or step_mapping_entries(attempt) != {
            "name": "Require snapshot policy from this attempt",
            "if": "needs.policy-preflight.outputs.checked_attempt != github.run_attempt",
            "run": "|",
        } or run_body(attempt) != (
            "echo '::error::Snapshot policy must be checked again. Re-run all jobs or dispatch a new release.'\n"
            "exit 1"
        )):
            problems.append("snapshot verification must reject stale policy before running any other step")
        else:
            snapshot_attempt_step = attempt
    credential_context_lines = (
        context_match_lines(GITHUB_TOKEN, verify_job_start + 1, verify_job_end)
        | context_match_lines(GITHUB_CONTEXT_OBJECT, verify_job_start + 1, verify_job_end)
        | context_match_lines(SECRETS_CONTEXT, verify_job_start + 1, verify_job_end)
    )
    for index in range(verify_job_start + 1, verify_job_end):
        line = lines[index]
        if not (
            re.match(r"^\s*(?:GITHUB_TOKEN|GH_TOKEN)\s*:", line)
            or index in credential_context_lines
        ):
            continue
        step = enclosing_step(index)
        step_names = [
            entry.strip() for entry in (step or [])
            if entry.strip().startswith("- name: ")
        ]
        is_release_state = "- name: Resolve restart-safe release state" in step_names
        is_release_ci_assert = "- name: Assert required CI on the release head" in step_names
        is_package_acquisition = (
            line.strip() == "NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}"
            and any(
                name == "- name: Acquire private registry packages with credentials"
                for name in step_names
            )
        )
        if is_release_state and line.strip() == "GITHUB_TOKEN: ${{ github.token }}":
            continue
        if is_release_ci_assert and line.strip() == "GH_TOKEN: ${{ github.token }}":
            continue
        if is_package_acquisition:
            continue
        if (
            re.match(r"^\s*(?:GITHUB_TOKEN|GH_TOKEN)\s*:", line)
            or index in credential_context_lines
        ):
            problems.append("exposes a GitHub or package secret beyond approved acquisition and restart-safe state steps (#1712)")
            break

build_job_start = next(
    (index for index, line in enumerate(lines) if line == "  build:"),
    None,
)
if build_job_start is not None:
    build_job_end = next(
        (
            index for index in range(build_job_start + 1, len(lines))
            if re.match(r"^  [A-Za-z0-9_.-]+:\s*$", lines[index])
        ),
        len(lines),
    )
    build_context_lines = (
        context_match_lines(GITHUB_TOKEN, build_job_start + 1, build_job_end)
        | context_match_lines(GITHUB_CONTEXT_OBJECT, build_job_start + 1, build_job_end)
        | context_match_lines(SECRETS_CONTEXT, build_job_start + 1, build_job_end)
    )
    if any(
        (
            re.match(r"^\s*(?:GITHUB_TOKEN|GH_TOKEN)\s*:", lines[index])
            and lines[index].partition(":")[2].strip() not in ("''", '""')
        )
        or index in build_context_lines
        for index in range(build_job_start + 1, build_job_end)
    ):
        problems.append(
            "build job references a secrets context or GitHub token context (#1712)"
        )

# The job that calls changelog-release.yml receives its credential only through
# `secrets: inherit` and the release-app environment (#784), and the
# release-artifact build job runs adopter-owned build code (#975). Both are
# generator-determined, so both are pinned whole against the generator's own
# definitions, which the contract test carries.
def expected_job(variable):
    """A generated job the contract test carries line-prefixed with `|`."""
    carried = os.environ.get(variable, "").splitlines()
    if not carried or any(not line.startswith("|") for line in carried):
        return []
    return [line[1:] for line in carried]


EXPECTED_SNAPSHOT_JOB = expected_job(
    "EXPECTED_RELEASE_POLICY_SNAPSHOT_JOB" if release_mode == "release-snapshot"
    else "EXPECTED_RELEASE_SNAPSHOT_JOB"
)
EXPECTED_BUILD_JOB = expected_job("EXPECTED_RELEASE_BUILD_JOB")
EXPECTED_PRIVATE_BUILD_JOB = expected_job("EXPECTED_RELEASE_PRIVATE_BUILD_JOB")
BUILD_RUNNER = re.compile(
    r"'(?!(?:vars|inputs|matrix|needs|github|env|secrets)\.)(?!(?:macos|windows)-)"
    r"[A-Za-z0-9][A-Za-z0-9._-]*'"
    r"|\$\{\{ fromJSON\(vars\.CI_LANE_TRUSTED_(?:MACOS|WINDOWS)\) \}\}"
)


def comment_or_blank(line):
    text = line.strip()
    return not text or text.startswith("#")


YAML_COMMENT_INDICES = yaml_comment_indices(raw_lines)


def job_body(source_lines, comments, start, end):
    """A job's body lines without blank lines or full-line YAML comments."""
    return [
        source_lines[index] for index in range(start + 1, end)
        if source_lines[index].strip() and index not in comments
    ]


def template_body(template):
    """The generator's job, header dropped, normalized as job_body normalizes."""
    return job_body(template, yaml_comment_indices(template), 0, len(template))


def dedented_job_body(start, end, expected_first_indent):
    """The job body shifted back by one uniform offset, or None.

    Re-indenting every line of a job body by the same amount changes no YAML
    value, block scalar content included; anything else is a different job.
    """
    body = job_body(raw_lines, YAML_COMMENT_INDICES, start, end)
    if not body:
        return None
    offset = len(body[0]) - len(body[0].lstrip(" ")) - expected_first_indent
    if offset < 0 or any(line[:offset].strip() for line in body):
        return None
    return [line[offset:] for line in body]


def top_level_job_end(position):
    return next(
        (entry[0] for entry in job_headers[position + 1:] if entry[1] == jobs_indent),
        jobs_end,
    )


def generated_build_job(body):
    """The template body with this job's runner matrix substituted, if that
    matrix has exactly the generator's shape; None otherwise."""
    template = template_body(
        EXPECTED_PRIVATE_BUILD_JOB if expected_allowlist_for_build else EXPECTED_BUILD_JOB
    )
    placeholder_line = "@@BUILD_MATRIX@@"
    if template.count(placeholder_line) != 1:
        return None
    try:
        first = body.index("        include:") + 1
        last = body.index("    runs-on: ${{ matrix.os }}", first)
    except ValueError:
        return None
    matrix = body[first:last]
    if not matrix or len(matrix) % 2:
        return None
    for position in range(0, len(matrix), 2):
        runner = matrix[position]
        if not runner.startswith("          - os: ") or not BUILD_RUNNER.fullmatch(runner[len("          - os: "):]):
            return None
        if matrix[position + 1] != "            dependency-index: %d" % (position // 2):
            return None
    placeholder = template.index(placeholder_line)
    return template[:placeholder] + matrix + template[placeholder + 1:]


expected_allowlist_for_build = os.environ.get("EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES", "")
if not EXPECTED_SNAPSHOT_JOB or not EXPECTED_BUILD_JOB or not EXPECTED_PRIVATE_BUILD_JOB:
    problems.append("cannot read the generated snapshot and build jobs to pin them (ADR 0099)")
if release_mode == "release-snapshot":
    for job_id, variable in (
        ("policy-preflight", "EXPECTED_RELEASE_POLICY_PREFLIGHT_JOB"),
        ("policy-publish", "EXPECTED_RELEASE_POLICY_PUBLISH_JOB"),
    ):
        expected_body = template_body(expected_job(variable))
        bodies = [
            dedented_job_body(start, top_level_job_end(position), 4)
            for position, (start, indent, key, _value) in enumerate(job_headers)
            if indent == jobs_indent and key == job_id
        ]
        if not expected_body or bodies != [expected_body]:
            problems.append(f"{job_id} is not the pinned generated OIDC policy job")
for build_position, (build_start, header_indent, build_key, _value) in enumerate(job_headers):
    if header_indent != jobs_indent or build_key != "build":
        continue
    build_body = dedented_job_body(build_start, top_level_job_end(build_position), 4)
    if build_body is None or build_body != generated_build_job(build_body):
        problems.append(
            "build job is not the generated release-artifact build job (#975)"
        )
snapshot_jobs = 0
snapshot_workflow = "changelog-snapshot-policy.yml" if release_mode == "release-snapshot" else "changelog-release.yml"
for snapshot_index, (snapshot_job_start, header_indent, _key, _value) in enumerate(job_headers):
    if header_indent != jobs_indent:
        continue
    snapshot_job_end = top_level_job_end(snapshot_index)
    if not any(
        f"{snapshot_workflow}@" in raw_lines[index] and not comment_or_blank(raw_lines[index])
        for index in range(snapshot_job_start + 1, snapshot_job_end)
    ):
        continue
    snapshot_jobs += 1
    # Pinned whole, so no separate context scan: the generated job reads no
    # token or secrets context, and any job that differs is already refused.
    if dedented_job_body(snapshot_job_start, snapshot_job_end, 4) != template_body(EXPECTED_SNAPSHOT_JOB):
        problems.append("snapshot job is not the generated snapshot job (#784)")
if not snapshot_jobs:
    # This file was selected because it names changelog-release.yml@; a caller
    # whose snapshot job cannot be found has inputs nothing pinned.
    problems.append("has no readable job calling changelog-release.yml to pin (#784)")

# The publish job holds publication credentials, so it is pinned whole like
# the snapshot and build jobs: a substring check of each input accepted a
# secret appended to a generated value. release-node's package-dirs input is
# the caller's pinned package-directory selection (ADR 0099).
PUBLISH_JOB_VARIABLES = {
    "release-node": "EXPECTED_RELEASE_NODE_PUBLISH_JOB",
    "release-artifact": "EXPECTED_RELEASE_ARTIFACT_PUBLISH_JOB",
    "release-snapshot": "EXPECTED_RELEASE_SNAPSHOT_PUBLISH_JOB",
}


def generated_publish_job():
    """The generator's publish job for this caller, or None if unreadable."""
    template = template_body(expected_job(PUBLISH_JOB_VARIABLES.get(release_mode, "")))
    if not template:
        return None
    placeholder = "'@@PACKAGE_DIRS@@'"
    holders = [index for index, line in enumerate(template) if placeholder in line]
    if release_mode != "release-node":
        return None if holders else template
    package_dirs = os.environ.get("RELEASE_CALLER_PACKAGE_DIRS_JSON", "")
    if len(holders) != 1 or not package_dirs or "'" in package_dirs:
        return None
    template[holders[0]] = template[holders[0]].replace(placeholder, "'%s'" % package_dirs)
    return template


publish_jobs = 0
expected_publish_job = generated_publish_job()
for publish_position, (publish_start, header_indent, publish_key, _value) in enumerate(job_headers):
    if header_indent != jobs_indent or publish_key != "publish":
        continue
    publish_jobs += 1
    if expected_publish_job is None or dedented_job_body(
        publish_start, top_level_job_end(publish_position), 4
    ) != expected_publish_job:
        problems.append("publish job is not the generated publish job (ADR 0099)")
if publish_jobs != 1:
    problems.append("publish job is not the generated publish job (ADR 0099)")

acquisition_job_start = next(
    (index for index, line in enumerate(lines) if line == "  acquire-private-dependencies:"),
    None,
)
if acquisition_job_start is not None:
    acquisition_job_end = next(
        (
            index for index in range(acquisition_job_start + 1, len(lines))
            if re.match(r"^  [A-Za-z0-9_.-]+:\s*$", lines[index])
        ),
        len(lines),
    )
    acquisition_context_lines = (
        context_match_lines(GITHUB_TOKEN, acquisition_job_start + 1, acquisition_job_end)
        | context_match_lines(GITHUB_CONTEXT_OBJECT, acquisition_job_start + 1, acquisition_job_end)
        | context_match_lines(SECRETS_CONTEXT, acquisition_job_start + 1, acquisition_job_end)
    )
    for index in range(acquisition_job_start + 1, acquisition_job_end):
        line = lines[index]
        if not (
            re.match(r"^\s*(?:GITHUB_TOKEN|GH_TOKEN)\s*:", line)
            or index in acquisition_context_lines
        ):
            continue
        step = enclosing_step(index)
        step_names = [
            entry.strip() for entry in (step or [])
            if entry.strip().startswith("- name: ")
        ]
        is_package_acquisition = (
            line.strip() == "NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}"
            and "- name: Acquire private registry packages with credentials" in step_names
        )
        if not is_package_acquisition:
            problems.append(
                "private acquisition exposes credentials or another secret context (#1712)"
            )
            break

expected_read_permissions = (
    {"contents": "read", "checks": "read"} if has_ci_assert else {"contents": "read"}
)
if permission_values(0, jobs_index, 0) != expected_read_permissions:
    problems.append(
        "requires workflow permissions to be exactly contents: read (#1712)"
        if expected_read_permissions == {"contents": "read"}
        else "requires workflow permissions to be exactly contents: read and checks: read (#1712/#2260)"
    )
if verify_job_start is not None and permission_values(
    verify_job_start, verify_job_end, verify_job_fields_indent
) != expected_read_permissions:
    problems.append(
        "requires verify-job permissions to be exactly contents: read (#1712)"
        if expected_read_permissions == {"contents": "read"}
        else "requires verify-job permissions to be exactly contents: read and checks: read (#1712/#2260)"
    )

expected_install_condition = "steps.release-version.outputs.selected == 'true'"
if release_mode == "release-snapshot":
    expected_install_condition += " && hashFiles('package.json') != ''"
# The token reaches only the shared acquisition script, which npm cache adds
# the exact locked private downloads; the tree installs without it (ADR 0220).
selection_path_guard_step = named_step(
    "Refuse a repository-controlled selection contract path", "verify"
)
selection_path_guard_fields = step_mapping_entries(selection_path_guard_step)
if (
    selection_path_guard_fields is None
    or set(selection_path_guard_fields) != {"name", "run"}
    or run_body(selection_path_guard_step) != (
        "if [ -e .changelog-contract ] || [ -L .changelog-contract ]; "
        'then echo "::error::.changelog-contract is reserved for the canonical '
        'selection contract"; exit 1; fi'
    )
):
    problems.append(
        "does not refuse a repository-controlled selection contract path (#1712)"
    )
contract_path_guard_step = named_step(
    "Refuse a repository-controlled dependency acquisition contract path", "verify"
)
contract_path_guard_fields = step_mapping_entries(contract_path_guard_step)
if (
    contract_path_guard_fields is None
    or set(contract_path_guard_fields) != {"name", "if", "run"}
    or yaml_scalar_value(contract_path_guard_fields.get("if", ""))
    != expected_install_condition
    or run_body(contract_path_guard_step) != (
        "if [ -e .verjson-npm-acquisition-contract ] || [ -L .verjson-npm-acquisition-contract ]; "
        'then echo "::error::.verjson-npm-acquisition-contract is reserved for the canonical '
        'dependency acquisition contract"; exit 1; fi'
    )
):
    problems.append(
        "does not refuse a repository-controlled dependency acquisition contract path (#1712)"
    )
acquisition_checkout_step = named_step("Check out the canonical dependency acquisition contract", "verify")
acquisition_checkout_fields = step_mapping_entries(acquisition_checkout_step)
if (
    acquisition_checkout_fields is None
    or set(acquisition_checkout_fields) != {"name", "if", "uses", "with"}
    or yaml_scalar_value(acquisition_checkout_fields.get("if", ""))
    != expected_install_condition
    or yaml_scalar_value(acquisition_checkout_fields.get("uses", "")) != RELEASE_CHECKOUT
    or step_mapping_values(acquisition_checkout_step, "with") != {
        "repository": "verJSON/.github",
        "ref": os.environ.get("CONTRACT_REF", ""),
        "path": ".verjson-npm-acquisition-contract",
        "persist-credentials": "false",
    }
):
    problems.append(
        "does not check out the dependency acquisition contract at its pinned ref (#1712)"
    )
install_step = named_step("Acquire private registry packages with credentials", "verify")
install_fields = step_mapping_entries(install_step)
if (
    install_fields is None
    or set(install_fields) != {"name", "if", "run", "env"}
    or yaml_scalar_value(install_fields.get("name", ""))
    != "Acquire private registry packages with credentials"
    or yaml_scalar_value(install_fields.get("if", ""))
    != expected_install_condition
    or install_fields.get("env") != ""
):
    problems.append(
        "does not pin credentialed install step inputs and working directory (#1717)"
    )
expected_install_run = "\n".join((
    'workspace_root="$(git rev-parse --show-toplevel)"',
    'if [ -e "$workspace_root/.npmrc" ] || [ -L "$workspace_root/.npmrc" ]; then',
    '  echo "::error::repository-controlled .npmrc is not allowed during credentialed release installation"',
    "  exit 1",
    "fi",
    "bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh",
    "rm -rf .verjson-npm-acquisition-contract",
))
if run_body(install_step) != expected_install_run:
    problems.append(
        "does not reject repository-controlled npm configuration before credentialed install (#1717)"
    )
if step_mapping_values(install_step, "env") != {
    "NODE_AUTH_TOKEN": "${{ secrets.NODE_AUTH_TOKEN }}",
    "PRIVATE_PACKAGE_REGISTRY": "https://npm.pkg.github.com",
    "npm_config_cache": "${{ runner.temp }}/verjson-npm-cache",
}:
    problems.append(
        "does not allowlist the credentialed dependency installation environment (#1717)"
    )
tokenless_install_step = named_step("Install dependencies without credentials")
tokenless_install_fields = step_mapping_entries(tokenless_install_step)
if (
    tokenless_install_fields is None
    or set(tokenless_install_fields) != {"name", "if", "run", "env"}
    or yaml_scalar_value(tokenless_install_fields.get("if", ""))
    != expected_install_condition
    or run_body(tokenless_install_step) != "npm ci --ignore-scripts --prefer-offline"
    or step_mapping_values(tokenless_install_step, "env") != {
        "NODE_AUTH_TOKEN": "''",
        "npm_config_cache": "${{ runner.temp }}/verjson-npm-cache",
    }
):
    problems.append(
        "does not install the dependency tree from the acquisition cache without credentials (#1712)"
    )

for name in (
    "Install dependencies without credentials",
    "Run dependency lifecycle scripts without credentials",
    "Prepare release package metadata",
    "Stamp the dispatched package versions",
    "Run the release verification suite",
):
    step = named_step(name)
    if step is None or not any(
        entry.strip() == "NODE_AUTH_TOKEN: ''" for entry in step
    ):
        problems.append(
            "does not explicitly clear package credentials before %s (#1712)" % name
        )
    if name == "Run dependency lifecycle scripts without credentials" and run_body(step) != "npm rebuild":
        problems.append(
            "does not restore dependency lifecycle execution after acquisition (#1712)"
        )


for index, line in enumerate(lines):
    if "NODE_AUTH_TOKEN" not in line or not GITHUB_TOKEN.search(line):
        continue
    step = enclosing_step(index)
    if step is None or not any("npm publish" in entry for entry in step):
        problems.append(
            "binds NODE_AUTH_TOKEN to GITHUB_TOKEN at line %d, outside the "
            "`npm publish` step. A repository-scoped GITHUB_TOKEN cannot read a "
            "private @verjson package owned by another repository, so the "
            "install 401s after the tag has already been pushed. Install with "
            "NODE_AUTH_TOKEN and keep GITHUB_TOKEN for npm publish (#465)"
            % (index + 1)
        )

workflow_steps = list(workflow_step_blocks())
verification_job_steps = list(workflow_step_blocks("verify"))
expected_verification_step_identities = [
    ("Prepare job-scoped changelog tool cache", ""),
    ("Release only from the default branch", ""),
    ("Bind a proposer dispatch to its exact derived head", ""),
    ("Check out the tree that will be released", RELEASE_CHECKOUT),
    ("Refuse a repository-controlled selection contract path", ""),
    ("Check out the canonical selection contract", RELEASE_CHECKOUT),
    ("Resolve the release selection and version", ""),
    ("Resolve restart-safe release state", ""),
    ("Check out the existing snapshot for resumed verification", RELEASE_CHECKOUT),
    ("", RELEASE_SETUP_NODE),
    ("Capture trusted release verification runtime", ""),
]
if release_mode == "release-node":
    expected_verification_step_identities.append(
        ("Refuse a package this release can never publish", "")
    )
expected_verification_step_identities.extend((
    ("Refuse a repository-controlled dependency acquisition contract path", ""),
    ("Check out the canonical dependency acquisition contract", RELEASE_CHECKOUT),
    ("Acquire private registry packages with credentials", ""),
    ("Install dependencies without credentials", ""),
    ("Run dependency lifecycle scripts without credentials", ""),
    ("Prepare release package metadata", ""),
    ("Stamp the dispatched package versions", ""),
))
completion_flag_count = (generator_provenance_tokens() or []).count("--require-downstream-completion")
if completion_flag_count != (1 if completion_required else 0) or (completion_required and release_mode != "release-snapshot"):
    problems.append("downstream completion policy differs from generated contract")
if release_mode == "release-snapshot":
    expected_verification_step_identities.insert(0, ("Require snapshot policy from this attempt", ""))
gateway_binding_name = "Bind the release to the authenticated gateway completion"
gateway_binding = None
if completion_required:
    position = expected_verification_step_identities.index(("Check out the existing snapshot for resumed verification", RELEASE_CHECKOUT))
    expected_verification_step_identities.insert(position + 1, (gateway_binding_name, ""))
    gateway_binding = named_step(gateway_binding_name, "verify")
    if (gateway_binding is None or step_mapping_entries(gateway_binding) != {
        "name": gateway_binding_name,
        "if": "steps.release-version.outputs.selected == 'true'", "env": "", "run": "|",
    } or step_mapping_values(gateway_binding, "env") != {
        "VERSION": "${{ steps.release-version.outputs.version }}",
        "TAG_OBJECT": "${{ needs.policy-preflight.outputs.tag_object }}",
        "SNAPSHOT_COMMIT": "${{ needs.policy-preflight.outputs.snapshot_commit }}",
        "COMPLETION_EXPIRES": "${{ needs.policy-preflight.outputs.completion_expires }}",
    } or run_body(gateway_binding) != "\n".join((
        'test -n "$TAG_OBJECT"', 'test -n "$SNAPSHOT_COMMIT"',
        'test "$(git rev-parse --verify "refs/tags/$VERSION")" = "$TAG_OBJECT"',
        'test "$(git rev-parse --verify HEAD)" = "$SNAPSHOT_COMMIT"',
        'test "$(date +%s)" -lt "$COMPLETION_EXPIRES"',
    ))):
        problems.append("historical verification must bind the approved gateway completion")
    publish_notes = named_step("Publish the snapshot release notes", "publish")
    publish_env = step_mapping_values(publish_notes, "env") if publish_notes is not None else None
    publish_lines = [line.strip() for line in (run_body(publish_notes) or "").splitlines()]
    publish_pairs = set(zip(publish_lines, publish_lines[1:]))
    deadline_guard = (
        'test "$(date +%s)" -lt "$COMPLETION_EXPIRES" || '
        '{ echo "::error::Gateway completion expired before the GitHub Release write."; exit 1; }'
    )
    if (not publish_env or publish_env.get("COMPLETION_EXPIRES") !=
        "${{ needs.policy-publish.outputs.completion_expires }}" or any(
            (deadline_guard, command) not in publish_pairs for command in (
                'gh release edit "$VERSION" --notes-file "$notes"',
                'gh release create "$VERSION" --verify-tag --notes-file "$notes"',
            )
        )):
        problems.append("snapshot publication must check gateway completion expiry before each Release write")
if has_ci_assert:
    expected_verification_step_identities.append(
        ("Assert required CI on the release head", "")
    )
expected_verification_step_identities.append(
    ("Run the release verification suite", "")
)
verification_step_identities = []
for step in verification_job_steps:
    fields = step_mapping_entries(step)
    if fields is None:
        verification_step_identities.append(None)
        continue
    verification_step_identities.append((
        yaml_scalar_value(fields.get("name", "")) or "",
        yaml_scalar_value(fields.get("uses", "")) or "",
    ))
lane_preflight_identity = ("Validate required OS-scoped build lanes", "")
if lane_preflight_identity in verification_step_identities:
    preflight_position = expected_verification_step_identities.index(
        ("Resolve the release selection and version", "")
    ) + 1
    expected_verification_step_identities.insert(
        preflight_position, lane_preflight_identity
    )
if verification_step_identities != expected_verification_step_identities:
    problems.append("does not use the approved verify-job step sequence (#1717)")
setup_node_steps = [
    step for step in verification_job_steps
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("uses", ""))
    == RELEASE_SETUP_NODE
]
if (
    len(setup_node_steps) != 1
    or expected_setup_node_inputs() is None
    or step_mapping_values(setup_node_steps[0], "with")
    != expected_setup_node_inputs()
):
    problems.append("does not use the approved setup-node inputs (#1717)")
preacquisition_steps = []
package_directories_assignment = expected_package_directories_assignment()
if package_directories_assignment is None:
    problems.append("does not declare valid package directories in generator provenance (#1717)")
for step in verification_job_steps:
    fields = step_mapping_entries(step)
    if fields is None:
        continue
    if step == snapshot_attempt_step or step == gateway_binding:
        continue
    step_name = yaml_scalar_value(fields.get("name", "")) or ""
    if step_name == "Refuse a repository-controlled dependency acquisition contract path":
        break
    if step_name == "Validate required OS-scoped build lanes":
        # The generated contract pins this step to the dispatch options and
        # hashes its complete YAML block. Omit it here because runner labels vary.
        continue
    body = run_body(step)
    if body is not None:
        contract_ref = os.environ.get("CONTRACT_REF", "")
        if contract_ref:
            body = body.replace(
                f"release-snapshot {contract_ref}",
                "release-snapshot <contract-ref>",
            )
    if body is not None and step_name == "Refuse a package this release can never publish":
        body_lines = body.splitlines()
        assignment_lines = [
            index for index, line in enumerate(body_lines)
            if line.startswith("package_dirs=(")
        ]
        if (
            len(assignment_lines) != 1
            or body_lines[assignment_lines[0]] != package_directories_assignment
        ):
            problems.append(
                f"has an unapproved package-directory assignment in {step_name} (#1717)"
            )
        else:
            body_lines[assignment_lines[0]] = "package_dirs=(<approved-directories>)"
            body = "\n".join(body_lines)
    environment = step_mapping_values(step, "env") if "env" in fields else {}
    action_inputs = step_mapping_values(step, "with") if "with" in fields else {}
    if completion_required and step_name == "Check out the existing snapshot for resumed verification":
        if action_inputs is None or action_inputs.get("ref") != "refs/tags/${{ steps.release-version.outputs.version }}":
            problems.append("historical checkout must use the authenticated full tag ref")
        else:
            action_inputs = dict(action_inputs, ref="${{ steps.release-version.outputs.version }}")
    if ("env" in fields and environment is None) or ("with" in fields and action_inputs is None):
        problems.append("cannot safely inspect pre-credential verify-step settings (#1717)")
    if environment is not None and "CONTRACT_REF" in environment:
        contract_ref = os.environ.get("CONTRACT_REF", "")
        if not contract_ref or environment["CONTRACT_REF"] != contract_ref:
            problems.append(
                "does not bind the release preview to its pinned contract ref (#1717)"
            )
        else:
            environment = dict(environment)
            environment["CONTRACT_REF"] = "<contract-ref>"
    if step_name == "" and fields.get("uses", "").startswith("actions/setup-node@"):
        action_inputs = None
    digest_fields = dict(fields)
    if "uses" in digest_fields:
        digest_fields["uses"] = yaml_scalar_value(digest_fields["uses"])
        # The step sequence above already binds each action to its declared
        # pin, so the digest records which pin, not its value: a Renovate bump
        # of the declaration must not invalidate the approved shape.
        digest_fields["uses"] = {
            RELEASE_CHECKOUT: "<declared actions/checkout pin>",
            RELEASE_SETUP_NODE: "<declared actions/setup-node pin>",
        }.get(digest_fields["uses"], digest_fields["uses"])
    if step_name == "Check out the canonical selection contract":
        expected_selection_checkout = {
            "repository": "verJSON/.github",
            "ref": os.environ.get("CONTRACT_REF", ""),
            "path": ".changelog-contract",
            "persist-credentials": "false",
        }
        if action_inputs != expected_selection_checkout:
            problems.append(
                "does not check out the canonical selection contract at its pinned ref (#1717)"
            )
        else:
            digest_fields["with"] = "<canonical-selection-contract-checkout>"
            action_inputs = dict(action_inputs)
            action_inputs["ref"] = "<contract-ref>"
    preacquisition_steps.append(json.dumps({
        "fields": digest_fields,
        "env": environment,
        "with": action_inputs,
        "run": body,
    }, sort_keys=True, separators=(",", ":")))
stamp_steps = [
    step for step in verification_job_steps
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("name", "")) == "Stamp the dispatched package versions"
]
if len(stamp_steps) != 1:
    problems.append("does not use one approved version-stamp step (#1717)")
else:
    stamp_step = stamp_steps[0]
    stamp_fields = step_mapping_entries(stamp_step)
    stamp_environment = step_mapping_values(stamp_step, "env")
    stamp_body = run_body(stamp_step)
    stamp_lines = stamp_body.splitlines() if stamp_body is not None else []
    stamp_assignment_lines = [
        index for index, line in enumerate(stamp_lines)
        if line.startswith("package_dirs=(")
    ]
    if (
        package_directories_assignment is None
        or len(stamp_assignment_lines) != 1
        or stamp_lines[stamp_assignment_lines[0]] != package_directories_assignment
    ):
        problems.append(
            "has an unapproved package-directory assignment in Stamp the dispatched package versions (#1717)"
        )
    else:
        stamp_lines[stamp_assignment_lines[0]] = "package_dirs(<approved-directories>)"
    approved_stamp_condition = "steps.release-version.outputs.selected == 'true'"
    if release_mode == "release-snapshot":
        approved_stamp_condition += " && hashFiles('package.json') != ''"
    approved_stamp_fields = {
        "name": "Stamp the dispatched package versions",
        "if": approved_stamp_condition,
        "env": "",
        "run": "|",
    }
    approved_stamp_environment = {
        "PACKAGE_VERSION": "${{ steps.release-version.outputs.package-version }}",
        "NODE_AUTH_TOKEN": "''",
    }
    approved_stamp_body = "\n".join((
        'if [[ "$PACKAGE_VERSION" == *+* ]]; then',
        '  echo "::error::npm strips build metadata from package versions; release a version without build metadata."',
        '  exit 1',
        'fi',
        "package_dirs(<approved-directories>)",
        'for package_dir in "${package_dirs[@]}"; do',
        '  npm version --prefix "$package_dir" "$PACKAGE_VERSION" --no-git-tag-version --ignore-scripts --allow-same-version',
        "done",
    ))
    if (
        stamp_fields != approved_stamp_fields
        or stamp_environment != approved_stamp_environment
        or "\n".join(stamp_lines) != approved_stamp_body
    ):
        problems.append(
            "does not match the approved package-version stamp step (#1717)"
        )
preacquisition_digest = hashlib.sha256(
    "\n".join(preacquisition_steps).encode()
).hexdigest()
preacquisition_profile = "release-snapshot-resume" if completion_required else release_mode
if preacquisition_digest != APPROVED_RELEASE_PREACQUISITION_STEPS_SHA256.get(preacquisition_profile):
    problems.append(
        "contains an unapproved verify step before credentialed dependency installation "
        f"(#1717): {release_mode} pre-credential step digest {preacquisition_digest}"
    )
verification_runtime_steps = [
    step for step in verification_job_steps
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("name", ""))
    == "Capture trusted release verification runtime"
]
verification_runtime_step = (
    verification_runtime_steps[0] if len(verification_runtime_steps) == 1 else None
)
verification_runtime_fields = step_mapping_entries(verification_runtime_step)
verification_runtime_positions = [
    index for index, step in enumerate(verification_job_steps)
    if step is verification_runtime_step
]
setup_node_positions = [
    index for index, step in enumerate(verification_job_steps)
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("uses", "")) is not None
    and yaml_scalar_value(fields.get("uses", "")).casefold().startswith("actions/setup-node@")
]
workflow_mapping_key_counts = mapping_key_counts(workflow_structure.splitlines())
if workflow_mapping_key_counts.get("__unsupported_flow_environment_mapping__", 0):
    problems.append("uses an unsupported or ambiguous environment mapping (#1717)")
if workflow_mapping_key_counts.get("PATH", 0):
    problems.append("overrides the runner-managed PATH before release verification (#1717)")
if (
    verification_runtime_fields is None
    or set(verification_runtime_fields)
    != {"name", "id", "if", "shell", "run"}
    or verification_runtime_fields.get("id") != "release-verification-runtime"
    or verification_runtime_fields.get("if")
    != "steps.release-version.outputs.selected == 'true'"
    or verification_runtime_fields.get("shell")
    != "/bin/bash --noprofile --norc -e -o pipefail {0}"
    or len(verification_runtime_positions) != 1
    or len(setup_node_positions) != 1
    or verification_runtime_positions[0] != setup_node_positions[0] + 1
    or release_mode not in APPROVED_RELEASE_VERIFICATION_RUNTIME_SCRIPT_SHA256
    or run_body(verification_runtime_step) is None
    or hashlib.sha256(run_body(verification_runtime_step).encode()).hexdigest()
    != APPROVED_RELEASE_VERIFICATION_RUNTIME_SCRIPT_SHA256.get(release_mode)
):
    problems.append("does not capture trusted release verification runtime inputs (#1717)")

ci_assert_steps = [
    step for step in workflow_steps
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("name", "")) == "Assert required CI on the release head"
]
if len(ci_assert_steps) > 1:
    problems.append("must not emit more than one required-CI assert step (#2260)")
elif len(ci_assert_steps) == 1:
    ci_assert_step = ci_assert_steps[0]
    ci_assert_fields = step_mapping_entries(ci_assert_step)
    ci_assert_body = run_body(ci_assert_step)
    ci_assert_sha256 = (
        hashlib.sha256(ci_assert_body.encode()).hexdigest()
        if ci_assert_body is not None else "unparseable"
    )
    if (
        ci_assert_fields is None
        or ci_assert_fields.get("shell") != "/bin/bash --noprofile --norc -e -o pipefail {0}"
        or ci_assert_fields.get("if") != "steps.release-version.outputs.selected == 'true'"
        or "continue-on-error" in ci_assert_fields
        or release_mode not in APPROVED_RELEASE_CI_ASSERT_SCRIPT_SHA256
        or ci_assert_body is None
        or ci_assert_sha256 != APPROVED_RELEASE_CI_ASSERT_SCRIPT_SHA256.get(release_mode)
    ):
        problems.append(
            "does not match the approved release CI assert script "
            f"(#2260): {ci_assert_sha256}"
        )
    ci_assert_env = step_mapping_values(ci_assert_step, "env") or {}
    if ci_assert_env.get("GH_TOKEN") != "${{ github.token }}":
        problems.append("release CI assert must receive github.token as GH_TOKEN only (#2260)")
    if "GITHUB_TOKEN" in ci_assert_env:
        problems.append("release CI assert must not set GITHUB_TOKEN (#2260)")
    if "RELEASE_REQUIRED_CI_CONTEXTS" not in ci_assert_env:
        problems.append("release CI assert must declare RELEASE_REQUIRED_CI_CONTEXTS (#2260)")
elif has_ci_assert:
    problems.append("required-CI assert step name present but not parseable as a step (#2260)")

verification_steps = [
    step for step in workflow_steps
    if (fields := step_mapping_entries(step)) is not None
    and yaml_scalar_value(fields.get("name", "")) == "Run the release verification suite"
]
if len(verification_steps) != 1:
    problems.append(
        "must contain exactly one named release verification suite step (#569)"
    )
else:
    verification_step = verification_steps[0]
    verification_fields = step_mapping_entries(verification_step)
    if verification_fields is None:
        problems.append("cannot safely inspect the release verification step (#1717)")
    else:
        if verification_fields.get("shell") != "/bin/bash --noprofile --norc -e -o pipefail {0}":
            problems.append("does not pin release verification to an absolute Bash executable (#1717)")
        if verification_fields.get("if") != "steps.release-version.outputs.selected == 'true'":
            problems.append("does not require a selected version before release verification (#1717)")
        if "continue-on-error" in verification_fields:
            problems.append("allows the release verification step to continue after failure (#1717)")
        if step_mapping_values(verification_step, "env") != EXPECTED_RELEASE_VERIFICATION_ENV:
            problems.append("does not isolate release verification from prior lifecycle environment (#1717)")
    if verification_step is None or any(
        "NODE_AUTH_TOKEN" in entry and PRIVATE_NODE_TOKEN.search(entry)
        for entry in verification_step
    ):
        problems.append(
            "exposes secrets.NODE_AUTH_TOKEN to the release verification suite (#1712)"
        )
    if verification_step is None or not any(
        "PACKAGE_VERSION" in entry
        and "steps.release-version.outputs.package-version" in entry
        for entry in verification_step
    ):
        problems.append(
            "cannot diagnose the stamped dispatch version when verification fails (#862)"
        )
    verification_script_body = run_body(verification_step)
    verification_script_sha256 = (
        hashlib.sha256(verification_script_body.encode()).hexdigest()
        if verification_script_body is not None else "unparseable"
    )
    if (
        verification_fields is None
        or release_mode not in APPROVED_RELEASE_VERIFICATION_SCRIPT_SHA256
        or verification_script_body is None
        or verification_script_sha256
        != APPROVED_RELEASE_VERIFICATION_SCRIPT_SHA256.get(release_mode)
    ):
        problems.append(
            "does not match the approved release verification script "
            f"(#1717): {verification_script_sha256}"
        )
for index, line in enumerate(lines):
    if "NODE_AUTH_TOKEN" not in line or not PRIVATE_NODE_TOKEN.search(line):
        continue
    step = enclosing_step(index)
    if step is None:
        indent = len(line) - len(line.lstrip())
        parent = next(
            (
                entry.strip()
                for entry in reversed(lines[:index])
                if entry.strip()
                and len(entry) - len(entry.lstrip()) < indent
            ),
            "",
        )
        if parent == "secrets:":
            continue
        problems.append(
            "exposes secrets.NODE_AUTH_TOKEN outside a step-scoped environment (#569)"
        )
        continue
    step_names = [
        entry.strip()
        for entry in step
        if entry.strip().startswith("- name: ")
    ]
    is_acquisition = (
        "- name: Acquire private registry packages with credentials" in step_names
    )
    expected_run = None
    in_private_acquisition_job = (
        acquisition_job_start is not None
        and acquisition_job_start < index < acquisition_job_end
    )
    if is_acquisition and not in_private_acquisition_job:
        expected_run = "\n".join((
            'workspace_root="$(git rev-parse --show-toplevel)"',
            'if [ -e "$workspace_root/.npmrc" ] || [ -L "$workspace_root/.npmrc" ]; then',
            '  echo "::error::repository-controlled .npmrc is not allowed during credentialed release installation"',
            "  exit 1",
            "fi",
            "bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh",
            "rm -rf .verjson-npm-acquisition-contract",
        ))
    elif is_acquisition:
        expected_run = "\n".join((
            "set -euo pipefail",
            "umask 077",
            '[ -n "$NODE_AUTH_TOKEN" ] || { echo "::error::private release acquisition requires NODE_AUTH_TOKEN"; exit 1; }',
            ': > "$NPM_CONFIG_GLOBALCONFIG"',
            r'''printf '%s\n' 'registry=https://registry.npmjs.org/' '//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}' > "$NPM_CONFIG_USERCONFIG"''',
            "bash .verjson-npm-acquisition-contract/scripts/npm-private-acquisition.sh",
            "rm -rf .verjson-npm-acquisition-contract",
            'rm -f "$NPM_CONFIG_USERCONFIG"',
        ))
    if not is_acquisition or run_body(step) != expected_run:
        problems.append(
            "runs an unexpected credentialed acquisition command (#1712)"
        )


# A package-less repository verifies through its own scripts/release-verify.sh,
# which may run on Node; package metadata cannot say so (#1906). Model the
# runner's PATH and environment for that hook, but never execute shell text read
# from a release caller. Only model after both caller step bodies and the exact
# verification environment match their pinned generated forms.
PACKAGE_LESS_SELECTED = "steps.release-version.outputs.selected == 'true'"
PACKAGE_LESS_REFUSAL = "::error::No package.json and no executable scripts/release-verify.sh"
PACKAGE_LESS_NODE_VERSION = re.compile(r"\$\{\{ '([0-9]+(?:\.[0-9]+){0,2})' \}\}")
EXPECTED_RELEASE_MODE = os.environ.get("EXPECTED_RELEASE_MODE", "")
PACKAGE_LESS_SAFE_HOST_ENV = ("LANG", "LC_ALL")


class PackageLessUnreadable(Exception):
    pass


def package_less_admits(condition):
    if condition != PACKAGE_LESS_SELECTED:
        raise PackageLessUnreadable(
            "has a verify step condition the package-less check cannot evaluate: %s" % condition
        )
    return True


# The values a verify step's env: may take from earlier steps, by exact text. A
# runner resolves them; the check substitutes what the emulated job produced
# and refuses any other expression rather than guessing its value.
PACKAGE_LESS_DISPATCH_EXPRESSIONS = {
    "${{ steps.release-version.outputs.package-version }}": "9.8.7",
    "${{ vars.CI_PACKAGE_RETENTION_KEEP || '3' }}": "3",
}


def package_less_runner_environment(search_path, runner_temp, tool_cache):
    """Build the scrubbed environment that the package-less hook would receive."""
    environment = {
        name: os.environ[name]
        for name in PACKAGE_LESS_SAFE_HOST_ENV
        if name in os.environ
    }
    home = os.path.join(runner_temp, "home")
    temporary = os.path.join(runner_temp, "tmp")
    os.makedirs(home, exist_ok=True)
    os.makedirs(temporary, exist_ok=True)
    environment.update(
        PATH=search_path,
        HOME=home,
        TMPDIR=temporary,
        RUNNER_TEMP=runner_temp,
        VERJSON_CHANGELOG_TOOL_CACHE=tool_cache,
    )
    return environment


def package_less_step_environment(step, runtime_outputs):
    """Resolve a step's own env:, so the check runs it as the runner would."""
    values = step_mapping_values(step, "env")
    if values is None:
        raise PackageLessUnreadable("has a release verification suite env the package-less check cannot read")
    expressions = dict(PACKAGE_LESS_DISPATCH_EXPRESSIONS)
    for output in ("path", "cache"):
        expressions["${{ steps.release-verification-runtime.outputs.%s }}" % output] = (
            runtime_outputs.get(output, "")
        )
    environment = {}
    for key, raw in values.items():
        value = yaml_scalar_value(raw)
        if value is not None and "${{" in value:
            value = expressions.get(value)
        if value is None:
            raise PackageLessUnreadable(
                "has a release verification suite env value the package-less check cannot evaluate: %s" % key
            )
        environment[key] = value
    return environment


def package_less_verification(steps, root, with_hook):
    """Model the package-less verify job without running caller-provided commands."""
    tree = os.path.join(root, "tree")
    runner_temp = os.path.join(root, "runner")
    os.makedirs(os.path.join(tree, "scripts"))
    os.makedirs(runner_temp)
    search_path = os.environ.get("PATH", "")
    runtime_outputs = {}
    tool_cache = os.path.join(runner_temp, "verjson-changelog-tools")
    node_directory = None
    node_version = None
    for step in steps:
        fields = step_mapping_entries(step) or {}
        name = yaml_scalar_value(fields.get("name", "")) or ""
        uses = yaml_scalar_value(fields.get("uses", "")) or ""
        condition = fields.get("if")
        if uses.casefold().startswith("actions/setup-node@"):
            if not package_less_admits(condition):
                continue
            version = PACKAGE_LESS_NODE_VERSION.fullmatch(
                yaml_scalar_value((step_mapping_values(step, "with") or {}).get("node-version", "")) or ""
            )
            if version is None:
                raise PackageLessUnreadable("has a setup-node version the package-less check cannot read")
            node_directory = os.path.join(runner_temp, "setup-node", "bin")
            node_version = version.group(1)
            search_path = node_directory + os.pathsep + search_path
        elif name == "Capture trusted release verification runtime":
            if not package_less_admits(condition):
                continue
            runtime_outputs = {"path": search_path, "cache": tool_cache}
        elif name == "Run the release verification suite":
            if not package_less_admits(condition):
                raise PackageLessUnreadable("does not run its release verification suite on a package-less tree")
            environment = package_less_runner_environment(search_path, runner_temp, tool_cache)
            environment.update(package_less_step_environment(step, runtime_outputs))
            verification_path = environment.get("RELEASE_VERIFICATION_PATH", "")
            captured_path = runtime_outputs.get("path", "")
            node_is_visible = (
                node_directory is not None
                and node_version is not None
                and node_directory in captured_path.split(os.pathsep)
                and node_directory in verification_path.split(os.pathsep)
            )
            stdout = "setup-node %s\n" % node_version if node_is_visible else ""
            if environment.get("GITHUB_TOKEN") or environment.get("NODE_AUTH_TOKEN"):
                stdout += "host-credential-env-present\n"
            if with_hook:
                return subprocess.CompletedProcess(
                    ["package-less-verification-model"],
                    0 if node_is_visible else 1,
                    stdout,
                    None,
                )
            if PACKAGE_LESS_REFUSAL not in (run_body(step) or ""):
                raise PackageLessUnreadable(
                    "does not refuse a package-less tree without scripts/release-verify.sh before the snapshot"
                )
            return subprocess.CompletedProcess(
                ["package-less-verification-model"], 1, PACKAGE_LESS_REFUSAL + "\n", None
            )
    raise PackageLessUnreadable("has no release verification suite the package-less check can run")


def package_less_emulation_is_trusted(steps):
    """Only model pinned bodies, environment, actions, and conditions."""
    if EXPECTED_RELEASE_MODE not in APPROVED_RELEASE_VERIFICATION_RUNTIME_SCRIPT_SHA256:
        return False
    setup_steps = []
    runtime_steps = []
    verification_steps = []
    for step in steps:
        fields = step_mapping_entries(step) or {}
        name = yaml_scalar_value(fields.get("name", "")) or ""
        uses = yaml_scalar_value(fields.get("uses", "")) or ""
        if name == "Capture trusted release verification runtime":
            runtime_steps.append(step)
        elif name == "Run the release verification suite":
            verification_steps.append(step)
        if uses.casefold().startswith("actions/setup-node@"):
            setup_steps.append(step)
    if len(setup_steps) != 1 or len(runtime_steps) != 1 or len(verification_steps) != 1:
        return False
    setup_fields = step_mapping_entries(setup_steps[0])
    runtime_fields = step_mapping_entries(runtime_steps[0])
    runtime_body = run_body(runtime_steps[0])
    verification_body = run_body(verification_steps[0])
    verification_fields = step_mapping_entries(verification_steps[0])
    return (
        setup_fields is not None
        and yaml_scalar_value(setup_fields.get("uses", "") or "") == RELEASE_SETUP_NODE
        and yaml_scalar_value(setup_fields.get("if", "") or "") == PACKAGE_LESS_SELECTED
        and runtime_fields is not None
        and yaml_scalar_value(runtime_fields.get("if", "") or "") == PACKAGE_LESS_SELECTED
        and verification_fields is not None
        and yaml_scalar_value(verification_fields.get("if", "") or "") == PACKAGE_LESS_SELECTED
        and runtime_body is not None
        and hashlib.sha256(runtime_body.encode()).hexdigest()
        == APPROVED_RELEASE_VERIFICATION_RUNTIME_SCRIPT_SHA256[EXPECTED_RELEASE_MODE]
        and verification_body is not None
        and hashlib.sha256(verification_body.encode()).hexdigest()
        == APPROVED_RELEASE_VERIFICATION_SCRIPT_SHA256.get(EXPECTED_RELEASE_MODE)
        and verification_fields is not None
        and step_mapping_values(verification_steps[0], "env") == EXPECTED_RELEASE_VERIFICATION_ENV
    )


def check_package_less_verification(steps):
    expected = os.environ.get("EXPECTED_RELEASE_NODE_VERSION", "")
    if not expected.strip():
        problems.append(
            "cannot verify the package-less release hook: "
            "EXPECTED_RELEASE_NODE_VERSION is unset; regenerate the contract test "
            "with its configured --node-version (#1906)"
        )
        return
    try:
        with tempfile.TemporaryDirectory() as root:
            with_hook = package_less_verification(steps, root, with_hook=True)
        if with_hook.returncode != 0 or (
            "setup-node %s" % expected
        ) not in with_hook.stdout.splitlines():
            problems.append(
                "does not give a package-less verification hook the configured Node %s (#1906): %s"
                % (expected, with_hook.stdout.strip()[-400:])
            )
            return
        if "host-credential-env-present" in with_hook.stdout.splitlines():
            problems.append(
                "exposes host credential variables to package-less release verification code (#1906)"
            )
            return
        # release-snapshot is the mode built for package-less repositories
        # (#1206): the same tree with no hook has nothing to verify and must stop
        # the release here, before the snapshot job can run.
        if EXPECTED_RELEASE_MODE == "release-snapshot":
            with tempfile.TemporaryDirectory() as root:
                without_hook = package_less_verification(steps, root, with_hook=False)
            if without_hook.returncode == 0:
                problems.append(
                    "lets a package-less tree without scripts/release-verify.sh pass release verification (#1206)"
                )
                return
            # Any other failure is incidental, not the refusal the snapshot relies on.
            if not any(line.startswith(PACKAGE_LESS_REFUSAL) for line in without_hook.stdout.splitlines()):
                problems.append(
                    "does not refuse a package-less tree without scripts/release-verify.sh before the snapshot (#1206): %s"
                    % without_hook.stdout.strip()[-400:]
                )
                return
    except PackageLessUnreadable as unreadable:
        problems.append("%s (#1906)" % unreadable)
        return
    # Printed here, not by the caller, so the line proves this check ran.
    print("ok - %s gives a package-less verification hook the configured Node %s (#1906)" % (path, expected))


if EXPECTED_RELEASE_MODE not in ("release-node", "release-artifact", "release-snapshot"):
    problems.append("cannot determine the release caller mode for package-less verification (#1906)")
elif EXPECTED_RELEASE_MODE == "release-snapshot" and None not in verification_job_steps:
    if package_less_emulation_is_trusted(verification_job_steps):
        check_package_less_verification(verification_job_steps)
    else:
        problems.append(
            "cannot safely model package-less verification from a caller that differs from its pinned steps (#1906)"
        )

for problem in problems:
    sys.stderr.write("FAIL - %s %s\n" % (path, problem))
sys.exit(1 if problems else 0)
RELEASE_SHAPE_PY

# Every workflow that calls changelog-release.yml is a release caller, whatever
# it happens to be named. Keying these checks on one filename let a caller named
# anything else — publish.yml, release-package.yml, a second caller kept beside
# the first — collect zero checks and report green, which is the failure mode
# this whole file exists to remove.
release_workflows=""
for candidate in "$root"/.github/workflows/*.yml "$root"/.github/workflows/*.yaml; do
  [ -f "$candidate" ] || continue
  if grep -qE 'changelog-(release|snapshot-policy)\.yml@' "$candidate"; then
    release_workflows="$release_workflows$candidate
"
  fi
done

while IFS= read -r release_workflow; do
  [ -n "$release_workflow" ] || continue
  # The release caller was the last adopter file still hand-copied from a
  # sibling, so one ordering bug propagated to every migrated repository at once
  # (#463, #464, #465). Provenance is asserted first because it is the only check
  # that also catches the defects nobody has named yet. A caller is conformant
  # only if it is the BYTE-IDENTICAL output of one of the generator's own release
  # modes — the mode name in its own provenance comment selects which shape the
  # rest of this loop enforces; nothing here infers the mode from file content.
  release_mode=""
  if grep -q "gen-changelog-caller.sh release-node $CONTRACT_REF" "$release_workflow"; then
    release_mode=release-node
  elif grep -q "gen-changelog-caller.sh release-artifact $CONTRACT_REF" "$release_workflow"; then
    release_mode=release-artifact
  elif grep -q "gen-changelog-caller.sh release-snapshot $CONTRACT_REF" "$release_workflow"; then
    release_mode=release-snapshot
  else
    fail "$release_workflow is not a generated release caller at $CONTRACT_REF. Inspect the existing release workflow and repository configuration to determine its mode and all custom generator options. Regenerate the complete caller set at $CONTRACT_REF in a clean temporary checkout, review the full diff, then replace the committed set together. Supported release modes are release-node, release-artifact for GitHub Release assets, and release-snapshot when the release workflow publishes nothing."
  fi
  snapshot_workflow=changelog-release.yml
  expected_snapshot_permission_count=2
  if [ "$release_mode" = release-snapshot ]; then
    snapshot_workflow=changelog-snapshot-policy.yml
    expected_snapshot_permission_count=3
  fi
  grep -qF "/$snapshot_workflow@$CONTRACT_REF" "$release_workflow" \
    || fail "$release_workflow does not call the snapshot workflow at the pin"
  workflow_package_dirs_json=""
  workflow_package_dirs_shell=""
  workflow_relative_path="${release_workflow#"$root"/}"
  if ! workflow_package_dirs_json="$(python3 - "$EXPECTED_RELEASE_CALLER_PACKAGE_DIRS_JSON" "$workflow_relative_path" <<'PY'
import json
import sys

try:
    callers = json.loads(sys.argv[1])
except ValueError as error:
    raise SystemExit(f"expected release caller selections are invalid: {error}")
if not isinstance(callers, dict):
    raise SystemExit("expected release caller selections must be a JSON object")
directories = callers.get(sys.argv[2])
if not isinstance(directories, list) or not directories:
    raise SystemExit("release caller has no pinned package-directory selection")
print(json.dumps(directories, separators=(",", ":")))
PY
)"; then
    fail "$release_workflow has no pinned package-directory selection; regenerate the contract test with --release-caller-package-dirs"
    continue
  fi
  if ! workflow_package_dirs_shell="$(python3 - "$workflow_package_dirs_json" <<'PY'
import json
import shlex
import sys

print(" ".join(shlex.quote(directory) for directory in json.loads(sys.argv[1])))
PY
)"; then
    fail "$release_workflow has invalid pinned package-directory JSON"
    continue
  fi
  grep -qF "run-name: Release \${{ inputs.version || 'auto' }} \${{ inputs.selector_digest || 'manual' }}" "$release_workflow" \
    || fail "$release_workflow lacks the resolved-version run title required for idempotent dispatch"

  # Comments stripped before structural matching so a migration note naming a
  # retired token does not read as live credential wiring.
  sed 's/#.*//' "$release_workflow" >"$work/release-stripped.yml"

  # Renovate's GitHub Actions manager does not implement `# renovate: ignore`
  # for setup-node's uses-with fields. A literal expression remains the same
  # runtime string but is intentionally dynamic to Renovate (#700). release-node
  # stamps this in both its verify and publish jobs (node-release.yml receives
  # it too); release-artifact and release-snapshot have no publish-side Node
  # job, so it appears only once, in verify's setup-node.
  release_node_occurrences=2
  { [ "$release_mode" = release-artifact ] || [ "$release_mode" = release-snapshot ]; } \
    && release_node_occurrences=1
  printf -v expected_node_version "node-version: \${{ '%s' }}" "$EXPECTED_RELEASE_NODE_VERSION"
  [ "$(awk -v expected="$expected_node_version" '
      { line = $0; sub(/^[[:space:]]+/, "", line); sub(/[[:space:]]+$/, "", line) }
      line == expected { count++ }
      END { print count + 0 }
    ' "$work/release-stripped.yml")" -eq "$release_node_occurrences" ] \
    || fail "$release_workflow does not use Node $EXPECTED_RELEASE_NODE_VERSION consistently; regenerate $release_mode and contract-test with the same --node-version (#520)"
  [ "$(awk -v expected="scope: '$EXPECTED_RELEASE_SCOPE'" '
      { line = $0; sub(/^[[:space:]]+/, "", line); sub(/[[:space:]]+$/, "", line) }
      line == expected { count++ }
      END { print count + 0 }
    ' "$work/release-stripped.yml")" -eq "$release_node_occurrences" ] \
    || fail "$release_workflow does not use npm scope $EXPECTED_RELEASE_SCOPE consistently; regenerate $release_mode and contract-test with the same --scope (#520)"

  # The job that calls changelog-release.yml, isolated as a block rather than
  # grepped for. `needs:` and `runner:` are ordinary keys that also appear under
  # other jobs, so a guard matching them anywhere in the file passes on exactly
  # the shape it exists to reject.
  snapshot_job="$(awk '
    /^jobs:[[:space:]]*$/ { in_jobs = 1; next }
    !in_jobs { next }
    /^[^[:space:]]/ { in_jobs = 0; next }
    {
      indentation = match($0, /[^ ]/) - 1
      job_header = $0 ~ /^[ ]+[A-Za-z0-9_.-]+:[[:space:]]*$/
      if (job_header && !job_indent) job_indent = indentation
      if (job_header && indentation == job_indent) {
      if (block ~ /changelog-(release|snapshot-policy)\.yml@/) { printf "%s", block; done = 1; exit }
      block = ""
      }
      if (job_indent && indentation >= job_indent) block = block $0 "\n"
    }
    END { if (!done && block ~ /changelog-(release|snapshot-policy)\.yml@/) printf "%s", block }
  ' "$release_workflow")"

  grep -qE '^[[:space:]]+release_app_client_id:[[:space:]]*\$\{\{[[:space:]]*vars\.RELEASE_APP_CLIENT_ID[[:space:]]*\}\}[[:space:]]*$' \
    <<<"$snapshot_job" \
    || fail "$release_workflow does not pass the organization RELEASE_APP_CLIENT_ID variable to the release workflow"
  grep -qE '^[[:space:]]+release_environment:[[:space:]]+release-app[[:space:]]*$' \
    <<<"$snapshot_job" \
    || fail "$release_workflow does not select the release-app environment"
  grep -qE '^[[:space:]]+secrets: inherit$' <<<"$snapshot_job" \
    || fail "$release_workflow snapshot lacks inherited environment context"
  # Captured, never piped: under pipefail an early-exit `grep -q` that matches
  # while sed is still writing kills sed with SIGPIPE, and the negated 141
  # would accept the very reference this guard exists to reject.
  snapshot_effective="$(sed 's/#.*//' <<<"$snapshot_job")"
  ! grep -qE 'PRIVATE_KEY|ORG_ADMIN_TOKEN|push_token|github\.token' <<<"$snapshot_effective" \
    || fail "$release_workflow snapshot forwards credentials instead of selecting its environment"
  snapshot_permissions="$(awk '
    NR == 1 { job_indent = match($0, /[^ ]/) - 1; next }
    {
      if ($0 ~ /^[[:space:]]*$/) {
        if (in_permissions) print
        next
      }
      indentation = match($0, /[^ ]/) - 1
      if (!field_indent && indentation > job_indent) field_indent = indentation
      if (indentation == field_indent && $0 ~ /^[ ]+permissions:[[:space:]]*$/) {
        in_permissions = 1
        next
      }
      if (in_permissions && indentation <= field_indent) exit
      if (in_permissions) print
    }
  ' <<<"$snapshot_job")"
  snapshot_permissions_effective="$(sed 's/#.*//' <<<"$snapshot_permissions" | sed '/^[[:space:]]*$/d')"
  [ "$(grep -c . <<<"$snapshot_permissions_effective")" -eq "$expected_snapshot_permission_count" ] \
    && grep -qE '^[[:space:]]+contents:[[:space:]]+read[[:space:]]*$' <<<"$snapshot_permissions_effective" \
    && grep -qE '^[[:space:]]+actions:[[:space:]]+read[[:space:]]*$' <<<"$snapshot_permissions_effective" \
    || fail "$release_workflow snapshot permissions differ from the pinned workflow contract"
  if [ "$release_mode" = release-snapshot ]; then
    grep -qE '^[[:space:]]+id-token:[[:space:]]+write[[:space:]]*$' <<<"$snapshot_permissions_effective" \
      || fail "$release_workflow snapshot must pass OIDC only to the pinned policy wrapper"
  fi

  # The reusable workflow and its engine are one contract. Checking only the
  # uses: ref lets a caller execute workflow A with contract_ref B (#349).
  grep -qE "^[[:space:]]+contract_ref:[[:space:]]*${CONTRACT_REF}[[:space:]]*$" \
    <<<"$snapshot_job" \
    || fail "$release_workflow passes a contract_ref that differs from its changelog-release.yml pin"
  grep -qF 'prefix: ${{ inputs.prefix }}' <<<"$snapshot_job" \
    || fail "$release_workflow does not pass the selected release namespace to changelog-release.yml"
  grep -qF 'selection_digest: ${{ needs.verify.outputs.selection-digest }}' <<<"$snapshot_job" \
    || fail "$release_workflow does not pass the resolved selection digest to changelog-release.yml"

  # #463/#464. changelog-release.yml consumes NEXT/, writes an immutable
  # CHANGELOG/<version>.md, commits, tags and pushes to the default branch in one
  # atomic push. Nothing after that is recoverable by re-dispatch: the same
  # version is refused because the tag exists, a higher one because NEXT/ was
  # already consumed. So the snapshot may never be the first job to run.
  grep -qE '^[[:space:]]+needs:[[:space:]]*[^[:space:]]' <<<"$snapshot_job" \
    || fail "$release_workflow runs the irreversible snapshot with no needs:, so a red tree is discovered only after the tag has been pushed (#463, #464)"

  # #465. Omitting the optional runner input lets changelog-release.yml route the
  # snapshot by its own default while the caller's jobs route by another. On a
  # private repository the snapshot half — the half that mutates protected main —
  # then queues on hosted runners with no check run and no error.
  grep -qE '^[[:space:]]+runner:[[:space:]]*[^[:space:]]' <<<"$snapshot_job" \
    || fail "$release_workflow passes no explicit runner:, so the snapshot and the publish half can land on different runner pools (#465)"

  # #519. Verification must see the version selected by workflow_dispatch. The
  # stamp is deliberately uncommitted: verify applies it to the dispatch tree,
  # while the immutable node-release reusable workflow reapplies it to the tag
  # before its build. The reusable workflow owns publication and restart safety;
  # duplicating either concern into every generated caller recreates #455.
  verify_job="$(awk '
    /^  verify:[[:space:]]*$/ { in_job = 1 }
    in_job && /^  [A-Za-z0-9_.-]+:[[:space:]]*$/ && $0 !~ /^  verify:/ { exit }
    in_job { print }
  ' "$release_workflow")"
  publish_job="$(awk '
    /^  publish:[[:space:]]*$/ { in_job = 1 }
    in_job && /^  [A-Za-z0-9_.-]+:[[:space:]]*$/ && $0 !~ /^  publish:/ { exit }
    in_job { print }
  ' "$release_workflow")"
  build_job="$(awk '
    /^  build:[[:space:]]*$/ { in_job = 1 }
    in_job && /^  [A-Za-z0-9_.-]+:[[:space:]]*$/ && $0 !~ /^  build:/ { exit }
    in_job { print }
  ' "$release_workflow")"
  acquisition_job="$(awk '
    /^  acquire-private-dependencies:[[:space:]]*$/ { in_job = 1 }
    in_job && /^  [A-Za-z0-9_.-]+:[[:space:]]*$/ && $0 !~ /^  acquire-private-dependencies:/ { exit }
    in_job { print }
  ' "$release_workflow")"
  stamp_before() {
    local job="$1" consumer_pattern="$2" stamp_line consumer_line
    stamp_line="$(grep -n -m1 \
      'npm version .*--no-git-tag-version --ignore-scripts --allow-same-version' \
      <<<"$job" | cut -d: -f1 || true)"
    consumer_line="$(grep -n -m1 -E "$consumer_pattern" <<<"$job" | cut -d: -f1 || true)"
    [ -n "$stamp_line" ] && [ -n "$consumer_line" ] && [ "$stamp_line" -lt "$consumer_line" ]
  }
  stamp_before "$verify_job" 'scripts/release-verify\.sh|npm run build|npm run typecheck|npm run lint|npm test' \
    || fail "$release_workflow does not stamp the dispatched package version before the verification build or suite (#519)"
  grep -qF "package_dirs=($workflow_package_dirs_shell)" <<<"$verify_job" \
    || fail "$release_workflow does not stamp every package directory selected for publication (#557)"
  prepare_line="$(grep -n -m1 'scripts/release-prepare-packages\.sh "\$PACKAGE_VERSION"' \
    <<<"$verify_job" | cut -d: -f1 || true)"
  stamp_line="$(grep -n -m1 \
    'npm version .*--no-git-tag-version --ignore-scripts --allow-same-version' \
    <<<"$verify_job" | cut -d: -f1 || true)"
  [ -n "$prepare_line" ] && [ -n "$stamp_line" ] && [ "$prepare_line" -lt "$stamp_line" ] \
    || fail "$release_workflow does not prepare package metadata before stamping and verifying the release tree (#550)"
  if [ "$release_mode" = release-node ]; then
    grep -qF "uses: verJSON/.github/.github/workflows/node-release.yml@$CONTRACT_REF" \
      <<<"$publish_job" \
      || fail "$release_workflow does not delegate publication to node-release.yml at the immutable contract pin (#455)"
    grep -qF 'needs: [verify, snapshot]' <<<"$publish_job" \
      || fail "$release_workflow does not gate publication on both verification and snapshot state"
    grep -qF "if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')" \
      <<<"$publish_job" \
      || fail "$release_workflow cannot safely resume publication after reusing an immutable snapshot"
    # node-release.yml cannot refuse an unpublishable package in time: it only
    # ever runs as `publish`, after `snapshot` has already pushed the immutable
    # tag. `verify` is the last stage that still precedes that push (#1206).
private_guard_step="$(awk '
  /^[[:space:]]*- name: Refuse a package this release can never publish$/ {
    found = 1
    step_indent = match($0, /[^ ]/) - 1
    next
  }
  found && /^[[:space:]]*-[[:space:]]/ && match($0, /[^ ]/) - 1 == step_indent { exit }
  found { print }
' <<<"$verify_job")"
    grep -qF 'private === true' <<<"$private_guard_step" \
      && grep -qF 'exit 1' <<<"$private_guard_step" \
      || fail "$release_workflow does not refuse a private, unpublishable package before the snapshot is tagged (#1206)"
  elif [ "$release_mode" = release-snapshot ]; then
    # release-snapshot: the adopter publishes NOTHING from the release workflow
    # (#1206). Its whole reason to exist is reaching changelog-release.yml, so
    # verify -> snapshot is asserted exactly as for the other two modes above and
    # publish is reduced to creating the tag's GitHub Release from the immutable
    # snapshot. The assertions below are therefore mostly NEGATIVE: any build
    # matrix, private-dependency acquisition, artifact attachment or reusable
    # publication delegation appearing here is a hand edit, not this mode.
    [ -z "$build_job" ] \
      || fail "$release_workflow has a build job; release-snapshot publishes nothing and must be regenerated as release-artifact if it now ships assets (#1206)"
    [ -z "$acquisition_job" ] \
      || fail "$release_workflow adds private dependency acquisition absent from the generated contract"
    ! grep -qF 'uses: verJSON/.github/.github/workflows/node-release.yml' <<<"$publish_job" \
      || fail "$release_workflow delegates publication to node-release.yml; regenerate it as release-node instead of hand-editing a snapshot-only caller (#1206)"
    grep -qF 'needs: [verify, snapshot, policy-publish]' <<<"$publish_job" \
      || fail "$release_workflow does not gate publication on both verification and snapshot state"
    grep -qF "if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || (needs.snapshot.result == 'skipped' && needs.verify.outputs.snapshot-exists == 'true')) && needs.policy-publish.result == 'success'" \
      <<<"$publish_job" \
      || fail "$release_workflow cannot safely resume publication after reusing an immutable snapshot"
    publish_ref='ref: ${{ needs.verify.outputs.version }}'
    if [ "$EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED" = true ]; then
      publish_ref='ref: refs/tags/${{ needs.verify.outputs.version }}'
    fi
    grep -qF "$publish_ref" <<<"$publish_job" \
      || fail "$release_workflow publishes from a ref other than the tagged snapshot"
    grep -qF 'test -f "CHANGELOG/$VERSION.md"' <<<"$publish_job" \
      || fail "$release_workflow publish job does not verify the immutable release note before publishing"
    grep -qF '# RESTART_SAFE_GH_RELEASE_BEGIN' <<<"$publish_job" \
      && grep -qF '# RESTART_SAFE_GH_RELEASE_END' <<<"$publish_job" \
      || fail "$release_workflow publish job does not use the restart-safe GitHub Release publication shape (#862)"
    ! grep -qE 'gh release upload|actions/(download|upload)-artifact' <<<"$publish_job" \
      || fail "$release_workflow publish job attaches release artifacts; release-snapshot attaches none, so regenerate it as release-artifact (#1206)"
    # The one job holding contents: write in this mode. It runs no adopter-owned
    # hook and uses only GITHUB_TOKEN.
    publish_permissions="$(awk '
      /^    permissions:[[:space:]]*$/ { in_permissions = 1; next }
      in_permissions && /^    [^[:space:]]/ { exit }
      in_permissions { print }
    ' <<<"$publish_job")"
    publish_permissions_effective="$(sed 's/#.*//' <<<"$publish_permissions" | sed '/^[[:space:]]*$/d')"
    [ "$(grep -c . <<<"$publish_permissions_effective")" -eq 1 ] \
      && grep -qE '^[[:space:]]+contents:[[:space:]]+write[[:space:]]*$' <<<"$publish_permissions_effective" \
      || fail "$release_workflow publish job grants more than contents-write; a snapshot-only release publishes nothing else (#1206)"
    [ "$(sed 's/#.*//' <<<"$publish_job" | grep -Ec 'secrets\b')" -eq 1 ] \
      && grep -qF 'GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}' <<<"$publish_job" \
      || fail "$release_workflow publish job references a secret other than the job's own GITHUB_TOKEN; a snapshot-only release needs no publication credential (#1206)"
  else
    # release-artifact: publication is not a reusable-workflow delegation —
    # there is no artifact-release.yml counterpart to node-release.yml — so the
    # caller must instead run a caller-declared build matrix and inline the
    # restart-safe GitHub Release logic itself (#975).
    [ -n "$build_job" ] \
      || fail "$release_workflow has no build job; release-artifact requires a caller-declared build matrix (#975)"
    if [ -n "$EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES" ]; then
      [ -n "$acquisition_job" ] \
        || fail "$release_workflow omits the independently authorized private dependency acquisition"
      acquisition_job_code="$(sed -e 's/^[[:space:]]*#.*//' -e 's/^[[:space:]]*//' <<<"$acquisition_job")"
      [ "$(grep -cxF "APPROVED_INTERNAL_PACKAGES: '$EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES'" <<<"$acquisition_job_code")" -eq 1 ] \
        && [ "$(grep -cxF "APPROVED_PRIVATE_PACKAGES: '$EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES'" <<<"$acquisition_job_code")" -eq 1 ] \
        && [ "$(grep -cE 'APPROVED_(INTERNAL|PRIVATE)_PACKAGES:' <<<"$acquisition_job_code")" -eq 2 ] \
        || fail "$release_workflow private package allowlist differs from the generated contract"
      # npm ci and the acquisition script prefer npm-shrinkwrap.json, so the lock
      # held to the allowlist must be the only lock either one can read.
      [ ! -e "$root/npm-shrinkwrap.json" ] && [ ! -L "$root/npm-shrinkwrap.json" ] \
        || fail "$release_workflow private acquisition cannot hold npm-shrinkwrap.json to the generated private package authorization"
      python3 - "$root/package-lock.json" "$EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES" <<'PY' \
        || fail "$release_workflow repository lock differs from the generated private package authorization"
import base64
import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse

lock = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
approved = set(filter(None, sys.argv[2].split(",")))
if lock.get("lockfileVersion") not in (2, 3) or not isinstance(lock.get("packages"), dict):
    raise SystemExit(1)
found = set()
for path, entry in lock["packages"].items():
    installed = "node_modules/" in path
    resolved_value = entry.get("resolved")
    # The script reads every resolved URL, the root entry's included, and
    # WHATWG URL parsing maps non-ASCII hosts that a Python parse does not.
    if isinstance(resolved_value, str) and (not path or not resolved_value.isascii()):
        raise SystemExit(1)
    # Workspace members are local, never fetched, and carry no resolved URL.
    if not path or (not installed and not isinstance(resolved_value, str)):
        continue
    name = path.rsplit("node_modules/", 1)[1] if installed else path
    resolved_host = ""
    if isinstance(entry.get("resolved"), str):
        try:
            # WHATWG URL parsing, which the acquisition script uses, reads a
            # backslash in a special scheme's authority as a path separator.
            resolved_host = (urlparse(entry["resolved"].replace("\\", "/")).hostname or "").lower().rstrip(".")
        except ValueError:
            resolved_host = ""
    # An npm alias installs a GitHub Packages package under another name, so
    # the alias target and the download host count as well as the path.
    if (
        not name.startswith("@verjson/")
        and not str(entry.get("name") or "").startswith("@verjson/")
        and resolved_host != "npm.pkg.github.com"
    ):
        continue
    if not installed or name not in approved or (entry.get("name") not in (None, name)):
        raise SystemExit(1)
    resolved = entry.get("resolved", "")
    parsed = urlparse(resolved)
    resolved_path = unquote(parsed.path)
    parts = resolved_path.split("/")
    integrity = entry.get("integrity")
    if (parsed.scheme != "https" or parsed.netloc != "npm.pkg.github.com"
            or parsed.query or parsed.fragment or resolved != f"https://npm.pkg.github.com{resolved_path}"
            or "\\" in resolved_path or len(parts) != 6 or parts[1] != "download"
            or f"{parts[2].lower()}/{parts[3]}" != name or not parts[4] or not parts[5]
            or not isinstance(integrity, str)
            or re.fullmatch(r"sha512-[A-Za-z0-9+/]{86}==", integrity) is None):
        raise SystemExit(1)
    try:
        digest = base64.b64decode(integrity.removeprefix("sha512-"), validate=True)
    except ValueError:
        raise SystemExit(1)
    if len(digest) != 64:
        raise SystemExit(1)
    found.add(name)
if found != approved:
    raise SystemExit(1)
PY
    else
      [ -z "$acquisition_job" ] \
        || fail "$release_workflow adds private dependency acquisition absent from the generated contract"
    fi
    grep -qE '^[[:space:]]+strategy:[[:space:]]*$' <<<"$build_job" \
      && grep -qE '^[[:space:]]+include:[[:space:]]*$' <<<"$build_job" \
      && grep -qE '^[[:space:]]+- os:[[:space:]]*[^[:space:]].*$' <<<"$build_job" \
      || fail "$release_workflow build job has no non-empty runner matrix"
    grep -qxF '    runs-on: ${{ matrix.os }}' <<<"$build_job" \
      || fail "$release_workflow build job does not run on its approved OS matrix"
    while IFS= read -r runner_selector; do
      runner_selector="${runner_selector#*: }"
      [[ "$runner_selector" =~ ^\'[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*\'$ ]] \
        && [[ ! "${runner_selector:1:${#runner_selector}-2}" =~ ^(vars|inputs|matrix|needs|github|env|secrets)\. ]] \
        || [[ "$runner_selector" =~ ^\$\{\{[[:space:]]fromJSON\(vars\.CI_LANE_TRUSTED_(MACOS|WINDOWS)\)[[:space:]]\}\}$ ]] \
        || fail "$release_workflow build matrix contains an unreviewed runner selector: $runner_selector (ADR 0103)"
      if [[ "$runner_selector" =~ ^\'.*\'$ ]] \
        && [[ "${runner_selector:1:${#runner_selector}-2}" =~ ^(macos|windows)- ]]; then
        fail "$release_workflow uses a literal metered OS selector forbidden by ADR 0103: $runner_selector"
      fi
      if [[ "$runner_selector" =~ vars\.(CI_LANE_TRUSTED_(MACOS|WINDOWS)) ]]; then
        lane_name="${BASH_REMATCH[1]}"
        grep -qF "$lane_name: \${{ vars.$lane_name }}" <<<"$verify_job" \
          && grep -qF 'Validate required OS-scoped build lanes' <<<"$verify_job" \
          && grep -qF 'must be a non-empty JSON runner-label array' <<<"$verify_job" \
          || fail "$release_workflow does not fail loudly before snapshot when $lane_name is unset or malformed"
      fi
    done < <(grep -E '^[[:space:]]+- os:' <<<"$build_job")
    if [ -n "$EXPECTED_RELEASE_LANE_PREFLIGHT_SHA256" ]; then
      lane_preflight="$(awk '
        /^      - name: Validate required OS-scoped build lanes$/ { found = 1 }
        found && /^      - name:/ && !/Validate required OS-scoped build lanes$/ { exit }
        found { print }
      ' <<<"$verify_job")"
      if command -v sha256sum >/dev/null 2>&1; then
        lane_preflight_sha256="$(printf '%s' "$lane_preflight" | sha256sum | cut -d' ' -f1)"
      elif command -v shasum >/dev/null 2>&1; then
        lane_preflight_sha256="$(printf '%s' "$lane_preflight" | shasum -a 256 | cut -d' ' -f1)"
      else
        fail "cannot verify the provenance-authorized OS lane preflight without a SHA-256 tool"
      fi
      [ "$lane_preflight_sha256" = "$EXPECTED_RELEASE_LANE_PREFLIGHT_SHA256" ] \
        || fail "$release_workflow OS lane preflight logic differs from the provenance-authorized contract"
      lane_preflight_run="$(awk '
        /^        run: \|$/ { in_run = 1; next }
        in_run && /^      - name:/ { exit }
        in_run { sub(/^          /, ""); print }
      ' <<<"$lane_preflight")"
      lane_names="$(sed -n "s/^[[:space:]]*REQUIRED_BUILD_LANES: '\\(.*\\)'$/\\1/p" <<<"$lane_preflight")"
      [ -n "$lane_preflight_run" ] && [ -n "$lane_names" ] \
        || fail "$release_workflow OS lane preflight has no executable body or lane list"
      run_lane_preflight_case() {
        env -i PATH="$PATH" REQUIRED_BUILD_LANES="$lane_names" \
          CI_LANE_TRUSTED_MACOS="$1" CI_LANE_TRUSTED_WINDOWS="$2" \
          bash --noprofile --norc -c "$lane_preflight_run"
      }
      assert_lane_preflight_rejects() {
        local case_name="$1" macos_value="$2" windows_value="$3" diagnostic="$4" output
        if output="$(run_lane_preflight_case "$macos_value" "$windows_value" 2>&1)"; then
          fail "$release_workflow OS lane preflight accepted $case_name"
        elif grep -qF "$diagnostic" <<<"$output"; then
          printf 'ok - %s OS lane preflight rejects %s with a lane-specific diagnostic\n' \
            "$release_workflow" "$case_name"
        else
          fail "$release_workflow OS lane preflight reported the wrong diagnostic for $case_name"
        fi
      }
      if run_lane_preflight_case '["macos-15","macos-15-large"]' '["windows-2025"]' >/dev/null 2>&1; then
        printf 'ok - %s OS lane preflight accepts pinned labels from each required family\n' \
          "$release_workflow"
      else
        fail "$release_workflow OS lane preflight rejects valid pinned labels"
      fi
      if [[ ",$lane_names," == *,CI_LANE_TRUSTED_MACOS,* ]]; then
        assert_lane_preflight_rejects "wrong-family macOS labels" '["ubuntu-24.04"]' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must contain pinned macOS labels without padding or latest segments'
        assert_lane_preflight_rejects "rolling macOS labels" '["macos-latest"]' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must contain pinned macOS labels without padding or latest segments'
        assert_lane_preflight_rejects "unversioned macOS labels" '["macos-preview"]' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must contain pinned macOS labels without padding or latest segments'
        assert_lane_preflight_rejects "padded macOS labels" '["macos-15 "]' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must contain pinned macOS labels without padding or latest segments'
        assert_lane_preflight_rejects "empty macOS selector" '[]' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must be a non-empty JSON runner-label array'
        assert_lane_preflight_rejects "unset macOS selector" '' '["windows-2025"]' \
          'CI_LANE_TRUSTED_MACOS must be a non-empty JSON runner-label array'
      fi
      if [[ ",$lane_names," == *,CI_LANE_TRUSTED_WINDOWS,* ]]; then
        assert_lane_preflight_rejects "wrong-family Windows labels" '["macos-15"]' '["macos-15"]' \
          'CI_LANE_TRUSTED_WINDOWS must contain pinned Windows labels without padding or latest segments'
        assert_lane_preflight_rejects "rolling Windows labels" '["macos-15"]' '["windows-latest"]' \
          'CI_LANE_TRUSTED_WINDOWS must contain pinned Windows labels without padding or latest segments'
        assert_lane_preflight_rejects "unversioned Windows labels" '["macos-15"]' '["windows-next"]' \
          'CI_LANE_TRUSTED_WINDOWS must contain pinned Windows labels without padding or latest segments'
        assert_lane_preflight_rejects "padded Windows labels" '["macos-15"]' '[" windows-2025"]' \
          'CI_LANE_TRUSTED_WINDOWS must contain pinned Windows labels without padding or latest segments'
        assert_lane_preflight_rejects "malformed Windows selector" '["macos-15"]' '{invalid' \
          'CI_LANE_TRUSTED_WINDOWS must be a non-empty JSON runner-label array'
      fi
    else
      ! grep -qF 'Validate required OS-scoped build lanes' <<<"$verify_job" \
        || fail "$release_workflow includes an OS lane preflight without approved trusted lanes"
    fi
    if [ -n "$acquisition_job" ]; then
      grep -qxF '    runs-on: ${{ matrix.os }}' <<<"$acquisition_job" \
        || fail "$release_workflow acquisition job does not run on its approved OS matrix"
      grep -qF 'timeout-minutes: 45' <<<"$acquisition_job" \
        || fail "$release_workflow acquisition matrix exceeds ADR 0103's 45-minute bound"
      grep -qF 'needs: [verify, snapshot, acquire-private-dependencies]' <<<"$build_job" \
        || fail "$release_workflow private build matrix is not gated on credentialed acquisition"
    grep -qF "if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped') && needs.acquire-private-dependencies.result == 'success'" \
        <<<"$build_job" \
        || fail "$release_workflow private build matrix can run without successful acquisition"
      acquisition_permissions="$(awk '/^    permissions:/{seen=1;next} seen && /^    [^ ]/{exit} seen{print}' <<<"$acquisition_job" | sed 's/#.*//' | sed '/^[[:space:]]*$/d')"
      [ "$(grep -c . <<<"$acquisition_permissions")" -eq 2 ] \
        && grep -qE '^[[:space:]]+contents:[[:space:]]+read[[:space:]]*$' <<<"$acquisition_permissions" \
        && grep -qE '^[[:space:]]+packages:[[:space:]]+read[[:space:]]*$' <<<"$acquisition_permissions" \
        || fail "$release_workflow private acquisition must have exactly contents-read and packages-read"
      grep -qF 'ref: ${{ needs.verify.outputs.version }}' <<<"$acquisition_job" \
        && grep -qF 'persist-credentials: false' <<<"$acquisition_job" \
        && grep -qF 'npm ci --ignore-scripts --prefer-offline --audit=false --fund=false' <<<"$acquisition_job" \
        && grep -qF 'NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}' <<<"$acquisition_job" \
        && grep -qF "uses: $EXPECTED_RELEASE_CACHE_SAVE" <<<"$acquisition_job" \
        || fail "$release_workflow private acquisition weakened its credentialless handoff"
      [ "$(sed 's/#.*//' <<<"$acquisition_job" | grep -Ec 'secrets\b')" -eq 1 ] \
        && ! grep -qE 'scripts/release-|npm (run|test|exec)' <<<"$acquisition_job" \
        || fail "$release_workflow private acquisition exposes credentials to repository execution or another secret"
      grep -qF "uses: $EXPECTED_RELEASE_CACHE_RESTORE" <<<"$build_job" \
        && grep -qF 'fail-on-cache-miss: true' <<<"$build_job" \
        && grep -qF "NODE_AUTH_TOKEN: ''" <<<"$build_job" \
        || fail "$release_workflow private build does not restore dependencies with credentials blanked"
      acquisition_selectors="$(grep -E '^[[:space:]]+- os:' <<<"$acquisition_job" | sed 's/^[[:space:]]*//' || true)"
      build_selectors="$(grep -E '^[[:space:]]+- os:' <<<"$build_job" | sed 's/^[[:space:]]*//' || true)"
      [ "$acquisition_selectors" = "$build_selectors" ] \
        || fail "$release_workflow private acquisition and credentialless build runner matrices differ"
      acquisition_indices="$(grep -E '^[[:space:]]+dependency-index:' <<<"$acquisition_job" | sed 's/^[[:space:]]*//' || true)"
      build_indices="$(grep -E '^[[:space:]]+dependency-index:' <<<"$build_job" | sed 's/^[[:space:]]*//' || true)"
      [ "$acquisition_indices" = "$build_indices" ] \
        || fail "$release_workflow private acquisition and credentialless build dependency indices differ"
      expected_index=0
      while IFS= read -r dependency_index; do
        [ "$dependency_index" = "dependency-index: $expected_index" ] \
          || fail "$release_workflow dependency indices must be unique canonical matrix positions"
        expected_index=$((expected_index + 1))
      done <<<"$build_indices"
      [ "$expected_index" -gt 0 ] \
        || fail "$release_workflow private dependency matrix has no bound index"
      while IFS= read -r runner_selector; do
        runner_selector="${runner_selector#*: }"
        [[ "$runner_selector" =~ ^\'[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*\'$ ]] \
          && [[ ! "${runner_selector:1:${#runner_selector}-2}" =~ ^(vars|inputs|matrix|needs|github|env|secrets)\. ]] \
          || [[ "$runner_selector" =~ ^\$\{\{[[:space:]]fromJSON\(vars\.CI_LANE_TRUSTED_(MACOS|WINDOWS)\)[[:space:]]\}\}$ ]] \
          || fail "$release_workflow acquisition matrix contains an unreviewed runner selector: $runner_selector (ADR 0103)"
        if [[ "$runner_selector" =~ ^\'.*\'$ ]] \
          && [[ "${runner_selector:1:${#runner_selector}-2}" =~ ^(macos|windows)- ]]; then
          fail "$release_workflow acquisition uses a literal metered OS selector forbidden by ADR 0103: $runner_selector"
        fi
      done < <(grep -E '^[[:space:]]+- os:' <<<"$acquisition_job")
      [ "$(grep -cF 'key: release-dependencies-${{ github.run_id }}-${{ github.run_attempt }}-${{ matrix.dependency-index }}' <<<"$acquisition_job")" -eq 1 ] \
        && [ "$(grep -cF 'key: release-dependencies-${{ github.run_id }}-${{ github.run_attempt }}-${{ matrix.dependency-index }}' <<<"$build_job")" -eq 1 ] \
        || fail "$release_workflow dependency cache keys are not bound identically to run, attempt, and matrix OS index"
    else
      grep -qF 'needs: [verify, snapshot]' <<<"$build_job" \
        || fail "$release_workflow does not gate the build matrix on both verification and snapshot state"
    grep -qF "if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped')" \
        <<<"$build_job" \
        || fail "$release_workflow cannot safely resume the build matrix after reusing an immutable snapshot"
    fi
    grep -qF 'ref: ${{ needs.verify.outputs.version }}' <<<"$build_job" \
      || fail "$release_workflow builds artifacts from a ref other than the tagged snapshot"
    grep -qF 'timeout-minutes: 45' <<<"$build_job" \
      || fail "$release_workflow build matrix exceeds ADR 0103's 45-minute bound"
    grep -qF -- '-x scripts/release-build.sh' <<<"$build_job" \
      || fail "$release_workflow does not require an executable scripts/release-build.sh build hook"
    grep -qF "uses: $EXPECTED_RELEASE_UPLOAD_ARTIFACT" <<<"$build_job" \
      || fail "$release_workflow build job does not upload artifacts at the pinned actions/upload-artifact commit"
    grep -qF 'name: release-artifacts-${{ strategy.job-index }}' <<<"$build_job" \
      || fail "$release_workflow build job does not key each runner's upload uniquely by strategy.job-index"
    # #975 (security). The build matrix runs adopter-owned scripts/release-build.sh
    # — potentially third-party build tooling (e.g. Electron/native code-signing
    # dependencies) — on caller-chosen runners. It must never be able to push, and
    # it must never see the release App credential that mints main-protection-bypass
    # tokens (that credential belongs only to snapshot's changelog-release.yml
    # delegation, checked above). A denylist of secret names would need updating
    # every time a new sensitive secret is added elsewhere in this contract, so this
    # bans the whole secrets context instead: scripts/release-build.sh receives only
    # RELEASE_VERSION as a plain input, never a secret.
    build_permissions="$(awk '
      /^    permissions:[[:space:]]*$/ { in_permissions = 1; next }
      in_permissions && /^    [^[:space:]]/ { exit }
      in_permissions { print }
    ' <<<"$build_job")"
    build_permissions_effective="$(sed 's/#.*//' <<<"$build_permissions" | sed '/^[[:space:]]*$/d')"
    [ "$(grep -c . <<<"$build_permissions_effective")" -eq 1 ] \
      && grep -qE '^[[:space:]]+contents:[[:space:]]+read[[:space:]]*$' <<<"$build_permissions_effective" \
      || fail "$release_workflow build job grants more than contents-read; the build matrix runs adopter-owned scripts/release-build.sh on caller-chosen runners and must never receive write access (#975)"
    # Match the bare word, not just the dot-accessor form: ${{ secrets['NAME'] }}
    # and ${{ toJSON(secrets) }} both expose secret material without the literal
    # substring "secrets." ever appearing, and both must be caught too.
    # Captured rather than piped into grep -q, as for the snapshot guard above.
    build_job_effective="$(sed 's/#.*//' <<<"$build_job")"
    ! grep -qE 'secrets\b' <<<"$build_job_effective" \
      || fail "$release_workflow build job references a secrets context; the build matrix runs adopter-owned scripts/release-build.sh on caller-chosen runners and must never receive any secret, especially not the release App credential that mints main-protection-bypass tokens (#975)"
    grep -qF 'needs: [verify, snapshot, build]' <<<"$publish_job" \
      || fail "$release_workflow does not gate publication on verification, snapshot, and build state"
    grep -qF "if: always() && needs.verify.result == 'success' && needs.verify.outputs.selected == 'true' && (needs.snapshot.result == 'success' || needs.snapshot.result == 'skipped') && needs.build.result == 'success'" \
      <<<"$publish_job" \
      || fail "$release_workflow cannot safely resume publication after reusing an immutable snapshot and build matrix"
    grep -qF "uses: $EXPECTED_RELEASE_DOWNLOAD_ARTIFACT" <<<"$publish_job" \
      || fail "$release_workflow publish job does not download artifacts at the pinned actions/download-artifact commit"
    grep -qF 'pattern: release-artifacts-*' <<<"$publish_job" \
      && grep -qF 'merge-multiple: true' <<<"$publish_job" \
      || fail "$release_workflow publish job does not merge every runner's release-artifacts-* upload"
    grep -qF 'test -f "CHANGELOG/$VERSION.md"' <<<"$publish_job" \
      || fail "$release_workflow publish job does not verify the immutable release note before publishing"
    grep -qF '# RESTART_SAFE_GH_RELEASE_BEGIN' <<<"$publish_job" \
      && grep -qF '# RESTART_SAFE_GH_RELEASE_END' <<<"$publish_job" \
      || fail "$release_workflow publish job does not use the restart-safe GitHub Release publication shape (#862)"
    grep -qF 'gh release upload "$VERSION" release-artifacts/* --clobber' <<<"$publish_job" \
      || fail "$release_workflow publish job does not idempotently attach every downloaded artifact to the release"
  fi
  # #975 (security). A workflow-level env: block (0-indent, a sibling of jobs:)
  # could smuggle a secret past the per-job secrets scan above: ${{ env.NAME }}
  # inside the build job never contains the literal word "secrets", even though
  # the workflow-level env: entry that defines NAME does. The generator's own
  # template never emits a workflow-level env: block, so rejecting one outright
  # is a zero-false-positive tightening rather than scanning and folding it in.
  ! grep -qE '^env:[[:space:]]*$' "$release_workflow" \
    || fail "$release_workflow declares a workflow-level env: block; a job could read a secret placed there via \${{ env.NAME }} without the literal secrets context ever appearing inside the job itself, bypassing the build job's secrets scan (#975)"
  grep -qF 'group: release-${{ github.repository }}' "$release_workflow" \
    && grep -qF 'cancel-in-progress: false' "$release_workflow" \
    || fail "$release_workflow does not serialize destructive package cleanup across release versions (#889)"
  grep -qF "if: needs.verify.outputs.selected == 'true' && needs.verify.outputs.snapshot-exists != 'true'" <<<"$snapshot_job" \
    || fail "$release_workflow does not skip empty selections or resume an existing immutable snapshot"
  grep -qF 'snapshot-exists: ${{ steps.release-state.outputs.snapshot-exists }}' \
    <<<"$verify_job" \
    || fail "$release_workflow does not propagate verified snapshot state"
  grep -qF 'selected: ${{ steps.release-version.outputs.selected }}' \
    <<<"$verify_job" \
    || fail "$release_workflow does not propagate the resolved selection state"
  grep -qF 'version: ${{ steps.release-version.outputs.version }}' \
    <<<"$verify_job" \
    || fail "$release_workflow does not propagate the resolved release version"
  grep -qF 'selection-digest: ${{ steps.release-version.outputs.selection-digest }}' \
    <<<"$verify_job" \
    || fail "$release_workflow does not propagate the resolved selection digest"
  release_plan_command='release-plan --repo-root "$GITHUB_WORKSPACE"'
  if [ "$EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED" = true ]; then
    release_plan_command='release-plan --resume-existing --repo-root "$GITHUB_WORKSPACE"'
  fi
  grep -qF "$release_plan_command" \
    <<<"$verify_job" \
    || fail "$release_workflow does not resolve the version with the pinned release-plan engine"
  grep -qF 'GITHUB_STEP_SUMMARY' <<<"$verify_job" \
    || fail "$release_workflow does not expose the release resolution summary"
  grep -qF 'echo "VERJSON_CHANGELOG_TOOL_CACHE=$RUNNER_TEMP/verjson-changelog-tools" >> "$GITHUB_ENV"' \
    <<<"$verify_job" \
    || fail "$release_workflow does not give repository verification hooks a job-writable changelog cache beneath runner.temp (#630)"
  first_two_verify_steps="$(awk '/^[[:space:]]+- name:/ { sub(/^[[:space:]]*/, ""); print; if (++count == 2) exit }' <<<"$verify_job")"
  if [ "$release_mode" = release-snapshot ]; then
    expected_verify_start=$'- name: Require snapshot policy from this attempt\n- name: Prepare job-scoped changelog tool cache'
  else
    expected_verify_start=$'- name: Prepare job-scoped changelog tool cache\n'
  fi
  [[ "$first_two_verify_steps" == "$expected_verify_start"* ]] \
    && grep -qF 'INPUT_VERSION: ${{ inputs.version }}' <<<"$verify_job" \
    || fail "$release_workflow does not pass the optional version to the release plan"
  grep -qF "if: steps.release-version.outputs.selected == 'true' && steps.release-state.outputs.snapshot-exists == 'true'" <<<"$verify_job" \
    || fail "$release_workflow does not condition resumed verification on an existing snapshot"
  resume_ref='ref: ${{ steps.release-version.outputs.version }}'
  if [ "$EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED" = true ]; then
    resume_ref='ref: refs/tags/${{ steps.release-version.outputs.version }}'
  fi
  grep -qF "$resume_ref" <<<"$verify_job" \
    || fail "$release_workflow verifies the later dispatch tree instead of the existing tagged snapshot"
  if [ "$release_mode" = release-node ]; then
    for publish_input in \
      'version: ${{ needs.verify.outputs.version }}' \
      'prefix: ${{ inputs.prefix }}' \
      "contract-ref: $CONTRACT_REF" \
      "$expected_node_version" \
      "scope: '$EXPECTED_RELEASE_SCOPE'" \
      "package-dirs: '$workflow_package_dirs_json'" \
      "release-assets: '$EXPECTED_RELEASE_ASSETS_JSON'" \
      'runner: ${{'; do
      grep -qF "$publish_input" <<<"$publish_job" \
        || fail "$release_workflow does not pass '$publish_input' to node-release.yml"
    done
    grep -qF 'NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}' <<<"$publish_job" \
      || fail "$release_workflow does not pass the private-dependency token to node-release.yml"
  fi

  # The trigger surface and the install credential are checked structurally,
  # because both were shipped here as line-oriented greps first and both were
  # trivially evadable: an `on:` blocklist accepts every trigger nobody thought
  # to list (`workflow_call`, `release`, `workflow_run`), and a `^on:$` anchor
  # never sees `on: {workflow_dispatch: ..., push: ...}` written in flow style.
  # The rules below are allowlists over a parsed trigger set, and the parser
  # refuses anything it cannot read rather than passing it.
  #
  # PyYAML is deliberately not used: the canonical contract runs on a bare
  # python3 with no third-party dependency, and a "use it if importable"
  # fallback would put every adopter without it on the untested path.
  CONTRACT_REF="$CONTRACT_REF" \
    EXPECTED_RELEASE_CHECKOUT="$EXPECTED_RELEASE_CHECKOUT" \
    EXPECTED_RELEASE_SETUP_NODE="$EXPECTED_RELEASE_SETUP_NODE" \
    EXPECTED_RELEASE_NODE_VERSION="$EXPECTED_RELEASE_NODE_VERSION" \
    EXPECTED_RELEASE_CACHE_SAVE="$EXPECTED_RELEASE_CACHE_SAVE" \
    EXPECTED_RELEASE_SNAPSHOT_JOB="$EXPECTED_RELEASE_SNAPSHOT_JOB" \
    EXPECTED_RELEASE_POLICY_SNAPSHOT_JOB="$EXPECTED_RELEASE_POLICY_SNAPSHOT_JOB" \
    EXPECTED_RELEASE_POLICY_PREFLIGHT_JOB="$EXPECTED_RELEASE_POLICY_PREFLIGHT_JOB" \
    EXPECTED_RELEASE_POLICY_PUBLISH_JOB="$EXPECTED_RELEASE_POLICY_PUBLISH_JOB" \
    EXPECTED_RELEASE_BUILD_JOB="$EXPECTED_RELEASE_BUILD_JOB" \
    EXPECTED_RELEASE_PRIVATE_BUILD_JOB="$EXPECTED_RELEASE_PRIVATE_BUILD_JOB" \
    EXPECTED_RELEASE_NODE_PUBLISH_JOB="$EXPECTED_RELEASE_NODE_PUBLISH_JOB" \
    EXPECTED_RELEASE_ARTIFACT_PUBLISH_JOB="$EXPECTED_RELEASE_ARTIFACT_PUBLISH_JOB" \
    EXPECTED_RELEASE_SNAPSHOT_PUBLISH_JOB="$EXPECTED_RELEASE_SNAPSHOT_PUBLISH_JOB" \
    EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED="$EXPECTED_DOWNSTREAM_COMPLETION_REQUIRED" \
    EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES="$EXPECTED_RELEASE_APPROVED_INTERNAL_PACKAGES" \
    RELEASE_CALLER_PACKAGE_DIRS_JSON="$workflow_package_dirs_json" \
    EXPECTED_RELEASE_MODE="$release_mode" \
    python3 "$work/release-shape.py" "$release_workflow" \
    || fail "$release_workflow: see above"

  # Text presence is not behavior: a no-op shell command can carry the entire
  # diagnostic and emit nothing. Execute the generated failure path with a
  # failing repository hook and require its original status and safe output.
  verification_fixture="$(mktemp -d "$work/release-verification.XXXXXX")"
  verification_script="$verification_fixture/verify.sh"
  awk '
    function indent(line, trimmed) {
      trimmed = line
      sub(/^[ ]*/, "", trimmed)
      return length(line) - length(trimmed)
    }
    {
      current_indent = indent($0)
      trimmed = $0
      sub(/^[ ]*/, "", trimmed)
    }
    !found && trimmed == "- name: Run the release verification suite" {
      step_indent = current_indent
      found = 1
      next
    }
    found && !capture && current_indent == step_indent + 2 && trimmed == "run: |" {
      run_indent = current_indent
      capture = 1
      next
    }
    capture {
      if (trimmed != "" && current_indent <= run_indent) exit
      if (trimmed == "") {
        print ""
        next
      }
      if (!body_indent) body_indent = current_indent
      print substr($0, body_indent + 1)
    }
  ' "$release_workflow" >"$verification_script"
  [ -s "$verification_script" ] \
    || fail "$release_workflow has no executable release verification body"
mkdir -p "$verification_fixture/scripts"
mkdir -p "$verification_fixture/tmp"
printf '%s\n' '#!/usr/bin/env bash' 'exit 23' \
    >"$verification_fixture/scripts/release-verify.sh"
  chmod +x "$verification_fixture/scripts/release-verify.sh"
  verification_rc=0
  (
    cd "$verification_fixture"
  RUNNER_TEMP="$verification_fixture/tmp" \
  RELEASE_VERIFICATION_PATH="$PATH" \
  CI_PACKAGE_RETENTION_KEEP=3 \
  PACKAGE_VERSION=9.8.7 NODE_AUTH_TOKEN=do-not-print-this \
      bash -eo pipefail "$verification_script"
  ) >"$verification_fixture/output" 2>&1 || verification_rc=$?
  [ "$verification_rc" -eq 23 ] \
    || fail "$release_workflow does not preserve a failing suite's exit status (#862)"
  grep -qF 'Release verification failed against stamped dispatch version 9.8.7. Check for the hardcoded-version footgun:' \
    "$verification_fixture/output" \
    || fail "$release_workflow does not emit the stamped-version failure diagnostic (#862)"
  ! grep -qF 'do-not-print-this' "$verification_fixture/output" \
    || fail "$release_workflow exposes the verification credential in its failure diagnostic (#862)"
done <<RELEASE_WORKFLOWS
$release_workflows
RELEASE_WORKFLOWS
echo "ok - render, validation and release automation share one immutable pin"
# Every discovered release caller was parsed and restricted to workflow_dispatch
# inside the loop above. Do not inspect the loop variable here: after the loop it
# identifies only the last caller and silently drops coverage for every earlier one.
echo "ok - every release caller is dispatched explicitly, not derived from pushes to main"

# The regression this file exists to prevent was a hand-written local renderer
# that kept working while silently diverging from the contract.
grep -q 'gen-changelog-caller.sh' "$renderer" \
  || fail "$renderer is not the generated renderer; regenerate it"
echo "ok - the renderer delegates to the contract instead of reimplementing it"

# A non-executable script fails CI with exit 126 long after the diff looks fine.
for file in "$renderer" "$0"; do
  [ -x "$file" ] || fail "$file is not executable"
done
echo "ok - contract scripts are executable"

# Guarded, because render-next exits non-zero on an empty NEXT/ — which is
# exactly the state a release leaves behind. The final fixture proves this guard
# is still load-bearing rather than dead code.
#
# The tolerated cause is decided from the TREE, not from the exit status (#399,
# duplicate #419). Keyed on the status alone, every renderer failure reported
# `ok - no unreleased fragments to render`: an unreachable contract fetch, a
# digest mismatch, a malformed fragment, a missing python3, the #398 argv
# ceiling. Each of those is a broken adopter announcing a clean release, and
# `2>/dev/null` threw away the only sentence that said which.
#
# So: an emptied NEXT/ is the one state that excuses a non-zero exit, and it is
# observable directly. A failure with fragments still present is a failure, and
# the captured stderr is printed rather than discarded.
#
# The rendered log travels through a file, never through a variable handed to
# execve. A single argv or environment string is capped at MAX_ARG_STRLEN — a
# fixed 128 KiB, unrelated to the far larger ARG_MAX that a check would read —
# so an adopter whose unreleased NEXT/ crossed that line died here with a bare
# "Argument list too long" and exit 126, naming neither the changelog nor the
# fragment count (#398). NEXT/ is per-change and never batched, so it grows past
# 128 KiB in the ordinary course of a busy release cycle; releasing consumes it,
# but the release path runs this suite, so the failure gated its own remedy.
render_rc=0
"$renderer" >"$work/rendered" 2>"$work/render-err" || render_rc=$?
# README.md and 0000-archive.md are excluded by name here for the same reason the
# python block skips them: neither is a renderable fragment, so a NEXT/ holding
# only those is "emptied" as far as the renderer is concerned.
renderable_left="$(python3 - "$root/NEXT" <<'PY'
import sys
from pathlib import Path

count = 0
for path in Path(sys.argv[1]).glob("*.md"):
    if path.name in {"README.md", "0000-archive.md"}:
        continue
    lines = path.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0] != "---":
        count += 1
        continue
    try:
        end = lines.index("---", 1)
    except ValueError:
        count += 1
        continue
    if not any(line.partition(":")[0].strip() == "component" for line in lines[1:end]):
        count += 1
print(count)
PY
)"
if [ "$render_rc" -ne 0 ] && [ "${renderable_left:-0}" -gt 0 ]; then
  echo "the renderer exited $render_rc with $renderable_left unreleased fragment(s) still in NEXT/." >&2
  echo "This is not the post-release empty-NEXT/ case; the renderer itself is broken." >&2
  echo "--- renderer stderr ---" >&2
  cat "$work/render-err" >&2 || true
  echo "--- end renderer stderr ---" >&2
  fail "render-next failed for a reason other than an emptied NEXT/"
fi
if [ "$render_rc" -eq 0 ]; then
  ROOT="$root" RENDERED_PATH="$work/rendered" python3 - <<'PY'
import os
import re
import sys
from pathlib import Path

root = Path(os.environ["ROOT"])
rendered = Path(os.environ["RENDERED_PATH"]).read_text(encoding="utf-8")
# 0000-archive.md is special-cased by name and is not rendered in strict mode.
skip = {"README.md", "0000-archive.md"}
fragments = sorted(p for p in (root / "NEXT").glob("*.md") if p.name not in skip)
fragments = [
    path
    for path in fragments
    if not any(
        line.partition(":")[0].strip() == "component"
        for line in path.read_text(encoding="utf-8").split("---", 2)[1].splitlines()
    )
]
if not fragments:
    sys.exit("NEXT/ holds no renderable fragments but the renderer produced output")

def unquote(value):
    """The text a YAML-quoted scalar denotes.

    Reimplemented rather than imported, deliberately: this file exists to check
    the engine's output, so it must not borrow the engine's reading of the
    input. But it does have to read the same subset. YAML *requires* a quoted
    scalar wherever a value contains `: `, which is the shape of every
    conventional-commit title, so a parser that keeps the quotes as literal text
    rejects the one spelling a YAML parser accepts and reports it as a missing
    title. A value that merely opens and closes with a quote is not a quoted
    scalar and is returned untouched.
    """
    if len(value) < 2 or value[0] not in "'\"" or value[-1] != value[0]:
        return value
    quote, inner = value[0], value[1:-1]
    index = 0
    while index < len(inner):
        if quote == '"' and inner[index] == "\\":
            index += 2
            continue
        if inner[index] == quote:
            if quote == "'" and inner[index : index + 2] == "''":
                index += 2
                continue
            return value
        index += 1
    if quote == "'":
        return inner.replace("''", "'")
    return inner.replace('\\"', '"').replace("\\\\", "\\")


for path in fragments:
    front = path.read_text(encoding="utf-8").split("---", 2)[1]
    meta = {}
    for line in front.splitlines():
        key, sep, value = line.partition(":")
        if sep:
            meta[key.strip()] = unquote(value.strip())
    if f"## {meta['title']}" not in rendered:
        sys.exit(f"{path.name}: title missing from the rendered log")
    # Identity is not decoration: only issue-form entries render a `#n`
    # back-link, so a fragment demoted to `id` silently loses release linkage
    # and no validation error is raised.
    #
    # The trailing group is the `; refs #a, #b` an entry renders when it links
    # issues it does not own (#316). Anchoring `_$` straight after the back-link
    # rejected that combination even though validation accepts it and the engine
    # renders it — and the test is generated, so the adopter had no legal way out
    # (#461). It stays a spelled-out shape rather than `.*`, because the anchor is
    # what makes a truncated or embellished back-link fail — and the group is
    # required, not optional, once the fragment declares `refs`, so a linkage the
    # render drops is caught by the same assertion that the missing back-link is.
    # Whether the numbers are the declared ones is the engine's business; this
    # file checks the shape it emits, never re-derives the input.
    if "issue" in meta:
        refs_group = r"(?:; refs #\d+(?:, #\d+)*)"
        if not meta.get("refs", "").strip():
            refs_group += "?"
        pattern = (
            rf"^_Date: {re.escape(meta['date'])}; issue #{re.escape(meta['issue'])}"
            rf"{refs_group}_$"
        )
        if not re.search(pattern, rendered, re.MULTILINE):
            sys.exit(f"{path.name}: issue back-link missing from the rendered log")

# Metadata, not filename allocation, orders the log.
dates = re.findall(r"^_Date: (\d{4}-\d{2}-\d{2});", rendered, re.MULTILINE)
if dates != sorted(dates, reverse=True):
    sys.exit("rendered log is not newest-first by metadata date")
PY
  echo "ok - every unreleased fragment renders with its metadata linkage, newest first"
else
  echo "ok - no unreleased fragments to render (a release consumed them)"
fi

# CHANGELOG.md is generated by `release`, never authored. Asserting it absent
# fails the moment the contract works as intended, so assert instead that it is
# exactly what the released snapshots render to.
if [ -e "$root/CHANGELOG.md" ]; then
  python3 "$contract" render-released --repo-root "$root" >"$work/released"
  diff -q "$work/released" "$root/CHANGELOG.md" >/dev/null \
    || fail "CHANGELOG.md was hand-edited; it must equal the rendered released snapshots"
  echo "ok - CHANGELOG.md is generated from released snapshots, not authored"
else
  echo "ok - no aggregate changelog yet; nothing has been released"
fi

# A root NEXT.md may survive as a pointer, but never as a second running log:
# entries written there are invisible to validation, rendering and release.
if [ -e "$root/NEXT.md" ] && grep -q '^## ' "$root/NEXT.md"; then
  fail "NEXT.md still holds log entries; NEXT/ is the only unreleased store"
fi
echo "ok - NEXT/ is the only unreleased store"

# Releases are the only writer of released history. A stray .releaserc.json
# silently reintroduces release-on-merge, which never consumes a fragment.
[ ! -e "$root/.releaserc.json" ] \
  || fail ".releaserc.json reintroduces semantic-release outside the contract"

new_fixture() {
  rm -rf "$fixture_root/case"
  mkdir -p "$fixture_root/case/NEXT"
}

write_fragment() {
  # write_fragment <relative-path> <date> <identity-line> <title> [impact]
  local impact="${5:-}"
  {
    echo "---"
    echo "date: $2"
    echo "$3"
    [ -z "$impact" ] || echo "impact: $impact"
    echo "title: $4"
    echo "---"
    echo
    echo "Body."
  } >"$fixture_root/case/$1"
}

init_fixture_repo() {
  git -C "$fixture_root/case" init -q
  git -C "$fixture_root/case" config user.name Test
  git -C "$fixture_root/case" config user.email test@example.com
}

# The rules this repository relies on, exercised against the pinned contract so
# that re-pinning to a revision that dropped one fails here rather than in a
# release six weeks later.
new_fixture
for slug in first second; do
  write_fragment "NEXT/2026-08-01-issue-43-$slug.md" 2026-08-01 "issue: 43" Duplicate
done
if python3 "$contract" validate --repo-root "$fixture_root/case" 2>"$fixture_root/error"; then
  fail "duplicate issue identity was accepted"
fi
grep -q 'duplicate identity issue:43' "$fixture_root/error"
echo "ok - duplicate issue identities are rejected"

new_fixture
write_fragment NEXT/2026-08-01-issue-43-wrong-date.md 2026-07-31 "issue: 43" "Wrong date"
if python3 "$contract" validate --repo-root "$fixture_root/case" 2>"$fixture_root/error"; then
  fail "mismatched filename metadata was accepted"
fi
grep -q 'does not match' "$fixture_root/error"
echo "ok - filename and metadata must agree"

new_fixture
printf '# Legacy entry\n\nBody.\n' >"$fixture_root/case/NEXT/2026-08-01-legacy.md"
if python3 "$contract" validate --repo-root "$fixture_root/case" 2>"$fixture_root/error"; then
  fail "a pre-contract fragment name was accepted"
fi
grep -q 'does not follow the canonical contract' "$fixture_root/error"
echo "ok - pre-contract fragment names are rejected"

new_fixture
write_fragment NEXT/2026-07-31-issue-99-zzz.md 2026-07-31 "issue: 99" Older
write_fragment NEXT/2026-08-01-issue-1-aaa.md 2026-08-01 "issue: 1" Newer
ordered="$(python3 "$contract" render-next --repo-root "$fixture_root/case")"
[ "$(grep -n '^## Newer$' <<<"$ordered" | cut -d: -f1)" \
  -lt "$(grep -n '^## Older$' <<<"$ordered" | cut -d: -f1)" ] \
  || fail "rendering order followed slug allocation instead of metadata"
echo "ok - rendering order follows metadata instead of slug allocation"

# Issue-less work keeps the literal -issue- filename segment; only the identity
# varies. A -id- filename is rejected even though the metadata key is `id`.
new_fixture
write_fragment NEXT/2026-08-01-issue-20260801T184500Z-timestamped.md \
  2026-08-01 "id: 20260801T184500Z" "Issue-less work"
python3 "$contract" validate --repo-root "$fixture_root/case"
echo "ok - issue-less work may use a UTC timestamp identity"

# New fragments must state release intent at review time. Existing unreleased
# fragments keep their patch fallback, so adopting this contract never rewrites
# an old NEXT/ entry or an immutable CHANGELOG/ snapshot (#800).
new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
write_fragment NEXT/2026-08-15-issue-800-missing-impact.md \
  2026-08-15 "issue: 800" "Missing impact"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "new fragment without impact"
if python3 "$contract" validate --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "a new fragment without explicit impact was accepted"
fi
grep -q 'impact is required.*major, minor, or patch' "$fixture_root/error"
python3 "$contract" validate --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD --allow-missing-impact-through 9999-12-31
echo "ok - new fragments require explicit impact after the bounded migration window"

new_fixture
init_fixture_repo
write_fragment NEXT/2026-08-01-issue-43-legacy-impact.md \
  2026-08-01 "issue: 43" "Legacy implicit patch"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
write_fragment NEXT/2026-08-15-issue-800-explicit-impact.md \
  2026-08-15 "issue: 800" "Explicit impact" minor
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "new fragment with impact"
python3 "$contract" validate --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD
echo "ok - legacy implicit-patch fragments remain valid while new fragments declare impact"

new_fixture
init_fixture_repo
write_fragment NEXT/2026-08-01-issue-43-legacy-rename.md \
  2026-08-01 "issue: 43" "Renamed identity"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
mv "$fixture_root/case/NEXT/2026-08-01-issue-43-legacy-rename.md" \
  "$fixture_root/case/NEXT/2026-08-01-issue-800-renamed-identity.md"
python3 - "$fixture_root/case/NEXT/2026-08-01-issue-800-renamed-identity.md" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
path.write_text(
    path.read_text(encoding="utf-8").replace("issue: 43", "issue: 800"),
    encoding="utf-8",
)
PY
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "rename to a different identity"
git -C "$fixture_root/case" diff --find-renames --name-status "$base...HEAD" \
  | grep -q '^R' || fail "identity-change fixture was not classified as a rename"
if python3 "$contract" validate --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "a NEXT rename to a different identity bypassed explicit impact"
fi
grep -q 'impact is required.*major, minor, or patch' "$fixture_root/error"
echo "ok - NEXT renames to a different identity require explicit impact"

# ADR 0017's check-pr rule, both halves: an ordinary pull request may neither
# write released history nor consume a fragment.
new_fixture
init_fixture_repo
write_fragment NEXT/2026-08-01-issue-43-base.md 2026-08-01 "issue: 43" Base
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
mkdir -p "$fixture_root/case/CHANGELOG"
printf 'snapshot\n' >"$fixture_root/case/CHANGELOG/v9.9.9.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "write released history"
if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "a pull request writing released history was accepted"
fi
grep -q 'released snapshots' "$fixture_root/error"
echo "ok - pull requests cannot write released history"

new_fixture
init_fixture_repo
write_fragment NEXT/2026-08-01-issue-43-base.md 2026-08-01 "issue: 43" Base
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
git -C "$fixture_root/case" rm -q "NEXT/2026-08-01-issue-43-base.md"
git -C "$fixture_root/case" commit -qm "consume a fragment"
if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "a pull request deleting a NEXT/ fragment was accepted"
fi
grep -q 'NEXT' "$fixture_root/error"
echo "ok - pull requests cannot consume NEXT/ fragments"

# Dependency-only bot updates are still observable changes. The policy is keyed
# exclusively to the changed-file boundary, not actor identity, so Renovate and
# human-authored updates receive the same requirement.
#
# One base repository, then one branch and one check-pr per path. Repeating
# git init for the same base commit dominated this loop; checkout keeps a later
# path from seeing an earlier path's file, so the rejection names that path alone
# (#1977).
# BEGIN engine-path-dependency-fixtures
new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
dependency_base="$(git -C "$fixture_root/case" rev-parse HEAD)"
dependency_path_index=0
for dependency_path in \
  package.json apps/api/package-lock.json pnpm-lock.yaml web/yarn.lock \
  pyproject.toml requirements.txt requirements-dev.txt poetry.lock Pipfile \
  Pipfile.lock uv.lock services/worker/go.mod services/worker/go.sum \
  crates/core/Cargo.toml Cargo.lock infra/.terraform.lock.hcl; do
  dependency_path_index=$((dependency_path_index + 1))
  git -C "$fixture_root/case" checkout -q -B "dependency-path-$dependency_path_index" "$dependency_base"
  mkdir -p "$(dirname "$fixture_root/case/$dependency_path")"
  printf 'dependency update\n' >"$fixture_root/case/$dependency_path"
  git -C "$fixture_root/case" add .
  git -C "$fixture_root/case" commit -qm "renovate dependency update"
  if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
    --base "$dependency_base" --head HEAD 2>"$fixture_root/error"; then
    fail "dependency change without a fragment was accepted: $dependency_path"
  fi
  grep -qxF "changelog: dependency manifests or lockfiles require a new NEXT fragment: $dependency_path" \
    "$fixture_root/error" \
    || fail "dependency rejection did not name only $dependency_path"
done
echo "ok - dependency manifests and lockfiles require a new fragment for every actor (#524)"
# END engine-path-dependency-fixtures

new_fixture
init_fixture_repo
printf '{"version":"1.0.0"}\n' >"$fixture_root/case/package.json"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
printf '{"version":"1.0.1"}\n' >"$fixture_root/case/package.json"
write_fragment NEXT/2026-08-01-issue-524-dependency.md \
  2026-08-01 "issue: 524" "Dependency update"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "dependency update with fragment"
python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
echo "ok - a dependency change with a new valid fragment is accepted"

# The generator can reproduce older immutable contracts for audits. Only run
# this mutation suite once the pinned engine advertises the #1455 boundary.
if grep -q '^def is_release_relevant_change' "$contract"; then
# Behavior, configuration, code, documentation, and pins need release context
# even when no dependency manifest is involved. The decision is based on the
# final base-to-head tree, so adding a fragment and deleting it later cannot
# leave an undocumented change behind (#1455).
new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
mkdir -p "$fixture_root/case/docs"
printf 'documented behavior\n' >"$fixture_root/case/docs/runbook.md"
write_fragment NEXT/2026-09-23-issue-1455-release-context.md \
  2026-09-23 "issue: 1455" "Require release context" patch
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "document behavior with fragment"
python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
echo "ok - non-dependency change with a new valid fragment is accepted"

git -C "$fixture_root/case" rm -q NEXT/2026-09-23-issue-1455-release-context.md
git -C "$fixture_root/case" commit -qm "remove fragment"
if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "non-dependency change accepted after its fragment was deleted"
fi
grep -q 'release-relevant changes require a new NEXT fragment' "$fixture_root/error"
echo "ok - deleting a branch fragment cannot hide non-dependency release context"

new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
mkdir -p "$fixture_root/case/docs"
printf 'undocumented behavior\n' >"$fixture_root/case/docs/runbook.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "document behavior without fragment"
if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "non-dependency change without a fragment was accepted"
fi
grep -q 'release-relevant changes require a new NEXT fragment' "$fixture_root/error"
echo "ok - non-dependency changes require a new fragment"

# Same shared base as the dependency paths. This loop stays inside the
# is_release_relevant_change guard so an older pinned engine still skips it
# (#1977).
# BEGIN engine-path-executable-fixtures
new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
executable_base="$(git -C "$fixture_root/case" rev-parse HEAD)"
executable_path_index=0
for executable_path in \
  .github/workflows/ci.test.yml \
  .github/workflows/release.spec.yaml \
  .github/actions/test/action.yml \
  tests/action.yml \
  packages/foo/tests/action.yaml; do
  executable_path_index=$((executable_path_index + 1))
  git -C "$fixture_root/case" checkout -q -B "executable-path-$executable_path_index" "$executable_base"
  mkdir -p "$fixture_root/case/$(dirname "$executable_path")"
  printf 'name: executable\n' >"$fixture_root/case/$executable_path"
  git -C "$fixture_root/case" add .
  git -C "$fixture_root/case" commit -qm "add executable github yaml"
  if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
    --base "$executable_base" --head HEAD 2>"$fixture_root/error"; then
    fail "executable GitHub YAML escaped release context: $executable_path"
  fi
  grep -qxF "changelog: release-relevant changes require a new NEXT fragment (all paths except changelog stores and test-only files): $executable_path" \
    "$fixture_root/error" \
    || fail "executable YAML rejection did not name only $executable_path"
done
echo "ok - executable GitHub YAML takes precedence over test exemptions"
# END engine-path-executable-fixtures
fi

new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
printf '{"version":"1.0.0"}\n' >"$fixture_root/case/package.json"
printf '# NEXT fragments\n' >"$fixture_root/case/NEXT/README.md"
write_fragment NEXT/2026-08-26-issue-1116-adoption.md \
  2026-08-26 "issue: 1116" "Adopt changelog contract"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "adopt contract with dependency manifest"
python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
echo "ok - NEXT README is not mistaken for an invalid fragment during adoption (#1116)"

base="$(git -C "$fixture_root/case" rev-parse HEAD)"
git -C "$fixture_root/case" rm -q NEXT/README.md
git -C "$fixture_root/case" commit -qm "remove changelog documentation"
python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
echo "ok - removing NEXT README does not consume a fragment (#1116)"

printf '# NEXT fragments\n' >"$fixture_root/case/NEXT/README.md"
git -C "$fixture_root/case" add NEXT/README.md
git -C "$fixture_root/case" commit -qm "restore changelog documentation"
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
mkdir -p "$fixture_root/case/docs"
git -C "$fixture_root/case" mv NEXT/README.md docs/changelog-fragments.md
write_fragment NEXT/2026-08-26-issue-20260826T120000Z-move-docs.md \
  2026-08-26 "id: 20260826T120000Z" "Move changelog documentation" patch
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "move changelog documentation"
python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
echo "ok - moving NEXT README does not consume a fragment (#1116)"

new_fixture
init_fixture_repo
printf '{"version":"1.0.0"}\n' >"$fixture_root/case/package.json"
write_fragment NEXT/2026-08-01-issue-524-existing.md \
  2026-08-01 "issue: 524" "Existing entry"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
printf '{"version":"1.0.1"}\n' >"$fixture_root/case/package.json"
printf '\nMore.\n' >>"$fixture_root/case/NEXT/2026-08-01-issue-524-existing.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "dependency update reusing fragment"
if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base "$base" --head HEAD 2>"$fixture_root/error"; then
  fail "dependency change reused an existing fragment"
fi
grep -q 'new NEXT fragment' "$fixture_root/error"
echo "ok - dependency updates cannot reuse an unrelated existing fragment"

new_fixture
init_fixture_repo
printf 'base\n' >"$fixture_root/case/README.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm base
base="$(git -C "$fixture_root/case" rev-parse HEAD)"
for unrelated in package.json.md package-lock.yaml requirements.md \
  Cargo.lock.backup terraform.lock.hcl docs/go.mod.md; do
  mkdir -p "$(dirname "$fixture_root/case/$unrelated")"
  printf 'not a dependency boundary\n' >"$fixture_root/case/$unrelated"
done
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm "similarly named files"
if grep -q '^def is_release_relevant_change' "$contract"; then
  if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
    --base "$base" --head HEAD 2>"$fixture_root/error"; then
    fail "similarly named non-dependency files escaped release context"
  fi
  grep -q 'release-relevant changes require a new NEXT fragment' "$fixture_root/error"
  if grep -q 'dependency manifests or lockfiles' "$fixture_root/error"; then
    fail "similarly named files were misclassified as dependency manifests"
  fi
  echo "ok - similarly named files remain non-dependencies but require release context"
else
  python3 "$contract" check-pr --repo-root "$fixture_root/case" --base "$base" --head HEAD
  echo "ok - similarly named non-dependency files do not trigger the fragment rule"
fi

if python3 "$contract" check-pr --repo-root "$fixture_root/case" \
  --base malformed-api-sha --head HEAD 2>"$fixture_root/error"; then
  fail "malformed pull-request revision input was accepted"
fi
grep -q 'malformed-api-sha' "$fixture_root/error"
echo "ok - malformed pull-request revision input fails closed"

new_fixture
init_fixture_repo
mkdir -p "$fixture_root/case/CHANGELOG"
write_fragment NEXT/2026-08-01-issue-43-release.md 2026-08-01 "issue: 43" Release
printf 'immutable\n' >"$fixture_root/case/CHANGELOG/v1.0.0.md"
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm initial
if python3 "$contract" release --repo-root "$fixture_root/case" --version v1.0.0 \
  2>"$fixture_root/error"; then
  fail "a released snapshot overwrite was accepted"
fi
grep -q 'already exists' "$fixture_root/error"
[ "$(cat "$fixture_root/case/CHANGELOG/v1.0.0.md")" = 'immutable' ] \
  || fail "a rejected release still mutated the snapshot"
echo "ok - released snapshots cannot be overwritten"

new_fixture
init_fixture_repo
mkdir -p "$fixture_root/case/CHANGELOG"
printf 'baseline\n' >"$fixture_root/case/CHANGELOG/v1.0.0.md"
write_fragment NEXT/2026-08-01-issue-43-impact.md \
  2026-08-01 "issue: 43" "Minor release" minor
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm initial
before="$(git -C "$fixture_root/case" status --porcelain)"
next_version="$(python3 "$contract" next-version --repo-root "$fixture_root/case")"
[ "$next_version" = v1.1.0 ] \
  || fail "next-version derived '$next_version' instead of v1.1.0"
[ "$(git -C "$fixture_root/case" status --porcelain)" = "$before" ] \
  || fail "next-version mutated the release tree"
if python3 "$contract" release --repo-root "$fixture_root/case" --version v1.0.1 \
  2>"$fixture_root/error"; then
  fail "a release smaller than the selected impact was accepted"
fi
grep -q 'require a minor bump' "$fixture_root/error"
[ "$(git -C "$fixture_root/case" status --porcelain)" = "$before" ] \
  || fail "a rejected impact mismatch mutated the release tree"
rendered="$(python3 "$contract" render-next --repo-root "$fixture_root/case")"
[[ "$rendered" != *"impact:"* ]] \
  || fail "release impact leaked into rendered changelog text"
python3 "$contract" release --repo-root "$fixture_root/case" \
  --version "$next_version" >/dev/null
[ -f "$fixture_root/case/CHANGELOG/v1.1.0.md" ] \
  || fail "the required impact bump wrote no snapshot"
echo "ok - next-version matches release enforcement without mutating the tree"

# The regression this file exists to prevent: prove that the repository-level
# assertions above survive a real release, instead of asserting a pre-release
# state that the first tag destroys. Every branch taken above is taken again
# here against a released tree.
new_fixture
init_fixture_repo
write_fragment NEXT/2026-08-01-issue-43-released.md 2026-08-01 "issue: 43" Released
git -C "$fixture_root/case" add .
git -C "$fixture_root/case" commit -qm initial
python3 "$contract" release --repo-root "$fixture_root/case" --version v1.0.0 >/dev/null
[ -f "$fixture_root/case/CHANGELOG/v1.0.0.md" ] || fail "release wrote no snapshot"
[ -e "$fixture_root/case/CHANGELOG.md" ] || fail "release generated no aggregate changelog"
[ -z "$(ls -1 "$fixture_root/case/NEXT" 2>/dev/null)" ] \
  || fail "release left fragments behind in NEXT/"
python3 "$contract" render-released --repo-root "$fixture_root/case" >"$work/after"
diff -q "$work/after" "$fixture_root/case/CHANGELOG.md" >/dev/null \
  || fail "the generated CHANGELOG.md does not equal the rendered released snapshots"
# If this ever succeeds, the guard around the render block above is dead code and
# a future edit could reintroduce the unguarded form without any test failing.
if python3 "$contract" render-next --repo-root "$fixture_root/case" >/dev/null 2>&1; then
  fail "render-next succeeded on an emptied NEXT/; the guard above is now dead code"
fi
# Retired-caller scan runs once up front (#1977 A-3); do not repeat it here.
echo "ok - a real release produces exactly the state asserted above"
EOF
}

# Never hand an operator a file that does not parse. The premise of generating
# these at all is that they should not be able to receive a silent footgun.
case "$mode" in
  codeowners)
    out="$(codeowners_bytes)"
    ;;
  workflow)
    out="$(emit_workflow)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated workflow is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    ;;
  generated-artifacts)
    out="$(emit_generated_artifacts false)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated workflow is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    ;;
  pr-gate)
    out="$(emit_pr_gate)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated PR gate is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    ;;
  generated-artifacts-with-adr-index)
    out="$(emit_generated_artifacts true)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated workflow is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    ;;
  adr-index-generator)
    # The same emitter the pin digests, so the mode and `ADR_INDEX_SHA256` cannot
    # disagree about what an adopter is supposed to have on disk.
    out="$(emit_adr_index_generator)" \
      || { echo "$(basename "$0"): cannot resolve gen-adr-index.sh at $ref" >&2; exit 1; }
    printf '%s\n' "$out" | bash -n 2>/dev/null \
      || { echo "internal error: generated ADR index generator is not valid bash; refusing to emit" >&2; exit 3; }
    ;;
  adr-index-test)
    # `$?` is captured on the failure branch itself: `if ! cmd` would invert the
    # status being read and turn a refusal into a silent exit 0.
    emit_status=0
    out="$(emit_adr_index_test)" || emit_status=$?
    if [ "$emit_status" != 0 ]; then
      # 3 means the canonical suite resolved but no longer carries the line this
      # mode rewrites; emit_adr_index_test has already said so on stderr.
      [ "$emit_status" = 3 ] \
        || echo "$(basename "$0"): cannot resolve gen-adr-index.test.sh at $ref" >&2
      exit "$emit_status"
    fi
    printf '%s\n' "$out" | bash -n 2>/dev/null \
      || { echo "internal error: generated ADR index test is not valid bash; refusing to emit" >&2; exit 3; }
    ;;
  release-node)
    out="$(emit_release_node)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated release caller is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    # The verify job's guards are shell, and a release caller that cannot parse
    # fails at the step that was supposed to protect the release.
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c '
import sys, yaml
doc = yaml.safe_load(sys.stdin)
for job in doc["jobs"].values():
    for step in job.get("steps", []):
        if "run" in step:
            print(step["run"])
            print("")
' 2>/dev/null | bash -n 2>/dev/null \
        || { echo "internal error: generated release caller contains invalid bash; refusing to emit" >&2; exit 3; }
    fi
    ;;
  release-artifact)
    out="$(emit_release_artifact)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated release caller is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    # The verify/build job guards are shell, and a release caller that cannot
    # parse fails at the step that was supposed to protect the release.
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c '
import sys, yaml
doc = yaml.safe_load(sys.stdin)
for job in doc["jobs"].values():
    for step in job.get("steps", []):
        if "run" in step:
            print(step["run"])
            print("")
' 2>/dev/null | bash -n 2>/dev/null \
        || { echo "internal error: generated release caller contains invalid bash; refusing to emit" >&2; exit 3; }
    fi
    ;;
  release-snapshot)
    out="$(emit_release_snapshot)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated release caller is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    # The verify job's guards are shell, and a release caller that cannot parse
    # fails at the step that was supposed to protect the release.
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c '
import sys, yaml
doc = yaml.safe_load(sys.stdin)
for job in doc["jobs"].values():
    for step in job.get("steps", []):
        if "run" in step:
            print(step["run"])
            print("")
' 2>/dev/null | bash -n 2>/dev/null \
        || { echo "internal error: generated release caller contains invalid bash; refusing to emit" >&2; exit 3; }
    fi
    ;;
  release-propose)
    out="$(emit_release_propose)"
    if command -v python3 >/dev/null 2>&1 && python3 -c 'import yaml' 2>/dev/null; then
      printf '%s\n' "$out" | python3 -c 'import sys, yaml; yaml.safe_load(sys.stdin)' 2>/dev/null \
        || { echo "internal error: generated release proposer is not valid YAML; refusing to emit" >&2; exit 3; }
    fi
    ;;
  renderer)
    out="$(emit_renderer)"
    printf '%s\n' "$out" | bash -n 2>/dev/null \
      || { echo "internal error: generated renderer is not valid bash; refusing to emit" >&2; exit 3; }
    ;;
  contract-test)
    out="$(emit_contract_test)"
    # Do not pipe a captured generated program into a validator that may exit
    # before the producer finishes. Under pipefail that turns the intended
    # syntax diagnostic into printf's SIGPIPE. A file-backed stdin preserves
    # the validator result independently of output size and read-ahead.
    syntax_input="$(mktemp)"
    printf '%s\n' "$out" >"$syntax_input"
    if ! bash -n <"$syntax_input" 2>/dev/null; then
      rm -f "$syntax_input"
      echo "internal error: generated contract test is not valid bash; refusing to emit" >&2
      exit 3
    fi
    rm -f "$syntax_input"
    ;;
  *)
    echo "$(basename "$0"): unknown mode; the usage line lists every mode" >&2
    usage
    ;;
esac
printf '%s\n' "$out"
