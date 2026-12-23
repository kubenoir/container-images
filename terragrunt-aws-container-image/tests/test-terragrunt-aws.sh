#!/bin/sh
set -eu

echo "Run test..."

git --version
aws --version
terraform version
terragrunt --version
tflint --version

# no provider and no AWS account is needed: the module has only an output
cd "$(mktemp -d)"
mkdir module live
cat > module/main.tf <<'HCL'
terraform {
  required_version = ">= 1.0"
}

variable "name" {
  description = "Name in the greeting"
  type        = string
}

output "greeting" {
  description = "Greeting"
  value       = "Hello ${var.name}"
}
HCL
cat > live/terragrunt.hcl <<'HCL'
terraform {
  source = "../module"
}

inputs = {
  name = "Terragrunt"
}
HCL

tflint --chdir=module
cd live
terragrunt run --non-interactive -- apply -auto-approve
terragrunt run --non-interactive -- output -raw greeting | grep -q "Hello Terragrunt"

echo "OK: Terraform, Terragrunt, TFLint and the AWS CLI are working."
