#!/usr/bin/env bash
# Tests of the Renovate preset renovate/base.json and renovate/k8s.json, which read each file with jq.
# Run it from the repository root: tests/test-renovate-presets.sh. Each case checks that a rule of
# the presets is present.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0
cases=0

# The automerge configuration of base.json covers each update after all checks pass (#52).
cases=$((cases + 1))
if jq -e '.automerge == true and (.packageRules[] | select(.automerge == true) | (.matchUpdateTypes // []) == [])' \
  "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: automerge is enabled for all updates"
else
  echo "FAIL renovate/base.json: automerge for all updates is missing"
  failures=$((failures + 1))
fi

# The rangeStrategy of base.json is bump, so version ranges update with lock files (#79).
cases=$((cases + 1))
if jq -e '.rangeStrategy == "bump"' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: rangeStrategy is bump"
else
  echo "FAIL renovate/base.json: rangeStrategy is bump is missing"
  failures=$((failures + 1))
fi

# The abandonmentThreshold of base.json is 18 months (#122).
cases=$((cases + 1))
if jq -e '.abandonmentThreshold == "18 months"' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: abandonmentThreshold is 18 months"
else
  echo "FAIL renovate/base.json: abandonmentThreshold is 18 months is missing"
  failures=$((failures + 1))
fi

