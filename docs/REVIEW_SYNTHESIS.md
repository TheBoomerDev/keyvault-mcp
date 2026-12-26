# Síntesis de revisiones especialistas

**Fecha:** 2026-12-24  
**Alcance:** integración de cinco revisiones documentales independientes (producto/arquitectura, economics, frontera de seguridad, OpenAPI/MCP y UX/UI). Se contrastaron los hallazgos principales con el dossier actual. No hay implementación ni checkout Git; esto no es una auditoría de runtime ni una aprobación de producción.

## Dictamen ejecutivo

El dossier expresa con claridad el valor central —ejecutar acciones con credenciales sin entregar por defecto el secreto al agente— y separa conceptualmente el core local del SaaS. Aún no está listo para congelar el contrato de implementación: alcance MVP, capacidades self-host/SaaS y onboarding de workload tienen contradicciones documentales; falta además elegir un único flujo end-to-end con el que validar seguridad y valor.

La prioridad es reducir el primer corte a una operación útil y verificable en modo local, con un destino allowlisted, grants y denegación/revocación comprobables. Antes de implementar el onboarding remoto, hay que especificar cómo nace una workload identity y qué puede hacer mientras está `unclaimed`. El wallet y el cobro deben seguir detrás de la puerta de piloto, seguridad y validación económica/legal.

## Hallazgos consolidados por prioridad

### P0 — Resolver antes de congelar el contrato de implementación

1. **Frontera local/SaaS incoherente.** `README.md` líneas 15–20 y `SPEC.md` líneas 12–15, 45–47 posponen SaaS, wallet y billing para el core self-hosted. Sin embargo, `openapi.yaml` expone `/v1/wallet` (líneas 209–235), devuelve `402` por saldo en ejecución (77–84) y aplica `WorkloadBearer` a rutas de claims y wallet. Debe definirse si el YAML representa solo SaaS, si habrá contratos/perfiles por despliegue o si esas operaciones se excluyen del servidor local; el cliente self-hosted no debe anunciar dependencias de billing que no tiene.

2. **Bootstrap y permisos del agente `unclaimed` sin especificar.** `SPEC.md` línea 41 permite identidad y wallet sandbox autónomas; `openapi.yaml` define creación del claim con `WorkloadBearer` en 156–162 y estados `unclaimed/claimed/...` en 297–310, pero no define el mecanismo verificable por el que se emite inicialmente ese token ni una matriz de permisos por estado. Especificar emisión, vínculo con workspace/tenant, rotación y revocación, además de reglas positivas y negativas para catálogo, ejecución, approvals, wallet y claim antes/después de reclamar. Es una brecha de especificación, no evidencia de explotación runtime.

3. **MVP demasiado ancho para validar el riesgo central.** Producto/arquitectura recomiendan reducir Console, policies, vault, backup, executor HTTP, MCP y billing simultáneos a un flujo vertical acotado: una operación tipada, un executor/destino y una interfaz mínima. Los criterios deben incluir secreto ausente en la salida, policy deny, revocación, redacción y recuperación de backup. La implementación actual es inexistente, así que todavía no hay evidencia de estos controles.

### P1 — Corregir para mantener un dossier coherente

4. **Wallet en navegación mientras SaaS está diferido.** `docs/HUMAN_INTERFACE.md` líneas 9 y 15 incluye saldo y Wallet dentro de las vistas principales; `README.md` líneas 15–20 difiere SaaS/wallet. Marcar estas vistas como alcance SaaS futuro o retirarlas de la navegación MVP.

5. **Ruta de redeem divergente.** `docs/MCP_API_DOCS.md` líneas 42–47 propone `POST /v1/agents/claims/{code}/redeem`, mientras `openapi.yaml` líneas 178–195 define `POST /v1/agents/claims/redeem` y lleva `claim_id` en JSON. Elegir una forma y actualizar ambos documentos; el cuerpo evita colocar el handle en URL, donde puede acabar en logs de proxy/tracing.

6. **Economics aún hipotética.** Bajo la referencia de tarjeta doméstica de EEUU de 2,9% + $0,30, los packs de $1/$5/$10 dejan $0,671/$4,555/$9,410 antes de ejecución, infraestructura, soporte, fraude, devoluciones e impuestos. El fee fijo consume 32,9% del pack de $1. Mantener el precio por acción provisional, no hacer del pack de $1 la recarga predeterminada sin datos, y medir costes por tipo de operación, mix de pago, conversión y refunds en un piloto acotado. No se ha demostrado rentabilidad ni demanda.

