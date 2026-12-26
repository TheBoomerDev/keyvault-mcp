# Estrategia de apertura y licenciamiento (source-available)

## Objetivo

Que cualquier persona pueda self-hostear y auditar un gestor seguro de acceso para agentes. El core tiene valor completo sin cuenta ni SaaS. Los adaptadores de LLM/clientes no son propietarios ni condicionados a un proveedor.

## Repositorio y paquetes propuestos

- `core`: vault, policies, grants, audit y ejecución tipada; source-available (PolyForm Noncommercial 1.0.0).
- `mcp-stdio`: adapter local; source-available (PolyForm Noncommercial 1.0.0).
- `api`: contrato OpenAPI y casos de uso comunes; source-available (PolyForm Noncommercial 1.0.0) salvo que el threat model exija separar un servicio SaaS específico.
- `console-local`: UI humana local; source-available (PolyForm Noncommercial 1.0.0).
- `cloud-control-plane`: SaaS tenant/workload/billing, separado de runtime local. Su licencia se declara explícitamente (no se simula una licencia abierta).
- `integrations`: adapters pequeños revisables, permisos explícitos y test vectors sin secretos reales; PolyForm Noncommercial 1.0.0.

## Distribución

1. Source auditable y versionado con tags firmados.
2. Paquetes reproducibles y SBOM; checksums y provenance públicos.
3. Release notes de seguridad y política de divulgación coordinada.
4. Registro público de vulnerabilidades y matriz de plataformas probadas.
5. Instalación default local-only; README explica socket/loopback, backups y límite ante malware/root.

## Licencia (decidida 2026-12-25; actualizada a no comercial)

PolyForm Noncommercial 1.0.0 (`SPDX: PolyForm-Noncommercial-1.0.0`) para `core`, `mcp-stdio`, `api`, `console-local`, `integrations` y la documentación: **source-available**, uso no comercial permitido (investigación, estudio, proyectos personales, docencia, organismos sin ánimo de lucro). **Cualquier uso comercial —producto o servicio de pago, SaaS gestionado, distribución comercial o integración en una oferta comercial— requiere una licencia comercial separada negociada y por escrito con el titular (`@TheBoomerDev` en GitHub; ver `COMMERCIAL-LICENSE.md`).** Contribuciones con DCO y provenance conservada; el titular no relicencia contribuciones a términos comerciales sin acuerdo con sus autores. `cloud-control-plane` es un despliegue separado y su licencia se declara explícitamente. Queda revisión legal y de provenance antes del primer release público.

## Frontera cloud

El SaaS vende operación, colaboración, identidad y servicio gestionado. No extrae en secreto el vault self-hosted, no fuerza sincronización y no requiere una llamada remota para desbloquear la bóveda local. Los bridges remotos se instalan de forma explícita con workload token revocable y alcance reducido.

## Seguridad OSS

- Reproducible builds, firma de releases, attestations, SBOM y revisión de dependencias.
- Código de crypto mínimo; usar bibliotecas mantenidas y review experto.
- Fuzz de parser/import; tests de canary secret en stdout/logs/telemetry.
- Threat model público con límites; no afirmar “zero knowledge” ni “military grade” sin definición y evidencia.
- Security policy que define versiones soportadas, ventana de divulgación y contacto.
- Ningún ejemplo usa credenciales reales ni callbacks que filtran plaintext.

## Funnel de adopción

Documentación neutral MCP + examples para clientes distintos; plantilla de CI sandbox; un adapter útil; quickstart self-host; luego SaaS beta voluntaria. No usar auto-claim/bonus como sustituto de demanda. Medir instalación exitosa, repetición de uso, aprobación humana y retención antes de referral.

## Gate

Revisión legal de PolyForm Noncommercial 1.0.0 y del texto de licencia comercial, provenance y riesgo de distribución antes de primer release; auditoría independiente de vault/executor antes de marcar beta. El repo público `TheBoomerDev/keyvault-mcp` ya existe con el dossier y el gate de CI; aún no hay código.
