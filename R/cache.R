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
#' \dontrun{
#' od_cache_dir()
#' }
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

# Base location of the pre-built data files: the `data-2017` GitHub Release on
# the public odsp-data repo (data assets are hosted separately from the package
# code). Configurable (option or env var) so the host can move without a code
# change; future survey years get their own release.
od_data_source <- function() {
  getOption(
    "odsp.data_url",
    Sys.getenv(
      "ODSP_DATA_URL",
      unset = "https://github.com/viniciusoike/odsp-data/releases/download/data-2017"
    )
  )
}

od_cache_url <- function(file) {
  paste(od_data_source(), file, sep = "/")
}

# Integrity manifest -----------------------------------------------------------
# Expected md5 + byte size for each hosted table asset, so a truncated or
# corrupted download is caught rather than silently read. md5 (base `tools`)
# rather than sha256 keeps this dependency-free on R >= 4.1 (`tools::sha256sum`
# arrived in R 4.6). Keyed by file name for the current release; when survey
# waves diverge this and od_data_source() become year-aware together. Regenerate
# with data-raw/manifest.R after rebuilding the cached/ artifacts.
od_data_manifest <- function() {
  list(
    "geo_pod.rds" = list(
      md5 = "1e812b17be1b138e0054eba3556d6d28",
      bytes = 2906638L
    ),
    "tbl_pod.csv.gz" = list(
      md5 = "c7553a8cf7c53214561f6ee0f73b8605",
      bytes = 274312L
    ),
    "geo_pod_travel.rds" = list(
      md5 = "c6f416a0325b42d09dc1fd094650608c",
      bytes = 4949596L
    ),
    "tbl_pod_travel.rds" = list(
      md5 = "ac74a35a988ac937b334072fa3cd4789",
      bytes = 647802L
    )
  )
}

# Verify a file against the manifest. A no-op for files not listed (e.g. an
# overridden source). Aborts with a classed condition so od_cache_fetch() can
# clean up and tests can assert on it.
od_verify_file <- function(path, file) {
  spec <- od_data_manifest()[[file]]
  if (is.null(spec)) {
    return(invisible(path))
  }
  bytes <- file.info(path)$size
  md5 <- unname(tools::md5sum(path))
  if (!isTRUE(bytes == spec$bytes) || !isTRUE(md5 == spec$md5)) {
    rlang::abort(
      c(
        sprintf("Downloaded '%s' failed its integrity check.", file),
        i = sprintf("expected md5 %s (%d bytes)", spec$md5, spec$bytes),
        x = sprintf("got      md5 %s (%s bytes)", md5, bytes),
        i = "Retry, or set `options(odsp.data_url = ...)` if you host the data yourself."
      ),
      class = "odsp_checksum_error"
    )
  }
  invisible(path)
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
    if (file.exists(dest)) {
      unlink(dest)
    }
    stop(
      "Failed to download '",
      file,
      "' from ",
      url,
      ".\nCheck your internet connection or set `options(odsp.data_url = ...)`.",
      call. = FALSE
    )
  }

  # Verify integrity; drop the bad copy so a retry re-downloads.
  tryCatch(
    od_verify_file(dest, file),
    odsp_checksum_error = function(e) {
      unlink(dest)
      stop(e)
    }
  )

  dest
}

#' List or clear the odsp data cache
#'
#' @return `od_cache_list()` returns a character vector of cached file paths.
#'   `od_cache_clear()` invisibly returns the number of files removed.
#' @export
#'
#' @examples
#' \dontrun{
#' od_cache_list()
#' }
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
