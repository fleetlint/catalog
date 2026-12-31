# TFLint (see https://fleetlint.org/stacks/#terraform--opentofu). Written by fleetlint fix; adjust freely.
# Add the ruleset of your cloud provider at a fixed version, then run `tflint --init`:
#   plugin "aws" {
#     enabled = true
#     version = "x.y.z"
#     source  = "github.com/terraform-linters/tflint-ruleset-aws"
#   }
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
