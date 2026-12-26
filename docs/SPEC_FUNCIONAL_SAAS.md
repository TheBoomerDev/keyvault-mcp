# SPEC_FUNCIONAL_SAAS — identidad, wallet y operación gestionada

## Estado y alcance

Dossier only, no implementation and no live billing. Esta unidad viene después de probar el core local. Stripe recibe compras, no guarda el inventario de secretos; el ledger propio es fuente de verdad del balance de acciones. Open question legal sobre créditos sin fecha de caducidad.

## S1. Persona y workspace

- Clerk autentica a personas.
- Backend valida issuer, audience y JWKS/configuración del entorno; no confiar en client UI o email como tenant boundary.
- Roles: owner, admin de seguridad, operator y billing manager (separación mínima propuesta).
- **Aceptación:** petición sin workspace/actor autenticado se deniega; un usuario de otro workspace no puede inferir recursos.

## S2. Workload identity, enrollment y claim

**Bootstrap (D-20, decidido 2026-12-25).** No hay alta anónima ni creación autónoma de identidades.

- **Invitación humana one-time.** Un `owner`/`admin` autenticado (Clerk) crea la invitación en la Console: `POST /v1/agents/invitations` (`HumanSession`) → `enrollment_token` opaco mostrado una vez (se guarda hash), un solo uso, TTL por defecto 900 s (máximo 86400), revocable, con rate limit por humano y workspace. Ligada al workspace que la emitió.
- **Enrollment.** El operador del agente canjea la invitación en `POST /v1/agents/enroll` (único endpoint sin auth; token en el body, nunca en URL): crea `AgentIdentity` en estado `unclaimed`, ligada al workspace de la invitación, con scope `agent:self` y `workload_token` mostrado una vez. Token expirado, ya usado o revocado → `409` sin mutación.
- **Claim.** El agente `unclaimed` puede crear un challenge one-time (`POST /v1/agents/claims`). Una persona con `HumanSession` del mismo workspace lo redime en `POST /v1/agents/claims/redeem` con `claim_id` en JSON; la identidad pasa a `claimed`. El claim no crea grants, no añade saldo y no concede acceso a secretos; la auditoría registra actor y cambio.
- **Challenge.** Un solo uso, breve y revocable; no es token de acceso. Transferir titularidad invalida challenges pendientes y no revela secretos ni créditos.

### Matriz de permisos por estado (SaaS)

| Operación | `unclaimed` | `claimed` | `suspended`/`revoked` |
|---|---|---|---|
| `GET /v1/agents/me` | sí | sí | no (token rechazado) |
| `POST /v1/agents/claims` | sí | no | no |
| `GET /v1/credentials` | no | sí, filtrado por policy | no |
| `POST /v1/executions`, `GET /v1/executions/{executionId}` | no | sí, con grant válido | no |
| `POST /v1/approvals`, `GET /v1/approvals/{approvalId}` | no | sí, con grant válido | no |
| `GET /v1/wallet` | no | sí (SaaS) | no |
| Grants, bonus o wallet pre-claim | no | — | no |

- Sin saldo ni wallet promotora antes del claim; el claim no dispara compra ni autoRefill.
- **Aceptación:** replay, expirado, revocado o cross-workspace falla sin mutación; `unclaimed` no obtiene catálogo, ejecución, approvals ni wallet; `suspended`/`revoked` invalidan tokens de inmediato.

## S3. Wallet ledger

- Guardar ledger append-only: purchase credit, welcome/referral promotional credit, reservation, debit, release/refund, expiry/adjustment con actor/reason/reference/idem key.
- Unidades enteras; cada modificación en transacción idempotente. Separar paid/promotional grants y cuotas.
- Balance = suma de eventos reconciliados; cache reconstruible del ledger.
- **Aceptación:** replay/concurrencia no duplica; debit no lleva el saldo por debajo del límite en transacción concurrente.

## S4. Checkout pack

- Persona autenticada elige pack, revisa moneda, créditos/units, pago y bonus; redirige a Stripe Checkout.
- Webhook firmado reconcilia modo, producto/price, amount, currency, customer y estado; acredita una vez.
- UI redirect no acredita y la tool MCP no crea checkout.
- **Aceptación:** tests Stripe test mode con success, failure, replay y refund; balance igual al ledger tras cada caso.

## S5. AutoRefill

- Opt-in humano, threshold, pack, medio permitido, cap mensual, periodo, recordatorio y cancelación.
- No lo enciende el agente. Fallo de pago no deja estado ambiguity ni acumula retries sin límite.
- **Aceptación:** límite no supera cap; cancelación se respeta; cobro duplicado no duplica crédito y recibe notificación.

## S6. Referral y bienvenida (posterior)

- Claim/registro no obtiene bonos sin regla de elegibilidad.
- Evitar self-referral, múltiples cuentas/dispositivos, loops y abuso de identidad.
- Bonus promo es bucket separado y ajustable; términos públicos indican elegibilidad y corrección por fraude.
- **Aceptación:** caso de fraude detectado no puede mover créditos a cash ni eludir límite de elegibilidad.

## S7. SaaS tenant isolation

- Vault/keyset propio por tenant; envelope encryption vía KMS; scope/tenant se resuelve en servidor.
- Metering de acciones y secrets son sistemas separados. Personal soporte no consulta plaintext en operaciones normales.
- **Aceptación:** matriz de negative requests cross-tenant para get/list/create/revoke/execution/audit/wallet.

## Desactivación y salida

Definir export/recovery/borrado, soporte, saldo pagado restante, disputas/refunds, webhook retention y cierre de workspace antes de primera beta. No autodestruir datos/cobros al borrar la cuenta.
