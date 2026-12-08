# POD zones (2017)

An `sf` object with the borders of the 2017 OD zones.
[`read_od_zones()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
also returns the 2023 zones.

## Usage

``` r
zones
```

## Format

### `zones`

An `sf` data frame with 517 rows and 11 columns.

- code_zone:

  Numeric code identifying each OD zone.

- name_zone:

  Name of the OD zone.

- code_muni:

  Numeric code identifying each municipality.

- name_muni:

  Name of the municipality.

- code_district:

  Numeric code identifying each district.

- name_district:

  Name of the district.

- area_ha:

  Area of the polygon in hectares (ha).

- is_cbd:

  Dummy equal to 1 if the zone is inside São Paulo's central business
  district (CBD).

- name_region:

  Name of the region. Applies only to the municipality of São Paulo.

- region_simplified:

  Simplified name of each region.

- code_region:

  Numeric code identifying each region.

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>
