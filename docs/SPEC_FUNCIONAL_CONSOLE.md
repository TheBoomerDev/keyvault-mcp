# SPEC_FUNCIONAL_CONSOLE — UI humana y HTTP API

## Alcance

Console local para configurar vault, agents, policies, approvals, audit y recuperación. API HTTP de use cases que la Console usa y MCP adapta. Escuchar en loopback o socket por defecto. No mostrar el valor de credenciales en el panel.

## Funcionalidades

### H1. Onboarding y vault health

- Explicar local vs SaaS y límites de protección del host.
- Crear/desbloquear vault, revisar último backup, lock status y versión de clave.
- No incluir secrets reales en ejemplos o onboarding.
- **Aceptación:** usuario reconoce si opera local o SaaS; vault bloqueado no carga metadatos sensibles.

### H2. Credentials

- Tabla filtrada por alias/tipo/entorno, estado y última rotación.
- Add/update/revoke por formulario con secretos enmascarados, autenticación step-up si aplica.
- No hay botón “revelar” para el MVP.
- **Aceptación:** teclado/copy/export/historial no filtran el canary; los campos nunca llegan a analytics.

### H3. Agent/grant management

- Mostrar ID, propietario, estado, último uso, grants y caducidad.
- Grant wizard limita credential, operación, destino, TTL y usos; resumen antes de confirmar.
- Revocar agente/grant con efecto inmediato y confirmación clara.
- **Aceptación:** confirmar un grant una vez no crea acceso permanente; revocado muestra estado y deniega siguiente request.

### H4. Approval queue

- Resumen: agente, alias de credencial, acción, destino, campos, vigencia y coste si SaaS.
- CTA `Denegar`, `Permitir una vez`, `Crear grant limitado`; nada prechecked.
- Authenticated human session y step-up para acciones sensibles.
- **Aceptación:** un request sin usuario humano no se autoriza; MCP solo presenta pending receipt y nunca aprueba.

### H5. Audit

- Filtrar actor/acción/periodo/decision. Export JSON/CSV sin plaintext ni bearer token.
- Evitar confirmar si una credential oculta existe a un actor sin scope.
- **Aceptación:** export incluye trace/request IDs y decisiones sin secretos.

### H6. Wallet SaaS (fase posterior)

- Esta vista no aparece en el piloto local ni en la Console self-host.
- Mostrar saldo pagado/promocional separado, ledger y límites.
- `Insufficient balance` bloquea la operación facturable y ofrece un enlace opaco para que una persona autenticada revise el agente.
- La persona puede reclamar el agente, pero claim no concede grants, no revela secretos y no acepta compras ni autoRefill.
- Bootstrap por invitación humana one-time (D-20): la Console emite la invitación; `unclaimed` solo puede leer su identidad y pedir claim challenge, sin catálogo, ejecución, wallet ni crédito pre-claim.
- Pantalla `/dashboard/credits` (SaaS) con pestañas `Actividad`, `Recargar`, `Afiliados`, `Facturación`; mantener el mismo idioma en toda la Console.
- Desglosar pagos, créditos pagados, promocionales, consumidos, pendientes y moneda; saldo contextual siempre visible.

## API ownership

OpenAPI 3.1 es contrato HTTP; Console llama API; MCP mapea tools a casos de uso. La aprobación human-only se expone a sesión humana y step-up, nunca se incorpora como tool de agente.

## Dependencias

Local Console depende C1-C4/C7. Approval H4 depende C3-C5. Wallet requiere SPEC SaaS y business/legal gate.
