# List or clear the odsp data cache

`od_cache_list()` lists the files in the cache; `od_cache_clear()`
deletes them.

## Usage

``` r
od_cache_list()

od_cache_clear(files = NULL)
```

## Arguments

- files:

  Optional character vector of file names to remove. If `NULL`
  (default), the entire cache is cleared.

## Value

`od_cache_list()` returns a character vector of cached file paths.
`od_cache_clear()` invisibly returns the number of files removed.

## Examples

``` r
if (FALSE) { # \dontrun{
od_cache_list()
} # }
```
