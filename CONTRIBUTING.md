# Contribuir

- Licencia: PolyForm Noncommercial 1.0.0 (ver `LICENSE`); uso comercial solo con licencia negociada (`COMMERCIAL-LICENSE.md`). Las contribuciones se aceptan con DCO (`git commit -s`) y la aceptación de [`CLA.md`](./CLA.md) (borrador; concede al titular derechos de relicenciamiento comercial; revisión legal pendiente). Las contribuciones aceptadas quedan además bajo PolyForm NC.
- Vulnerabilidades: reporte privado vía GitHub Security Advisories (ver [`.github/SECURITY.md`](./.github/SECURITY.md)); no abrir issues públicos con detalles explotables.
- No incluir credenciales, tokens ni secretos reales en ejemplos, tests o issues.
- Gate local antes de abrir PR: `bash scripts/check_contract.sh`.
- Cambios de contrato: actualizar `openapi.yaml` y los docs del dossier en el mismo commit; no reescribir registros históricos de `docs/reviews/` ni `docs/REVIEW_SYNTHESIS.md` (añadir bloques fechados).
- Decisiones abiertas: registrar en `docs/DECISIONS.md`; no inventar mecanismos no decididos.
