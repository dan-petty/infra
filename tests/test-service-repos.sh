#!/usr/bin/env bash
# Tests of the base k8s/bases/service-repos (docs/service-repos.md) with its test overlay
# k8s/tests/service-repos. Run it with `tests/test-service-repos.sh`. It runs kustomize,
# yq, helm and kubeconform.
#
# The first checks read the fields of the rendered overlay. The next checks render the Application
# templates of the two ApplicationSets for each services entry of k8s/tests/service-repos/services/.
# Only the ApplicationSet controller of Argo CD runs the generators, and `argocd appset generate`
# needs an Argo CD server. Thus the test gives the template and the templatePatch of each set to
# `helm template`, which also runs Go templates with the sprig functions. The params are the keys of
# the entry and the path of its file under the pathParamPrefix of the Git files generator
# (applicationset/generators/repo_path_utils.go of Argo CD v3.6.2). The test merges the patch into
# the Application, checks each Application with kubeconform, and renders the chart
# charts/service-tenant with the value files of each tenant Application.
#
# Limits: Argo CD renders each string of the template alone, and `helm template` renders the
# template as one text. The test entries hold no character that this changes. `helm template` has
# no missingkey=error: a missing key gives an empty string. Thus the test refuses an empty string in
# an Application, and one case shows that an entry with no path gives one.
#
# The yq expressions and the expected values in single quotes hold $ for the variables of yq and for
# the text $values of Argo CD, not for the shell.
# shellcheck disable=SC2016
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
overlay="$root/k8s/tests/service-repos"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failures=0
cases=0

empty='[.. | select(tag == "!!str" and . == "")] | length'
annotation='.metadata.annotations["argocd-image-updater.argoproj.io/'

pass() {
  cases=$((cases + 1))
  echo "ok   $1"
}

fail() {
  cases=$((cases + 1))
  failures=$((failures + 1))
  echo "FAIL $1"
}

# expect NAME FILE EXPRESSION WANT: the yq expression EXPRESSION on the one document of FILE gives
# the yq value WANT. yq compares maps and lists by reference, so the test compares their JSON with
# sorted keys.
expect() {
  local name="$1" file="$2" expression="$3" want="$4" got wanted
  got="$(yq "$expression | sort_keys(..) | to_json(0)" "$file" 2>&1)" || true
  wanted="$(yq -n "$want | sort_keys(..) | to_json(0)" 2>&1)" || true
  if [ "$got" = "$wanted" ]; then
    pass "$name"
  else
    fail "$name: got $got, want $wanted"
  fi
}

# object KIND NAME: write the object KIND/NAME of the rendered overlay to the work folder as
# NAME.yaml. The overlay must have exactly one.
object() {
  local selector="select(.kind == \"$1\" and .metadata.name == \"$2\")" count
  count="$(yq ea "[$selector] | length" "$rendered")"
  if [ "$count" -ne 1 ]; then
    fail "the overlay has $count objects $1/$2, want 1"
  fi
  yq ea "$selector" "$rendered" >"$work/$2.yaml"
}

rendered="$work/overlay.yaml"
kustomize build "$overlay" >"$rendered"
object ApplicationSet service-tenants
object ApplicationSet service-workloads
object AppProject services-admin
object ImageUpdater service-repos
tenants="$work/service-tenants.yaml"
workloads="$work/service-workloads.yaml"
project="$work/services-admin.yaml"
updater="$work/service-repos.yaml"

for set in service-tenants service-workloads; do
  s="$work/$set.yaml"
  expect "$set: Go templates with missingkey=error" "$s" \
    '[.spec.goTemplate, .spec.goTemplateOptions]' '[true, ["missingkey=error"]]'
  # Argo CD adds the resources finalizer only when preserveResourcesOnDeletion is false. A
  # finalizer in the template deletes the resources of the Application although the option is set.
  expect "$set: preserveResourcesOnDeletion and no resources finalizer" "$s" \
    '[.spec.syncPolicy.preserveResourcesOnDeletion, .spec.template.metadata.finalizers]' '[true, null]'
done

