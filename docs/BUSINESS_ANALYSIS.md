# Business Analysis — Keyvault MCP

## Hipótesis de valor

Los agentes pueden usar un secreto de forma acotada sin leerlo, y una persona puede auditar/revocar esa capacidad. Self-host cubre a quien quiere custodia local; SaaS vende conveniencia, colaboración, identidad y operación gestionada. Esta hipótesis necesita entrevistas/prueba con desarrolladores; no hay validación de mercado documentada todavía.

## Modelo candidato

- Self-hosted core gratis y con funcionalidad útil sin cuenta.
- SaaS: cobrar por acciones seguras ejecutadas y servicios gestionados; prepago en packs como UX de cobro.
- Login Clerk para usuarios humanos; Stripe Checkout para cargas puntuales/consentidas.
- Agente nuevo puede tener wallet sandbox con cuota baja y protección contra sybil. Un agente no es titular legal ni comprador.
- Saldo insuficiente pausa operaciones facturables y genera claim link. El humano reclama y decide si compra o configura autoRefill.

## Aritmética de propuesta

A `$0.0001` por acción:
- `$1` equivale a 10.000 acciones; `$5` a 50.000; `$10` a 100.000.
- Un bonus inicial de `$1` equivale a 10.000 acciones. Si el mismo agente gana 10.000 acciones por claim y se autocrea sin identidad fuerte, el coste promocional puede escalar; limitar abuso antes de abrir onboarding.
- Stripe publica como referencia estadounidense para tarjetas domésticas `2.9% + $0.30` por transacción (consultado 2026-12-24). Bajo esa hipótesis, el cobro de `$1` deja `$0.671` antes de impuestos, fraude, soporte, KMS/infra y otros fees; `$5` deja `$4.555`; `$10` deja `$9.410`. La tasa depende de país, tarjeta y método: calcular con la cuenta/mercado real antes de fijar precio.
- El cargo unitario de `$0.0001` es unidad de ledger, no transacción de Stripe. Cobrar cada acción individual destruiría el margen con el componente fijo. Vender recargas/packs y descontar internamente.

## Punto crítico: qué significa “acción”

No tratar CRUD completo como una unidad sin matices. Crear, cambiar permisos, rotar, ejecutar con secreto, leer metadatos, validar, aprobar y fallar tienen valor/riesgo/coste distintos. Recomendación para experimento:

1. Cobrar por ejecución autorizada de operación de negocio, con contador de uso claro.
2. No cobrar denegaciones, validación fallida, consulta de saldo, lectura de metadatos permitidos ni reintentos idempotentes.
3. CRUD administrativo de secretos podría estar incluido en tier self-host/seat SaaS y no usar el mismo contador, para no penalizar rotación de seguridad.
4. Publicar tabla de acciones antes del checkout; ledger muestra cada débito y unidad equivalente.

## Riesgos del monedero

- Pack `$1`: tasa fija de tarjeta pesa 32.9% del importe en el escenario US doméstico antes de todo lo demás. El pack puede usarse como promoción experimental, pero no es ideal como mínimo cobrado a tarjeta.
- Packs sin caducidad: definen obligación de servicio futuro; dimensionar pasivo, cierre de cuenta, reembolsos, saldos residuales, inactividad y ley aplicable. Pueden existir restricciones sobre stored value/expiry.
- Bonus acumulativo `5%, 10%, 15%…` sin cap: pasivo e incentivo indefinido. No usarlo en lanzamiento hasta definir techo, base, renovación, pausa, cancelación, pagos fallidos, devolución, cambios de pack, prorata y ventanas exactas.
- AutoRefill: consentimiento explícito, importe/umbral, límite por ciclo, autenticación de compra, notificaciones y cancelación simples. No activar desde herramienta del agente.
- Referral: limitar créditos promocionales por usuario/agente/workspace, bloquear self-referrals, reversar fraude y no permitir cobro/transferencia de créditos.
- Créditos auto-creados: sin protección de identidad y rate limits son una API pública de bonos gratuitos. Separar registro de agente de claim humano y de compra.

## Recomendación provisional

- Mantener `$0.0001` como valor nominal para uso interno de pricing/ledger, no afirmar que es rentable.
- Lanzar con pack mínimo cobrable mayor que `$1` o permitir la recarga de `$1` solo con método de bajo coste/umbral/promoción limitada; comparar fees por mercado y tasas de checkout.
- Reducir fidelidad a fórmula con cap (por ejemplo, evaluar 20% máximo) y con ledger/promotional credits claramente separados. No asumir el 20% sin validar margen.
- Acotar bonus gratuito a un presupuesto de piloto y emitirlo una vez por persona/workspace verificado, con controles de abuso.
- Experimento de 4 semanas: 5–10 usuarios design partners; registrar operaciones reales, coste computacional, importe, fallos, soporte y conversión. Simular tres escenarios (solo 1$, mezcla 1/5/10, recargas recurrentes) antes de publicar precios.

## Stripe y credits — frontera de proveedor

Stripe documenta que Billing Credits se aplican a suscripciones con precios medidos y no son stored value/cash balance ni valen para pagos a terceros; para un wallet de acciones propio, Stripe debe cobrar los packs y el ledger propio mantiene el saldo/consumo, sujeto a revisión contractual y legal. No llamar al sistema una tarjeta de regalo o saldo de efectivo. No asumir que una integración de Billing Credits representa el ledger propuesto.

## Go-to-market

1. OSS local-first y guía con instalación reproducible; benchmark comparativo contra gestores existentes, sin claims absolutos de seguridad.
2. Prueba con proveedores de MCP distintos y proyectos reales de CI/agent tooling.
3. SaaS beta cerrada: workspace, identity, approvals, audit, packs; sin referral ni bonus acumulado hasta que la economía y antifraude tengan datos.
4. Añadir afiliados y autoRefill tras medir churn, fraude, soporte y margen.

## Referencias verificadas

- Stripe pricing: https://stripe.com/pricing (consulta 2026-12-24; página indica 2.9% + $0.30 para tarjetas domésticas en EEUU; el precio varía por método y país).
- Stripe billing credits: https://docs.stripe.com/billing/subscriptions/usage-based/billing-credits (prepaid/promotional credits; alcance, límites y usos prohibidos descritos por Stripe).
- Stripe payment credits: https://docs.stripe.com/payments/advanced/credits (marcada **Private preview** y Stripe no mantiene esos créditos; no basar el MVP en ella).
- Fuente de verdad interna recomendada: ledger append-only de unidades; el precio/fees de Stripe no determinan saldo ni autorizan acceso a secretos.

## Gates sin cerrar

Mercado/competidores y disposición a pagar; país y entidad vendedora; moneda/IVA; precio y comisiones reales; obligaciones sobre créditos sin caducidad; ToS de Stripe; modelo exacto de bonus; revisión legal de la licencia (PolyForm Noncommercial 1.0.0 decidida en D-07; licencia comercial negociable D-21); SLOs y coste de seguridad/soporte. Requieren datos/revisión experta antes de cobro real.
