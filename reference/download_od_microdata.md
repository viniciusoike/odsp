# Download the POD household-travel microdata from Metrô-SP

Downloads the official Origin-Destination survey microdata directly from
Metrô-SP's open-data portal and returns the path to the extracted SPSS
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

odsp downloads the microdata from Metrô-SP's portal
(<https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino>)
and does not re-host it. Pass the returned path to
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md),
or call
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
with no `path` to download and read in one step. To download from
another location, set the `odsp.microdata_url` option or the
`ODSP_MICRODATA_URL` environment variable to the URL of the zip file.

Metro-SP ships each wave as one zip with maps and tables, so the first
download is large: about 200 MB for 2023. The 2023 data comes from the
revised release of 19 February 2025, which corrects the household and
family weights.

## Examples

``` r
if (FALSE) { # \dontrun{
sav <- download_od_microdata(2023)
md <- read_od_microdata(sav, year = 2023)
} # }
```
