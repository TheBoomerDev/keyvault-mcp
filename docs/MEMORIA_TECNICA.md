# MEMORIA_TECNICA — Keyvault MCP

## Límites de componentes

| Componente | Trust boundary | Estado/datos | Interfaz |
|---|---|---|---|
| `vault-core` | proceso local confiable | ciphertext, wrapped keys, key version | vault interface |
| `policy-engine` | servidor local/SaaS | agent, credential reference, grant, decision | typed service |
| `executor` | contexto de ejecución privilegiado mínimo | secreto transitorio; resultado allowlisted | adapter per target |
| `mcp-stdio` | cliente MCP potencialmente hostil | alias/request/receipt seguro | MCP stdio |
| `console-local` | sesión humana local | secret entry/approval/policy | local API/socket |
| `http-api` | trust boundary SaaS | auth/session, workload identity | OpenAPI 3.1 |
| `audit` | append-only lógico | actor/policy/result ID sin plaintext | event storage |
| `wallet` | sistema económico separado | units, reservation, debit, payment refs | internal service |
| `stripe-adapter` | vendor/payment boundary | checkout, event IDs, references | Stripe API/webhooks |

## Entidades lógicas

`Credential`: `credential_id`, `vault_id`, alias, kind, ciphertext, wrapped-key version, labels allowlisted, timestamps/state.

`AgentIdentity`: opaque ID, tenant/workspace reference, owner link optional, public key/token binding, scopes, status, timestamps.

`Grant`: ID, subject, credential, action set, destination allowlist, expiry, usage cap, state. It holds no secret.

`ApprovalRequest`: request ID, execution summary, expiry, human decision, step-up proof reference; no plaintext.

`Execution`: idempotency key, actor, credential reference, operation type, target, policy decision, sanitized result ref, cost units; no request secret.

`AuditEvent`: event ID, event type, actor ID, target opaque ID, policy outcome, timestamp, correlation IDs, redacted reason. Integrity chain is a future enhancement, not guarantee against host root.

`WalletLedger`: immutable `entry_id`, owner, unit delta integer, bucket, event type, payment/referral reference, idempotency key, timestamp, prior balance optional. Never use float or mutation overwrite.

## Primary indexes/constraints to validate in implementation

- unique `(workspace_id, agent_id)` and unique workload key fingerprint.
- unique `(tenant_id, idempotency_key, operation_kind)` for requests/reservations.
- unique Stripe `event.id` and unique purchase reference before credit.
- compound indexes `(workspace_id, status, created_at)` for approvals and audit.
- lookup by credential ID always includes vault/tenant authorization predicate.
- atomic constraint for grant remaining uses and wallet available units.

## Process contracts

1. `request_execution`: authenticate workload → resolve server-side tenant → validate request → resolve credential ref → check grant and destination → reserve usage/wallet if SaaS → ask human or execute → commit/release reservation → emit sanitized receipt/event.
2. If the executor succeeds but ledger commit fails, operation replay protection must preserve effect and reconcile status; do not blindly repeat the external action.
3. `request_approval`: persist request and notify UI; it cannot change grant directly.
4. Human approval: authenticated session + step-up + decision; revalidate actual request/grant before execution. Approval is one-use and time-bound.
5. Stripe webhook: verify raw body signature → dedupe event → fetch/reconcile Checkout/Payment state → write one ledger credit → record webhook outcome.

## Encryption and key custody

- AEAD for secret value and sensitive metadata; per-vault/per-tenant DEK, wrapped under OS-keystore/KMS key.
- Passphrase derives/unlocks key through selected KDF; product-level key recovery requires explicit user choice and failure explanation.
- Avoid custom crypto; algorithms/parameters are a security review gate.
- Cloud support operators cannot use KMS decrypt by default; break-glass action auditable and narrowly scoped.

## Observability

Permitted: request ID, actor ID, tool/operation kind, decision reason code, latency, limits, payment reference, retry count. Prohibited: plaintext credentials, authorization headers, full request bodies with secrets, vault passphrase, workload bearer, payment method PAN/CVC. Redaction uses schema-aware allowlists, not only regex.

## Candidate implementation sequence

1. Threat model + library/platform decision and encrypted fixture.
2. Local core/CLI/policy and executor sandbox.
3. MCP stdio adapter and second-client smoke.
4. Console/API + OpenAPI/Scalar.
5. Package/sign/recovery/security audit.
6. SaaS isolation/Clerk/workload/ledger in Stripe test mode.
7. Usage-priced beta after legal/finance and reliability gates.

No entity is a finalized DB schema. SQLite/Postgres and crypto/runtime choices await architecture review.
