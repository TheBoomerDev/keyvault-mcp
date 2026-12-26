# Keyvault MCP — Spec (source of truth)

**Estado:** propuesta documental revisada por perfiles; sin implementación. Los hallazgos y límites de evidencia están en `docs/REVIEW_SYNTHESIS.md`.  
**Versión:** 0.3.0 · **Fecha:** 2026-12-25 · **Implementación:** ninguna.

## 1. Objetivo

Permitir que una persona y sus agentes gestionen credenciales con permisos mínimos, auditoría y custodia explícita. El core debe funcionar localmente sin LLM, cuenta, Stripe ni Clerk. MCP es una interfaz de integración; el producto y el motor de políticas no dependen de MCP ni de un proveedor/modelo.

## 1.1 Alcance congelado del MVP v0.1 (decisión del titular, 2026-12-25)

Un solo flujo vertical, verificable de punta a punta: `un secreto → un grant de un uso → una operación HTTP tipada allowlisted → resultado saneado`, con denegación, expiración y revocación comprobables.

- **Incluido:** un vault local, policy default-deny, grants, 1 executor HTTP tipado, MCP stdio con las 5 tools del piloto, CLI y Console mínima (aprobar/denegar, ver auditoría), OpenAPI/Scalar.
- **Fuera de v0.1:** backup UI/recovery automatizado, rotación automática, adaptadores OAuth amplios, shell, wallet/billing, claims/enrollment SaaS, referral, bonus y multi-tenant cloud. Cada uno entra en su fase con sus gates.

## 2. Productos y límites

1. **Core self-hosted:** bóveda cifrada, CLI, servicio local, políticas, auditoría y MCP stdio. Gratis, sin cuenta ni telemetría obligatoria.
2. **Console self-hosted opcional:** UI humana local y API local, accesibles solo por loopback o socket Unix por defecto.
3. **SaaS gestionado:** API, UI, identidad Clerk, Stripe y wallet. Debe ser un despliegue/superficie separado del core self-hosted.
4. **Bridge MCP remoto opcional:** conecta agentes a SaaS con identidad de workload de corta duración y alcance limitado; nunca acepta claves maestras ni contraseñas de vault como parámetros de tools.

## 3. Modelo de seguridad

- El agente no enumera valores secretos ni los recibe por defecto. Ve alias, metadatos permitidos y resultado de autorización.
- Operación preferida: ejecutar un proceso/comando local con el secreto inyectado en memoria o por pipe/socket protegido; ocultar el valor de argv, logs, errores, environment dumps y respuestas MCP.
- `reveal` directo no existe en el MVP. Si se incorpora después, exige sesión humana interactiva, autorización explícita y auditoría; nunca se habilita mediante la misma credencial del agente.
- Aprobación humana se realiza fuera de MCP, en UI/CLI de confianza. Una herramienta MCP no puede aprobar su propia petición ni modificar políticas de autorización.
- Policy default-deny: sujeto, credencial, operación, destino, vigencia y límites deben coincidir. Entitlements del SaaS son independientes de ACL de secretos.
- Escrituras y wallet son idempotentes, ledger append-only y con claves de idempotencia.

## 4. Entidades

`User`, `Workspace`, `Vault`, `Credential`, `AgentIdentity`, `Grant`, `ApprovalRequest`, `Execution`, `AuditEvent`, `Wallet`, `LedgerEntry`, `Purchase`, `Referral`, `AutoRefillAgreement`.

Una credencial tiene `id`, `workspace_id`, `provider/type`, `label`, `ciphertext`, `key_version`, `metadata_allowlist`, `created_at`, `rotated_at`, `revoked_at`; no se indexa ni devuelve el plaintext. Grants acotan `agent_id`, `credential_id`, `actions`, `target_policy`, `expires_at`, `max_uses` y estado. Cada tenant y cada vault tiene una clave de datos distinta.

## 5. Wallet y precios — hipótesis SaaS, fuera del piloto local

- Unidad interna `$0.0001` por acción facturable (D-09, decidida 2026-12-25 como hipótesis de trabajo): no es precio público ni cargo Stripe unitario. El ledger usaría enteros; no se ha demostrado margen ni coste por operación.
- Packs `$1/$5/$10`, equivalentes a 10.000/50.000/100.000 acciones nominales. `$5` es el mínimo de tarjeta del piloto (D-10, decidido 2026-12-25); el pack de `$1` queda solo para un experimento acotado o un método de pago de menor coste.
- No cobrar denegaciones, validaciones fallidas, lectura de metadatos ni reintentos idempotentes. Definir la unidad de acción antes de cobrar.
- Saldo pagado, promocional y pendiente se separan en el ledger. Las reglas de caducidad, reembolso, cierre y jurisdicción siguen abiertas.
- AutoRefill exige consentimiento humano, umbral, límite por ciclo, avisos y cancelación simple. No se activa ni modifica por MCP.
- El bonus acumulativo de 5 puntos porcentuales mensuales, afiliados y bienvenida de `$1` siguen sin aprobar; el diseño debe fijar topes y controles antifraude antes de beta.
- Claim y wallet pertenecen solo a SaaS. Antes del claim humano, un agente `unclaimed` solo puede leer su identidad y pedir un claim challenge; no tiene credenciales, grants, wallet ni operaciones pagadas. Bootstrap D-20 (decidido 2026-12-25): invitación humana one-time → enrollment → `unclaimed` con scope `agent:self` → claim humano → `claimed`. Matriz en `docs/SPEC_FUNCIONAL_SAAS.md` §S2.
- Sin saldo: denegar la operación facturable y ofrecer una notificación/enlace opaco para la persona. No exponer al agente datos de pago ni habilitar compra, recarga o cambio de titularidad por MCP.

