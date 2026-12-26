# MCP + HTTP API + Scalar

## Neutralidad

MCP es un adapter; core, policies y SDK no dependen de Claude, OpenAI, Gemini, Hermes ni de un modelo. Cualquier cliente compatible con MCP puede invocar las tools; controles de seguridad viven en el servidor y no en instrucciones del prompt.

## Transporte

- MVP local: MCP stdio; stdout reservado al protocolo, diagnósticos por stderr/log seguro.
- Remote SaaS: MCP Streamable HTTP con TLS, workload authentication, rate limiting, límites de sesión y cierre; evitar SSE legacy salvo requisito de compatibilidad.
- El cliente siempre puede usar HTTP API/SDK sin MCP.

## Tools MCP propuestas

| Tool | Acción | Devuelve | Hint |
|---|---|---|---|
| `credential_catalog` | Lista referencias visibles y metadatos permitidos | `credential_id`, alias, tipo, labels filtrados | read-only |
| `request_execution` | Solicita ejecutar una operación tipada con grant | `request_id`, estado, resultado saneado | no read-only |
| `execution_status` | Consulta estado de petición propia | estado y resultado saneado | read-only |
| `request_approval` | Crea una solicitud para humano | id y expiración | no aprueba |
| `agent_identity` | Devuelve identidad/scopes del agente actual | id, workspace, scopes no secretos | read-only |

Estas cinco tools son el alcance del piloto local. `wallet_balance` es una opción de solo lectura para SaaS posterior; no hay `wallet_usage` ni herramientas de compra, recarga, aprobación o cambio de titularidad. La lista de credenciales se filtra antes de devolver resultados. Ninguna tool acepta secreto plaintext, `tenant_id` autoritativo ni shell arbitraria.

## Request de ejecución

```json
{
  "credential_id": "cred_opaque",
  "operation": {"kind": "http_request", "method": "POST", "path": "/v1/jobs", "body": {"name": "job"}},
  "purpose": "create a staging job"
}
```

El header `Idempotency-Key` (requerido, 16-128 caracteres) es el mecanismo de idempotencia; el body del execution no lleva `idempotency_key`. El servidor valida actor, tenant, grant, destino, método/endpoint, payload, expiración y límites. En modo SaaS también valida saldo/reserva antes de ejecutar. No confiar en `purpose` como autorización. El executor añade el secreto al conector seguro, no al resultado MCP.

## HTTP/OpenAPI 3.1

Rutas candidatas del contrato HTTP:
- `GET /v1/agents/me` y `GET /v1/credentials` — identidad y referencias visibles; la lista ya filtra a lo visible por política, sin parámetro `visible_to_me`.
- `POST /v1/executions`, `GET /v1/executions/{executionId}` — ejecutar una operación tipada y leer estado.
- `POST /v1/approvals`, `GET /v1/approvals/{approvalId}` — pedir revisión y leer solo el estado propio; la decisión approve/deny se expone en Human Console como `POST /v1/human/approvals/{approvalId}/decision` (`HumanSession` + step-up), nunca como tool MCP.
- `POST /v1/agents/invitations`, `POST /v1/agents/enroll` — SaaS-only: invitación humana one-time y canje por identidad `unclaimed` (scope `agent:self`), con `x-keyvault-deployment: saas-only` y server SaaS.
- `POST /v1/agents/claims`, `POST /v1/agents/claims/redeem` — SaaS-only, nunca habilitadas por el servidor local; marcadas en `openapi.yaml` con `x-keyvault-deployment: saas-only` y server SaaS.
- `GET /v1/wallet` — SaaS-only; marcada con `x-keyvault-deployment: saas-only` y server SaaS. Compras y autoRefill permanecen human-only; no hay tool MCP de compra.

Bootstrap (D-20, decidido 2026-12-25): no hay alta anónima. Un humano autenticado emite una invitación one-time (`POST /v1/agents/invitations`); el operador la canjea en `POST /v1/agents/enroll` (único endpoint sin auth, token en body) y obtiene una identidad `unclaimed` con scope `agent:self`, sin grants ni saldo. `POST /v1/agents/claims` crea el challenge one-time; `POST /v1/agents/claims/redeem` lo canjea con `claim_id` en JSON y sesión humana del mismo workspace. La matriz de permisos por estado está en `docs/SPEC_FUNCIONAL_SAAS.md` §S2 y en `x-keyvault-allowed-states` del OpenAPI. No se acepta claim code en path.

Spec usa bearer workload/human tokens diferenciados, scoping e idempotency headers. Respuestas de error normalizadas y sin IDs cross-tenant. Versionado `/v1`, paginación con límite, trace id que no incluya datos sensibles.

## Scalar y estado del contrato

Una sola fuente: `openapi.yaml`, revisado junto con API; Scalar debe renderizar ese archivo. Los endpoints comunes admiten server local y SaaS placeholder; cada path solo cloud fija su `servers` y lleva `x-keyvault-deployment: saas-only`. Esas rutas no existen en self-host. Redocly valida el contrato (`npx @redocly/cli lint openapi.yaml`) sin warnings; `info.license` es PolyForm Noncommercial 1.0.0 (SPDX `PolyForm-Noncommercial-1.0.0`; D-07, 2026-12-25). El gate vive en `scripts/check_contract.sh` y `.github/workflows/docs-ci.yml`. Scalar se publica en GitHub Pages: https://theboomerdev.github.io/keyvault-mcp/ (workflow `pages.yml`; sirve `site/index.html` + el mismo `openapi.yaml`). No hay implementación ejecutable ni backend desplegado.

## Aprobación humana

MCP no puede elevar permisos. El agente crea la solicitud y devuelve un enlace deep link opaco, con expiración; la persona autenticada confirma en consola. Verificación step-up (passkey/reauth) para grants amplios, export, rotación o acciones sensibles. El claim de SaaS no concede grants, saldo ni acceso a secretos; el bootstrap sigue el flujo de invitación D-20.
