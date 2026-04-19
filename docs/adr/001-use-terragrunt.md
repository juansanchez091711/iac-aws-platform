# ADR-001: Usar Terragrunt como wrapper de Terraform

## Metadata

| Campo | Valor |
|---|---|
| Estado | Aceptado |
| Fecha | 2024-03-01 |
| Autor | Platform Team |
| Revisores | Tech Lead, SRE Team |

## Contexto

Necesitamos gestionar infraestructura en múltiples environments (dev, staging, prod)
y múltiples cuentas de AWS. Con Terraform puro las opciones son:

1. **Workspaces**: un solo state con variables por workspace
2. **Directorios duplicados**: copiar y pegar configuración por environment
3. **Terragrunt**: wrapper que añade DRY patterns sobre Terraform

El equipo estaba duplicando bloques `backend`, `provider` y `terraform` en cada
módulo de cada environment — aproximadamente 800 líneas repetidas entre los
tres environments en la primera semana del proyecto.

## Decisión

Usamos **Terragrunt** como wrapper de Terraform.

La configuración de backend, provider y versiones se define una sola vez en
`live/terragrunt.hcl` y se hereda automáticamente en todos los módulos hijos
via `find_in_parent_folders()`.

## Alternativas consideradas

### Opción A: Terraform Workspaces
**Rechazada.** Los workspaces comparten el mismo state backend y las mismas
versiones de providers. No hay aislamiento real entre environments — un
`terraform destroy` en el workspace equivocado afecta prod. Además, la
lógica condicional por workspace (`var.environment == "prod" ? ... : ...`)
contamina los módulos con lógica de configuración.

### Opción B: Directorios duplicados sin Terragrunt
**Rechazada.** Requiere copiar bloques `backend {}`, `provider {}` y
`terraform {}` en cada módulo de cada environment. Con 5 módulos y 3
environments son 15 bloques idénticos que mantener en sincronía. Un cambio
de versión del provider AWS requiere 15 ediciones manuales.

### Opción C: Terragrunt (elegida)
**Aceptada.** Un solo `live/terragrunt.hcl` define backend, provider y
versiones. Cada environment tiene su `env.hcl` con los valores específicos.
Los módulos son agnósticos al environment — solo definen recursos.

## Consecuencias

### Positivas
- El bloque `backend` se genera automáticamente — cero duplicación
- Cambiar la versión del provider AWS es un cambio en un solo archivo
- `terragrunt run-all plan` permite ver el plan de todo un environment
  en un solo comando
- El remote state de cada módulo se aísla automáticamente con
  `path_relative_to_include()` — dev/networking y prod/networking tienen
  states separados sin configuración adicional
- Las cuentas AWS por environment se configuran en `env.hcl` —
  el mismo código corre en cuentas distintas sin modificación

### Negativas
- Terragrunt es una dependencia adicional que el equipo debe conocer
- El debugging de `find_in_parent_folders()` puede ser confuso al inicio
- Las versiones de Terragrunt y Terraform deben mantenerse compatibles

## Referencias
- [Terragrunt: Motivation](https://terragrunt.gruntwork.io/docs/getting-started/quick-start/)
- [Terraform Workspaces limitations](https://developer.hashicorp.com/terraform/language/state/workspaces#when-to-use-multiple-workspaces)