7. **Idioma de pestañas Wallet inconsistente.** `docs/HUMAN_INTERFACE.md` línea 31 usa «Actividad», «Recargar», «Afiliados», «Facturación»; la revisión UX encontró etiquetas inglesas en `docs/SPEC_FUNCIONAL_CONSOLE.md` líneas 43–47. Unificar idioma cuando Wallet entre en alcance.

8. **Decisiones de seguridad escritas como requisitos, aún sin evidencia.** Antes de beta/producción hacen falta decisiones y pruebas para canal local, aislamiento del proceso, límites de executor y SSRF, outputs sensibles, recuperación/rotación y límites de tenancy. La revisión de arquitectura también recomienda posponer decisiones irreversibles de stack y formato de vault hasta un spike de cifrado, distribución, actualización y recuperación.

## Corrección de un hallazgo preliminar

La revisión producto/arquitectura señaló como posible HIGH un `$ref` inválido en `/v1/executions` hacia `#/components/responses/InvalidRequest`. La lectura actual de `openapi.yaml` confirma que `components.responses.InvalidRequest` existe en líneas 425–430, por lo que esa referencia es válida. También existe `components.schemas.InvalidRequest` (416–417), con el mismo nombre en otra categoría; esto no vuelve ambiguo el `$ref` de respuesta. No se mantiene como defecto confirmado. El lint Redocly reportado por la revisión de contrato pasó con 4 warnings; conviene conservar ese lint en CI y atender sus avisos, pero no se dispone aquí del detalle de warnings para enumerarlos.

## Límites compartidos de las revisiones

- El workspace contiene un dossier documental, no código ni un checkout Git. No se verificaron autenticación real, aislamiento, persistencia, rate limits, logging, billing, MCP ejecutable ni comportamiento de UI.
- UX revisó documentos; accesibilidad visual, contraste, tipografía, responsive y polish no pudieron evaluarse sobre una interfaz renderizada.
- Economics usa una hipótesis de tarjeta doméstica de EEUU y no acredita costes de ejecución, payment mix, jurisdicción, aceptación del proveedor ni voluntad de pago.
- La síntesis no convierte requisitos escritos en controles implementados ni en aprobación de seguridad/producción.

## Secuencia recomendada

1. Registrar el caso de uso y el único flujo vertical del piloto local; retirar o etiquetar como futuro lo que no forme parte de ese flujo.
2. Definir el contrato de despliegue local frente a SaaS y alinear OpenAPI, MCP, Console y navegación con esa frontera.
3. Especificar bootstrap de workload y matriz de permisos por estado; decidir y unificar la ruta de redeem.
4. Validar OpenAPI en CI, revisar sus warnings y preparar casos de contrato positivos/negativos para claim, ejecución, revocación y separación de capacidades.
5. Implementar y probar el flujo local acotado; medir costes/uso con design partners antes de activar billing real.

## Fuentes

Revisiones de las tareas `t_f8f57a80` (producto/arquitectura), `t_56b87818` (economics), `t_51804db9` (frontera de seguridad), `t_d76e6ffb` (OpenAPI/MCP) y `t_04d25729` (UX/UI); contraste con `README.md`, `SPEC.md`, `openapi.yaml`, `docs/MCP_API_DOCS.md`, `docs/HUMAN_INTERFACE.md` y `docs/WALLET_ECONOMICS_REVIEW.md`.

## Decisiones del titular (2026-12-25)

- **P0-2 (bootstrap y permisos `unclaimed`):** resuelto en D-20. Invitación humana one-time (`POST /v1/agents/invitations`) → enrollment (`POST /v1/agents/enroll`) → identidad `unclaimed` con scope `agent:self` → claim humano (`POST /v1/agents/claims/redeem`) → `claimed`. Matriz de permisos por estado en `docs/SPEC_FUNCIONAL_SAAS.md` §S2 y `x-keyvault-allowed-states` en `openapi.yaml`. Sin alta anónima ni grants/saldo pre-claim.
- **P0-3 (MVP ancho):** resuelto en D-02 / `SPEC.md` §1.1. v0.1 = un flujo vertical (`secreto → grant de un uso → operación HTTP tipada → resultado saneado`) con MCP stdio y Console mínima; el resto pasa a fases con gates.
- **P1-6 (economía hipotética):** resuelto como hipótesis de trabajo en D-09/D-10 y `docs/WALLET_ECONOMICS_REVIEW.md`: `$0.0001` unidad interna provisional, `$5` mínimo de pack del piloto, `$1` solo experimento acotado; medir coste/payment mix/refunds antes de precios públicos.
- **Licencia:** D-07 inicialmente Apache-2.0; **actualizada por el titular el 2026-12-25 a PolyForm Noncommercial 1.0.0** (source-available, uso no comercial; cualquier uso comercial requiere licencia separada negociada por escrito con el titular, D-21). `cloud-control-plane` separado; revisión legal y provenance antes del release. `openapi.yaml` queda sin warnings de Redocly.
- **Gate de CI:** `scripts/check_contract.sh` (Redocly + grep de coherencia) y `.github/workflows/docs-ci.yml`; repo `TheBoomerDev/keyvault-mcp` (público desde el 2026-12-25) y workflow `docs-contract` en verde (runs `51783870931`, `51783946970`, `51915315147`); estado verificado por API de GitHub y `gh run watch` el 2026-12-25.

