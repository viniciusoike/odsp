# Changelog

## odsp (development version)

- Added the 2007-2017 pair to
  [`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md),
  from Metrô’s official correspondence. It has weights from the 2010
  census and the 2017 jobs to carry 2007 totals to the 2017 zones. The
  help page names 2007 zones whose totals are far off, because Metrô’s
  table leaves out some boundary moves.
- Added
  [`read_od_harmonized_areas()`](https://viniciusoike.github.io/odsp/reference/read_od_harmonized_areas.md),
  which gives the 1997 and 2007 zones common areas. It merges the 1997
  zones whose boundaries moved, so 165 of the 389 zones lose their own
  detail. The help page states the remaining error and that the method
  cannot be tested on the 1997 data.
- Fixed the readers treating a `year` given as a factor as its level
  number.
- Added
  [`vignette("microdata")`](https://viniciusoike.github.io/odsp/articles/microdata.md),
  which estimates commute time by family income from the 2023 microdata
  and compares the design with Metrô’s tables.

## odsp 0.1.1

- Fixed
  [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  to cluster by household (`id_dom`). Standard errors at the person,
  family, and trip levels were too small, because the design treated
  members, families, and trips of one household as independent. At the
  family level the change matters mostly for totals. The trip level now
  also counts the sampled households that made no trips. Point estimates
  do not change. The input must now contain `id_dom`, without blank ids
  ([\#13](https://github.com/viniciusoike/odsp/issues/13)).
- Added
  [`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md),
  the correspondence between the 2017 and 2023 zones from Metrô. It has
  weights from the 2022 census and the 2023 jobs to carry 2017 totals to
  the 2023 zones.
- Fixed
  [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  and
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  failing for 2017 when called as `odsp::` without attaching the
  package.

## odsp 0.1.0

- Added the 2023 survey year. `read_od_table(year = 2023)` and
  `download_od_table(year = 2023)` serve the 2023 zone table, with the
  same columns as 2017.
- Added the 2023 boundaries to
  [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  and
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  with `year = 2023`. They are downloaded from the `data-2023` release
  and cached; the 2017 boundaries stay bundled.
- Built the 2023 zone table from Metrô’s revised site tables of 19
  February
  2025. 
- Added the 2023 travel tables. `read_od_travel_table(year = 2023)` and
  `download_od_travel_table(year = 2023)` serve them with the same
  structure as
  2017. Travel time is the trip-weighted mean duration by origin zone.
- Added the 2023 microdata. `download_od_microdata(2023)` and
  `read_od_microdata(year = 2023)` fetch Metrô’s revised release of 19
  February 2025 (about 200 MB).
- Fixed
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  to fill the blank `id_dom` of the first 2023 record, so
  [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  no longer counts that household twice.
- Changed
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
  to allow up to an hour for the download and report the underlying
  error when it fails. `odsp.microdata_url` accepts a `{year}`
  placeholder.
- Fixed `od_survey_design(level = "trip")` to drop people who made no
  trips. The 2017 trip design failed on their missing weights.
- Changed `read_od_microdata(labelled = TRUE)` to convert only columns
  with value labels. It no longer turns numeric columns such as
  `duracao` and `distancia` into factors, and it reads the 2023
  interview date. The first-record flags become plain numbers, and 2023
  yes/no columns coded `"S"`/`"N"` map to their `Sim`/`Nao` labels.
- Changed
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  to return ASCII column names (`raca`, not `raça`).
- Moved each survey year to its own odsp-data release (`data-2017`,
  `data-2023`). `odsp.data_url` accepts a local directory and a `{year}`
  placeholder, and a local directory that does not exist raises an
  error.
- Fixed the cache so a file that no longer matches its checksum is
  downloaded again.
- Changed
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  to return lower-case column names, so
  [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  finds the weights of the 2023 file (`Fe_dom`, `Fe_fam`, `Fe_via`).
- Changed year errors to use cli.

## odsp 0.0.1

First working version, consolidating the code previously developed in
`tidypod` into a single, public-facing package.

### Data access

- Added
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  and
  [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md),
  which import the curated POD tables. Data is downloaded on first use
  and cached on disk.
- Added
  [`download_od_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md)
  and
  [`download_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md),
  which fill the cache before working offline. Downloads are verified
  against a bundled checksum manifest.
- Removed the `cached` argument (inherited from tidypod) from
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  and
  [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md).
- Added
  [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  and
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md),
  which return the survey boundaries as `sf` objects.
- Added
  [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md)
  and
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md),
  which describe what is available.
- Added `od_dictionary`, which documents the derived variables in
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md).

### Microdata

- Added
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md),
  which downloads the Metrô-SP household-travel microdata from the
  official open-data portal and caches the `.sav` on disk. odsp does not
  re-host the microdata.
- Added
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md),
  which reads the household-travel microdata. With no `path` it
  downloads the file via
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md);
  otherwise it reads a user-supplied `.sav`.
- Added
  [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md),
  which builds a stratified, weighted `survey` design at the person,
  household, family, or trip level.

### Caching

- Added
  [`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md),
  [`od_cache_list()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md),
  and
  [`od_cache_clear()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md),
  which manage the on-disk data cache. The cache location
  (`odsp.cache_dir`) and data source (`odsp.data_url`) are configurable
  via options or environment variables.
