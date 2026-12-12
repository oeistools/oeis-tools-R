# oeis.tools plan

## Status

- **0.3.1 accepted on CRAN** (first release; submitted 2026-09-26 from commit
  `69a2a93`, tag `v0.3.1`). README now carries CRAN badges and
  `install.packages("oeis.tools")`.
- GitHub release `v0.3.1` published 2026-10-13.

## Next steps

### Next version (0.3.2 or later)

- Remove `lintr` from `Suggests` in DESCRIPTION. Nothing in `R/`, `tests/` or
  `vignettes/` uses it; only the lint workflow does, and that installs it
  separately (`extra-packages: any::lintr`).
- Tidy the stray blank line between bullets in the 0.3.0 "Documentation"
  section of `NEWS.md`.

### Port from OEIS.R (archived 2026-12-12)

`OEIS.R` (github.com/EnriquePH/OEIS.R, 0.2.0) is superseded by this package.
It read the old internal format; port its features that `oeis.tools` still
lacks, using the JSON API:

- Search: `OEIS_search_url()` → an `oeis_search(query)` that returns ids and
  names (`https://oeis.org/search?q=…&fmt=json`).
- Size of the database: `OEIS_total_sequences()`.
- `Sequence` fields not kept yet: extensions (`OEIS_extensions()`, JSON
  `ext`), former A-number (`OEIS_formerly()`) and status (`OEIS_status()`).
- Cross-reference helpers on the `xref` lines: «Cf.» lists (`OEIS_cf()`),
  adjacent sequences (`OEIS_seqs_adjacent()`) and «Sequence in context»
  (`OEIS_seqs_in_context()`); today only `get_xref_ids()` exists.
- A one-row data frame of a sequence's fields (`OEIS_df()`).

Not ported: `OEIS_xml()`, `OEIS_internal_format()` (old page format) and
`OEIS_mathematica()` (already in `Sequence$mathematica`).
