# POD Zones

A spatial `sf` data.frame with 517 rows and 11 columns.

## Usage

``` r
zones
```

## Format

### `zones`

A `sf` data.frame with 517 rows and 11 columns:

- code_zone:

  Numeric code identifying each OD zone.

- name_zone:

  Name of the OD zone.

- code_muni:

  Numeric code identifying each city.

- name_muni:

  Name of the city.

- code_district:

  Numeric code identifying each district.

- name_district:

  Name of the district.

- area_ha:

  Area of the polygon in hectares (ha).

- is_cbd:

  Binary variable (dummy) indicating if district is inside the São Paulo
  CBD.

- name_region:

  Name of the region. Only applies for São Paulo

- region_simplified:

  Simplified name of each region.

- code_region:

  Numeric code identifying each region.

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>
