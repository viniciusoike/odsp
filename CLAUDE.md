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
3. **Microdata + survey designs** — `download_od_microdata()` fetches the
   official `.sav` directly from Metrô's open-data portal and caches it;
   `read_od_microdata()` reads it (downloads automatically when `path = NULL`, or
   reads a user-supplied `.sav`) and `od_survey_design()` builds the design.
   odsp streams from the canonical source — it does not re-host the microdata.

## Architecture

- `R/read_od.R` — public table/boundary readers, `list_od_tables()`,
  `od_available_years()`, year validation (`check_od_year()`).
- `R/cache.R` — download-and-cache layer (`od_cache_dir/list/clear`,
  `od_cache_fetch()`, `od_data_source()`, `od_cache_url()`).
- `R/read_microdata.R` — microdata downloader (`download_od_microdata()`,
  `od_microdata_manifest/url()` — per-wave zip URL + in-archive `.sav` path,
  source overridable via `odsp.microdata_url` / `ODSP_MICRODATA_URL`), reader,
  and `survey` design builder.
- `R/read_cached_tables.R` — **internal** cached-table readers
  (`read_cached_pod_tables()`, `read_cached_pod_travel_tables()`) that fetch the
  pre-built artifacts and shape them for the public readers. odsp is a pure
  serving layer; the raw-database build pipeline lives in the `odsp-data` repo,
  not here (see `docs/RELOCATION_PLAN.md`).
- `R/clean_pod_survey.R`, `R/pod_microdata_table.R`, `R/pod_tables_overall.R` —
  internal/experimental survey helpers, not part of the public path.
- `R/data.R` — roxygen docs for bundled datasets. `R/utils.R` —
  `globalVariables()`.
- `data/` — bundled `sf` boundaries + `od_dictionary` (`.rda`, xz).
- `data-raw/` — scripts that build the **bundled** data (`shapes.R`,
  `dictionary.R`, `DATASET.R`). Needs the raw Metrô shapefiles, which are
  **not** in the repo. (The table-artifact build and integrity manifest live in
  `odsp-data`, not here.)
- The raw-database build pipeline and the built artifacts now live in the
  [`odsp-data`](https://github.com/viniciusoike/odsp-data) repo under `build/`
  and `data/`. odsp itself ships no build code or data. (`cached/` is still
  `.Rbuildignore`'d as a local scratch dir if one is ever recreated.)

## Data hosting (important)

Tabular data is NOT bundled; it is fetched from `od_data_source()` and cached.
The assets live in the **`data-2017` GitHub Release on the public
[`odsp-data`](https://github.com/viniciusoike/odsp-data) repo** (data is hosted
separately from the package code). Verified anonymously downloadable.

To publish updated data: rebuild the artifacts in the `odsp-data` repo
(`Rscript build/run.R`), then upload `data/*` to a release on `odsp-data`
(`gh release create <tag> --repo viniciusoike/odsp-data <files>`). Regenerate
the integrity manifest there (`Rscript build/manifest.R`) and paste the result
into `od_data_manifest()` in `R/cache.R` — the manifest md5s must match the
published assets or downloads fail their integrity check. Future survey years
get their own release tag. Override the source without a code change:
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
`pod_table_*` builders (now in `odsp-data`, staged under `cached/`) and are
documented in `od_dictionary`. Keep this distinction explicit: the canonical,
unaggregated source is the microdata.
