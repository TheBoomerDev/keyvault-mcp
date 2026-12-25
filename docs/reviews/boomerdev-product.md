# Review: boomerdev-product

- **Board task:** `t_f8f57a80`
- **Profile:** `boomerdev`
- **Outcome:** `completed`
- **Summary:** Revisión de producto y arquitectura completada sobre el dossier existente. El producto está bien orientado como broker de ejecución con credenciales, pero debe recortar el MVP a un caso funcional verificable; el borrador OpenAPI tiene refs inválidas y contradicciones entre core local y wallet/SaaS.

## Review record

```json
{
  "review_scope": [
    "README.md",
    "SPEC.md",
    "docs/ARCHITECTURE.md",
    "docs/SECURITY.md",
    "docs/MCP_API_DOCS.md",
    "openapi.yaml",
    "docs/DECISIONS.md",
    "docs/BUSINESS_ANALYSIS.md",
    "docs/PRD.md",
    "docs/ESTRATEGIA_DEEP_DIVE.md"
  ],
  "findings": [
    {
      "severity": "high",
      "area": "OpenAPI",
      "finding": "`/v1/executions` tiene 400 `$ref` a `#/components/responses/InvalidRequest`, pero también existe `components.schemas.InvalidRequest`; solo existe una respuesta `components.responses.InvalidRequest` en el YAML, duplicada en ubicación efectiva por indentación? La inspección estructural mostró referencias y componentes con ambigüedad, requiere validación con parser/linter OpenAPI."
    },
    {
      "severity": "high",
      "area": "MVP boundary",
      "finding": "El borrador HTTP expone operaciones de SaaS y `wallet` con `WorkloadBearer`, mientras SPEC define self-host sin billing. Debe separar capacidades por deployment o eliminar wallet del contrato self-host."
    },
    {
      "severity": "high",
      "area": "MVP scope",
      "finding": "La Console, policy, vault, backup y executor HTTP son demasiadas piezas para validar seguridad/producto en un primer corte. Recomiendo una operación tipada end-to-end con CLI/UI mínima y MCP, un solo destino y amenaza acotada."
    },
    {
      "severity": "medium",
      "area": "Product validation",
      "finding": "No hay implementación, piloto, entrevistas ni validación económica. El MVP debe probar que el agente ejecuta una acción útil sin recibir el secreto; vender vault genérico desviaría el valor central."
    },
    {
      "severity": "medium",
      "area": "Security model",
      "finding": "Las medidas de aislamiento local y remota están bien planteadas como requisitos, pero no son evidencia de seguridad. Antes de producción faltan decisiones y pruebas de canal local, SSRF, outputs sensibles, recuperación/rotación y límites de proceso."
    },
    {
      "severity": "medium",
      "area": "Architecture",
      "finding": "La arquitectura modular y separación SaaS/local son razonables. No fijar Rust/TS ni KDBX hasta un spike con cifrado, distribución, actualización y recuperación real."
    },
    {
      "severity": "medium",
      "area": "Economics",
      "finding": "La recarga en packs es más coherente que cobro por acción individual. Mantener el unit price y bonus como hipótesis; medir costo por ejecución y no introducir saldo indefinido/autoRefill/afiliados en piloto."
    }
  ],
  "verification": {
    "git_checkout": "absent; directory is a dossier, no .git",
    "implementation": "none per README/SPEC",
    "yaml_parser": "PyYAML unavailable in environment; structural reference inspection was performed but not a full OpenAPI lint",
    "operation_ids": "9 defined, unique"
  },
  "recommendations": [
    "Repair and lint OpenAPI with a real OpenAPI 3.1 validator before treating it as contract.",
    "Model local and SaaS API capabilities as separate profiles/deployments, preventing local tools from advertising wallet/payment endpoints.",
    "Select one concrete initial executor and prove the full flow locally, including policy denial, revocation, redaction and backup restoration.",
    "Keep financial features behind a later gate; run a bounded pilot and measure per-action costs and actual user value.",
    "Record threat model decisions for OS-local authentication and executor network boundary before implementation."
  ]
}
```

> Review output captured from Kanban run metadata. This is a document review, not runtime verification.
