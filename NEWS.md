# odsp 0.0.1

First working version, consolidating the code previously developed in `tidypod`
into a single, public-facing package.

## Data access

* `read_od_table()` and `read_od_travel_table()` import the curated, zone-level
  POD tables. Data is downloaded on first use and cached on disk.
* `read_od_zones()`, `read_od_districts()`, and `read_od_municipalities()` return
  the survey boundaries as `sf` objects.
* `list_od_tables()` and `od_available_years()` describe what is available.
* `od_dictionary` documents the (derived) variables produced by
  `read_od_table()`.

## Microdata

* `read_od_microdata()` reads the Metrô-SP household-travel microdata from a
  user-supplied `.sav` file (the microdata is not redistributed).
* `od_survey_design()` builds a correctly weighted, stratified `survey` design at
  the person, household, family, or trip level.

## Caching

* `od_cache_dir()`, `od_cache_list()`, and `od_cache_clear()` manage the on-disk
  data cache. The cache location (`odsp.cache_dir`) and data source
  (`odsp.data_url`) are configurable via options or environment variables.
