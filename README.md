# AWS Infrastructure as Code Platform

[![Terraform](https://img.shields.io/badge/Terraform-1.7+-purple)](https://terraform.io)
[![Terragrunt](https://img.shields.io/badge/Terragrunt-0.57+-blue)](https://terragrunt.gruntwork.io)
[![tfsec](https://img.shields.io/badge/tfsec-passing-green)](https://tfsec.dev)
[![License](https://img.shields.io/badge/License-MIT-yellow)](LICENSE)

Infrastructure as Code platform para AWS usando Terraform y Terragrunt.
Implementa una arquitectura multi-environment con EKS, RDS, ElastiCache y
networking completo siguiendo AWS Well-Architected Framework.

## Arquitectura

[diagrama aquí — ver docs/diagrams/]

## Stack

| Herramienta | Versión | Propósito |
|---|---|---|
| Terraform | >= 1.7 | IaC engine |
| Terragrunt | >= 0.57 | DRY wrapper, remote state |
| tfsec | latest | Security scanning |
| checkov | latest | Policy as code |
| Infracost | latest | Cost estimation |
| terraform-docs | latest | Docs autogeneradas |

## Environments

| Environment | Account | Región | EKS nodes | RDS |
|---|---|---|---|---|
| dev | 123456789012 | us-east-1 | 2x t3.medium (spot) | db.t3.small, single-AZ |
| staging | 234567890123 | us-east-1 | 2x m5.large (spot) | db.t3.medium, single-AZ |
| prod | 987654321098 | us-east-1 | 3x m5.xlarge (on-demand) | db.r6g.large, multi-AZ |

## Uso rápido

```bash
# 1. Bootstrap del remote state (solo primera vez)
./scripts/bootstrap.sh dev

# 2. Validar todos los módulos
./scripts/validate-all.sh

# 3. Plan de un environment completo
cd live/dev && terragrunt run-all plan

# 4. Plan de un módulo específico
cd live/dev/networking && terragrunt plan

# 5. Estimación de costos
./scripts/cost-estimate.sh dev
```

## Decisiones de arquitectura

Ver [docs/adr/](docs/adr/) para Architecture Decision Records.

## Seguridad

- Credenciales AWS via OIDC en CI/CD — sin access keys estáticas
- Secrets en AWS Secrets Manager — nunca en código
- KMS encryption en RDS, EKS secrets y EBS volumes
- VPC Endpoints para S3 y ECR — tráfico nunca sale a internet
- tfsec + checkov en cada PR con falla automática
- OPA policies para tagging y configuraciones obligatorias