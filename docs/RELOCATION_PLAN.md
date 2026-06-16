# Task 4 — Relocate the table-build pipeline to `odsp-data`

_Drafted 2026-06-15. **Plan only — no files moved/deleted until approved.**_

Goal: make `odsp` a pure *serving* layer (like geobr), with the raw-DB → cached
artifact pipeline living in the `odsp-data` repo.

## Inventory

The two import engines are **dual-purpose**: their `cached = TRUE` branch is the
live read path used by the public readers; their `cached = FALSE` branch is the
build-from-DB pipeline that no user can run (it needs
`data-raw/DB_ORIGEM_DESTINO_SP`, which never ships).

| Code | Lines | Role | Disposition |
|------|-------|------|-------------|
| `R/import_pod_tables.R` `cached=TRUE` branch | ~20 | read path | **keep** (refactor into a reader) |
| `R/import_pod_tables.R` `connect_pod_db`, `pod_table_*`, `get_pod_table`, `cached=FALSE` branch | ~410 | build engine | **move** to odsp-data |
| `R/import_pod_travel_table.R` `cached=TRUE` branch | ~20 | read path | **keep** |
| `R/import_pod_travel_table.R` build engine | ~370 | build engine | **move** |
| `cached/run.R` | — | build driver | **move** |
| `R/utils.R` `ipc_fipe_adjust`, builder `globalVariables` | — | build-only | **move** with the builders |
| Suggests: DBI, RSQLite, janitor, purrr, stringr, tidyr | — | build-only (used *only* in the two engines) | **drop** from odsp DESCRIPTION |

Kept in odsp regardless (standard bundled-data convention): `data/*.rda` + the
`data-raw/` scripts that build the bundled `sf` boundaries and `od_dictionary`
(`shapes.R`, `dictionary.R`, `DATASET.R`). Those build *shipped package data*,
not the downloaded tables, so they stay.

## Public API impact (decision required)

`read_od_table()` / `read_od_travel_table()` currently expose `cached = TRUE`.
Once the builders leave, `cached = FALSE` cannot work. Two options:

- **A (recommended): drop the `cached` argument.** Readers become pure cached
  readers (`year`, `geo`, `tables`, `refresh`). Cleanest "serving layer". A
  breaking change, but the package is pre-1.0 and not yet on CRAN, and the
  removed path was unusable for everyone anyway. Note in `NEWS.md`.
- **B: keep `cached`, error on `FALSE`** with a message pointing to odsp-data.
  Non-breaking signature, but keeps a dead argument forever.

## Sequencing (each step reversible, tested before the next)

1. Branch.
2. **Extract** the `cached = TRUE` read paths into small readers in odsp (e.g.
   `R/read_cached_tables.R`); point `read_od_table()`/`read_od_travel_table()`
   at them. Behaviour identical for the cached path. document() + test().
3. **Remove** `connect_pod_db`, `pod_table_*`, `get_pod_table`, and the
   `cached = FALSE` branches from odsp. Drop the now-unused Suggests. Apply the
   chosen API option (A/B) + roxygen + `NEWS.md`. document() + test() + check().
4. **Land in odsp-data**: the moved builders + `run.R` as a build script;
   verify it regenerates artifacts whose md5 match `od_data_manifest()` (the
   manifest is the contract between the two repos). Document the build + release
   procedure in odsp-data's README.

## Acceptance

- odsp tarball no longer contains DB/build code; `R CMD check` clean.
- `od_data_manifest()` md5s still match the artifacts odsp-data produces.
- `read_od_table()` / `read_od_travel_table()` behave identically for end users.
