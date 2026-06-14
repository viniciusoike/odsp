# Data caching -----------------------------------------------------------------
# odsp does not ship its (large) tabular data inside the package. Instead the
# pre-built tables are downloaded on first use and cached on disk, so repeated
# calls are offline and fast. This mirrors the approach used by packages such as
# geobr and censobr.

#' Where odsp stores downloaded data
#'
#' Returns the path to the directory used to cache downloaded POD data. The
#' location follows R's standard per-user cache convention and can be overridden
#' with the `odsp.cache_dir` option or the `ODSP_CACHE_DIR` environment variable.
#'
#' @return A length-one character path. The directory is created if needed.
#' @export
#'
#' @examples
#' od_cache_dir()
od_cache_dir <- function() {
  dir <- getOption(
    "odsp.cache_dir",
    Sys.getenv("ODSP_CACHE_DIR", unset = tools::R_user_dir("odsp", "cache"))
  )
  if (!dir.exists(dir)) {
    dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  }
  dir
}

# Base location of the pre-built data files. Configurable (option or env var) so
# the host can move without a code change; future survey years get their own
# location.
#
# A `data-2017` GitHub Release already exists on the odsp repo with these assets,
# but odsp is currently PRIVATE, so its release assets are not anonymously
# downloadable. Until odsp (or a dedicated public data repo) is public, the
# default points at the public tidypod mirror. To switch:
#   unset = "https://github.com/viniciusoike/odsp/releases/download/data-2017"
od_data_source <- function() {
  getOption(
    "odsp.data_url",
    Sys.getenv(
      "ODSP_DATA_URL",
      unset = "https://github.com/viniciusoike/tidypod/raw/main/cached"
    )
  )
}

od_cache_url <- function(file) {
  paste(od_data_source(), file, sep = "/")
}

#' Fetch a data file, using the on-disk cache
#'
#' Downloads `file` from the configured data source on first use and returns the
#' path to the locally cached copy. Subsequent calls reuse the cache unless
#' `refresh = TRUE`.
#'
#' @param file Name of the file to fetch (e.g. `"tbl_pod.csv.gz"`).
#' @param refresh If `TRUE`, re-download even when a cached copy exists.
#' @param quiet If `TRUE`, suppress the download progress message.
#'
#' @return The path to the cached file.
#' @keywords internal
#' @noRd
od_cache_fetch <- function(file, refresh = FALSE, quiet = FALSE) {
  dest <- file.path(od_cache_dir(), file)

  if (!refresh && file.exists(dest)) {
    return(dest)
  }

  url <- od_cache_url(file)
  if (!quiet) {
    message("Downloading ", file, " from ", url)
  }

  ok <- tryCatch(
    {
      utils::download.file(url, destfile = dest, mode = "wb", quiet = quiet)
      TRUE
    },
    error = function(e) FALSE
  )

  if (!ok || !file.exists(dest)) {
    if (file.exists(dest)) unlink(dest)
    stop(
      "Failed to download '", file, "' from ", url,
      ".\nCheck your internet connection or set `options(odsp.data_url = ...)`.",
      call. = FALSE
    )
  }

  dest
}

#' List or clear the odsp data cache
#'
#' @return `od_cache_list()` returns a character vector of cached file paths.
#'   `od_cache_clear()` invisibly returns the number of files removed.
#' @export
#'
#' @examples
#' od_cache_list()
od_cache_list <- function() {
  list.files(od_cache_dir(), full.names = TRUE)
}

#' @rdname od_cache_list
#' @param files Optional character vector of file names to remove. If `NULL`
#'   (default), the entire cache is cleared.
#' @export
od_cache_clear <- function(files = NULL) {
  if (is.null(files)) {
    targets <- list.files(od_cache_dir(), full.names = TRUE)
  } else {
    targets <- file.path(od_cache_dir(), files)
    targets <- targets[file.exists(targets)]
  }
  unlink(targets, recursive = TRUE)
  invisible(length(targets))
}
