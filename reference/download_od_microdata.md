# Download the POD household-travel microdata from Metro-SP

Downloads the official Origin-Destination survey microdata directly from
Metro-SP's open-data portal and returns the path to the extracted SPSS
(`.sav`) file, cached on disk (see
[`od_cache_dir()`](https://viniciusoike.github.io/odsp/reference/od_cache_dir.md)).
Subsequent calls reuse the cache unless `refresh = TRUE`.

## Usage

``` r
download_od_microdata(year = 2017, refresh = FALSE, quiet = FALSE)
```

## Arguments

- year:

  Survey year. See
  [`od_available_years()`](https://viniciusoike.github.io/odsp/reference/od_available_years.md)
  for supported values.

- refresh:

  If `TRUE`, re-download even when a cached copy exists.

- quiet:

  If `TRUE`, suppress the download progress message.

## Value

The path to the cached `.sav` file.

## Details

odsp does not redistribute the microdata: it is downloaded from the
canonical source
(<https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino>).
Pass the returned path to
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md),
or simply call
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
with no `path` to download and read in one step.

## Examples

``` r
if (FALSE) { # \dontrun{
sav <- download_od_microdata(2017)
md <- read_od_microdata(sav)
} # }
```
