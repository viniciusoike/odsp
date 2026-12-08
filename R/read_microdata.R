# Microdata + survey designs ---------------------------------------------------
# The POD household-travel microdata is distributed by Metro-SP under its own
# terms, so odsp does not redistribute it: the user points these functions at
# their own downloaded SPSS (.sav) file. The value odsp adds is (a) a faithful,
# tidy import and (b) a correctly specified `survey` design with the right
# expansion weights and strata.

#' Levels at which the POD microdata can be analysed
#'
#' @return A character vector of valid `level` values for [od_survey_design()].
#' @export
#'
#' @examples
#' od_microdata_levels()
od_microdata_levels <- function() {
  c("person", "household", "family", "trip")
}

# Microdata source -------------------------------------------------------------
# The POD microdata is published on Metro-SP's open-data (DKAN) portal as a
# single zip per survey wave. `download_od_microdata()` fetches that official
# zip and extracts the SPSS file: odsp streams the microdata from the canonical
# source and never re-hosts it. Each manifest entry records the zip URL and the
# path of the `.sav` inside the archive.

od_microdata_manifest <- function() {
  list(
    `2017` = list(
      url = "https://transparencia.metrosp.com.br/sites/default/files/OD-2017.zip",
      sav = "OD-2017/Banco de Dados-OD2017/OD_2017_v1.sav"
    ),
    # Revised release of 19 Feb 2025 (~200 MB). It corrects the household and
    # family weights of the 31 Jan 2025 release, which must not be used.
    `2023` = list(
      url = "https://transparencia.metrosp.com.br/sites/default/files/Site_190225_PesquisaOD2023.zip",
      sav = "Site_190225/Banco2023_divulgacao_190225.sav"
    )
  )
}

# Resolve the zip URL for a year, allowing an override via option/env var so the
# source can move without a code change (mirrors od_data_source()).
od_microdata_url <- function(year) {
  default <- od_microdata_manifest()[[as.character(year)]]$url
  getOption(
    "odsp.microdata_url",
    Sys.getenv("ODSP_MICRODATA_URL", unset = default)
  )
}

#' Download the POD household-travel microdata from Metro-SP
#'
#' Downloads the official Origin-Destination survey microdata directly from
#' Metro-SP's open-data portal and returns the path to the extracted SPSS
#' (`.sav`) file, cached on disk (see [od_cache_dir()]). Subsequent calls reuse
#' the cache unless `refresh = TRUE`.
#'
#' odsp does not redistribute the microdata: it is downloaded from the canonical
#' source (<https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino>).
#' Pass the returned path to [read_od_microdata()], or simply call
#' [read_od_microdata()] with no `path` to download and read in one step.
#'
#' Metro-SP ships each wave as one zip with maps and tables, so the first
#' download is large: about 200 MB for 2023. The 2023 data comes from the
#' revised release of 19 February 2025, which corrects the household and family
#' weights.
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param refresh If `TRUE`, re-download even when a cached copy exists.
#' @param quiet If `TRUE`, suppress the download progress message.
#'
#' @return The path to the cached `.sav` file.
#' @export
#'
#' @examples
#' \dontrun{
#' sav <- download_od_microdata(2023)
#' md <- read_od_microdata(sav, year = 2023)
#' }
download_od_microdata <- function(year = 2017, refresh = FALSE, quiet = FALSE) {
  check_od_year(year)
  spec <- od_microdata_manifest()[[as.character(year)]]
  if (is.null(spec)) {
    cli::cli_abort(
      c(
        "{year} microdata is not available in odsp yet.",
        "i" = "Pass a downloaded {.file .sav} file to {.fn read_od_microdata} with {.arg path}."
      ),
      class = "odsp_unavailable_error"
    )
  }
  url <- od_microdata_url(year)
  sav_name <- basename(spec$sav)
  dest <- file.path(od_cache_dir(), sav_name)

  if (!refresh && file.exists(dest)) {
    return(dest)
  }

  if (!quiet) {
    message("Downloading POD ", year, " microdata from ", url)
  }

  tmp <- tempfile(fileext = ".zip")
  on.exit(unlink(tmp), add = TRUE)

  ok <- tryCatch(
    {
      utils::download.file(url, destfile = tmp, mode = "wb", quiet = quiet)
      TRUE
    },
    error = function(e) FALSE
  )
  if (!ok || !file.exists(tmp)) {
    stop(
      "Failed to download the POD ",
      year,
      " microdata from ",
      url,
      ".\nCheck your internet connection or set `options(odsp.microdata_url = ...)`.",
      call. = FALSE
    )
  }

  # Locate the .sav inside the archive. Prefer the manifest path, but fall back
  # to matching by file name in case the archive layout shifts between waves.
  members <- utils::unzip(tmp, list = TRUE)$Name
  member <- spec$sav
  if (!member %in% members) {
    hits <- grep(paste0("(^|/)", sav_name, "$"), members, value = TRUE)
    if (length(hits) == 0) {
      stop(
        "Could not find '",
        sav_name,
        "' inside the downloaded archive.",
        call. = FALSE
      )
    }
    member <- hits[[1]]
  }

  exdir <- tempfile()
  on.exit(unlink(exdir, recursive = TRUE), add = TRUE)
  utils::unzip(tmp, files = member, exdir = exdir, junkpaths = TRUE)

  extracted <- file.path(exdir, basename(member))
  if (
    !file.exists(extracted) || !file.copy(extracted, dest, overwrite = TRUE)
  ) {
    stop("Failed to extract the microdata file to the cache.", call. = FALSE)
  }

  dest
}

