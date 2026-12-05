# Security Policy

## Scope
CASTA is a **prototype** for synthetic/public/authorized data. It is not hardened for production or for real privileged client data.

## Reporting a vulnerability
Please do **not** open a public issue. Contact the repository maintainer privately (see the GitHub profile) with steps to reproduce. Expect an acknowledgement within a few days; this is a student project, so there is no SLA.

## Implemented security and privacy controls
| Threat | Control | Test |
|---|---|---|
| Prompt injection in source documents | C7 sanitizer redacts instruction-like sentences before extraction; verifier treats all model output as untrusted | `InjectionTests`, `LLMExtractorTests` |
| Model hallucination / fabricated evidence | C1 verbatim source-span verification | `VerifyTests.test_fabricated_quote_is_blocked` |
| Data of unknown provenance | Manifest `origin` allow-list; whole case refused otherwise | `PrivacyGateTests` |
| Unintended data egress to an LLM API | Off by default; needs `CASTA_ALLOW_EXTERNAL_LLM=1` **and** an API key | `PrivacyGateTests` |
| Formula injection via exported CSV | Cell neutralisation (`csv_safe`) | `ExportTests.test_csv_formula_injection_neutralised` |
| Silent modification of the record | Hash-chained audit log, `audit-verify` | `AuditTests` |
| Secrets in repo | `.env.example` has no values; never commit a real `.env` or API key (there is no `.gitignore`, so check `git status` before every commit) | - |

## Known gaps (see docs/07-limitations.md)
No authentication or per-user access control, no encryption at rest, no PII redaction, and the audit chain is tamper-*evident* only (someone with write access can rewrite the whole chain).
