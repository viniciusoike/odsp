# POD districts and regions (2017)

An `sf` object with the district borders of all municipalities in the
2017 survey.
[`read_od_districts()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
also returns the 2023 borders.

## Usage

``` r
districts
```

## Format

### `districts`

An `sf` data frame with 134 rows and 9 columns.

- code_district:

  Numeric code identifying each district.

- name_district:

  Name of the district.

- code_muni:

  Numeric code identifying each municipality.

- name_muni:

  Name of the municipality.

- area_ha:

  Area of the polygon in hectares (ha).

- is_cbd:

  Dummy equal to 1 if the district is inside São Paulo's central
  business district (CBD).

- name_region:

  Name of the region. Applies only to the municipality of São Paulo.

- region_simplified:

  Simplified name of each region.

- code_region:

  Numeric code identifying each region.

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>
