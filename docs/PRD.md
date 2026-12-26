# PRD — Keyvault MCP

## Problema

Los agentes necesitan usar credenciales en tareas concretas, pero entregarles valores permanentes amplía el riesgo de filtración, exposición en prompts/logs y acceso fuera de contexto. Las bóvedas tradicionales priorizan uso humano; los secretos en `.env` o variables no expresan grants por agente, destino, acción, vigencia y coste verificable.

## Usuarios

- Desarrollador que quiere que un agente despliegue o consulte un servicio con una credencial acotada.
- Operador self-hosted que exige custodia local y funcionamiento offline.
- Equipo que necesita políticas, aprobaciones, revocación y auditoría.
- Agente autónomo que necesita una identidad de workload y puede pausar cuando falta permiso o saldo.

## Propuesta

Core source-available local-first (PolyForm Noncommercial 1.0.0; uso comercial con licencia negociada), con adapters MCP portables y una consola humana. El SaaS añade identidad, aislamiento multi-tenant, auditoría gestionada y consumo prepago. El LLM nunca es parte del plano de confianza ni define autorización.

## Requisitos funcionales

### Must para MVP local
- Crear/desbloquear/cerrar vault cifrado y gestionar backup/recuperación.
- Crear credenciales y metadatos con ocultación por defecto.
- Registrar identidad de agente y grants acotados por secreto, operación, destino, vencimiento y cantidad de usos.
- Aprobar/rechazar solicitudes desde superficie humana confiable.
- Ejecutar una integración de referencia con secreto inyectado sin devolverlo a MCP.
- Auditar peticiones, decisiones, ejecuciones y revocación sin guardar secretos ni payloads sensibles.
- Revocar identidad/grant/credencial y comprobar el efecto.
- MCP stdio utilizable desde clientes distintos; core usable por CLI/SDK sin MCP.

### Must para SaaS posterior
- Registro/login con Clerk y workspaces/roles.
- Claim de identidad de agente con challenge one-time, expiración y evidencia de actividad; el claim no concede grants ni saldo.
- Wallet con ledger append-only, paquetes Stripe y acreditación idempotente por webhook verificado.
- AutoRefill con consentimiento humano, límites, cancelación, alertas y recuperación de fallos.
- Afiliados con atribución y antifraude.
- OpenAPI 3.1 y Scalar con ejemplos seguros. Las rutas SaaS deben quedar separadas de los endpoints self-host.
- Bootstrap (D-20 decidido 2026-12-25): invitación humana one-time + enrollment; sin wallet ni bonus pre-claim.

### Should
- Proveedores de secreto intercambiables: vault cifrado propio y adaptadores externos.
- Rotación guiada para proveedores soportados, de forma transaccional.
- Integración de CI y SDKs para varios lenguajes.
- Aprobación por política, ventana temporal, destino de red y monto.

### Fuera del MVP
- Autollenado general de navegador.
- Ejecución arbitraria de comandos o scripts solicitados por el modelo.
- Compartir secretos con URLs públicas.
- Compra automática o autoRefill iniciados por agente sin consentimiento humano previo.
- Multi-región SaaS o promesa de compliance no verificada.

## Flujos principales

### Configurar acceso local
1. Persona instala el core y crea vault con passphrase local.
2. Añade una credencial y crea identidad de agente local.
3. Define un grant de prueba de una sola acción, destino permitido y expiración corta.
4. El agente llama a `request_execution`; la UI/CLI muestra actor, credencial, destino y efecto.
5. Una vez autorizado, el executor usa el valor en memoria/pipe y registra resultado saneado.
6. La persona comprueba el evento y revoca el grant.

### Crear identidad y reclamar agente en SaaS
1. Un `owner`/`admin` autenticado crea una invitación one-time en su workspace (`POST /v1/agents/invitations`); el `enrollment_token` se muestra una vez y expira (D-20).
2. El operador del agente canjea la invitación en `POST /v1/agents/enroll` → identidad `unclaimed`, scope `agent:self`, sin grants ni saldo.
3. El agente solicita un claim challenge one-time; el challenge no es un token de acceso.
4. Una persona con sesión Clerk del mismo workspace inspecciona el agente y redime el claim (`claim_id` en JSON).
5. El claim pasa el estado a `claimed` y no crea grants ni saldo. La persona configura grants y límites por separado; auditoría registra el cambio.

### Agente sin saldo
1. En SaaS, la API bloquea la operación facturable y devuelve un estado genérico; nunca ejecuta parcialmente la acción.
2. El agente puede presentar un enlace opaco para que una persona autenticada revise el claim y el ledger.
3. Antes de claim no hay acceso a secretos, grants de cliente, wallet promocional ni acciones pagadas.
4. La persona decide si vincula el agente y, después, compra un pack o configura autoRefill con límites. El agente no inicia esos cambios.

## Métricas de piloto

- Cero valores secretos en respuestas, logs, trazas y errores de casos de prueba.
- 100% de intentos sin grant denegados; revocación efectiva antes de nueva ejecución.
- Proporción de operaciones que completan sin revelar el valor al cliente MCP.
- Tiempo de aprobación, tasa de falsos bloqueos y pasos humanos por tarea.
- Coste marginal por acción, coste de soporte y comisiones netas por paquete.
- Porcentaje de claims de agente reclamados por un humano y fraude de referral/refill.

## Dependencias y riesgos

Cifrado y recuperación, límites de procesos/shell, almacenamiento seguro de claves, identidad workload, aislamiento tenant, precio mínimo de pago de Stripe, obligaciones fiscales/consumo, privacidad, seguridad de cadena de suministro y licencias. Ningún KPI o precio se considera validado hasta un experimento con datos reales y revisión legal/seguridad.
