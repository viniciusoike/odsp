# odsp (development version)

* Added the 2023 survey wave. `read_od_table(year = 2023)` and
  `download_od_table(year = 2023)` serve the 2023 zone table, with the same
  columns as 2017.
* `read_od_zones()`, `read_od_districts()`, and `read_od_municipalities()`
  serve the 2023 boundaries with `year = 2023`. They are downloaded from the
  `data-2023` release and cached; the 2017 boundaries stay bundled.
* The 2023 zone table is built from Metrô's revised site tables of 19 February
  2025.
* `read_od_travel_table()` and `download_od_travel_table()` now error clearly
  for 2023, which has no travel tables in odsp yet.
* Added the 2023 microdata. `download_od_microdata(2023)` and
  `read_od_microdata(year = 2023)` fetch Metrô's revised release of 19 February
  2025 (about 200 MB).
* `read_od_microdata()` fills the blank `id_dom` of the first 2023 record, so
  `od_survey_design()` no longer counts that household twice.
* `download_od_microdata()` allows up to an hour for the download and reports
  the underlying error when it fails. `odsp.microdata_url` accepts a `{year}`
  placeholder.
* `od_survey_design(level = "trip")` drops people who made no trips. The 2017
  trip design failed on their missing weights.
* `read_od_microdata(labelled = TRUE)` converts only columns with value labels.
  It no longer turns numeric columns such as `duracao` and `distancia` into
  factors, and it reads the 2023 interview date. The first-record flags become
  plain numbers, and 2023 yes/no columns coded `"S"`/`"N"` map to their
  `Sim`/`Nao` labels.
* `read_od_microdata()` returns ASCII column names (`raca`, not `raça`).
* Each survey year now downloads from its own odsp-data release
  (`data-2017`, `data-2023`). `odsp.data_url` accepts a local directory and a
  `{year}` placeholder; a local directory that does not exist fails with a
  clear error.
* A cached file that no longer matches its checksum is downloaded again.
* `read_od_microdata()` returns lower-case column names, so
  `od_survey_design()` finds the weights of the 2023 file (`Fe_dom`,
  `Fe_fam`, `Fe_via`).
* Year errors now use cli.

# odsp 0.0.1

First working version, consolidating the code previously developed in `tidypod`
into a single, public-facing package.

## Data access

* `read_od_table()` and `read_od_travel_table()` import the curated, zone-level
  POD tables. Data is downloaded on first use and cached on disk.
* `download_od_table()` and `download_od_travel_table()` pre-fetch and cache the
  table assets for offline or scripted use, mirroring `download_od_microdata()`.
  Downloads are verified against a bundled checksum manifest.
* `read_od_table()` / `read_od_travel_table()` no longer take a `cached`
  argument. odsp is now a pure serving layer: the raw-database build pipeline
  lives in the [odsp-data](https://github.com/viniciusoike/odsp-data) repo, so
  the tables are always read from the cached, downloaded artifacts.
* `read_od_zones()`, `read_od_districts()`, and `read_od_municipalities()` return
  the survey boundaries as `sf` objects.
* `list_od_tables()` and `od_available_years()` describe what is available.
* `od_dictionary` documents the (derived) variables produced by
  `read_od_table()`.

## Microdata

* `download_od_microdata()` downloads the Metrô-SP household-travel microdata
  directly from the official open-data portal and caches the `.sav` on disk. The
  microdata is streamed from the canonical source, not redistributed by odsp.
* `read_od_microdata()` reads the household-travel microdata; with no `path` it
  downloads via `download_od_microdata()`, or it reads a user-supplied `.sav`.
* `od_survey_design()` builds a correctly weighted, stratified `survey` design at
  the person, household, family, or trip level.

## Caching

* `od_cache_dir()`, `od_cache_list()`, and `od_cache_clear()` manage the on-disk
  data cache. The cache location (`odsp.cache_dir`) and data source
  (`odsp.data_url`) are configurable via options or environment variables.
