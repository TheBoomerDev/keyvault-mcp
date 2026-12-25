# UX/UI — interfaz humana

## Principios

La persona entiende qué agente pide qué, para cuál credencial, con qué acción, a qué destino, durante cuánto tiempo y qué cuesta. El valor secreto permanece oculto; ninguna pantalla lo muestra accidentalmente al abrir, copiar, exportar o consultar auditoría.

## Navegación

- **Overview:** vault health, agentes activos, peticiones pendientes y actividad reciente. El saldo aparece solo en una Console SaaS autenticada.
- **Credentials:** lista con alias, tipo, etiquetas de entorno, propietario, estado, última rotación y grants. El valor nunca se muestra en lista/búsqueda.
- **Agents:** identidad, estado, último uso, dispositivos, grants y acción de revocar.
- **Requests:** cola de aprobación.
- **Policies:** reglas por vault/agent/credential/action/destination/time/use count.
- **Audit:** eventos filtrables y exportación saneada.
- **Wallet (SaaS):** balance, ledger, top-up, autoRefill y referral.
- **Settings:** seguridad de sesión, backup, recovery, notificaciones y datos de facturación.

## Pantalla de aprobación

Resumen visual legible: agente verificado, credencial por alias, operación concreta, destino normalizado, campos que se enviarán, vigencia, número de usos, coste previsto, resultado esperado y riesgo. Botones separados `Denegar`, `Permitir una vez`, `Crear grant limitado`. Sin CTA confuso de aprobar permanentemente. Autoapprove solo desde una policy explícita creada por humano.

## Claim de agente SaaS

- El bootstrap y el claim son rutas SaaS posteriores; no existen en el piloto local.
- Mostrar identificador/huella, fecha de creación y actividad previa disponible.
- Claim requiere sesión humana autenticada y challenge de un solo uso, breve y revocable; transferir titularidad invalida challenges pendientes.
- Reclamar vincula la identidad al workspace. No concede grants, saldo, compra ni acceso a secretos automáticamente.
- Bootstrap (D-20): un `owner`/`admin` crea una invitación one-time en la Console; el operador la canjea en `POST /v1/agents/enroll` y obtiene una identidad `unclaimed` con scope `agent:self`. Sin alta anónima.
- Mientras `unclaimed` solo ve su identidad y pide claim challenge; catálogo, ejecución, approvals y wallet están denegados. Invitación y challenge expiran, son de un uso y revocables.

## Wallet y cobro (SaaS posterior)

La UI de wallet no se muestra en el piloto local. En SaaS usa pestañas **Actividad**, **Recargar**, **Afiliados**, **Facturación**. Separa saldo promocional y pagado; presenta tipo/concepto/cantidad del ledger y export. Packs `$1/$5/$10` siguen siendo hipótesis; Finanzas recomienda probar `$5` como mínimo de tarjeta con el payment mix real. AutoRefill requiere opt-in humano, umbral, máximo mensual, método y preview; cancelar con un clic. Mostrar importe cargado y créditos antes de confirmar. Las microacciones no se cobran vía Stripe una a una: el ledger interno descuenta unidades.

## Estados y accesibilidad

Empty states explican setup; pending/delayed/denied/expired/out-of-balance no se confunden con error. No revelar si existe credencial a un actor sin permiso. Teclado, focus visible, contraste WCAG AA y confirmaciones no basadas solo en color. Responsive para aprobar en móvil, con resúmenes; evitar enseñar secretos incluso en notificaciones push/email.

## No hacer

No copiar secreto en el dashboard por default, no incluirlo en enlaces, no mostrarlo en logs ni analytics, no activar recarga automática con un checkbox marcado, no ocultar el total/cap mensual, no usar UI de wallet como sustituto de policy de acceso.
