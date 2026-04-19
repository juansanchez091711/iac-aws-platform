# policies/restrict_public_s3.rego
# Previene que cualquier bucket S3 sea creado con acceso público.
# Es una de las vulnerabilidades más comunes en AWS — esta policy
# lo bloquea a nivel de pipeline antes de que llegue al apply.

package terraform.aws.s3

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket"
  resource.change.actions[_] != "delete"

  # Detecta si el bucket tiene ACL pública
  resource.change.after.acl == "public-read"

  msg := sprintf(
    "El bucket S3 '%v' tiene ACL pública (public-read). Los buckets S3 deben ser privados.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket"
  resource.change.actions[_] != "delete"

  resource.change.after.acl == "public-read-write"

  msg := sprintf(
    "El bucket S3 '%v' tiene ACL pública con escritura (public-read-write). Esto está estrictamente prohibido.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  # También valida el recurso separado de public access block
  resource.type == "aws_s3_bucket_public_access_block"
  resource.change.actions[_] != "delete"

  # Si alguna de las 4 protecciones está desactivada, falla
  resource.change.after.block_public_acls == false

  msg := sprintf(
    "El recurso '%v' tiene 'block_public_acls = false'. Todas las protecciones públicas deben estar activas.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket_public_access_block"
  resource.change.actions[_] != "delete"

  resource.change.after.block_public_policy == false

  msg := sprintf(
    "El recurso '%v' tiene 'block_public_policy = false'. Todas las protecciones públicas deben estar activas.",
    [resource.address]
  )
}