# A pause of a generated Application is spec.syncPolicy.automated.enabled: false. The set
# writes each field of its template back, unless the field is in the ignore list. Thus the list
# holds the field of the pause, and the pause stays until the field is set back to true.
expect "service-workloads: the set keeps the pause of automated sync of each Application" "$workloads" \
  '[.spec.ignoreApplicationDifferences[].jsonPointers[]] | any_c(. == "/spec/syncPolicy/automated/enabled")' 'true'

# Each set has one Git files generator with one file pattern, and the two sets read the entry files
# of one folder. The test reads the folder and the pathParamPrefix from each set, as Argo CD does.
generator_dir() { dirname "$(yq '.spec.generators[0].git.files[0].path' "$work/$1.yaml")"; }
generator_prefix() { yq '.spec.generators[0].git.pathParamPrefix' "$work/$1.yaml"; }
for set in service-tenants service-workloads; do
  expect "$set: one Git files generator with one file pattern" "$work/$set.yaml" \
    '[(.spec.generators | length), (.spec.generators[0] | has("git")), (.spec.generators[0].git.files | length)]' '[1, true, 1]'
done
if [ "$(generator_dir service-tenants)" = "$(generator_dir service-workloads)" ]; then
  pass "the two sets read the entry files of one folder"
else
  fail "the two sets read the entry files of one folder: $(generator_dir service-tenants), $(generator_dir service-workloads)"
fi
tenant_dir="$(generator_dir service-tenants)"
PREFIX="$(generator_prefix service-tenants)" expect "service-tenants: the template reads the entry file through the pathParamPrefix of its generator" "$tenants" \
  '[.spec.template | .. | select(tag == "!!str") | select(test("\\." + strenv(PREFIX) + "\\.path\\."))] | length > 0' 'true'
# The value files of the tenant chart name the values source by its ref, and the values source is the
# environment repository that the generator reads.
expect "service-tenants: each value file names the ref of the values source" "$tenants" \
  '.spec.template.spec.sources[1].ref as $ref | [.spec.template.spec.sources[0].helm.valueFiles[] | test("^\\$" + $ref + "/")] | all' 'true'
expect "service-tenants: the values source is the environment repository of the generator" "$tenants" \
  '(.spec.template.spec.sources[1].repoURL == .spec.generators[0].git.repoURL) and (.spec.template.spec.sources[1].targetRevision == .spec.generators[0].git.revision)' 'true'

# A key that only some entries have is optional. Argo CD renders with missingkey=error, which stops
# a render that reads a key that the entry does not have, and `helm template` has no such option. So
# the test reads the rule from the text: the template of a set reads no optional key, and the
# templatePatch reads an optional key only under `hasKey . "<key>"`. The optional keys are the keys
# that the entries of the test overlay do not all have.
optional="$(yq -o=json -I0 '.' "$overlay"/services/*.yaml |
  jq -rs '. as $docs | (map(keys) | add | unique)[] | select(. as $k | all($docs[]; has($k)) | not)')"
for set in service-tenants service-workloads; do
  template_text="$(yq '.spec.template | to_json(0)' "$work/$set.yaml")"
  patch_text="$(yq '.spec.templatePatch // ""' "$work/$set.yaml")"
  unguarded=""
  for key in $optional; do
    reads="\\.$key([^A-Za-z0-9_]|\$)"
    if grep -Eq "$reads" <<<"$template_text"; then
      unguarded="$unguarded template:$key"
    fi
    if grep -Eq "$reads" <<<"$patch_text" && ! grep -Fq "hasKey . \"$key\"" <<<"$patch_text"; then
      unguarded="$unguarded patch:$key"
    fi
  done
  if [ -z "$unguarded" ] && [ -n "$optional" ]; then
    pass "$set: reads each optional key of the entries only under hasKey in the templatePatch"
  else
    fail "$set: reads each optional key of the entries only under hasKey in the templatePatch:$unguarded"
  fi
done

# The chart refuses a reserved project only for tenant-<name>. The selector keeps service-workloads
# from putting the Application <name> into an AppProject that exists, such as default.
expect "service-workloads: the selector refuses each reserved project of the chart" "$workloads" \
  '[.spec.generators[0].selector.matchExpressions[] | select(.key == "name" and .operator == "NotIn") | .values[]] | sort' \
  "$(yq -o json -I0 '.reservedProjects | sort' "$root/charts/service-tenant/values.yaml")"

