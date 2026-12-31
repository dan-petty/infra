# tflint settings of the OpenTofu job of CI: all rules of the terraform ruleset, which tflint
# bundles, so `tflint --init` downloads no plugin. CI runs
# `tflint --recursive --config "$PWD/.tflint.hcl"` from the repository root.
plugin "terraform" {
  enabled = true
  preset  = "all"
}

# tflint 0.66.0 reads only `.tf` and `.tf.json` files, so it skips the `versions.tofu` file of each
# module and example and reports both rules. Turn them off until a tflint release reads `.tofu`
# files.
rule "terraform_required_version" {
  enabled = false
}

rule "terraform_required_providers" {
  enabled = false
}
