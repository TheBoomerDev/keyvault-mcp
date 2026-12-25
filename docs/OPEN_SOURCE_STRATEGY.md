# Open Source Strategy

## Objetivo

Que cualquier persona pueda self-hostear y auditar un gestor seguro de acceso para agentes. El core tiene valor completo sin cuenta ni SaaS. Los adaptadores de LLM/clientes no son propietarios ni condicionados a un proveedor.

## Repositorio y paquetes propuestos

- `core`: vault, policies, grants, audit y ejecución tipada; open source.
- `mcp-stdio`: adapter local; open source.
- `api`: contrato OpenAPI y casos de uso comunes; open source salvo que el threat model exija separar un servicio SaaS específico.
- `console-local`: UI humana local; open source.
- `cloud-control-plane`: SaaS tenant/workload/billing, separado de runtime local. Si parte del servicio es cerrado, declararlo claramente y no simular una licencia abierta.
- `integrations`: adapters pequeños revisables, permisos explícitos y test vectors sin secretos reales.

## Distribución

1. Source auditable y versionado con tags firmados.
2. Paquetes reproducibles y SBOM; checksums y provenance públicos.
3. Release notes de seguridad y política de divulgación coordinada.
4. Registro público de vulnerabilidades y matriz de plataformas probadas.
5. Instalación default local-only; README explica socket/loopback, backups y límite ante malware/root.

## Licencia (decidida 2026-12-25)

Apache-2.0 para `core`, `mcp-stdio`, `api`, `console-local` e `integrations`: permisiva, con concesión expresa de patentes. `cloud-control-plane` es un despliegue separado; si se mantiene cerrado se declara explícitamente y no se simula una licencia abierta. Contribuciones con DCO y provenance conservada. El titular aprobó esta dirección; queda revisión legal y de provenance antes del primer release público.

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

Revisión de licencia, provenance y riesgo de distribución antes de primer release; auditoría independiente de vault/executor antes de marcar beta. El repo privado `TheBoomerDev/keyvault-mcp` ya existe con el dossier y el gate de CI; aún no hay código.