expect "service-tenants: the chart pin is the release of version.txt" "$tenants" \
  '.spec.template.spec.sources[0] | [.repoURL, .path, .targetRevision]' \
  "[\"https://github.com/dan-petty/infra.git\", \"charts/service-tenant\", \"v$(cat "$root/version.txt")\"]"
expect "service-tenants: FailOnSharedResource, so two entries cannot take one object" "$tenants" \
  '.spec.template.spec.syncPolicy.syncOptions' '["FailOnSharedResource=true"]'
expect "services-admin: the sources of the tenant chart and the entries" "$project" '.spec.sourceRepos' \
  '["https://github.com/dan-petty/infra.git", "https://git.example.com/environment.git"]'
expect "services-admin: Namespace is the only cluster-scoped kind" "$project" \
  '.spec.clusterResourceWhitelist' '[{"group": "", "kind": "Namespace"}]'
expect "services-admin: argocd for the AppProjects, and each namespace but the reserved ones" "$project" \
  '[.spec.destinations[] | .namespace]' \
  '["argocd", "object-store", "*", "!kube-system", "!kube-public", "!kube-node-lease", "!default", "!monitoring"]'
expect "services-admin: only the namespaced kinds that the chart renders, with the kinds of the store" "$project" \
  '.spec.namespaceResourceWhitelist' \
  '[{"group": "argoproj.io", "kind": "AppProject"}, {"group": "networking.k8s.io", "kind": "NetworkPolicy"},
    {"group": "", "kind": "LimitRange"}, {"group": "traefik.io", "kind": "Middleware"},
    {"group": "", "kind": "ServiceAccount"}, {"group": "rbac.authorization.k8s.io", "kind": "Role"},
    {"group": "rbac.authorization.k8s.io", "kind": "RoleBinding"},
    {"group": "external-secrets.io", "kind": "SecretStore"},
    {"group": "seaweed.seaweedfs.com", "kind": "Bucket"},
    {"group": "seaweed.seaweedfs.com", "kind": "S3Identity"},
    {"group": "seaweed.seaweedfs.com", "kind": "S3Policy"},
    {"group": "seaweed.seaweedfs.com", "kind": "S3PolicyBinding"},
    {"group": "seaweed.seaweedfs.com", "kind": "S3Credentials"},
    {"group": "external-secrets.io", "kind": "ExternalSecret"},
    {"group": "external-secrets.io", "kind": "PushSecret"},
    {"group": "generators.external-secrets.io", "kind": "Password"}]'

# The render of the templates, in a chart with one template file for the template of the set and one
# for its templatePatch.
chart="$work/render"
mkdir -p "$chart/templates" "$work/applications"
printf 'apiVersion: v2\nname: render\nversion: 0.1.0\n' >"$chart/Chart.yaml"

# generate SET ENTRY OUT: write to OUT the Application that the ApplicationSet SET generates from the
# entry file ENTRY. A template error stops the test.
generate() {
  local set="$work/$1.yaml" entry="$2" out="$3"
  {
    echo '{{- with .Values }}'
    printf 'apiVersion: argoproj.io/v1alpha1\nkind: Application\n'
    yq '.spec.template' "$set"
    echo '{{- end }}'
  } >"$chart/templates/application.yaml"
  {
    echo '{{- with .Values }}'
    yq '.spec.templatePatch // ""' "$set"
    echo '{{- end }}'
  } >"$chart/templates/patch.yaml"
  # The params of the Git files generator with goTemplate: the keys of the entry, and the path of
  # the entry file under the pathParamPrefix.
  PREFIX="$(generator_prefix "$1")" DIR="$(generator_dir "$1")" FILE="$(basename "$entry")" yq '.[strenv(PREFIX)] = {"path": {
      "path": strenv(DIR), "basename": (strenv(DIR) | split("/") | .[-1]), "filename": strenv(FILE),
      "segments": (strenv(DIR) | split("/"))}}' "$entry" >"$work/params.yaml"
  rm -rf "$work/out"
  helm template render "$chart" --values "$work/params.yaml" --output-dir "$work/out" >/dev/null
  # helm writes no file for a template that renders no text.
  if [ -f "$work/out/render/templates/patch.yaml" ]; then
    yq ea '. as $item ireduce ({}; . * $item)' "$work/out/render/templates/application.yaml" \
      "$work/out/render/templates/patch.yaml" >"$out"
  else
    yq '.' "$work/out/render/templates/application.yaml" >"$out"
  fi
}

