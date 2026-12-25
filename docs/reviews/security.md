# Review: security

- **Board task:** `t_51804db9`
- **Profile:** `cargoffer-security`
- **Outcome:** `completed`
- **Summary:** Revisión de frontera completada sobre arquitectura, especificación funcional SaaS, contrato OpenAPI y documentación MCP. Resultado concreto: una brecha de especificación HIGH en bootstrap/autoridad del agente no reclamado y una discrepancia LOW de ruta de redeem; no hay código en este workspace, por lo que ambos hallazgos son contractuales y el comportamiento runtime queda sin verificar.

## Review record

```json
{
  "review_result": "No se puede aprobar la frontera de autenticación del onboarding con la especificación actual: requiere aclarar bootstrap de workload y qué permisos tiene el estado unclaimed antes de considerar el contrato listo para implementar.",
  "findings": [
    {
      "id": "SEC-BOUNDARY-1",
      "severity": "HIGH",
      "status": "specification gap; implementation impact unverified",
      "evidence": "openapi.yaml:156-162 define POST /v1/agents/claims con security WorkloadBearer; docs/SPEC_FUNCIONAL_SAAS.md:14-19 dice que el agente recibe identidad de corta duración y puede solicitar claim, pero no describe registro/bootstrap ni restricciones mientras status=unclaimed (openapi.yaml:297-310).",
      "risk": "Sin el mecanismo de bootstrap y matriz de permisos explícitos no se puede revisar si un atacante puede crear identidades, si el agente queda bloqueado o si identidad no reclamada puede ejecutar operaciones antes de vínculo humano.",
      "action": "Especificar bootstrap verificable y separado del workload token normal; definir operaciones permitidas/prohibidas para unclaimed, incluyendo claim, catálogo, ejecución y wallet; convertirlo en casos positivos/negativos antes de implementar."
    },
    {
      "id": "SEC-BOUNDARY-2",
      "severity": "LOW",
      "status": "contract inconsistency",
      "evidence": "docs/MCP_API_DOCS.md:42-47 documenta POST /v1/agents/claims/{code}/redeem; openapi.yaml:178-195 define POST /v1/agents/claims/redeem y claim_id en JSON.",
      "risk": "Implementaciones/consumidores pueden divergir. Incluir un handle en URL también puede filtrarlo a logs de proxy/tracing.",
      "action": "Unificar la ruta con el OpenAPI y mantener claim_id en body; redactar cuerpos sensibles y limitar intentos."
    }
  ],
  "checked": [
    "Arquitectura de agente y frontera humana: docs/ARCHITECTURE.md:59-65, SPEC.md:19-24, 49-55.",
    "Contrato de API/MCP y operaciones human-only: openapi.yaml:125-207, 236-286; docs/MCP_API_DOCS.md:57-63.",
    "Declaración de alcance: README.md:3-4 y docs/SECURITY.md:48-60 confirman dossier sin código y controles no verificados."
  ],
  "not_checked": [
    "Implementación de autenticación/autorización, persistencia, rate limits, logging, aislamiento tenant, pruebas de abuso y comportamiento runtime: no hay código ejecutable en el workspace."
  ],
  "workspace_baseline": "git status/diff no disponibles: git devolvió 'no es un repositorio git'; rg --files mostró solo documentos y openapi.yaml, sin fuentes de implementación.",
  "recommendation": "Mantener el contrato como no aprobado para implementación hasta cerrar SEC-BOUNDARY-1 y fijar SEC-BOUNDARY-2. No es evidencia de una vulnerabilidad explotable en runtime."
}
```

> Review output captured from Kanban run metadata. This is a document review, not runtime verification.