#' Read the POD household-travel microdata
#'
#' Reads the Origin-Destination survey microdata from the SPSS (`.sav`) file
#' distributed by Metro-SP. The data is returned faithfully (no aggregation);
#' pass the result to [od_survey_design()] to build a weighted survey design.
#'
#' If `path` is `NULL` (default), the microdata is downloaded from Metro-SP and
#' cached via [download_od_microdata()]. Pass a `path` to read a `.sav` file you
#' have already downloaded yourself.
#'
#' @param path Path to the POD microdata `.sav` file. If `NULL` (default), the
#'   file is downloaded and cached via [download_od_microdata()].
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param labelled If `TRUE` (default), convert SPSS labelled columns to factors
#'   with ASCII-transliterated labels. Identifier, weight, first-record flag
#'   (`f_dom`, `f_fam`, `f_pess`), income, quantity, age, and zone columns keep
#'   their codes. Columns without value labels are left as they are.
#'
#' @return A [tibble][tibble::tibble] of microdata, one row per trip record,
#'   with lower-case column names in every survey year.
#' @export
#'
#' @examples
#' \dontrun{
#' md <- read_od_microdata()
#' design <- od_survey_design(md, level = "person")
#' }
read_od_microdata <- function(path = NULL, year = 2017, labelled = TRUE) {
  check_od_year(year)

  if (is.null(path)) {
    path <- download_od_microdata(year)
  } else if (!is.character(path) || length(path) != 1L || !file.exists(path)) {
    stop(
      "`path` must point to the POD microdata '.sav' file, or be left NULL to ",
      "download it automatically. See `download_od_microdata()`.",
      call. = FALSE
    )
  }
  rlang::check_installed("haven", "to read the SPSS microdata.")

  pod <- haven::read_sav(path)
  # The 2023 file mixes case (Fe_dom, Fe_fam, Fe_via, DATA); 2017 is lower case.
  names(pod) <- tolower(names(pod))

  if (labelled) {
    rlang::check_installed(
      c("forcats", "stringi"),
      "to transliterate SPSS value labels."
    )
    pod <- dplyr::mutate(
      pod,
      dplyr::across(
        dplyr::where(haven::is.labelled) &
          !dplyr::contains(c(
            "fe_",
            "renda_",
            "qt_",
            "idade",
            "zona",
            "co_",
            "id_"
          )) &
          !dplyr::any_of(c("f_dom", "f_fam", "f_pess")),
        labelled_ascii
      )
    )
  }

  tibble::as_tibble(pod)
}

# Convert an SPSS labelled vector to an ASCII-clean factor.
labelled_ascii <- function(x) {
  x <- haven::as_factor(x)
  forcats::fct_relabel(x, stringi::stri_trans_general, id = "Latin-ASCII")
}

#' Build a survey design from POD microdata
#'
#' Wraps [survey::svydesign()] with the correct expansion weights and strata for
#' the requested analysis level. The POD design is stratified by survey zone
#' (`zona`). The person, household, and family levels keep one record per unit,
#' the one Metro-SP flags as its first record (`f_pess`, `f_dom`, `f_fam`). The
#' trip level keeps every record with a positive trip weight, which drops people
#' who made no trips.
#'
#' @param data POD microdata, as returned by [read_od_microdata()].
#' @param level Analysis level. One of `"person"`, `"household"`, `"family"`, or
#'   `"trip"`. See [od_microdata_levels()].
#'
#' @return A [survey::svydesign()] object.
#' @export
#'
#' @examples
#' \dontrun{
#' md <- read_od_microdata(year = 2023)
#' design <- od_survey_design(md, level = "household")
#' survey::svymean(~idade, design, na.rm = TRUE)
#' }
od_survey_design <- function(
  data,
  level = c("person", "household", "family", "trip")
) {
  level <- match.arg(level)
  stopifnot(is.data.frame(data))
  rlang::check_installed("survey", "to build survey designs.")

  spec <- switch(
    level,
    person = list(weight = "fe_pess", flag = "f_pess"),
    household = list(weight = "fe_dom", flag = "f_dom"),
    family = list(weight = "fe_fam", flag = "f_fam"),
    trip = list(weight = "fe_via", flag = NULL)
  )

  missing_cols <- setdiff(c(spec$weight, spec$flag, "zona"), names(data))
  if (length(missing_cols) > 0) {
    stop(
      "`data` is missing expected column(s): ",
      paste(missing_cols, collapse = ", "),
      ". Did you read it with `read_od_microdata()`?",
      call. = FALSE
    )
  }

  # Metro flags the first record of each person, household, and family. The
  # flags are more reliable than the ids: the first record of the 2023 file
  # has a blank `id_dom`. People without trips have no trip weight.
  keep <- if (is.null(spec$flag)) {
    data[[spec$weight]] > 0
  } else {
    as.numeric(data[[spec$flag]]) == 1
  }
  data <- data[!is.na(keep) & keep, ]

  survey::svydesign(
    ids = ~1,
    weights = stats::reformulate(spec$weight),
    strata = ~zona,
    data = data
  )
}
