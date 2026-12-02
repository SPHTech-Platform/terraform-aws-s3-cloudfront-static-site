locals {
  acm_domains  = [for domain in var.domains : domain if domain.include_in_acm]
  domain_parts = length(local.acm_domains) > 0 ? split(".", local.acm_domains[0].domain) : []
}

module "acm" {
  #checkov:skip=CKV_TF_1:Ensure Terraform module sources use a commit hash
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 6.0.0"

  region = "us-east-1"

  create_certificate     = var.create_certificate
  create_route53_records = false
  wait_for_validation    = false

  key_algorithm     = var.acm_key_algorithm
  validation_method = var.validation_method

  domain_name               = length(local.acm_domains) > 0 ? local.acm_domains[0].domain : ""
  subject_alternative_names = length(local.acm_domains) > 0 ? concat([format("*.%s", join(".", slice(local.domain_parts, 0, length(local.domain_parts))))]) : []
}