# base.json requests dan-petty as a reviewer on each Renovate pull request (#145).
cases=$((cases + 1))
if jq -e '
  ((.vulnerabilityAlerts.reviewers // []) | index("dan-petty") != null)
  and ((.lockFileMaintenance.reviewers // []) | index("dan-petty") != null)
  and any(.packageRules[]; (.matchPackageNames // []) == ["*"] and ((.reviewers // []) | index("dan-petty") != null))
' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: reviewers includes dan-petty"
else
  echo "FAIL renovate/base.json: dan-petty reviewer is missing"
  failures=$((failures + 1))
fi

# Each manager names a repository in its own form, and the title takes that name. Each form of
# dan-petty/infra and of dan-petty/github-workflows gets a topic that starts with the short name of
# its repository, so that the title stays within the 60 characters of the title check. The last
# rule that sets a topic and can match the form gives the topic: a rule with no matchPackageNames
# can match each name.
# topic_case REPOSITORY: each form of the name of dan-petty/REPOSITORY gets a topic that starts with
# dan-petty/REPOSITORY.
topic_case() {
  cases=$((cases + 1))
  if jq -e --arg repo "dan-petty/$1" '
    .packageRules as $rules
    | [range(0; $rules | length) | select($rules[.].commitMessageTopic != null)] as $topics
    | all($repo, "github.com/\($repo)", "https://github.com/\($repo)", "https://github.com/\($repo).git";
        . as $name
        | [$topics[] as $i | $rules[$i]
          | select(.matchPackageNames == null or any(.matchPackageNames[];
              . as $p | if startswith("/") then ($name | test($p[1:-1])) else . == $name end))
          | $i] as $matches
        | ($matches | length) > 0
          and ($rules[$matches | max].commitMessageTopic | startswith($repo)))
  ' "$root/renovate/base.json" >/dev/null 2>&1; then
    echo "ok   renovate/base.json: each form of the name dan-petty/$1 gets the topic dan-petty/$1"
  else
    echo "FAIL renovate/base.json: a form of the name dan-petty/$1 keeps its own name in the title"
    failures=$((failures + 1))
  fi
}
topic_case infra
topic_case github-workflows

# The copier update of the repository template gets the topic dan-petty/github-workflows template,
# so that its title differs from the update of a caller of the same release.
cases=$((cases + 1))
if jq -e '
  .packageRules as $rules
  | [range(0; $rules | length) | select($rules[.].commitMessageTopic != null)
    | select(($rules[.].matchManagers // ["copier"]) | index("copier") != null)
    | select($rules[.].matchPackageNames == null or any($rules[.].matchPackageNames[];
        . as $p | startswith("/") and ("https://github.com/dan-petty/github-workflows.git" | test($p[1:-1]))))]
  | length > 0 and $rules[max].commitMessageTopic == "dan-petty/github-workflows template"
' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: the copier update gets the topic dan-petty/github-workflows template"
else
  echo "FAIL renovate/base.json: the copier update has no topic of its own"
  failures=$((failures + 1))
fi

# The copier update runs `copier update` on a clean branch. In the group infra, the other managers
# change files of the branch first, and copier stops ("Destination repository is dirty", #216).
# So each rule of renovate/k8s.json that sets the group infra leaves the copier manager out.
cases=$((cases + 1))
if jq -e '
  [.packageRules[] | select(.groupName == "infra")] as $groups
  | ($groups | length) > 0 and all($groups[]; (.matchManagers // []) | index("!copier") != null)
' "$root/renovate/k8s.json" >/dev/null 2>&1; then
  echo "ok   renovate/k8s.json: the group infra leaves the copier update out"
else
  echo "FAIL renovate/k8s.json: the group infra takes the copier update"
  failures=$((failures + 1))
fi

# The repository template of dan-petty/github-workflows renders the callers
# .github/workflows/pr-title.yml and .github/workflows/release.yml (templates/repository/ of its
# tag v0.1.0), and the copier update moves their pin with the other files of the template (#225).
# So a rule of base.json turns off the github-actions manager for the pin of
# dan-petty/github-workflows in each of these files: each pin has one owner. Two owners make the
# copier update conflict.
callers='[".github/workflows/pr-title.yml", ".github/workflows/release.yml"]'
cases=$((cases + 1))
if jq -e --argjson callers "$callers" '
  any(.packageRules[]; .enabled == false
    and ((.matchManagers // []) | index("github-actions") != null)
    and ((.matchPackageNames // []) | index("dan-petty/github-workflows") != null)
    and ($callers - (.matchFileNames // []) == []))
' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: Renovate leaves each caller of the template to the copier update"
else
  echo "FAIL renovate/base.json: Renovate moves a caller of the template: $callers"
  failures=$((failures + 1))
fi

# The workflows and the template left infra (#217): a newer release of infra has neither. So a rule
# of base.json turns off the github-actions manager and the copier manager for each form of the
# name of infra, in each file, with no other condition.
cases=$((cases + 1))
if jq -e '
  any(.packageRules[]; . as $rule | .enabled == false
    and ((.matchManagers // []) | sort) == ["copier", "github-actions"]
    and (keys - ["description", "enabled", "matchManagers", "matchPackageNames"] == [])
    and all("dan-petty/infra", "https://github.com/dan-petty/infra.git";
      . as $name | any($rule.matchPackageNames[]?; . as $p | startswith("/") and ($name | test($p[1:-1])))))
' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: Renovate leaves each caller and each template render of infra alone"
else
  echo "FAIL renovate/base.json: Renovate moves a caller or a template render of infra"
  failures=$((failures + 1))
fi

# The copier update has one branch for each repository, with no split into major, minor and patch,
# and runs weekly on Monday UTC so workflow-only releases do not open two PRs mid-week (#225, #343).
cases=$((cases + 1))
if jq -e 'any(.packageRules[]; (.matchManagers // []) == ["copier"]
  and .separateMajorMinor == false and .separateMinorPatch == false
  and .schedule == ["* * * * 1"])' \
  "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: the copier update has one branch on a weekly schedule"
else
  echo "FAIL renovate/base.json: the copier update lacks single-branch or weekly schedule"
  failures=$((failures + 1))
fi

# Non-template callers of dan-petty/github-workflows stay on one branch across minor and patch (#343).
cases=$((cases + 1))
if jq -e 'any(.packageRules[]; (.matchManagers // []) == ["github-actions"]
  and (.matchPackageNames // []) == ["dan-petty/github-workflows"]
  and .separateMinorPatch == false)' \
  "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: dan-petty/github-workflows callers share one minor/patch branch"
else
  echo "FAIL renovate/base.json: dan-petty/github-workflows callers split minor and patch"
  failures=$((failures + 1))
fi

# Multi-manager tools (uv, ruff, rumdl, actionlint) group all package forms after container images (#343).
cases=$((cases + 1))
if jq -e '
  .packageRules as $rules
  | ([range(0; $rules | length) | select($rules[.].groupName == "container images")] | max) as $docker_idx
  | ([range(0; $rules | length) | select($rules[.].groupName == "uv")] | max) as $uv_idx
  | ($uv_idx > $docker_idx)
  and any($rules[]; .groupName == "uv" and (.matchPackageNames // []) == ["astral-sh/uv", "ghcr.io/astral-sh/uv"])
  and any($rules[]; .groupName == "ruff" and (.matchPackageNames // []) == ["ruff", "astral-sh/ruff-pre-commit"])
  and any($rules[]; .groupName == "rumdl" and (.matchPackageNames // []) == ["rumdl", "rvben/rumdl-pre-commit"])
  and any($rules[]; .groupName == "actionlint" and (.matchPackageNames // []) == ["kjanat/actionlint", "docker.io/kjanat/actionlint"])
' "$root/renovate/base.json" >/dev/null 2>&1; then
  echo "ok   renovate/base.json: multi-manager tools share one group each"
else
  echo "FAIL renovate/base.json: multi-manager tool group rule is missing or out of order"
  failures=$((failures + 1))
fi

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
