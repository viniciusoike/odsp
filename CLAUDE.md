# CLAUDE.md

Guidance for working in the `odsp` R package. See `dev/PROJECT_BRIEF.md`
for the goal, how the related repos fit together, and the roadmap.

## What this package is

`odsp` provides tidy access to the **São Paulo Origin-Destination
Survey** (*Pesquisa Origem-Destino*, “POD”), run by Metrô-SP. It is the
consolidated successor to the older `tidypod` package. Three data
layers:

1.  **Aggregated tables** —
    [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md),
    [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md).
    Curated, *derived* zone-level summaries. Downloaded on first use and
    disk-cached.
2.  **Spatial boundaries** —
    [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
    [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md).
    `sf` objects: 2017 is bundled, later waves are downloaded from their
    release and cached.
3.  **Microdata + survey designs** —
    [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
    fetches the official `.sav` directly from Metrô’s open-data portal
    and caches it;
    [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
    reads it (downloads automatically when `path = NULL`, or reads a
    user-supplied `.sav`) and
    [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
    builds the design. odsp streams from the canonical source — it does
    not re-host the microdata.

## Architecture

- `R/read_od.R` — public table/boundary readers,
  [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md),
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md),
  year validation (`check_od_year()`).
- `R/cache.R` — download-and-cache layer (`od_cache_dir/list/clear`,
  `od_cache_fetch()`, `od_data_source()`, `od_cache_url()`).
- `R/read_microdata.R` — microdata downloader
  ([`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md),
  `od_microdata_manifest/url()` — per-wave zip URL + in-archive `.sav`
  path, source overridable via `odsp.microdata_url` /
  `ODSP_MICRODATA_URL`), reader, and `survey` design builder.
- `R/read_cached_tables.R` — **internal** cached-table readers
  (`read_cached_pod_tables()`, `read_cached_pod_travel_tables()`) that
  fetch the pre-built artifacts and shape them for the public readers.
  odsp is a pure serving layer; the raw-database build pipeline lives in
  the `odsp-data` repo.
- `R/data.R` — roxygen docs for bundled datasets. `R/utils.R` —
  [`globalVariables()`](https://rdrr.io/r/utils/globalVariables.html).
- `data/` — bundled `sf` boundaries + `od_dictionary` (`.rda`, xz).
- `data-raw/` — scripts that build the **bundled** data (`shapes.R`,
  `dictionary.R`, `DATASET.R`). Needs the raw Metrô shapefiles, which
  are **not** in the repo; they live on the T7 drive under
  `$DATA_ROOT/odsp/raw/`.
- The table build pipeline, the built artifacts and the integrity
  manifest live in the
  [`odsp-data`](https://github.com/viniciusoike/odsp-data) repo under
  `build/` and `data/`. odsp ships no build code.

## Data hosting (important)

Tabular data is NOT bundled; it is fetched from `od_data_source()` and
cached. The assets live in one GitHub Release per survey wave
(`data-2017`, `data-2023`) on the public
[`odsp-data`](https://github.com/viniciusoike/odsp-data) repo.

To publish updated data: rebuild the artifacts in the `odsp-data` repo
(`Rscript build/run.R`, or `build/run_2023.R`), then upload them to that
wave’s release
(`gh release create data-<year> --repo viniciusoike/odsp-data <files>`).
Regenerate the integrity manifest there (`Rscript build/manifest.R`) and
paste the result into `od_data_manifest()` in `R/cache.R`. The manifest
md5s must match the published assets or downloads fail their integrity
check. Override the source without a code change:
`options(odsp.data_url = "...")` or env var `ODSP_DATA_URL`.

## Conventions

- roxygen2 with markdown (`Roxygen: list(markdown = TRUE)`). After any
  change to roxygen comments or exports, run `devtools::document()` and
  commit the regenerated `NAMESPACE` and `man/`.
- testthat 3rd edition. Network-free tests live in `tests/testthat/`; do
  not add tests that hit the network in CI.
- Internal functions: mark with `#' @keywords internal` + `#' @noRd`.
- Every public reader takes `year` and validates it via
  `check_od_year()`, so adding a wave never breaks the API.
- R style (from the user’s global config): RStudio-style section headers
  `# Section ----` / `## Subsection ----` filled to ~76 chars. No
  box-style `====` comment borders. Concise comments.

## Common commands

``` r

devtools::load_all()      # load the package
devtools::test()          # run tests (set options(odsp.cache_dir=tempdir()))
devtools::document()      # regenerate NAMESPACE + man/
devtools::check()         # full R CMD check
```

## Faithful vs derived

[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
returns *editorial* aggregations (age → young/adult/elder, jobs → broad
sectors, income bands, etc.). These definitions live in the
`pod_table_*` builders in `odsp-data` and are documented in
`od_dictionary`. Keep this distinction explicit: the canonical,
unaggregated source is the microdata.
