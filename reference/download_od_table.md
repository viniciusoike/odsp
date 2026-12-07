# Pre-download the POD aggregated tables

Downloads and caches the pre-built table assets so later calls to
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
/
[`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md)
run offline. Each download is verified against a bundled checksum
manifest. This is the explicit counterpart to the automatic download
those readers perform on first use, and mirrors
[`download_od_microdata()`](https://viniciusoike.github.io/odsp/reference/download_od_microdata.md)
for scripted, offline, or air-gapped workflows.

## Usage

``` r
download_od_table(year = 2017, refresh = FALSE, quiet = FALSE)

download_od_travel_table(year = 2017, refresh = FALSE, quiet = FALSE)
```

## Arguments

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values.

- refresh:

  If `TRUE`, re-download even when a cached copy exists.

- quiet:

  If `TRUE`, suppress the download progress messages.

## Value

Invisibly, a character vector of cached file paths.

## Details

`download_od_table()` fetches both the plain and geometry-joined zone
tables; `download_od_travel_table()` does the same for the travel
tables, which are available for 2017 only.

## Examples

``` r
if (FALSE) { # \dontrun{
download_od_table()
download_od_travel_table()
} # }
```
