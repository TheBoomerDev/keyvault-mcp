# Keyvault MCP — broker de secretos para agentes

> **Tipo:** potencial proyecto source-available local-first + SaaS posterior (PolyForm Noncommercial 1.0.0; uso comercial negociable).  
> **Estado:** dossier de diseño con revisión de perfiles y decisiones del titular aplicadas (2026-12-25); repo público `TheBoomerDev/keyvault-mcp` con OpenAPI y gate de CI. Sin código todavía.  
> **Actualizado:** 2026-12-25.

## Concepto

Permite que un agente pida ejecutar una acción concreta con una credencial sin recibir por defecto el valor secreto. El motor local o cloud verifica identidad, grants, operación, destino, vigencia y límites. Cuando sea posible, un executor inyecta el secreto en memoria/pipe/SDK y devuelve solo el resultado saneado.

El core funciona sin LLM, cuenta, Clerk, Stripe ni red. MCP es un adapter; un SDK/HTTP API ofrece los mismos casos de uso. La Console humana administra vaults, approvals, policies, agents y auditoría. El SaaS es una capa posterior, separada del modo self-host.

## Primer alcance propuesto

1. Vault cifrado local y backup/recuperación.
2. Identidad de agente y grants mínimos, de un uso o con expiración.
3. Un executor de API HTTP allowlisted; nada de shell arbitrario.
4. MCP stdio con tools que no enumeran ni devuelven plaintext y no aprueban permisos.
5. Console local y OpenAPI 3.1; Scalar renderiza el contrato.
6. SaaS, Clerk, Stripe, wallet, referral y autoRefill se posponen hasta superar piloto local, revisión de seguridad y validación económica/legal.

## Monetización propuesta y límites

El usuario propuso `$0.0001` por acción, welcome bonus `$1`, packs `$1/$5/$10`, saldo sin caducidad, autoRefill y bonus mensual acumulativo de 5 puntos, afiliados en créditos, Clerk y Stripe. El titular aprobó (2026-12-25) mantener `$0.0001` como unidad interna provisional y `$5` como mínimo de tarjeta del piloto; `$1` solo como experimento acotado. El resto (bonus, afiliados, autoRefill) sigue siendo hipótesis.

A ese unit price, `$1` equivale a 10.000 acciones; una referencia publicada por Stripe para tarjetas domésticas de EEUU es 2.9% + `$0.30` por transacción. En ese escenario el pack de `$1` deja `$0.671` antes de costes restantes. Cobrar por acción individual no es viable con fee fijo; se recomienda recargar packs y descontar con ledger idempotente. El autoRefill lo debe aceptar y controlar una persona. Ver [`BUSINESS_ANALYSIS.md`](./docs/BUSINESS_ANALYSIS.md).

## Mapa de documentos

