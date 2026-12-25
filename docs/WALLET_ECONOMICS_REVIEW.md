# Wallet economics review

**Date:** 2026-12-24  
**Scope:** review of proposed wallet pricing and operating economics. This is a document review; there is no implemented billing system or customer data.

## Verdict

The proposed `$0.0001` per billable action and `$1/$5/$10` packs can be tested in a constrained pilot. They do not establish profitability or readiness for live billing. Unit execution costs, actual payment mix, seller jurisdiction/currency, and willingness to pay are unknown.

## Payment fee sensitivity

The dossier uses Stripe's published US domestic card reference of `2.9% + $0.30` per transaction. These calculations are conditional on that assumption:

| Pack | Estimated fee | Fee as share of sale | Net before all other costs | Nominal actions at $0.0001 |
|---:|---:|---:|---:|---:|
| $1 | $0.329 | 32.9% | $0.671 | 10,000 |
| $5 | $0.445 | 8.9% | $4.555 | 50,000 |
| $10 | $0.590 | 5.9% | $9.410 | 100,000 |

Under this assumption the fixed fee share falls below 10% at a transaction amount of about `$4.23`. Net proceeds still need to cover execution, KMS/infra, support, fraud, refunds, taxes and the obligation to provide future service for outstanding paid credits. A `$1` welcome grant is 10,000 nominal actions; its real cost cannot be estimated until execution costs are measured.

## Findings and recommendations

1. **Keep the unit price provisional.** Measure variable cost by operation type and define the billable event before freezing a price. Do not charge denied requests, validation failures or idempotent retries. Use integer ledger units and ensure retries cannot debit twice.
2. **Do not make `$1` the default card top-up.** Its fixed fee consumes 32.9% under the cited scenario. Evaluate `$5` as the initial minimum using the actual payment mix; retain `$1` only for a capped experiment or a lower-cost payment method.
3. **Separate paid, promotional and pending credits** in the ledger, UI, expiry/refund rules and reconciliation. Limit welcome/referral credits by verified person/workspace and pilot budget; reverse fraudulent grants.
4. **Defer uncapped loyalty and auto-refill.** Any loyalty experiment needs a cap, calculation base, eligibility, reset behavior for cancellation/payment failure, and per-top-up limit. Auto-refill needs explicit human opt-in, threshold, cycle cap, notices and easy cancellation.
5. **Resolve prepaid-balance policy before live charges:** refunds, account closure, residual balances, inactivity, insolvency, currency, VAT and supported jurisdictions. The current docs correctly mark these as legal/provider gates, not settled decisions.
6. **Run a four-week design-partner pilot** with 5–10 users. Measure successful operations, variable cost by type, failures/retries, top-up conversion, support and refunds. Model pack mix and contribution margin before publishing prices.

## Evidence and limits

Reviewed `README.md`, `docs/BUSINESS_ANALYSIS.md`, `SPEC.md` and `docs/DECISIONS.md`. The fee arithmetic was independently recalculated with Python using the stated US card fee assumption. This review does not establish market demand, profitability, Stripe acceptance or legal compliance.

## Resolución del titular (2026-12-25)

- `$0.0001` por acción se mantiene como unidad interna provisional, no como precio público (D-09).
- `$5` será el pack mínimo del piloto; `$1` solo experimento acotado o método de pago de menor coste (D-10).
- Bonus de bienvenida/afiliados y autoRefill siguen siendo hipótesis: requieren topes, antifraude y datos del piloto de 5-10 design partners.
- Gate: medir coste por tipo de operación, payment mix, conversión y refunds antes de publicar precios.
