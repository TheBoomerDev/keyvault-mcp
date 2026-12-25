# INDEX_AGENT — Keyvault MCP

## Mental model
Un secret broker con frontera humana de policy. Agentes solicitan operaciones con referencias opacas; el servidor comprueba identidad, policy y grant, y un executor utiliza el valor dentro del límite de custodia. El secreto nunca vuelve por defecto al agente. Core no depende de modelo ni vendor.

## Sources of truth
- `SPEC.md` — alcance y contrato del producto.
- `docs/ESTRATEGIA_DEEP_DIVE.md` — filtrado de features y scope elegido.
- `docs/SPEC_FUNCIONAL_CORE.md` — primer kit local.
- `docs/SPEC_FUNCIONAL_CONSOLE.md` — superficie humana/API.
- `docs/SPEC_FUNCIONAL_SAAS.md` — ampliación SaaS posterior.
- `docs/SECURITY.md` — amenazas y gates.
- `docs/MCP_API_DOCS.md` + `openapi.yaml` — adapter MCP y contrato HTTP.
- `docs/BUSINESS_ANALYSIS.md` + `docs/WALLET_ECONOMICS_REVIEW.md` — hipótesis y revisión financiera.
- `docs/REVIEW_SYNTHESIS.md` + `docs/reviews/` — findings de producto, finanzas, seguridad, API y UX.
- `docs/DECISIONS.md` — decisiones abiertas y owners.

## Boundaries
- Core local: offline y sin cuenta, LLM, Clerk, Stripe ni telemetría obligatoria.
- SaaS y self-host: despliegues separados.
- MCP: no revela plaintext, no aprueba, no cambia ACLs, no compra/recarga.
- Clerk identifica personas. Workload identity de agente es diferente.
- Stripe confirma pago; ledger interno append-only guarda el balance.
- Cero código implementado; OpenAPI es borrador de diseño.

## Scope
Local vault + grants + un executor HTTP allowlisted + MCP stdio + CLI/local Console mínima + OpenAPI/Scalar docs. SaaS wallet, autoRefill y bonus llegan después del piloto local y los gates legales/financieros/seguridad. Bootstrap de agentes decidido en D-20: invitación humana one-time → `unclaimed` (scope `agent:self`) → claim humano. MVP v0.1 acotado a un flujo vertical (SPEC §1.1). Referral y fidelidad sin cap quedan fuera de beta.

## Primera verificación
Vault de laboratorio con canary secret; un solo destino staging. Completar ejecución tipada y demostrar que ningún output/log/audit contiene el canary. Ver `CASOS_DE_USO.md` para el inventario de flujos y `docs/AUDIT_CHECKLIST.md` para gates de release.
