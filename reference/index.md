# Package index

## Aggregated tables

Curated zone and travel summaries. Downloaded on first use and cached on
disk.

- [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  : Read the São Paulo Origin-Destination survey tables
- [`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
  : Read the São Paulo Origin-Destination travel tables
- [`download_od_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md)
  [`download_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/download_od_table.md)
  : Pre-download the POD aggregated tables
- [`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md)
  : List available POD tables
- [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  : Available POD survey years

## Spatial boundaries

`sf` boundaries for the survey area. 2017 is bundled; later survey years
are downloaded on first use.

- [`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  [`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  [`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
  : Read POD spatial boundaries

## Zone crosswalk

Translate zones between survey years.

- [`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md)
  : Read the zone crosswalk between two survey years
- [`read_od_harmonized_areas()`](https://viniciusoike.github.io/odsp/reference/read_od_harmonized_areas.md)
  : Read the areas that compare the 1997 and 2007 zones

## Microdata and survey designs

Download Metrô’s microdata, read it, and build weighted `survey`
designs.

- [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
  : Download the POD household-travel microdata from Metrô-SP
- [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  : Read the POD household-travel microdata
- [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
  : Build a survey design from POD microdata
- [`od_microdata_levels()`](https://viniciusoike.github.io/odsp/reference/od_microdata_levels.md)
  : Levels at which the POD microdata can be analysed

## Caching

Manage the on-disk data cache.

- [`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)
  : Where odsp stores downloaded data
- [`od_cache_list()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md)
  [`od_cache_clear()`](https://viniciusoike.github.io/odsp/reference/od_cache_list.md)
  : List or clear the odsp data cache

## Datasets

Bundled spatial boundaries and the variable dictionary.

- [`zones`](https://viniciusoike.github.io/odsp/reference/zones.md) :
  POD zones (2017)
- [`districts`](https://viniciusoike.github.io/odsp/reference/districts.md)
  : POD districts and regions (2017)
- [`cities`](https://viniciusoike.github.io/odsp/reference/cities.md) :
  POD municipalities (2017)
- [`od_dictionary`](https://viniciusoike.github.io/odsp/reference/od_dictionary.md)
  : POD variable dictionary
