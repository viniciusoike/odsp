# POD Districts and Regions

A spatial `sf` object with the district borders all of POD cities.

## Usage

``` r
districts
```

## Format

### `districts`

A `sf` data.frame with 134 rows and 7 columns.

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
