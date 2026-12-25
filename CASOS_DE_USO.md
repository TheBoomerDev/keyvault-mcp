# Casos de uso — Keyvault MCP

## UC-01: Ejecutar una acción con secreto local

1. La persona guarda un secreto de laboratorio en un vault local.
2. La persona registra un agente y crea un grant de un uso para una operación y destino allowlisted.
3. El agente llama a la tool `request_execution` con referencia opaca y payload tipado.
4. El policy engine verifica identidad, credencial, operación, destino, vigencia y usos.
5. Si la policy exige permiso humano, la operación queda pendiente y la persona confirma en Console.
6. El executor inyecta el valor en el conector de destino y lo retira de la respuesta del agente.
7. La auditoría guarda decisión y resultado saneado; el grant queda consumido.

**Criterio:** el destino de staging recibe el canary correcto, pero el agente/MCP response, logs y auditoría no contienen el canary.

## UC-02: Denegar fuera de policy

El agente solicita otra credencial, método, destino, endpoint o acción. El servicio deniega sin devolver si existe un secreto oculto. No se cobra en SaaS y registra decisión con razón genérica segura.

## UC-03: Revocar agente o grant

Una persona revoca el grant/identidad en local. Próxima llamada se deniega, incluso si se conserva el MCP session. Los grants nuevos necesitan autorización humana.

## UC-04: Backup y recuperación de vault

La persona exporta backup cifrado, valida checksum, cierra la instancia y restaura en entorno de laboratorio. Se valida acceso sin imprimir plaintext en pantalla/log.

## UC-05: Agente autónomo crea identidad en SaaS

Bootstrap D-20 (decidido 2026-12-25): una persona `owner`/`admin` emite una invitación one-time y el operador del agente la canjea en `POST /v1/agents/enroll` para crear la identidad `unclaimed` (scope `agent:self`). El agente pide un claim challenge y la persona, tras verificar ID/actividad y con sesión Clerk del mismo workspace, lo redime. El claim no otorga grant, saldo pagado, wallet promocional, tarjeta, purchase consent ni autoRefill. Sin alta anónima.

## UC-06: Saldo insuficiente

Solo en SaaS: una operación facturable insuficiente responde `402` sin ejecutar la acción. El agente recibe estado genérico y una invitación opaca a avisar al humano; saldo/ledger y recarga quedan bajo Console autenticada. El servidor local no devuelve `402` ni implementa wallet.


## UC-07: Compra de pack

La persona escoge importe y revisa créditos, moneda, bonus y total; Stripe procesa en sandbox. Webhook firmado e idempotente acredita ledger una vez. Duplicado no duplica saldo.

## UC-08: AutoRefill consentido

La persona selecciona método permitido, threshold, pack, límite máximo y aceptación expresa. Cada recarga notifica importe y créditos. Cancelar impide cargos futuros; fallo deja wallet en estado explícito.

## UC-09: Inyección de webhook duplicado

Stripe envía el mismo event ID más de una vez. Ledger conserva una sola acreditación; reconciliación muestra la fuente del pago y estado.

## UC-10: Usuario de otro tenant prueba ID ajeno

Llamar a cualquier endpoint con `credential_id`, `execution_id`, `approval_id` o `wallet_id` de otro tenant no revela ni existencia ni datos y no produce mutaciones.

## UC-11: Cliente MCP alternativo

Un cliente MCP estándar diferente a Hermes invoca `tools/list` y una acción de laboratorio. Los contratos, scopes y denegaciones se mantienen iguales y sin conocimiento del modelo.

## UC-12: Falla segura

Destino timeout, malformed response o cancelación. El secreto no aparece en error/traza; se define resultado de reserva/debit. Reintento con la misma idempotency key no repite efecto ni cargo.
