# Technical / legal audit checklist

This is a checklist for future evidence. It does not assert that the controls have passed.

## Product and privacy
- [ ] Data inventory by local/managed mode; purposes, retention and deletion paths.
- [ ] DPIA/privacy review if usage/audit or identity data creates high risk.
- [ ] Controller/processor roles, DPA, subprocessor list, international transfers and incident notice.
- [ ] User-facing terms define action metering, credits, refund, closure, residual balances and tax.
- [ ] No credential or auth token enters analytics/support/email/chat.

## Security
- [ ] Threat model and abuse cases reviewed by an independent security specialist.
- [ ] Crypto library, KDF parameters, key rotation and backup/restore reviewed and evidenced.
- [ ] Canary tests prove redaction across stdout/stderr/logs/traces/DB/crash reports.
- [ ] Grant/revocation and approval step-up behavior tested.
- [ ] SSRF, DNS rebinding, egress, shell injection and parser fuzz review.
- [ ] Cross-tenant negative tests and support break-glass audit.
- [ ] Incident response, vulnerability intake and release support windows.

## OSS supply chain
- [ ] Third-party asset/dependency license inventory and provenance.
- [ ] Source-available license (PolyForm Noncommercial 1.0.0) and commercial license terms reviewed with counsel; inbound contribution/patent policy defined.
- [ ] SBOM, reproducible build, signed tags/artifacts and checksum published.
- [ ] Public security policy and vulnerability disclosure contact.

## Billing
- [ ] Stripe account country, payment method, fees and minimum accepted transaction verified.
- [ ] Packs/credits satisfy Stripe agreement and law in launch jurisdictions.
- [ ] Ledger idempotence, reservations, refunds/disputes and webhook replay tested in test mode.
- [ ] Bonus, referral, expiration and autoRefill consent/cancellation rules explicit.
- [ ] Tax-inclusive/exclusive display, receipts, VAT, accounting and unclaimed credit liability checked.

## Release
- [ ] Local-only secure defaults documented; no public bind by default.
- [ ] No production secrets in examples or test fixtures.
- [ ] Vulnerability and data deletion tests pass.
- [ ] Independent go/no-go from product owner and security reviewer.
