# POD municipalities (2017)

An `sf` object with the borders of the municipalities in the 2017
survey.
[`read_od_municipalities()`](https://viniciusoike.github.io/odsp/reference/read_od_zones.md)
also returns the 2023 borders.

## Usage

``` r
cities
```

## Format

### `cities`

An `sf` data frame with 39 rows and 4 columns.

- code_muni:

  Numeric code identifying each municipality.

- name_muni:

  Name of the municipality.

- code_muni_ibge:

  7-digit code from IBGE, Brazil's statistics office.

- area_ha:

  Area of the polygon in hectares (ha).

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>
