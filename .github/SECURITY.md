# Política de seguridad

Este repositorio **no contiene código ejecutable todavía**: es el dossier de diseño y el contrato OpenAPI 3.1 de
Keyvault MCP. El modelo de amenazas, controles y criterios go/no-go están en [`docs/SECURITY.md`](../docs/SECURITY.md);
la lista de verificación futura está en [`docs/AUDIT_CHECKLIST.md`](../docs/AUDIT_CHECKLIST.md).

## Cómo reportar una vulnerabilidad

- Usa **GitHub Private Vulnerability Reporting** (pestaña **Security → Report a vulnerability**) en
  `https://github.com/TheBoomerDev/keyvault-mcp/security/advisories/new`.
- No abras un issue público con detalles explotables, credenciales ni datos personales.
- Incluye: descripción, archivo/línea o endpoint afectado, impacto y pasos mínimos de reproducción.
- No envíes secretos reales en el reporte; usa valores canary.

## Alcance y expectativas

- Hallazgos válidos: contradicciones de seguridad en el contrato/documentación, rutas que filtren secretos,
  bypass de autorización/policy, problemas de aislamiento multi-tenant o abuso del flujo de enrollment/claim.
- Como no hay runtime, no hay parche de código ni ventana de soporte que prometer; el Titular evaluará el reporte,
  acreditará si procede y actualizará el dossier o el contrato.
- Divulgación coordinada: da un margen razonable al Titular antes de publicar; no se ofrece bug bounty ni pago.
- Licencia: el uso del material se rige por `LICENSE` (PolyForm Noncommercial 1.0.0); el reporte de seguridad no
  concede derechos sobre el proyecto.
