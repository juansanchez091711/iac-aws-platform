# policies/require_encryption.rego
# Valida que todos los recursos que manejan datos en reposo
# tengan encriptación habilitada. Cubre RDS, EBS, S3 y ElastiCache.

package terraform.aws.encryption

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_db_instance"
  resource.change.actions[_] != "delete"

  # storage_encrypted debe ser true explícitamente
  not resource.change.after.storage_encrypted

  msg := sprintf(
    "La instancia RDS '%v' no tiene encriptación de storage habilitada. Agrega 'storage_encrypted = true'.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_db_instance"
  resource.change.actions[_] != "delete"

  # Además de encriptar, debe usar una KMS key explícita (no la default)
  not resource.change.after.kms_key_id

  msg := sprintf(
    "La instancia RDS '%v' no tiene una KMS key explícita. Usa una key propia, no la default de AWS.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_ebs_volume"
  resource.change.actions[_] != "delete"

  not resource.change.after.encrypted

  msg := sprintf(
    "El volumen EBS '%v' no está encriptado. Agrega 'encrypted = true'.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_s3_bucket_server_side_encryption_configuration"
  resource.change.actions[_] != "delete"

  # Valida que el algoritmo sea aws:kms, no AES256
  rule := resource.change.after.rule[_]
  apply := rule.apply_server_side_encryption_by_default[_]
  apply.sse_algorithm != "aws:kms"

  msg := sprintf(
    "El bucket S3 '%v' usa AES256 en lugar de aws:kms. Se requiere encriptación con KMS.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_elasticache_replication_group"
  resource.change.actions[_] != "delete"

  not resource.change.after.at_rest_encryption_enabled

  msg := sprintf(
    "El ElastiCache '%v' no tiene encriptación en reposo. Agrega 'at_rest_encryption_enabled = true'.",
    [resource.address]
  )
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "aws_elasticache_replication_group"
  resource.change.actions[_] != "delete"

  not resource.change.after.transit_encryption_enabled

  msg := sprintf(
    "El ElastiCache '%v' no tiene encriptación en tránsito. Agrega 'transit_encryption_enabled = true'.",
    [resource.address]
  )
}