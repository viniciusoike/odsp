# Where odsp stores downloaded data

Returns the path to the directory used to cache downloaded POD data. The
location follows R's standard per-user cache convention and can be
overridden with the `odsp.cache_dir` option or the `ODSP_CACHE_DIR`
environment variable. Every year's files have their own names, so one
cache holds all survey years.

## Usage

``` r
od_cache_dir()
```

## Value

A length-one character path. The directory is created if needed.

## Data source

The zone and travel tables, and the 2023 boundaries, are downloaded from
the GitHub Release of the matching survey year on the
[odsp-data](https://github.com/viniciusoike/odsp-data) repository: tag
`data-2017` for 2017, `data-2023` for 2023.

Set the `odsp.data_url` option, or the `ODSP_DATA_URL` environment
variable, to download from somewhere else. The value is either a URL or
a local directory that holds the files of every year, such as the
`data/` folder of an odsp-data checkout. A `{year}` placeholder is
replaced by the survey year, which matches a host with one folder per
year:

    options(odsp.data_url = "~/GitHub/odsp-data/data")
    options(odsp.data_url = "https://example.com/odsp/data-{year}")

Downloads are checked against the md5 and size that odsp records for
each file, so a mirror must serve the same files.

## Examples

``` r
if (FALSE) { # \dontrun{
od_cache_dir()
} # }
```
