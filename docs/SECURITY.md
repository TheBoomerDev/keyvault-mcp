# SECURITY — amenaza, custodia y aislamiento

## Activos que proteger

Valores secretos; clave maestra y DEKs; identidad y grants; contenido de ejecución; sesiones y claim codes; fondos, saldo y medios de pago; logs/auditoría; claves de Clerk/Stripe/KMS; backups; artefactos de release.

## Adversarios y fronteras

- Prompt malicioso, agente comprometido o tool result con instrucciones hostiles.
- Cliente MCP distinto de Hermes o servidor MCP malicioso.
- Usuario del SO vecino, proceso local, malware o admin del host.
- SSRF/destino que roba secretos; DNS rebinding; cadena de dependencias/build comprometido.
- Ataque entre tenants, robo de sesión, abuso de APIs/ledger, webhook repetido o afiliado fraudulento.
- Personal de soporte, error operativo o backup expuesto.

Self-host no protege frente a root/admin, malware con permisos del usuario, keylogger o un host comprometido. Documentar explícitamente este límite. La API puede ser LLM-agnostic, pero el prompt del modelo no es control de seguridad.

## Controles obligatorios

### Custodia local
- Vault cifrado con AEAD y claves envueltas, KDF con parámetros mantenibles, rotación y revocación documentadas.
- Passphrase/clave nunca en argv, historial de shell, MCP arguments, archivo de configuración plano o variable global persistente.
- Socket local con ACL; loopback por defecto; no puerto LAN sin configuración explícita, TLS y autenticación.
- Backups cifrados fuera del directorio vivo; permisos restrictivos y restauración probada.

### MCP y agente
- Sin tools que expongan valores secretos, acepten contraseñas/master keys o aprueben grants.
- No listar credenciales salvo metadatos filtrados por policy.
- Requests tipados y allowlisted; no shell arbitrario ni URL arbitraria.
- Grants con least privilege, destino restringido, expiración, máximo usos, revocación inmediata y consentimiento humano.
- Output minimizado y saneado; tool descriptions no contienen valores ni ejemplos con secretos.
- Una identidad de agente revocable por persona, separada del login humano.

### SaaS
- KMS envelope encryption; segregación por tenant/workspace/vault.
- Clerk valida personas; workload tokens de corta duración autentican agentes; scopes y policy revisados en cada operación.
- No existe alta anónima habilitada en la propuesta. Antes de claim, una identidad SaaS no puede acceder a secretos/grants de cliente, ver una wallet o ejecutar acciones pagadas.
- El challenge de claim no es un token de acceso, compra o grant. Bootstrap D-20: invitación humana one-time (hash almacenado, TTL máximo 24 h, un solo uso, revocable, rate limit) canjeada en `POST /v1/agents/enroll`; `unclaimed` solo tiene scope `agent:self` (leer identidad y pedir claim challenge). Sin alta anónima ni wallet/bonus pre-claim.
- Stripe webhook signature + event dedupe + reconciliation; nunca confiar en redirect de Checkout para acreditar saldo.
- Límites de gasto por wallet, tenant, agente y periodo; alertas; antifraude de bienvenida/referral.
- Break-glass separado, time-bound, con autorización y audit trail; soporte ordinario no ve plaintext.

### Operación y cadena de suministro
- SAST/dependency audit, SBOM, builds reproducibles, firma y checksum; release provenance.
- Rate limits, límites de tamaño/tiempo, protección SSRF/DNS pinning, egress restrictivo.
- Logs estructurados con IDs, actor, policy decision, tipo de operación y latencia; nunca request body sensible.
- Política de retención/export/borrado y respuesta a incidentes definida antes de SaaS beta.

## Pruebas adversariales antes de beta

1. Grep/canary secret en stdout, stderr, trace, DB y crash report tras ejecución normal y fallida.
2. Intento de tool `get_secret`, auto-aprobación, cambio ACL, `../`, prompt injection y salida maliciosa.
3. Revocar grant con sesión existente; vencimiento y replay de claim code.
4. SSRF a loopback, metadata cloud, IPv6, redirect, DNS rebinding y destinos mixtos.
5. Aislamiento tenant en IDs, errores, exports y auditoría.
6. Repetir webhooks y solicitudes concurrentes; probar doble debit/credit.
7. Restauración de backup y rotación de claves con datos históricos.

## Criterio go/no-go

No publicar SaaS ni declarar secure antes de revisión independiente, pentest del flujo de autorización y ejecución, auditoría de cifrado, pruebas tenant y revisión legal/privacidad. No verificar estos controles aún: el producto no tiene código.
