# ESTRATEGIA_DEEP_DIVE — Keyvault MCP

## 1. Brainstorming sin filtro

1. Vault cifrado local con alias y metadatos minimizados.
2. MCP stdio con request/approval/execution sin `get_secret`.
3. Human Console con vista de grants y approvals.
4. Executor plugins para HTTP/API/CLI por adapters allowlisted.
5. Identidades por agente y grants de un uso o con vigencia corta.
6. Auditoría local append-only con redacción de datos sensibles.
7. SDK HTTP/CLI para agentes no-MCP, CI y aplicaciones.
8. SaaS con Clerk, claves por tenant, workload identity y approvals remotas.
9. Wallet prepago, uso por operación, recarga y antifraude.
10. Biblioteca de policies, rotación y health/expiry alerts.
11. Import/export KDBX y bridges con secret managers externos.
12. Partner/referral y claim flow para agentes autónomos.

## 2. Seis sombreros

- **Blanco (hechos):** no hay repo de producto ni experimento validado. La propuesta incluye OSS local, MCP, UI, OpenAPI/Scalar y wallet SaaS. El coste fijo del pago hace que tickets pequeños tengan margen peor.
- **Rojo (intuición):** “el agente usa la credencial sin verla” es el mensaje diferenciador más comprensible. El billing puede confundir si se mezcla con acceso seguro.
- **Negro (riesgos):** inyección mal diseñada, shell/SSRF, filtraciones por procesos/logs, grants demasiado amplios, onboarding de agentes abusable, créditos sin caducidad y afiliados fraudulentos.
- **Amarillo (beneficios):** permiso revocable por operación puede resultar más auditable que API keys duraderas; un core offline diferencia frente a vaults SaaS.
- **Verde (alternativas):** comenzar como sidecar sobre vault local existente; limitar MVP a un destino HTTP tipado; ofrecer SDK común y MCP como adapter; vender solo servicio gestionado.
- **Azul (proceso):** separar protocolo/policy/ejecutor de UI y billing; probar una operación real end-to-end con secret canary; billing solo después de validación técnica y comercial.

## 3. Pensamiento lateral y objeciones

- Si el requisito real es “no mostrar el secreto al modelo”, usar inyección en un proceso host-local y no un MCP que entregue value. El cliente MCP puede ser cualquier agente.
- Si el agente comparte la máquina y el usuario no confía en él, el aislamiento de proceso importa más que encriptar un archivo. Vault cifrado desbloqueado no resuelve malware bajo el mismo usuario.
- Si la operación no tiene un executor integrado, el sistema puede convertirse en otro almacén de credenciales que vuelve a exponerlas. El MVP necesita un destino/operación funcional de referencia.
- Si $0.0001 es demasiado pequeño para comunicar/cobrar, el ledger puede contar unidades y facturar bundles de acciones a precio mayor, sin Stripe por uso individual.

## 4. Features candidatas

| Capa | Feature | Diferencial | Monetización | Decisión |
|---|---|---|---|---|
| Vault | Cifrado local, backup y recuperación | Offline y propiedad local | OSS; servicio de backup opcional | **In MVP** |
| Agent Control | workload identity y grant mínimo | Revocar, limitar uso/destino | SaaS admin | **In MVP** |
| Broker | operación tipada + inyección | El agente no recibe el valor | SaaS ejecución | **In MVP** |
| MCP | stdio agnóstico | Portabilidad de cliente/modelo | Descubrimiento del producto | **In MVP** |
| Console | alta, grants, approval, revoke, audit | Humano entiende la petición | SaaS colaboración | **In MVP reducido** |
| API/SDK | HTTP API y SDK | No obliga a MCP | SaaS | **In MVP contract; impl later** |
| OpenAPI/Scalar | contrato público y referencia | Integración reproducible | Adquisición | **In MVP docs** |
| Billing | wallet ledger y packs | Prepago por acción | SaaS | **After local pilot** |
| Referral | créditos por invitación | Distribución viral | Crecimiento | **Backburner** |
| Fidelidad | bonus +5pp mensual | Retención | Retención | **Backburner; no congelar** |
| Integrations | todos los proveedores/CLIs | Cobertura | Diferenciación | **Backburner; 1 adapter primero** |
| Rotación | rotar credenciales automáticamente | Reduce exposición | SaaS tier | **Backburner** |
| KDBX import | reutilizar vault existente | Migración | OSS adoption | **Backburner** |
| Agent claim | agente precreado reclamado por humano | Human ownership | Activación | **SaaS beta; no MVP local** |

## 5. Segunda reducción por activo/dato

- **Credential vault** (vault + cipher + backup): una bóveda cifrada, metadatos allowlisted, alta, revocación.
- **Agent access** (identity + grants + approvals + audit): policy engine y evidencia de decisión.
- **Execution broker** (typed operation + destination + executor): un adapter de API HTTP de staging; evitar shell arbitrario.
- **Console & API** (human actions + OpenAPI): surface humana mínima y API neutral; MCP delega a estos casos de uso.
- **SaaS billing** (wallet + Stripe + referral): cuenta/ledger separado; después del piloto local y del análisis legal/fees.

## 6. Scope seleccionado y congelado para la propuesta

### El Kit local

Cifrar, desbloquear, crear/revocar credenciales, crear identidad de agente, grant temporal y audit. Un comando/operación tipada de referencia. Funciona offline y sin LLM, Clerk, Stripe ni cuenta.

### El Broker

Core policy + executor para operación HTTP allowlisted + adapter MCP stdio. Ninguna tool revela plaintext. HTTP API puede habilitar los mismos use cases. MCP se añade como adapter fino.

### La Console

Primera versión con credenciales enmascaradas, Agents, approval/reject, policies simplificadas, audit y recovery/backup. SaaS Console y wallet quedan posteriores. UI local no se abre en LAN por defecto.

### El SaaS

Definido en esta propuesta, no en la primera implementación. Clerk humano; identidad de agente propia; aislamiento/KMS; wallet ledger y Stripe packs; claim y autoRefill consentidos. Afiliados/bonus no entran en beta inicial.

### Backburner

Múltiples backends, varios adapters, auto-rotación, autollenado, referrals, bonus sin límite, pagos por acción individual, multi-región, compliance badges y acceso de soporte a plaintext.

## 7. Próxima verificación

Piloto local con datos ficticios y un destino de staging controlado. Retener el scope solo si el broker completa la operación sin emitir el valor secreto en ninguna salida observada. Tras eso, validar con 5–10 usuarios y una revisión financiera/legal el paquete de cobro. No se declara viable ni se abre SaaS hasta superar esos gates.
