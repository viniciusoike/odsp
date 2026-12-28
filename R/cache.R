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
#' Every year's files have their own names, so one cache holds all survey years.
#'
#' @section Data source:
#' The zone and travel tables, and the 2023 boundaries, are downloaded from the
#' GitHub Release of the matching survey year on the
#' [odsp-data](https://github.com/viniciusoike/odsp-data) repository: tag
#' `data-2017` for 2017, `data-2023` for 2023.
#'
#' Set the `odsp.data_url` option, or the `ODSP_DATA_URL` environment variable,
#' to download from somewhere else. The value is either a URL or a local
#' directory that holds the files of every year, such as the `data/` folder of
#' an odsp-data checkout. A `{year}` placeholder is replaced by the survey year,
#' which matches a host with one folder per year:
#'
#' ```r
#' options(odsp.data_url = "~/GitHub/odsp-data/data")
#' options(odsp.data_url = "https://example.com/odsp/data-{year}")
#' ```
#'
#' Downloads are checked against the md5 and size that odsp records for each
#' file, so a mirror must serve the same files.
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

# Base location of a survey year's data files. By default, the `data-<year>`
# GitHub Release on the public odsp-data repo. The `odsp.data_url` option or
# ODSP_DATA_URL env var overrides it with a URL or a local directory; a
# `{year}` placeholder in the override is replaced by the year.
od_data_source <- function(year) {
  override <- getOption("odsp.data_url", Sys.getenv("ODSP_DATA_URL"))
  if (!nzchar(override)) {
    return(paste0(
      "https://github.com/viniciusoike/odsp-data/releases/download/data-",
      year
    ))
  }

  source <- gsub("{year}", year, override, fixed = TRUE)
  if (grepl("^[A-Za-z][A-Za-z0-9+.-]*://", source)) {
    return(source)
  }

  # Anything without a URL scheme is a local directory.
  if (!dir.exists(source)) {
    cli::cli_abort(
      c(
        "Data directory not found: {.file {source}}.",
        "i" = "Set {.code options(odsp.data_url = ...)} or {.envvar ODSP_DATA_URL} to an existing directory or a URL."
      ),
      class = "odsp_source_error",
      call = NULL
    )
  }
  # download.file() reads local files through a file:// URL. Encode each path
  # segment, reserved characters such as "#" included; keep a Windows drive
  # letter ("C:") as is.
  path <- normalizePath(source, winslash = "/")
  segments <- strsplit(path, "/", fixed = TRUE)[[1]]
  encode <- !grepl("^[A-Za-z]:$", segments)
  segments[encode] <- vapply(
    segments[encode],
    utils::URLencode,
    character(1),
    reserved = TRUE
  )
  prefix <- if (.Platform$OS.type == "windows") "file:///" else "file://"
  paste0(prefix, paste(segments, collapse = "/"))
}

od_cache_url <- function(file, year) {
  paste(od_data_source(year), file, sep = "/")
}

# Integrity manifest -----------------------------------------------------------
# Expected md5 + byte size for each hosted table asset, by survey year, so a
# truncated or corrupted download is caught rather than silently read. md5
# (base `tools`) rather than sha256 keeps this dependency-free on R >= 4.1
# (`tools::sha256sum` arrived in R 4.6). Regenerate with build/manifest.R in
# the odsp-data repo after rebuilding the artifacts.
od_data_manifest <- function() {
  list(
    `2017` = list(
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
      ),
      "crosswalk_2007_2017.csv.gz" = list(
        md5 = "e7ddfdcf12f3e79599b87a91876a468f",
        bytes = 16483L
      ),
      "harmonized_areas_1997_2007.csv.gz" = list(
        md5 = "22fab412834b58cde6efe102f3538ed6",
        bytes = 7562L
      )
    ),
    `2023` = list(
      "geo_pod_2023.rds" = list(
        md5 = "d00f34102811bd533ff0e443ca49eaa9",
        bytes = 3162089L
      ),
      "tbl_pod_2023.csv.gz" = list(
        md5 = "21981348677788645707b55dc5413202",
        bytes = 257640L
      ),
      "zones_2023.rds" = list(
        md5 = "71fc7da9feabe2e8938d7fd89d225ce5",
        bytes = 1532556L
      ),
      "districts_2023.rds" = list(
        md5 = "56d6bdb9e62da90abd9487567c6bed8e",
        bytes = 812328L
      ),
      "cities_2023.rds" = list(
        md5 = "f376990e68710839b43ac1fb1e80884f",
        bytes = 514568L
      ),
      "geo_pod_travel_2023.rds" = list(
        md5 = "6a5b0e8cea5ff06e67dd91f68e29b5b8",
        bytes = 6326479L
      ),
      "tbl_pod_travel_2023.rds" = list(
        md5 = "79ca685692c4cac6232888d91ab009d1",
        bytes = 627137L
      ),
      "crosswalk_2017_2023.csv.gz" = list(
        md5 = "2fb02739cf16f339ee83350879529290",
        bytes = 11147L
      )
    )
  )
}

# Does a local file match the manifest for its year? Files not listed match.
od_file_matches <- function(path, file, year) {
  spec <- od_data_manifest()[[as.character(year)]][[file]]
  if (is.null(spec)) {
    return(TRUE)
  }
  isTRUE(file.info(path)$size == spec$bytes) &&
    isTRUE(unname(tools::md5sum(path)) == spec$md5)
}

# Verify a file against the manifest for its year. A no-op for files not
# listed. Aborts with a classed condition so od_cache_fetch() can clean up and
# tests can assert on it.
od_verify_file <- function(path, file, year) {
  if (!od_file_matches(path, file, year)) {
    spec <- od_data_manifest()[[as.character(year)]][[file]]
    bytes <- file.info(path)$size
    md5 <- unname(tools::md5sum(path))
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
#' `refresh = TRUE` or the cached copy no longer matches the manifest, in which
#' case it is downloaded again.
#'
#' @param file Name of the file to fetch (e.g. `"tbl_pod.csv.gz"`).
#' @param year Survey year the file belongs to; selects the data source and
#'   the manifest entry.
#' @param refresh If `TRUE`, re-download even when a cached copy exists.
#' @param quiet If `TRUE`, suppress the download progress message.
#'
#' @return The path to the cached file.
#' @keywords internal
#' @noRd
od_cache_fetch <- function(file, year, refresh = FALSE, quiet = FALSE) {
  dest <- file.path(od_cache_dir(), file)

  if (!refresh && file.exists(dest)) {
    if (od_file_matches(dest, file, year)) {
      return(dest)
    }
    if (!quiet) {
      cli::cli_inform(
        "Cached {.file {file}} does not match its checksum; downloading it again."
      )
    }
  }

  url <- od_cache_url(file, year)
  if (!quiet) {
    message("Downloading ", file, " from ", url)
  }

  # The libcurl method decodes percent-encoded file:// URLs; the internal
  # method, the default for file://, does not.
  download_args <- list(url, destfile = dest, mode = "wb", quiet = quiet)
  if (startsWith(url, "file://")) {
    download_args$method <- "libcurl"
  }
  ok <- tryCatch(
    {
      do.call(utils::download.file, download_args)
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
    od_verify_file(dest, file, year),
    odsp_checksum_error = function(e) {
      unlink(dest)
      stop(e)
    }
  )

  dest
}

#' List or clear the odsp data cache
#'
#' `od_cache_list()` lists the files in the cache; `od_cache_clear()` deletes
#' them.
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
