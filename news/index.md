# Changelog

## odsp (development version)

- Added the 2023 survey wave. `read_od_table(year = 2023)` and
  `download_od_table(year = 2023)` serve the 2023 zone table, with the
  same columns as 2017.
- [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  and
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  serve the 2023 boundaries with `year = 2023`. They are downloaded from
  the `data-2023` release and cached; the 2017 boundaries stay bundled.
- The 2023 zone table is built from Metrô’s revised site tables of 19
  February
  2025. 
- [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md),
  [`download_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md),
  and
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
  now error clearly for 2023, which has no travel tables or microdata in
  odsp yet.
- Each survey year now downloads from its own odsp-data release
  (`data-2017`, `data-2023`). `odsp.data_url` accepts a local directory
  and a `{year}` placeholder; a local directory that does not exist
  fails with a clear error.
- A cached file that no longer matches its checksum is downloaded again.
- [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  returns lower-case column names, so
  [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  finds the weights of the 2023 file (`Fe_dom`, `Fe_fam`, `Fe_via`).
- Year errors now use cli.

## odsp 0.0.1

First working version, consolidating the code previously developed in
`tidypod` into a single, public-facing package.

### Data access

- [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  and
  [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
  import the curated, zone-level POD tables. Data is downloaded on first
  use and cached on disk.
- [`download_od_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md)
  and
  [`download_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md)
  pre-fetch and cache the table assets for offline or scripted use,
  mirroring
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md).
  Downloads are verified against a bundled checksum manifest.
- [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  /
  [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
  no longer take a `cached` argument. odsp is now a pure serving layer:
  the raw-database build pipeline lives in the
  [odsp-data](https://github.com/viniciusoike/odsp-data) repo, so the
  tables are always read from the cached, downloaded artifacts.
- [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  and
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  return the survey boundaries as `sf` objects.
- [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md)
  and
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  describe what is available.
- `od_dictionary` documents the (derived) variables produced by
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md).

### Microdata

- [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
  downloads the Metrô-SP household-travel microdata directly from the
  official open-data portal and caches the `.sav` on disk. The microdata
  is streamed from the canonical source, not redistributed by odsp.
- [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  reads the household-travel microdata; with no `path` it downloads via
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md),
  or it reads a user-supplied `.sav`.
- [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  builds a correctly weighted, stratified `survey` design at the person,
  household, family, or trip level.

### Caching

- [`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md),
  [`od_cache_list()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md),
  and
  [`od_cache_clear()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md)
  manage the on-disk data cache. The cache location (`odsp.cache_dir`)
  and data source (`odsp.data_url`) are configurable via options or
  environment variables.
