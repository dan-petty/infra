# The example of the module tf/modules/github-repository: the settings of one repository. CI runs
# tofu init -backend=false and tofu validate in this folder. github.tfvars.example holds the values
# of a test. The github provider reads its token from GITHUB_TOKEN in the environment of the
# consumer.
provider "github" {
  owner = var.owner
}

module "github_repository" {
  source = "../../modules/github-repository"

  settings = var.settings
}
