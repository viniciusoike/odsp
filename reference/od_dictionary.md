# POD variable dictionary

A dictionary for the variables returned by
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md).
Most variables are *derived* aggregations built on top of the original
Metro-SP tables, so this dictionary is the canonical record of those
editorial definitions.

## Usage

``` r
od_dictionary
```

## Format

### `od_dictionary`

A `tibble` with 56 rows and 5 columns:

- variable:

  Variable name as it appears in
  [`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
  output.

- label_pt:

  Human-readable label in Portuguese.

- label_en:

  Human-readable label in English.

- digits:

  Suggested number of decimal digits for display, if any.

- highlighted:

  Logical flag for the headline variables surfaced in the dashboard.

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>

## Details

Income variables (`income_avg`, `income_pc`, `income_med`) have
different price bases by year: 2017 values are multiplied by an IPC-FIPE
factor of 1.1609, and 2023 values are nominal reais of October 2023. See
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
for the other differences between years.
