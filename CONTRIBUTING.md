# Contributing

Thanks for helping improve CASTA. This is a bounded teaching prototype, so contributions are welcome but scope is deliberately narrow.

## Ground rules
1. **Synthetic, public, or authorized data only.** Never commit real client or patient information. The ingest step refuses any other `origin`.
2. **Do not weaken a control to make a test pass.** Controls C1-C7 (see `docs/03-architecture.md`) exist for stakeholder-safety reasons. Changing one requires updating `docs/04-design-decisions.md` and `docs/06-traceability-matrix.md` in the same PR.
3. **Human authority is not negotiable.** Only `casta/review.py` may set `Status.APPROVED`, and only a person may accept the finished chronology (`casta/acceptance.py`). Do not add bulk auto-approve paths.
4. **Stay in scope.** Fault, causation, damages, valuation, negotiation, conflicts-of-interest and client/third-party communication are out of scope.

## Workflow
```bash
git clone <your-fork-url> && cd prostasia-casta
python3 -m unittest discover -s tests -v    # must pass
python3 -m casta demo                       # must succeed
```
- Branch from `main`, keep PRs small, and fill in the PR template.
- Add or update tests for every behavior change (success **and** failure path).
- Python 3.10+, standard library only. A new dependency needs a written justification in `docs/04-design-decisions.md`.
- Style: PEP 8, type hints on public functions, docstrings stating *why* for each control.

## AI-assisted contributions
Allowed and expected in this project, with discipline: review every generated line, run it, and add a short entry to `docs/08-ai-assisted-development-log.md` when AI materially shaped a design or caught/caused a defect. You remain responsible for the code you submit.

## Reporting problems
Use the issue templates. For security issues see `SECURITY.md`.
