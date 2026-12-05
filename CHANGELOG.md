# Changelog
All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/).

## [0.3.0] - 2026-11-30
### Added
- docs/11 discovery interview guide and notes template; docs/12 alternatives considered; docs/13 UML views (use case, sequence, state, class); user stories with acceptance criteria in docs/02.
- Project title and tagline updated (CASTA: Case Timelines You Can Trust).

## [0.2.1] - 2026-11-22
### Fixed
- Same-day chronology rows are now ordered by parsed 12-hour clock time, with untimed entries last (previously ordered by time text).
### Added
- docs/09 demonstration guide (normal and exception paths with real expected output) and docs/10 design change record.
- README: prerequisites, sample/authorized data guidance, demonstration path, links section. 66 tests total.

## [0.2.0] - 2026-11-14
### Added
- `question` review action and `NEEDS_INFO` status (park an entry that needs more information).
- `casta accept`: authorized reviewer accepts the exported chronology or sends it back; bound to a hash of the export and invalidated by any change.
- Document store: byte-identical copies of ingested sources in `output/<case>/documents/`, with file type and submission time.
- 10 new tests (63 total); docs/03 rewritten in Document Intelligence pipeline vocabulary; decisions D-17..D-20; requirement FR-11.

## [0.1.0] - 2026-11-14
### Added
- Bounded prototype: ingest -> sanitize -> extract -> verify -> flag -> human review -> gated export -> audit.
- Rule-based extractor (offline, deterministic) and optional LLM extractor (opt-in, untrusted-output boundary).
- Controls C1-C7: source-span verification, scope guard, date-in-quote, date sanity, confidence threshold,
  cross-document conflict detection, prompt-injection screen.
- Hash-chained audit log with `audit-verify`.
- Synthetic case `SYN-2025-0001` (10 documents, includes failure and adversarial cases).
- 53 automated tests at 0.1.0 (63 from 0.2.0); GitHub Actions CI; documentation set under `docs/`.