## 6. API y MCP

Contrato detallado en `docs/MCP_API_DOCS.md`. OpenAPI 3.1 es la fuente del Scalar; los paths de SaaS quedan marcados y apuntan a un host reservado de ejemplo, no desplegado. Tools del piloto local: `credential_catalog` (metadatos permitidos), `request_execution`, `execution_status`, `request_approval` (crear solicitud, no aprobar) y `agent_identity`. `wallet_balance` solo existe como tool SaaS posterior y nunca compra ni recarga.

Prohibido en MVP: `get_secret`, `list_all_secret_values`, cambiar ACL/policies por agente, aprobar solicitudes, transferir fondos, comprar créditos, activar autoRefill o cambiar propietario por MCP.

## 7. Aislamiento

- Self-host: proceso sin privilegios, usuario dedicado, umask 077, permisos restrictivos, socket local autenticado, bind loopback, CSRF/origin protection en UI, no abrir puertos LAN por defecto, sandbox/allowlist de ejecutables y destinos.
- SaaS: aislamiento lógico por tenant + RLS donde aplique + autorización en backend; claves envelope por tenant/vault vía KMS; separar credenciales, logs, billing y soporte; sin acceso plaintext para soporte.
- Nunca guardar credenciales en tablas de billing ni en Clerk/Stripe metadata.
- Clerk gestiona identidad humana. Workload identities propias, con rotación y revocación, identifican agentes. Clerk user token no sustituye el grant de credencial.
- Bootstrap de identidad decidido en D-20: invitación humana one-time, sin alta anónima ni grants/saldo pre-claim. Claim y wallet son SaaS-only; `unclaimed` no recibe grants de workspace, secretos ni operaciones pagadas.
- OpenAPI puede listar rutas SaaS en el mismo archivo solo si cada path SaaS fija explícitamente el server cloud; no se publican como endpoints locales.

## 8. Arquitectura candidata

Monorepo con core/SDK/API, adaptadores MCP stdio y HTTP, UI humana y servicio SaaS separados por paquete y despliegue. TypeScript/Node es candidato para UI/API/MCP; core de bóveda podría usar Rust o libsodium-compatible. No congelar stack hasta prototipo de cifrado, distribución, supply chain y operación local. El KDBX puede ser formato de import/export o backend opcional; no asumir que es la única base segura.

## 9. Licencia y monetización

Licencia decidida (D-07/D-21, 2026-12-25): PolyForm Noncommercial 1.0.0 (source-available) para core/runtime/MCP/console local/API/integrations; uso no comercial permitido. Cualquier uso comercial requiere una licencia separada negociada y por escrito con el titular (`@TheBoomerDev` en GitHub; `COMMERCIAL-LICENSE.md`). `cloud-control-plane` es un despliegue separado. Queda revisión legal y de provenance antes del primer release público; evitar relicenciar contribuciones sin derechos. SaaS cobra por uso de acciones y servicios gestionados; verificar costes de Stripe, soporte, almacenamiento, KMS, tráfico, devoluciones, fraude e impuestos antes de fijar precio definitivo.

## 10. Criterios de validación del piloto

- Un vault local de prueba cifra y descifra; plaintext nunca aparece en logs, argv, DB no cifrada, errores o respuestas de herramientas.
- Política deniega por defecto y grants expiran/revocan correctamente.
- MCP responde con cliente independiente de Hermes y sin modelo; contrato de tools no revela valores.
- Una acción local protegida funciona sin red; servicio no escucha en interfaz pública por defecto.
- OpenAPI valida; Scalar se sirve desde el mismo contrato. Las rutas SaaS no aparecen como endpoints locales.
- Solo después del piloto local: ledger wallet exacto ante retries y webhooks repetidos; packs y bonus reconciliados en Stripe test.
- Revisión de seguridad externa antes de beta pública; se documentan límites y recuperación de backups.

## 11. No objetivos del MVP

Gestor de passwords general con autollenado de navegador; compartir secretos por enlaces; OAuth universal con todos los proveedores; ejecutar shell arbitrario; rotación automática de cualquier proveedor; billing de acciones CRUD sin idempotencia; custody central sin opción self-host; afirmar aislamiento SaaS a partir de profile/config solamente.

## 12. Decisiones abiertas

Consultar `docs/DECISIONS.md`. A 2026-12-25 están decididas D-02 (MVP acotado), D-07 (PolyForm Noncommercial 1.0.0; licencia comercial negociable D-21), D-09/D-10 (unidad y pack de piloto) y D-20 (bootstrap). Ninguna decisión autoriza despliegue, cobro real, publicación de repositorio, compra de dominio ni migración de secretos reales.
