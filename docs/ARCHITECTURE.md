# Arquitectura — Keyvault MCP

## Principio

**El agente no es el custodio ni el autorizador.** Los agentes usan referencias opacas y piden operaciones a un broker. El usuario decide políticas; el executor controla el uso efectivo; MCP/API solo transportan solicitudes.

## Modos de despliegue

### Local self-host

```text
MCP client ──stdio──> MCP adapter ──> policy engine ──> local vault
                                      │                 │
                                      └──> executor <───┘
                                           │ secreto en memoria/pipe
                                           └──> destino permitido
Human UI/CLI ──socket Unix / loopback──> policy + audit
```

Un único usuario/dispositivo por defecto. Sin listener público, telemetría ni dependencia cloud. La UI web local debe validar Host/Origin/CSRF y usar sesión local; el socket Unix es preferible en Linux/macOS. Windows requiere named pipe/ACL equivalentes.

### SaaS

```text
Human UI ─ Clerk ─┐
Agent SDK/MCP ─ workload identity ─ API gateway ─ AuthZ/Policy ─ tenant services
                                                     ├─ KMS envelope encryption ─ vault store
                                                     ├─ immutable audit store
                                                     └─ wallet ledger ─ Stripe webhooks
```

La SaaS puede tener bridge MCP remoto Streamable HTTP, pero no comparte claves maestras entre tenants. AuthN autentica; policy AuthZ decide. Cada tool exige tenant, subject, scope, idempotency key y destino. La capa de negocio cobra una operación una sola vez. Las rutas cloud deben usar el servidor SaaS explícito del OpenAPI; el piloto local no implementa wallet ni claim.

## Módulos

- `core`: tipos, permisos, vault interface, criptografía y política; no conoce MCP, Clerk ni Stripe.
- `vault`: cifrado, KDF, key wrapping, rotación y backup; interfaces para backends.
- `executor`: adaptadores de destino (HTTP API/SDK), inyección protegida y redacción de secretos.
- `mcp-stdio`: adapter local; stdout reservado al protocolo.
- `mcp-http`: adapter opcional; TLS, auth workload, límites y rate limiting.
- `api`: OpenAPI 3.1; auth adapters y use cases.
- `console`: flujo humano, approvals y observabilidad segura.
- `billing`: wallet y Stripe; separada de vault.

## Cifrado y almacenamiento

En reposo, envelope encryption: DEK por vault/tenant, KEK local derivada/guardada en OS keystore o KMS; versionado de claves, nonce seguro y autenticación AEAD. Passphrase con KDF resistente calibrada por plataforma. Nada de clave maestra en config, command line, URL o MCP. Backups cifrados y restauración probada. Algoritmos concretos y parámetros se validan en threat review, no se inventan en esta fase.

## Ejecución segura

- No ejecutar comando arbitrario aportado por el modelo.
- Tool acepta operación tipada; adapter construye petición desde plantilla confiable y campos validados.
- Restricción de destino: hostname/servicio y método/paths permitidos, protección SSRF y resolución DNS validada.
- Secreto se obtiene justo antes del uso y se elimina de buffers cuando sea posible; no es una garantía contra dumps del SO.
- Evitar env vars si proceso/hijos pueden volcar `/proc`/entorno; preferir pipe/socket/SDK in-process.
- Redacción en errores, logs, tracing, crash reports, métricas y dumps.
- Procesos con usuario/permisos mínimos, sandbox cuando el SO lo permita, límites de CPU/memoria/tiempo/red.

## Identidad y aislamiento SaaS

- Clerk para persona; workload identity criptográfica para agente. La persona reclama identidad con challenge one-time y autoriza grants.
- Tenant id viene del contexto autenticado del servidor; nunca confiar en un `tenant_id` aportado por request.
- Chequeo de tenant al nivel de repositorio y al nivel de cada operación; denegación si falta contexto.
- KMS/keyset separado por tenant; rotación y revocación; logs sin plaintext.
- Entornos dev/staging/prod y cuentas Stripe/Clerk aislados. Soporte opera metadatos; acceso excepcional a plaintext requiere break-glass humano, justificación, tiempo corto y auditoría.

## Consistencia wallet

El ledger interno registra grant/debit/refund/bonus con unidades enteras y claves únicas. Al reservar una acción: autorización + reserva atómica; al ejecutar: commit debit o release/compensación. Reintento con misma idempotency key no vuelve a cobrar. Webhook Stripe se verifica y deduplica por event ID, consulta el estado de pago y acredita una vez. No se realiza cargo o refund dentro de MCP.

## Despliegue

- Self-host: paquete reproducible, firma/verificación de artefactos, SBOM, actualización firmada, backup y rollback.
- SaaS: servicios con secretos de infraestructura en KMS/secret manager; red privada; límites, alertas, métricas de autorización y coste.
- OpenAPI se versiona junto con API; Scalar consume el documento generado, nunca un contrato paralelo escrito a mano.