## Estado de cierre (2026-12-25)

Revisión de coherencia posterior, sin reescribir los hallazgos anteriores:

- **P0-1 (frontera local/SaaS):** corregido en el contrato. `openapi.yaml` marca claims/wallet con `x-keyvault-deployment: saas-only` y servidor SaaS; el `402` de `/v1/executions` es "SaaS only. Insufficient wallet balance… Local mode does not meter or return this status". `docs/SPEC_FUNCIONAL_CONSOLE.md` (H6) excluye la wallet del piloto local/self-host; `docs/MCP_API_DOCS.md` acota la validación de saldo/reserva a modo SaaS.
- **P0-2 (bootstrap y permisos `unclaimed`):** al cerrar esa revisión seguía abierto en `D-20`; **superado** por la decisión del titular del 2026-12-25 (D-20 decidido, ver «Decisiones del titular» arriba). No se inventó mecanismo ni matriz; `docs/PRD.md`, `docs/SPEC_FUNCIONAL_SAAS.md` (S2) y `docs/MCP_API_DOCS.md` explicitan que la identidad de workload solo existe por mecanismo aprobado y que el claim no crea grants ni saldo.
- **P0-3 (MVP ancho):** al cerrar esa revisión quedaba abierto (decisión de alcance, no incoherencia textual); **superado** por D-02 (MVP acotado, SPEC §1.1) el 2026-12-25.
- **P1-4 (wallet en navegación):** corregido. `docs/HUMAN_INTERFACE.md` etiqueta Wallet como `(SaaS)`; `docs/SPEC_FUNCIONAL_CONSOLE.md` dice que la wallet no aparece en piloto local / Console self-host.
- **P1-5 (ruta de redeem):** corregido. Única forma: `POST /v1/agents/claims/redeem` con `claim_id` en JSON y sesión humana (`HumanSession`); sin código en URL/path.
- **P1-6 (economics hipotética):** sigue abierto en cuanto a rentabilidad; D-09/D-10 (2026-12-25, ver «Decisiones del titular») fijan la hipótesis de trabajo (unidad interna `$0.0001`, `$5` como mínimo de tarjeta del piloto), pero no hay datos de coste ni demanda que la validen.
- **P1-7 (idioma de pestañas):** corregido. Pestañas SaaS unificadas en español: `Actividad`, `Recargar`, `Afiliados`, `Facturación`.
- **P1-8 (seguridad como requisito sin evidencia):** abierto por definición. El workspace es documental, no hay código ni runtime que verificar.
- **Alineaciones adicionales del contrato:** el ejemplo de `docs/MCP_API_DOCS.md` ya no pone `idempotency_key` en el body (mecanismo: header `Idempotency-Key`, requerido, 16–128 caracteres); `GET /v1/credentials` ya no anuncia el parámetro inexistente `visible_to_me`; `ExecutionRequest.operation` deja de envolver un `oneOf` de una sola rama; se añadió respuesta `4XX` a las dos operaciones que carecían de ella.
- **Lint OpenAPI:** `npx @redocly/cli lint openapi.yaml` → válido; entonces quedaba 1 warning conocido (`info-license`). Resuelto en «Decisiones del titular»: licencia PolyForm Noncommercial 1.0.0 y gate en CI.
- **Board:** tareas `t_f8f57a80`, `t_56b87818`, `t_51804db9`, `t_d76e6ffb`, `t_04d25729` y `t_a3d00d58` cerradas en el board `keyvault-mcp`; las decisiones que dependían del titular (D-20, alcance MVP, licencia, economía del piloto) quedaron resueltas el 2026-12-25 (ver «Decisiones del titular»).
- **Checkout Git:** esta síntesis (2026-12-24) describía un workspace «sin checkout Git»; desde el 2026-12-25 existe repo local `.git` (rama `main`, commits `90ee85e`→`078e3f8`, `origin https://github.com/TheBoomerDev/keyvault-mcp.git`, público). Los límites históricos siguen vigentes: el repo contiene solo dossier y gate, sin código ni runtime.
