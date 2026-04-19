# ADR-002: Estrategia de versionado de módulos Terraform

## Metadata

| Campo | Valor |
|---|---|
| Estado | Aceptado |
| Fecha | 2024-03-08 |
| Autor | Platform Team |
| Revisores | Tech Lead |

## Contexto

Los módulos de Terraform pueden consumirse de tres formas:

1. **Módulos locales**: referenciados por path relativo (`../modules/networking`)
2. **Módulos del registry público**: `terraform-aws-modules/vpc/aws`
3. **Módulos internos en Git**: versionados con tags (`git::https://...?ref=v1.2.0`)

Necesitamos decidir cómo estructurar y versionar nuestros módulos internos,
y cómo consumir los módulos públicos de la comunidad de forma segura y
reproducible.

## Decisión

Usamos una estrategia de **dos capas**:

**Capa 1 — Módulos públicos de la comunidad**: consumidos con versión
pinneada usando el operador `~>` (permite patch updates, bloquea minor/major).

```hcl
# Correcto: permite 5.8.x pero no 5.9.0
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.8"
}

# Incorrecto: cualquier versión futura puede romper el plan
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = ">= 5.0"
}
```

**Capa 2 — Módulos internos**: referenciados por path local dentro del mismo
repositorio. No se versionan con Git tags porque viven en el mismo repo que
el código que los consume — un cambio en el módulo y en el live van en el
mismo PR y el mismo commit.

```hcl
# En terragrunt.hcl
terraform {
  source = "../../../modules/networking"
}
```

## Alternativas consideradas

### Opción A: Módulos internos en repositorio separado con Git tags
**Rechazada para esta etapa.** Un repositorio separado de módulos con
versionado semántico (`v1.2.3`) es el patrón correcto para equipos grandes
donde distintos equipos consumen los módulos a distintas velocidades.
Para un equipo pequeño o proyecto de portafolio añade overhead sin beneficio:
cada cambio requiere un PR en el repo de módulos, publicar un tag, y otro
PR en el repo de live para actualizar la referencia.

Se documenta como evolución natural cuando el equipo crezca.

### Opción B: Sin pinning de versiones en módulos públicos
**Rechazada.** `version = ">= 5.0"` permite que un `terraform init` en
distintas fechas descargue versiones diferentes del módulo, rompiendo
la reproducibilidad. Un `terraform plan` puede dar resultados distintos
en la máquina del desarrollador y en CI.

### Opción C: Versión exacta pinneada (`version = "5.8.1"`)
**Rechazada.** Demasiado restrictivo — bloquea patch updates que pueden
incluir fixes de seguridad. El operador `~>` es el balance correcto:
permite patches automáticos, requiere decisión explícita para minor updates.

## Consecuencias

### Positivas
- Los planes de Terraform son reproducibles — el mismo commit siempre
  produce el mismo plan independientemente de cuándo se ejecute
- Las actualizaciones de módulos públicos son decisiones explícitas
  y visibles en los PRs (Dependabot puede automatizarlas)
- No hay overhead de gestionar un repositorio separado de módulos

### Negativas
- Un cambio breaking en un módulo interno afecta todos los environments
  simultáneamente — no hay forma de actualizar dev sin actualizar prod
- Cuando el equipo crezca, habrá que migrar a repositorio separado
  con versionado semántico

## Plan de evolución

Cuando haya más de un equipo consumiendo los módulos:

1. Extraer `modules/` a un repositorio `terraform-modules`
2. Implementar versionado semántico con Git tags (`v1.0.0`, `v1.1.0`)
3. Configurar Dependabot para PRs automáticos de actualizaciones
4. Mantener un `CHANGELOG.md` por módulo documentando breaking changes

## Referencias
- [Terraform: Module versioning](https://developer.hashicorp.com/terraform/language/modules/sources)
- [Semantic Versioning](https://semver.org/)
- [Terraform version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints)