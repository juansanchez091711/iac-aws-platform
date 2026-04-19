# ADR-003: Estrategia de tagging de recursos AWS

## Metadata

| Campo | Valor |
|---|---|
| Estado | Aceptado |
| Fecha | 2024-03-15 |
| Autor | Platform Team |
| Revisores | Tech Lead, FinOps |

## Contexto

Sin una estrategia de tagging consistente, los recursos AWS se vuelven
imposibles de gestionar a escala:

- No puedes saber qué equipo o servicio generó un costo específico
- No puedes filtrar recursos por environment en la consola de AWS
- No puedes auditar qué recursos no están gestionados por Terraform
- AWS Cost Explorer sin tags es una factura sin desglose

Necesitamos definir qué tags son obligatorios, cómo se aplican y cómo
se enforcea su cumplimiento.

## Decisión

### Tags obligatorios

Todos los recursos AWS deben tener estos 5 tags sin excepción:

| Tag | Descripción | Ejemplo | Quién lo setea |
|---|---|---|---|
| `Environment` | Environment de despliegue | `dev`, `staging`, `prod` | Terragrunt root config |
| `ManagedBy` | Herramienta que gestiona el recurso | `terraform` | Terragrunt root config |
| `Project` | Nombre del proyecto | `iac-aws-platform` | Terragrunt root config |
| `Owner` | Equipo responsable | `platform-team` | Terragrunt root config |
| `CostCenter` | Centro de costos para facturación | `platform-dev` | `env.hcl` por environment |

### Tags opcionales recomendados

| Tag | Descripción | Cuándo usarlo |
|---|---|---|
| `Service` | Microservicio o componente | Recursos de un servicio específico |
| `DataClassification` | Sensibilidad del dato | Recursos con datos de usuarios |
| `BackupPolicy` | Política de backup aplicada | RDS, EBS, S3 con datos críticos |
| `AutoShutdown` | Si el recurso se apaga fuera de horario | Recursos de dev/staging |

### Mecanismo de aplicación

Los tags obligatorios se aplican en **tres capas** para garantizar
que ningún recurso los omita:

**Capa 1 — Terraform default_tags**: el bloque `provider "aws"` en
`live/terragrunt.hcl` define `default_tags` que AWS aplica automáticamente
a todos los recursos creados por ese provider, sin necesidad de declararlo
en cada recurso.

```hcl
provider "aws" {
  default_tags {
    tags = {
      Environment = local.env
      ManagedBy   = "terraform"
      Project     = "iac-aws-platform"
      Owner       = "platform-team"
      CostCenter  = local.cost_center
    }
  }
}
```

**Capa 2 — OPA policy en CI**: `policies/enforce_tagging.rego` evalúa el
plan de Terraform y falla el pipeline si algún recurso no tiene los tags
obligatorios. Bloquea el merge del PR antes de que llegue a apply.

**Capa 3 — AWS Config Rule**: una regla de AWS Config verifica
continuamente que los recursos existentes tengan los tags requeridos.
Detecta recursos creados manualmente fuera de Terraform (click-ops).

### Valores permitidos por tag

Los valores de `Environment` están restringidos a un conjunto cerrado
para evitar variaciones (`Prod`, `production`, `PROD` son distintos en
los filtros de Cost Explorer):

```hcl
# modules/networking/variables.tf
variable "environment" {
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment debe ser: dev, staging o prod."
  }
}
```

## Alternativas consideradas

### Opción A: Tags solo en módulos, sin default_tags
**Rechazada.** Requiere declarar `tags = var.tags` en cada recurso
de cada módulo. Un recurso nuevo sin el bloque `tags` pasa desapercibido
hasta que se revisa Cost Explorer semanas después.

### Opción B: Tags opcionales — solo recomendados
**Rechazada.** Sin enforcement los tags son ignorados bajo presión de
tiempo. La experiencia del equipo en proyectos anteriores muestra que
el 40% de los recursos quedan sin tagear cuando son opcionales.

### Opción C: default_tags + OPA + AWS Config (elegida)
**Aceptada.** Las tres capas se complementan:
- `default_tags` elimina el error humano en recursos nuevos
- OPA bloquea en PR antes de que llegue a AWS
- AWS Config detecta recursos creados fuera de Terraform

## Consecuencias

### Positivas
- Cost Explorer puede desglosar costos por `Environment` y `CostCenter`
  desde el día 1 sin configuración adicional
- Es posible crear AWS Budgets por tag para alertas automáticas
  cuando un environment supera el presupuesto mensual
- Los recursos huérfanos (sin `ManagedBy = terraform`) son detectables
  con un simple filtro en la consola
- El tag `AutoShutdown` permite implementar apagado automático de
  recursos de dev fuera del horario laboral, reduciendo costos hasta un 70%

### Negativas
- Los `default_tags` de AWS no se aplican a todos los tipos de recursos
  (algunos servicios como Route53 tienen comportamiento distinto)
- El tag `CostCenter` requiere coordinación con el equipo de finanzas
  para mantener los valores sincronizados con el sistema de facturación

## Implementación en Cost Explorer

Con esta estrategia activada, en AWS Cost Explorer puedes crear estas vistas: