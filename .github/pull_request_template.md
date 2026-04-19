## Descripción
<!-- Explica QUÉ cambia y POR QUÉ. No el cómo — eso está en el código. -->



## Tipo de cambio
<!-- Marca con una X lo que aplica -->

- [ ] 🆕 Nuevo módulo o recurso
- [ ] 🔧 Modificación de recurso existente
- [ ] 🗑️ Eliminación de recurso
- [ ] 🔒 Mejora de seguridad
- [ ] 💰 Optimización de costos
- [ ] 📝 Solo documentación
- [ ] 🔁 Refactor (sin cambio funcional)

## Environments afectados

- [ ] dev
- [ ] staging
- [ ] prod

## Checklist de autor
<!-- Completa esto ANTES de solicitar review. PRs sin checklist completo serán cerrados. -->

### Código
- [ ] Corrí `terraform fmt` y no hay cambios de formato pendientes
- [ ] Corrí `terraform validate` en todos los módulos modificados
- [ ] Corrí `terragrunt run-all plan` en dev y el output es el esperado
- [ ] No hay credenciales, secrets ni datos sensibles en el código
- [ ] Las variables nuevas tienen `description` y `validation` donde aplica
- [ ] Los outputs nuevos tienen `description`

### Seguridad
- [ ] tfsec no reporta findings nuevos de severidad HIGH o CRITICAL
- [ ] checkov no reporta findings nuevos sin justificación documentada
- [ ] Si hay un `skip_check` nuevo en checkov, está comentado con el motivo
- [ ] Todos los recursos nuevos tienen encriptación habilitada
- [ ] Ningún recurso nuevo es accesible desde internet sin justificación

### Tagging y costos
- [ ] Todos los recursos nuevos tienen los tags obligatorios
- [ ] Revisé el comentario de Infracost y el delta de costo es esperado
- [ ] Si el costo aumenta más de $50/mes, está justificado en la descripción

### Documentación
- [ ] Actualicé el README del módulo si cambié inputs u outputs
- [ ] Si es un cambio de arquitectura relevante, creé o actualicé un ADR en `docs/adr/`
- [ ] Los nombres de recursos siguen la convención `{project}-{env}-{recurso}`

## Terraform plan (resumen)
<!-- Pega aquí el resumen del plan de dev. El workflow lo genera completo,
     pero un resumen ayuda al reviewer a entender el impacto de un vistazo. -->