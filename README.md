# CASTA - Case Timelines You Can Trust

**Every entry sourced. Every decision human.**

**Prostasía CASTA (Chronology Assembly & Source-Tagging Assistant)**: a bounded, AI-enabled prototype that turns a personal-injury case file into a **source-cited, human-approved chronology**. It implements the **Document Intelligence Agentic AI Pipeline** pattern.

[![CI](https://github.com/OWNER/prostasia-casta/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/prostasia-casta/actions)
![python](https://img.shields.io/badge/python-3.10%2B-blue) ![deps](https://img.shields.io/badge/dependencies-none-brightgreen) ![license](https://img.shields.io/badge/license-MIT-lightgrey)

> Course project (CEN4010, Assignment 2). **Synthetic data only. Not legal advice. Not for real client data.**

## The problem
Paralegals hand-build chronologies from piles of documents. It is slow and error-prone, and attorneys depend on the result. A plain AI summarizer is the wrong answer: it can invent events, silently pick between conflicting dates, drift into legal conclusions, and cannot show its source. CASTA treats AI output as **untrusted candidates**: each must be verified against the source text, ambiguous ones are escalated, and **only a human can approve** what gets exported. See [docs/01-problem-briefing.md](docs/01-problem-briefing.md).

## What the prototype demonstrates
One end-to-end slice: **documents -> verified candidate events -> review/escalation -> approved, cited chronology -> final accept/send-back -> audit trail**.

| Stage | Behavior |
|---|---|
| Input | Case folder with `manifest.json` + text documents; refuses data of unknown origin |
| AI-assisted processing | Event extraction (offline rule-based by default; optional LLM adapter) |
| Controls | C1 source-span check, C2 scope guard, C3 date-in-quote, C4/C5 escalation flags, C6 conflict detection, C7 injection screen |
| Review / escalation | Approve / edit / reject / ask for more information; escalated items need a written justification; blocked items cannot be overridden |
| Output | `chronology.csv` + `chronology.md` (approved entries only, each with doc/page/verbatim quote), then an accept/send-back decision by the authorized reviewer, and a hash-chained `audit.jsonl` |

## Architecture at a glance
```
case folder -> ingest -> document store -> sanitize(C7) -> EXTRACTOR (untrusted) -> verify(C1-C5) -> conflicts(C6)
            -> state.json -> HUMAN REVIEW -> release gate -> chronology.csv/.md -> ACCEPT / SEND BACK
                      every stage ---------------------------------------------> audit.jsonl (hash chain)
```
How each element of the Document Intelligence pipeline maps to a module, the full diagram, and the control catalogue: [docs/03-architecture.md](docs/03-architecture.md) and [docs/04-design-decisions.md](docs/04-design-decisions.md).

## Quick start (from a clean clone)
Requirements: **Python 3.10+**. No packages to install.
```bash
git clone https://github.com/OWNER/prostasia-casta.git
cd prostasia-casta
python3 -m casta demo          # full scripted end-to-end run
python3 -m unittest discover -s tests -v   # 66 tests
```
(`make demo` / `make test` are equivalent shortcuts.) Optional: `pip install -e .` gives a `casta` command.

### Expected demo result
18 candidate events -> 13 DRAFT, 4 ESCALATED, 1 BLOCKED; 3 document-level findings (missing file, undated note, prompt injection); scripted review approves 13, rejects 3, parks 1 as a question; export writes 13 cited rows; a stand-in attorney accepts the chronology; audit chain verifies (51 entries). Output goes to `output/demo/`.

## Prerequisites
- **Python 3.10 or newer** (`python3 --version`). Nothing else: no packages, no database, no network.
- A terminal. Works on macOS, Linux and Windows (use `py -3` or `python` where `python3` is not defined).
- Optional: a GitHub account to view CI results; an Anthropic API key only if you choose the optional LLM extractor.

## Sample data and authorized-data guidance
- A complete **synthetic** case ships in `data/synthetic/case-001/` (10 fictional documents, including failure and adversarial cases). It contains no real person, provider or claim.
- To try your own data, create a folder with a `manifest.json` and `.txt` files with optional `[Page N]` markers (see the sample for the format). Each manifest entry needs `doc_id`, `filename`, `doc_type` and `origin`.
- `origin` must be `synthetic`, `public` or `authorized`; anything else is refused. **Never put real client or patient information in this repository, in issues, or in a fork.** Use real material only if you have explicit authorization and your own secure environment; this prototype has no authentication, encryption at rest or PII redaction (see [docs/07-limitations.md](docs/07-limitations.md)).
- `output/` can contain retained copies of source documents and is **not** excluded automatically (the repo has no `.gitignore`). Do not `git add` it; check `git status` before each commit.

## Demonstration path
Follow [docs/09-demonstration-guide.md](docs/09-demonstration-guide.md): a one-command demo, a step-by-step normal path, and eight exception paths with the exact expected output. The change history behind the design is in [docs/10-design-change-record.md](docs/10-design-change-record.md); why this approach over the alternatives is in [docs/12-alternatives-considered.md](docs/12-alternatives-considered.md); design diagrams (use case, sequence, state, class) are in [docs/13-uml-views.md](docs/13-uml-views.md).

## Using it step by step
```bash
python3 -m casta run --case data/synthetic/case-001 --out output/case1      # ingest + extract + verify
python3 -m casta status --out output/case1                                  # see every event and flag
python3 -m casta review --out output/case1 --reviewer "J. Smith"            # interactive a/e/r/s/q
#   or batch: --decisions data/synthetic/case-001/demo_decisions.json
python3 -m casta export --out output/case1 --actor "J. Smith"               # release gate applies
python3 -m casta accept --out output/case1 --by "A. Attorney" --decision accept   # or: --decision revise --note "..."
python3 -m casta audit-verify --out output/case1                            # verify the hash chain
```
In the interactive review, `a` approves, `e` edits, `r` rejects, `?` parks an entry that needs more information, `s` skips, `q` quits. Export is **refused** if nothing is approved, or if two approved entries disagree on the date of the same event. Acceptance is tied to the exported files: re-exporting or editing them clears or invalidates it.

## Configuration
`config/casta.json` (override path with `--config` or `CASTA_CONFIG`):

| Key | Default | Meaning |
|---|---|---|
| `confidence_threshold` | 0.7 | Below this, an event is escalated |
| `conflict_similarity` | 0.6 | Token-overlap threshold for cross-document conflict detection |
| `allowed_origins` | synthetic, public, authorized | Manifest `origin` values accepted; anything else refuses the case |
| `llm_model`, `llm_max_tokens`, `llm_timeout_s` | `claude-sonnet-5-5`, 4000, 60 | Only used by the optional LLM extractor |

### Optional LLM extractor (off by default)
```bash
cp .env.example .env     # then export the variables (the app does not read .env itself)
export CASTA_ALLOW_EXTERNAL_LLM=1 ANTHROPIC_API_KEY=...
python3 -m casta run --case data/synthetic/case-001 --provider llm
```
Page text is sent to the Anthropic API, so use synthetic/public/authorized data only. The model's output goes through the same verification as the rule-based path; fabricated quotes are blocked. **This path is tested offline with a fake transport and has not been exercised against the live API in this repo's validation.**

## Repository layout
```
casta/            implementation (ingest, extractors, verify, review, export, audit, cli)
config/           casta.json
data/synthetic/   case-001: 10 fictional docs incl. failure + adversarial cases, demo_decisions.json
tests/            66 unittest tests (functional, failure, security, human authority, audit)
docs/             01 problem, 02 requirements, 03 architecture, 04 decisions, 05 validation,
                  06 traceability, 07 limitations, 08 AI-assisted development log,
                  09 demonstration guide, 10 design change record, 11 discovery interview guide,
                  12 alternatives considered, 13 UML design views
.github/          CI workflow, issue + PR templates
LICENSE  CONTRIBUTING.md  CODE_OF_CONDUCT.md  SECURITY.md  CHANGELOG.md
```

## Evidence and limits
Validation evidence and observed behavior: [docs/05-validation-evidence.md](docs/05-validation-evidence.md). Requirement-to-code-to-test mapping: [docs/06-traceability-matrix.md](docs/06-traceability-matrix.md).

**Read [docs/07-limitations.md](docs/07-limitations.md) before drawing conclusions.** In short: one small synthetic case, no real-user study, `.txt` input only, keyword/regex heuristics, a templated (non-GenAI) report step, no feedback loop from corrections into extraction, no authentication or PII redaction, and an untested-against-live-API LLM adapter.

## Out of scope
Fault, causation, damages, valuation, negotiation, conflict-of-interest, and client/third-party communication. The system blocks these rather than implementing them.

## Links
| Item | Link |
|---|---|
| Repository | https://github.com/OWNER/prostasia-casta *(replace OWNER with your GitHub username)* |
| Solution Design Report (PDF) | *(add link or file path once submitted)* |
| Demonstration | Local run path: [docs/09-demonstration-guide.md](docs/09-demonstration-guide.md); recorded demo: *(add link)* |
| CI | `.github/workflows/ci.yml` (Python 3.10, 3.11, 3.12) |

## Contributing, security, license
See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Licensed under [MIT](LICENSE).
