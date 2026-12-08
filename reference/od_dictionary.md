# POD variable dictionary

A dictionary for the variables returned by
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md).
Most variables are *derived* from the original Metrô-SP tables, and the
dictionary records how.

## Usage

``` r
od_dictionary
```

## Format

### `od_dictionary`

A `tibble` with one row per variable and 5 columns.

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

  Logical; `TRUE` for the main variables.

## Source

<https://www.metro.sp.gov.br/pesquisa-od/>

## Details

Income variables (`income_avg`, `income_pc`, `income_med`) have
different price bases by year. 2017 values are inflated by IPC-FIPE,
FIPE's consumer price index for the city of São Paulo, from April 2018
to January 2021 prices (a factor of 1.1609). 2023 values are nominal
reais of October 2023. See
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
for the other differences between years.
