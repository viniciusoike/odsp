# CLAUDE.md

Guidance for working in the `odsp` R package. See `docs/PROJECT_BRIEF.md` for the
strategic context and roadmap.

## What this package is

`odsp` provides tidy access to the **São Paulo Origin-Destination Survey**
(*Pesquisa Origem-Destino*, "POD"), run by Metrô-SP. It is the consolidated
successor to the older `tidypod` package. Three data layers:

1. **Aggregated tables** — `read_od_table()`, `read_od_travel_table()`. Curated,
   *derived* zone-level summaries. Downloaded on first use and disk-cached.
2. **Spatial boundaries** — `read_od_zones()`, `read_od_districts()`,
   `read_od_municipalities()`. Bundled `sf` objects.
3. **Microdata + survey designs** — `read_od_microdata()` (reader-only; user
   supplies their own Metrô `.sav`) and `od_survey_design()`.

## Architecture

- `R/read_od.R` — public table/boundary readers, `list_od_tables()`,
  `od_available_years()`, year validation (`check_od_year()`).
- `R/cache.R` — download-and-cache layer (`od_cache_dir/list/clear`,
  `od_cache_fetch()`, `od_data_source()`, `od_cache_url()`).
- `R/read_microdata.R` — microdata reader + `survey` design builder.
- `R/import_pod_tables.R`, `R/import_pod_travel_table.R` — **internal** engines
  (`import_pod_*`, `pod_table_*`) that build the tables from the SQLite database
  or read the cached artifacts. Not exported.
- `R/clean_pod_survey.R`, `R/pod_microdata_table.R`, `R/pod_tables_overall.R` —
  internal/experimental survey helpers, not part of the public path.
- `R/data.R` — roxygen docs for bundled datasets. `R/utils.R` —
  `globalVariables()` + deflator constants.
- `data/` — bundled `sf` boundaries + `od_dictionary` (`.rda`, xz).
- `data-raw/` — scripts that build the bundled data (`shapes.R`, `pod_tables.R`,
  `dictionary.R`, `DATASET.R`). Needs the raw Metrô DB/shapefiles, which are
  **not** in the repo.
- `cached/` — the data artifacts (git-ignored); published as GitHub Release
  assets, not shipped in the package tarball.

## Data hosting (important)

Tabular data is NOT bundled; it is fetched from `od_data_source()` and cached.
The assets live in the **`data-2017` GitHub Release on the public
[`odsp-data`](https://github.com/viniciusoike/odsp-data) repo** (data is hosted
separately from the package code). Verified anonymously downloadable.

To publish updated data: upload assets to a release on `odsp-data` (clone it,
or `gh release create <tag> --repo viniciusoike/odsp-data <files>`); the source
files are produced by `cached/run.R` + `data-raw/`. Future survey years get
their own release tag. Override the source without a code change:
`options(odsp.data_url = "...")` or env var `ODSP_DATA_URL`.

The old `tidypod` mirror is no longer used and can be archived.

## Conventions

- roxygen2 with markdown (`Roxygen: list(markdown = TRUE)`). After any change to
  roxygen comments or exports, run `devtools::document()` and commit the
  regenerated `NAMESPACE` and `man/`.
- testthat 3rd edition. Network-free tests live in `tests/testthat/`; do not add
  tests that hit the network in CI.
- Internal functions: mark with `#' @keywords internal` + `#' @noRd`.
- Every public reader takes `year` and validates it via `check_od_year()`, even
  while only 2017 is supported — this keeps the API stable as years are added.
- R style (from the user's global config): RStudio-style section headers
  `# Section ----` / `## Subsection ----` filled to ~76 chars. No box-style
  `====` comment borders. Concise comments.

## Common commands

```r
devtools::load_all()      # load the package
devtools::test()          # run tests (set options(odsp.cache_dir=tempdir()))
devtools::document()      # regenerate NAMESPACE + man/
devtools::check()         # full R CMD check
```

## Faithful vs derived

`read_od_table()` returns *editorial* aggregations (age → young/adult/elder,
jobs → broad sectors, income bands, etc.). These definitions live in the
`pod_table_*` builders and are documented in `od_dictionary`. Keep this
distinction explicit: the canonical, unaggregated source is the microdata.