- **API Reference (Scalar, GitHub Pages):** https://theboomerdev.github.io/keyvault-mcp/ — renderiza [`openapi.yaml`](./openapi.yaml) v0.3.0.
- [`INDEX_AGENT.md`](./INDEX_AGENT.md) — navegación condensada para agentes.
- [`SPEC.md`](./SPEC.md) — source of truth de producto y seguridad.
- [`CASOS_DE_USO.md`](./CASOS_DE_USO.md) — flujos de actor.
- [`docs/PRD.md`](./docs/PRD.md) — problemas, usuarios, requisitos y journeys.
- [`docs/ESTRATEGIA_DEEP_DIVE.md`](./docs/ESTRATEGIA_DEEP_DIVE.md) — ideas, filtrado y scope propuesto.
- [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md) — componentes y deployment.
- [`docs/MEMORIA_TECNICA.md`](./docs/MEMORIA_TECNICA.md) — modelo lógico y contratos internos.
- [`docs/SPEC_FUNCIONAL_CORE.md`](./docs/SPEC_FUNCIONAL_CORE.md) — Vault, permisos y broker.
- [`docs/SPEC_FUNCIONAL_CONSOLE.md`](./docs/SPEC_FUNCIONAL_CONSOLE.md) — UI humana y HTTP API.
- [`docs/SPEC_FUNCIONAL_SAAS.md`](./docs/SPEC_FUNCIONAL_SAAS.md) — Clerk, workload, wallet y operación cloud.
- [`docs/HUMAN_INTERFACE.md`](./docs/HUMAN_INTERFACE.md) — flujos, vistas y accesibilidad.
- [`docs/MCP_API_DOCS.md`](./docs/MCP_API_DOCS.md) — tools MCP y Scalar.
- [`openapi.yaml`](./openapi.yaml) — borrador de contrato OpenAPI 3.1, no desplegado.
- [`docs/SECURITY.md`](./docs/SECURITY.md) — amenazas, controles y gates de seguridad.
- [`docs/BUSINESS_ANALYSIS.md`](./docs/BUSINESS_ANALYSIS.md) — hipótesis económicas, fees, riesgos y piloto.
- [`docs/WALLET_ECONOMICS_REVIEW.md`](./docs/WALLET_ECONOMICS_REVIEW.md) — revisión financiera y escenarios calculados.
- [`docs/REVIEW_SYNTHESIS.md`](./docs/REVIEW_SYNTHESIS.md) — síntesis de las cinco revisiones de perfiles.
- [`docs/reviews/`](./docs/reviews/) — outputs preservados del board con procedencia por tarea.
- [`docs/OPEN_SOURCE_STRATEGY.md`](./docs/OPEN_SOURCE_STRATEGY.md) — distribución, licencia y cloud boundary.
- [`docs/AUDIT_CHECKLIST.md`](./docs/AUDIT_CHECKLIST.md) — checklist futuro; controles sin evidencia no se marcan aprobados.
- [`docs/DECISIONS.md`](./docs/DECISIONS.md) — decisiones abiertas y owners.
- [`scripts/check_contract.sh`](./scripts/check_contract.sh) — gate local: Redocly + coherencia mínima; CI en `.github/workflows/docs-ci.yml`.
- [`LICENSE`](./LICENSE) — PolyForm Noncommercial 1.0.0; [`COMMERCIAL-LICENSE.md`](./COMMERCIAL-LICENSE.md) — uso comercial solo con licencia negociada con el titular.
- [`CLA.md`](./CLA.md) — acuerdo de contribuidor (borrador, revisión legal pendiente); [`.github/SECURITY.md`](./.github/SECURITY.md) — política de reporte de seguridad.
- [`llms.txt`](./llms.txt) — índice compacto para agentes/LLMs.

## Coordinación

- Cinco revisiones quedaron registradas en el board `keyvault-mcp`: producto/arquitectura `t_f8f57a80`, finanzas `t_56b87818`, seguridad `t_51804db9`, OpenAPI/MCP `t_d76e6ffb` y UX `t_04d25729`.
- Sus resultados se preservan en [`docs/reviews/`](./docs/reviews/) y se sintetizan en [`docs/REVIEW_SYNTHESIS.md`](./docs/REVIEW_SYNTHESIS.md). El dossier incorporó sus hallazgos; la síntesis no es una auditoría de runtime.
- El perfil BoomerDev respondió además `PING-OK`; la revisión sustantiva está asociada a la tarea de producto/arquitectura, no a ese ping.
- El board conserva las tareas de revisión y síntesis; el cierre de decisiones y verificación se sigue en el supergoal `keyvault-mcp-cierre-20261225` del perfil `bibliotecario`.

## Licencia

**PolyForm Noncommercial 1.0.0** (ver [`LICENSE`](./LICENSE)): uso no comercial (investigación, estudio, proyectos personales, docencia y organismos sin ánimo de lucro) permitido bajo esos términos. **Cualquier uso comercial requiere una licencia separada negociada y por escrito con el titular** ([`COMMERCIAL-LICENSE.md`](./COMMERCIAL-LICENSE.md); contacto `@TheBoomerDev` en GitHub). Contribuciones: DCO (`git commit -s`) + CLA ([`CLA.md`](./CLA.md)). Seguridad: [`SECURITY.md`](./.github/SECURITY.md).

## Límites

El dossier no prueba seguridad, viabilidad de mercado, rentabilidad, compatibilidad de licencia ni conformidad legal. El modo self-host no protege frente a root, malware o procesos comprometidos en el mismo usuario. No migrar secretos reales ni conectar cuentas de cobro hasta superar sus gates.

Verificación (2026-12-25): repo público `TheBoomerDev/keyvault-mcp` (owner `TheBoomerDev`), remoto `origin` y workflow `docs-contract` en verde; verificado por API de GitHub (`gh repo`/`gh api`) y `gh run watch` (runs `51783870931`, `51783946970`, `51784033442`, `51915315147`).
