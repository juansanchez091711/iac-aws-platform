# policies/enforce_tagging.rego
# Valida que todos los recursos tengan los tags obligatorios

package terraform.aws.tagging

required_tags := {
  "Environment",
  "ManagedBy",
  "Project",
  "Owner",
  "CostCenter",
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.change.actions[_] != "delete"

  # Solo valida recursos que soporten tags
  resource.type in taggable_resources

  existing_tags := {tag | resource.change.after.tags[tag]}
  missing := required_tags - existing_tags
  count(missing) > 0

  msg := sprintf(
    "Resource '%v' (%v) está faltando los tags obligatorios: %v",
    [resource.address, resource.type, missing]
  )
}

taggable_resources := {
  "aws_instance",
  "aws_eks_cluster",
  "aws_db_instance",
  "aws_elasticache_cluster",
  "aws_lb",
  "aws_s3_bucket",
  "aws_security_group",
}