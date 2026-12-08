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

  Survey year. Only 2017 can be downloaded; for 2023, pass the `.sav`
  file to
  [`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
  with `path`.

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

## Examples

``` r
if (FALSE) { # \dontrun{
sav <- download_od_microdata(2017)
md <- read_od_microdata(sav)
} # }
```
