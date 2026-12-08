# Read the POD household-travel microdata

Reads the Origin-Destination survey microdata from the SPSS (`.sav`)
file distributed by Metrô-SP. The data is returned without aggregation.
Pass the result to
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
to build a weighted survey design.

## Usage

``` r
read_od_microdata(path = NULL, year = 2017, labelled = TRUE)
```

## Arguments

- path:

  Path to the POD microdata `.sav` file. If `NULL` (default), the file
  is downloaded and cached via
  [`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md).

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values.

- labelled:

  If `TRUE` (default), convert SPSS labelled columns to factors with
  ASCII-transliterated labels. The first-record flags (`f_dom`, `f_fam`,
  `f_pess`) become plain numbers. Columns without value labels, such as
  weights, ids, ages, and zones, are left as they are.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) of
microdata, one row per trip record, with lower-case ASCII column names
in every survey year.

## Details

If `path` is `NULL` (default), the microdata is downloaded from Metrô-SP
and cached via
[`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md).
Pass a `path` to read a `.sav` file you have already downloaded
yourself.

Column types differ between waves. In 2023, `id_fam` and `id_pess` are
numeric (character in 2017), and some numeric fields such as individual
income (`vl_ren_i`) are stored as text with `"NULL"` for missing values.
A few 2023 text columns code yes/no as `"S"`/`"N"`; with
`labelled = TRUE` they are mapped to their `Sim`/`Nao` labels, and `""`
or `"NULL"` become `NA`.

## Examples

``` r
if (FALSE) { # \dontrun{
md <- read_od_microdata()
design <- od_survey_design(md, level = "person")
} # }
```