# not_permitted CHART: the objects of the rendered chart CHART that the AppProject services-admin
# refuses, as a JSON list of "group/kind namespace": a kind of no allow-list, or a namespace that no
# destination admits or that a deny destination refuses.
not_permitted() {
  yq ea '[{"file": fi, "object": .}] |
    ([.[] | select(.file == 0) | .object][0]) as $p |
    [$p.spec.clusterResourceWhitelist[] | .group + "/" + .kind] as $cluster |
    [$p.spec.namespaceResourceWhitelist[] | .group + "/" + .kind] as $namespaced |
    [$p.spec.destinations[] | .namespace] as $destinations |
    [.[] | select(.file == 1) | .object |
      {"key": ((.apiVersion | sub("/?[^/]+$", "")) + "/" + .kind), "namespace": .metadata.namespace}] |
    map(select(
      (.namespace == null and (.key as $k | $cluster | any_c(. == $k) | not)) or
      (.namespace != null and (
        (.key as $k | $namespaced | any_c(. == $k) | not) or
        (.namespace as $n | $destinations | any_c(. == "!" + $n)) or
        (.namespace as $n | $destinations | any_c(. == "*" or . == $n) | not)))
    ) | .key + " " + (.namespace // "")) | to_json(0)' "$project" "$1"
}

for entry in "$overlay"/services/*.yaml; do
  file="$(basename "$entry")"
  name="$(yq '.name' "$entry")"
  tenant="$work/applications/tenant-$name.yaml"
  workload="$work/applications/$name.yaml"
  generate service-tenants "$entry" "$tenant"
  generate service-workloads "$entry" "$workload"

  expect "$file: tenant-$name has no empty field" "$tenant" "$empty" '0'
  expect "$file: $name has no empty field" "$workload" "$empty" '0'
  expect "$file: tenant-$name in services-admin, with the platform values and the entry file" "$tenant" \
    '[.metadata.name, .spec.project, .spec.sources[0].helm.valueFiles]' \
    "[\"tenant-$name\", \"services-admin\",
      [\"\$values/k8s/argocd/services/tenant-values.yaml\", \"\$values/$tenant_dir/$file\"]]"
  expect "$file: $name deploys the source of the entry into its first namespace" "$workload" \
    '[.metadata.name, .metadata.labels["app.kubernetes.io/part-of"], .spec.project, .spec.source.repoURL,
      .spec.source.path, .spec.source.targetRevision, .spec.destination.namespace]' \
    "$(yq '[.name, "service-repos", .name, .repoURL, .path, .targetRevision, .namespaces[0].name] |
      to_json(0)' "$entry")"
  # The ImageUpdater selects the service Application by its name and its labels, and not the tenant.
  updater_labels="$(yq -o=json -I0 '.spec.applicationRefs[0].labelSelectors.matchLabels' "$updater")"
  updater_pattern="$(yq '.spec.applicationRefs[0].namePattern' "$updater")"
  # shellcheck disable=SC2254
  case "$name" in
    $updater_pattern) pass "$file: the name pattern of the ImageUpdater matches $name" ;;
    *) fail "$file: the name pattern of the ImageUpdater matches $name" ;;
  esac
  expect "$file: the labels of $name have the label selector of the ImageUpdater" "$workload" \
    "(.metadata.labels // {}) as \$l | $updater_labels | to_entries | all_c(\$l[.key] == .value)" 'true'
  expect "$file: the labels of tenant-$name lack the label selector of the ImageUpdater" "$tenant" \
    "(.metadata.labels // {}) as \$l | $updater_labels | to_entries | any_c(\$l[.key] != .value)" 'true'
  if [ "$(yq '.images // [] | length' "$entry")" -gt 0 ]; then
    # The ImageUpdater reads the annotations of the Application that the entry with images gets.
    expect "$file: the ImageUpdater reads the annotations of $name" "$updater" \
      '.spec.applicationRefs[0].useAnnotations' 'true'
    # Image Updater with the write-back method argocd writes the digests into
    # spec.source.kustomize.images of the Application (the comment of the base names it). Argo CD must
    # keep that field when it syncs the Application. The method comes from the generated Application.
    case "$(yq "${annotation}write-back-method\"]" "$workload")" in
      argocd) written=/spec/source/kustomize/images ;;
      *) written="" ;;
    esac
    if [ -n "$written" ]; then
      WRITTEN="$written" expect "$file: the set keeps the field that Image Updater writes into $name" "$workloads" \
        '[.spec.ignoreApplicationDifferences[].jsonPointers[]] | any_c(. == strenv(WRITTEN))' 'true'
    else
      fail "$file: the write-back method of $name has no known field that Image Updater writes"
    fi
    expect "$file: $name has the image list of the entry" "$workload" "${annotation}image-list\"]" \
      "$(yq '[.images[] | .alias + "=" + .image] | join(",") | to_json(0)' "$entry")"
    expect "$file: $name has the write-back method argocd" "$workload" \
      "${annotation}write-back-method\"]" '"argocd"'
    expect "$file: $name has the update strategy digest for each image" "$workload" \
      '[.metadata.annotations | to_entries[] | select(.key | test("\\.update-strategy$"))] | from_entries' \
      "$(yq '[.images[] | {"key": "argocd-image-updater.argoproj.io/" + .alias + ".update-strategy",
        "value": "digest"}] | from_entries | to_json(0)' "$entry")"
    # The AppProject of the tenant chart permits no Pod and no ReplicaSet, so the status of the
    # Application holds no image. Image Updater considers such an image only with this annotation.
    # The value is a string: an unquoted true is a boolean.
    expect "$file: $name has the force-update annotation of each image" "$workload" \
      '[.metadata.annotations | to_entries[] | select(.key | test("\\.force-update$"))] | from_entries' \
      "$(yq '[.images[] | {"key": "argocd-image-updater.argoproj.io/" + .alias + ".force-update",
        "value": "true"}] | from_entries | to_json(0)' "$entry")"
    expect "$file: $name has no other annotation" "$workload" '.metadata.annotations | length' \
      "$(yq '.images | (length * 2) + 2' "$entry")"
  else
    expect "$file: $name has no annotation" "$workload" '.metadata.annotations' 'null'
  fi

  # The patches of the entry are the Kustomize patches of the service Application, as written.
  if [ "$(yq '.patches // [] | length' "$entry")" -gt 0 ]; then
    expect "$file: $name has the patches of the entry" "$workload" '.spec.source.kustomize' \
      "$(yq '{"patches": .patches} | to_json(0)' "$entry")"
  else
    expect "$file: $name has no Kustomize field" "$workload" '.spec.source.kustomize' 'null'
  fi

  # The chart renders with the value files of the tenant Application, from the test copy of the
  # environment repository: the platform values in tenant-values.yaml, then the entry file.
  values=()
  while IFS= read -r value; do
    case "$value" in
      "\$values/k8s/argocd/services/tenant-values.yaml") values+=(--values "$overlay/tenant-values.yaml") ;;
      "\$values/$tenant_dir/$file") values+=(--values "$entry") ;;
      *) values+=(--values "$work/unknown-value-file") ;;
    esac
  done < <(yq '.spec.sources[0].helm.valueFiles[]' "$tenant")
  if helm template "tenant-$name" "$root/charts/service-tenant" "${values[@]}" \
    >"$work/chart-$name.yaml" 2>"$work/chart.log"; then
    pass "$file: the chart renders with the value files of tenant-$name"
  else
    fail "$file: the chart renders with the value files of tenant-$name: $(cat "$work/chart.log")"
  fi
  refused="$(not_permitted "$work/chart-$name.yaml")"
  if [ "$refused" = '[]' ]; then
    pass "$file: services-admin permits each object of the chart"
  else
    fail "$file: services-admin permits each object of the chart: it refuses $refused"
  fi
  # An entry with the store gives the check above the store objects: a SecretStore in each
  # namespace of the entry, and the Role and the RoleBindings in the store namespace.
  if [ "$(yq '.secrets.store // false' "$entry")" = true ]; then
    yq ea '[select(.kind == "SecretStore" or .kind == "Role" or .kind == "RoleBinding") |
      .kind + " " + .metadata.namespace] | sort' "$work/chart-$name.yaml" >"$work/store-$name.yaml"
    expect "$file: the chart renders the store objects of tenant-$name" "$work/store-$name.yaml" '.' \
      "$(yq '.name as $n | [(.namespaces[] | "SecretStore " + .name), "Role " + $n + "-secrets",
        (.namespaces[] | "RoleBinding " + $n + "-secrets")] +
        (if ([.namespaces[] | select(.backup.quotaGiB != null)] | length) > 0 then ["SecretStore object-store", "RoleBinding " + $n + "-secrets"] else [] end) | sort | to_json(0)' "$entry")"
  fi
done

# The check of empty fields finds a missing key, which missingkey=error refuses in Argo CD.
yq 'del(.path)' "$overlay/services/minimal.yaml" >"$work/no-path.yaml"
generate service-workloads "$work/no-path.yaml" "$work/no-path-application.yaml"
expect "an entry with no path gives one empty field" "$work/no-path-application.yaml" "$empty" '1'
# The guard writes no annotation for an empty list of images.
yq '.images = []' "$overlay/services/minimal.yaml" >"$work/no-images.yaml"
generate service-workloads "$work/no-images.yaml" "$work/no-images-application.yaml"
expect "an entry with an empty list of images gives no annotation" "$work/no-images-application.yaml" \
  '.metadata.annotations' 'null'

# An entry with one image gets one force-update annotation.
yq '.images |= .[:1]' "$overlay/services/example.yaml" >"$work/one-image.yaml"
generate service-workloads "$work/one-image.yaml" "$work/one-image-application.yaml"
expect "an entry with one image gives one force-update annotation" "$work/one-image-application.yaml" \
  '[.metadata.annotations | to_entries[] | select(.key | test("\\.force-update$"))] | from_entries' \
  '{"argocd-image-updater.argoproj.io/web.force-update": "true"}'

yq '.patches = []' "$overlay/services/minimal.yaml" >"$work/no-patches.yaml"
generate service-workloads "$work/no-patches.yaml" "$work/no-patches-application.yaml"
expect "an entry with an empty list of patches gives no Kustomize field" "$work/no-patches-application.yaml" \
  '.spec.source.kustomize' 'null'
# A patch names the object that it changes, in the entry itself: no patch file of the service
# repository, and no patch of every object of a kind.
for bad in '[{"patch": "x"}]' '[{"path": "patch.yaml", "target": {"kind": "ConfigMap", "name": "web"}}]' \
  '[{"patch": "x", "target": {"kind": "ConfigMap"}}]'; do
  BAD="$bad" yq '.patches = (strenv(BAD) | from_json)' "$overlay/services/minimal.yaml" >"$work/bad.yaml"
  if helm template bad "$root/charts/service-tenant" --values "$overlay/tenant-values.yaml" \
    --values "$work/bad.yaml" >/dev/null 2>&1; then
    fail "the chart refuses the patches $bad"
  else
    pass "the chart refuses the patches $bad"
  fi
done

# kubeconform reads the schema of the CRD Application from the folder of the devtools image, as the
# kubeconform step of k8s-validate.yml of dan-petty/github-workflows does. The call names no schema
# on the network: the test renders objects of the kind Application only.
crd_schemas='/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'
if kubeconform -strict -summary -schema-location "$crd_schemas" "$work/applications"; then
  pass "kubeconform accepts each generated Application"
else
  fail "kubeconform accepts each generated Application"
fi

# The schema describes the CRD: the strict mode refuses an unknown field under spec, so an empty or
# permissive schema fails this case. The call takes the same options as the call above. The case
# requires the error of the unknown field, so a missing schema or a failed run does not pass it.
mkdir -p "$work/bad-application"
yq '.spec.bogusField = true' "$work/applications/example.yaml" >"$work/bad-application/example.yaml"
if kubeconform -strict -summary -schema-location "$crd_schemas" "$work/bad-application" \
  >"$work/bad-application.log" 2>&1; then
  fail "kubeconform refuses an Application with an unknown field"
elif grep -q "additional properties 'bogusField' not allowed" "$work/bad-application.log"; then
  pass "kubeconform refuses an Application with an unknown field"
else
  fail "kubeconform names the unknown field bogusField: $(cat "$work/bad-application.log")"
fi

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
