# Decisiones — Keyvault MCP

**Regla:** `OPEN` es hipótesis; no se presenta como decisión aprobada. Las decisiones finales sobre pagos, legal, licencia, exposición pública y custodia requieren al titular del proyecto.

| ID | Tema | Recomendación reversible | Estado | Gate / owner |
|---|---|---|---|---|
| D-01 | Boundary del producto | Core local-first + SaaS posterior con despliegue y claves separados | propuesta | BoomerDev decide categoría/producto |
| D-02 | MVP | Alcance acotado a un flujo vertical: vault local + grant + 1 executor HTTP tipado + MCP stdio + Console mínima (SPEC §1.1) | **decidido** (titular, 2026-12-25) | Gate de piloto local |
| D-03 | Entrega del secreto | Inyección por pipe/socket/SDK; nada de `get_secret` | criterio de seguridad | Security review + piloto |
| D-04 | OpenAPI | OpenAPI 3.1 como contrato HTTP; Scalar lo renderiza | **decidido/aplicado** (titular, 2026-12-25): contrato `openapi.yaml` v0.3.0 con Redocly 0 warnings; Scalar sin desplegar | API profile + publicar `/docs` cuando se pida |
| D-05 | Stack core | No fijar hasta spike criptográfico/distribución; TS para adapter es candidato | abierto | Arquitectura + benchmark de memoria/OS |
| D-06 | Cifrado/KDF | AEAD + envelope/key wrapping; parámetros elegidos tras review | abierto | Especialista crypto/pentest |
| D-07 | Licencia | PolyForm Noncommercial 1.0.0 (source-available) para core/runtime/MCP/console local/API/integrations; uso comercial solo con licencia separada negociada; cloud-control-plane separado | **decidido** (titular, 2026-12-25) | Legal + provenance antes del primer release |
| D-08 | Acción facturable | No cobrar una CRUD genérica; definir acción de valor, no cobrar denegación/retry | abierto | Finanzas + producto |
| D-09 | Unidad $0.0001 | Unidad interna provisional; no es precio público ni cargo Stripe unitario | **decidido como hipótesis de trabajo** (2026-12-25) | Datos de coste del piloto |
| D-10 | Pack de entrada | `$5` como mínimo de tarjeta del piloto; `$1` solo experimento acotado o método de menor coste | **decidido para el piloto** (2026-12-25) | Finanzas + medición de payment mix |
| D-11 | Welcome $1 | Aplicar solo con identity/rate limit/coste de piloto limitado | abierto | Antifraude + owner |
| D-12 | Bonus escalonado | No lanzar +5 puntos sin límite. Probar tope y reglas de reset | abierto | Owner, economía y legal |
| D-13 | Packs no caducables | Definir alcance, reembolso, cierre, residuales e insolvencia | legal gate | Asesoría jurisdicción/Stripe |
| D-14 | AutoRefill | Opt-in humano, threshold, max/ciclo, recordatorio, cancelación simple | propuesta | Product/legal + Stripe test |
| D-15 | Referral | Créditos limitados, sin cash-out, antifraude; posponer beta | backburner | Growth + fraude |
| D-16 | Claim agente | Challenge one-time; transferir titularidad no revela secreto ni compra | propuesta | Security + UX |
| D-17 | Identity | Clerk solo persona; workload identity separada, revocable y scoped | propuesta | API/security |
| D-18 | Tenant isolation | KMS envelope por tenant/vault, backend authZ por request | propuesta | Security review antes de SaaS |
| D-19 | Server local vs SaaS | OpenAPI común admite ambos servers; claim/wallet llevan server SaaS explícito y no existen en self-host | **decidido/aplicado** (titular, 2026-12-25): 5 paths `x-keyvault-deployment: saas-only` con server SaaS propio en `openapi.yaml` v0.3.0 | Lint en CI |
| D-20 | Bootstrap de agente | Invitación humana one-time → `POST /v1/agents/enroll` → identidad `unclaimed` (scope `agent:self`, sin grants ni saldo) → claim humano → `claimed`. Sin alta anónima. Matriz y límites en `docs/SPEC_FUNCIONAL_SAAS.md` §S2 | **decidido** (titular, 2026-12-25) | Tests anti-abuso antes de SaaS beta |
| D-21 | Licencia comercial | Negociación caso por caso con el titular (`@TheBoomerDev`, GitHub); sin tarifa pública; el permiso comercial solo existe por acuerdo escrito | **decidido** (titular, 2026-12-25) | Titular |

## Cuestiones para el titular

1. ¿El producto será un vault general o se limita a credenciales para ejecuciones de agentes? La propuesta elige el segundo para el MVP.
2. ¿La UX de pago se queda en USD y qué países se admiten primero? Sin ello no hay cifra total de fees/IVA.
3. ~~¿La licencia debe permitir SaaS competidor o se busca protección comercial?~~ **Resuelta**: PolyForm Noncommercial 1.0.0 (source-available, uso no comercial); cualquier uso comercial requiere licencia separada negociada con el titular (D-07/D-21); queda revisión legal pre-release.
4. ¿Qué grants pueden aprobarse automáticamente, y quién responde por el host self-hosted comprometido?
5. ¿El bonus de bienvenida y afiliado se pueden dejar fuera de la primera beta? Recomendado para limitar sybil y pasivo.

## Registro

2026-12-24: se redactaron hipótesis iniciales. Sin aprobación del titular, sin precios de Stripe creados, sin Clerk configurado, sin datos de clientes y sin código.
2026-12-24: producto, finanzas, seguridad, API y UX revisaron el dossier en el board `keyvault-mcp`; los outputs están en `docs/reviews/`. Se incorporaron límites local/SaaS y el bootstrap quedó abierto como D-20.
2026-12-25: el titular dio permiso para cerrar D-20 y aprobó el resto de propuestas: MVP acotado (D-02), `$0.0001` como unidad interna y `$5` como mínimo de pack del piloto (D-09/D-10) y lint OpenAPI en CI. Bootstrap decidido: invitación humana one-time, enrollment, `unclaimed` con scope `agent:self`, claim humano. Licencia: inicialmente propuesta Apache-2.0.
2026-12-25 (instrucción posterior del titular): la licencia pasa a **PolyForm Noncommercial 1.0.0** (source-available, uso no comercial). Cualquier uso comercial requiere licencia separada negociada y por escrito con el titular, `@TheBoomerDev` en GitHub (`COMMERCIAL-LICENSE.md`); se registra como D-21.
