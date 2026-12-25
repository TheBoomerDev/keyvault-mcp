# SPEC_FUNCIONAL_CORE — Vault, permisos y broker

## Alcance

Primera unidad a implementar: core self-host local, vault cifrado, identidad de agente, policy/grant, broker tipado, executor HTTP de staging y adapter MCP stdio. Sin billing. IDs aquí son funcionales; el modelo físico se decide en spike.

## Funcionalidades

### C1. Inicializar y desbloquear vault

- La persona crea un vault con passphrase solicitada en TTY/UI segura, nunca en argv o request MCP.
- Descifrado en memoria solo tras unlock; lock automático por inactividad, cierre y cambio de usuario.
- Cifrado y KDF configurables/versionados; permitir migración por key version.
- Backup cifrado y proceso de recuperación documentado.
- **Aceptación:** vault bloqueado no sirve contenido; incorrect passphrase deniega sin revelar metadata sensible; backup restaurado abre el mismo fixture.

### C2. Guardar y revocar credencial

- Guardar un plaintext desde canal humano seguro y asociar alias/metadatos allowlisted.
- Solo alias y metadata aprobados aparecen en `credential_catalog`.
- Revocar invalida grants dependientes o los marca como denegados.
- **Aceptación:** `credential_catalog` nunca incluye el valor, incluso frente a errores/campos desconocidos.

### C3. Identidad de agente

- Crear ID revocable, scopes base y etiqueta de propietario.
- Una identidad no equivale a usuario humano, no posee master key y no puede actuar sobre otros vaults.
- **Aceptación:** token workload caducado o revoked se rechaza; un token no revela credenciales fuera de los grants.

### C4. Grant mínimo

- Grant sujeto, credential, acción, destino, métodos/paths, vigencia y máximo de usos.
- Default deny y consumo atómico de `max_uses`.
- Aprobación por humano fuera del MCP cuando se requiere.
- **Aceptación:** cambiar cualquiera de sujeto/credential/action/destination/time/use count falla closed.

### C5. Executor tipado

- V1: una operación HTTP de staging (método/path allowlisted + JSON limitado) con secret injection mediante pipe/SDK controlado.
- No command string libre, header arbitrario del modelo o URL controlada sin policy.
- Resultado saneado con allowlist de response fields.
- **Aceptación:** canary presente en el destino de staging y ausente en resultados, argumentos, logs y auditoría.

### C6. MCP stdio

- Herramientas: `credential_catalog`, `request_execution`, `execution_status`, `request_approval`, `agent_identity`.
- No `get_secret`, `approve`, `grant`, `set_policy`, purchase ni autoRefill.
- stdout solo protocol; errors by request id sin values.
- **Aceptación:** cliente independiente completa handshake, tools list y flujo de denegación; ninguna tool recibe password/master key.

### C7. Audit

- Evento actor, operación tipada, policy outcome, timestamp, request/execution ID y estado; redacción garantizada.
- Audit no cambia policies y no es una prueba inviolable frente a root del host.
- **Aceptación:** las transiciones request→decision→execution pueden correlacionarse; export de fixture no incluye secret canary.

## Dependencias

C1 → C2 → C4; C3 + C2 + C4 → C5; C5 + C3 → C6; todas → C7.

## Orden de entrega

1. Crypto/storage threat review y vault file fixture.
2. Grant/policy con tests negative (una variable cambia, denegación).
3. Executor HTTP allowlisted + redacción comprobada.
4. MCP stdio adapter; integración desde segundo cliente.
5. Console/revocation/audit y restore drill.

## Notas

No se elige C#/.NET, TypeScript, Rust o SQLite hasta comprobar plataformas, secure input, packaging y bibliotecas. El producto no es un wrapper inseguro de `keypaste` ni copia su implementación. KDBX import se mantiene como backburner.
