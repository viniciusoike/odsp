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
# source can move without a code change (mirrors od_data_source()). A `{year}`
# placeholder in the override is replaced by the year.
od_microdata_url <- function(year) {
  default <- od_microdata_manifest()[[as.character(year)]]$url
  url <- getOption(
    "odsp.microdata_url",
    Sys.getenv("ODSP_MICRODATA_URL", unset = default)
  )
  gsub("{year}", year, url, fixed = TRUE)
}

#' Download the POD household-travel microdata from Metrô-SP
#'
#' Downloads the official Origin-Destination survey microdata directly from
#' Metrô-SP's open-data portal and returns the path to the extracted SPSS
#' (`.sav`) file, cached on disk (see [od_cache_dir()]). Subsequent calls reuse
#' the cache unless `refresh = TRUE`.
#'
#' odsp downloads the microdata from Metrô-SP's portal
#' (<https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino>)
#' and does not re-host it. Pass the returned path to [read_od_microdata()], or
#' call [read_od_microdata()] with no `path` to download and read in one step.
#' To download from another location, set the `odsp.microdata_url` option or
#' the `ODSP_MICRODATA_URL` environment variable to the URL of the zip file.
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

  # The 2023 zip is ~200 MB; R's default 60 s timeout covers the whole transfer.
  old <- options(timeout = max(3600, getOption("timeout")))
  on.exit(options(old), add = TRUE)
  err <- tryCatch(
    {
      utils::download.file(url, destfile = tmp, mode = "wb", quiet = quiet)
      NULL
    },
    error = function(e) conditionMessage(e)
  )
  if (!is.null(err) || !file.exists(tmp)) {
    stop(
      "Failed to download the POD ",
      year,
      " microdata from ",
      url,
      if (!is.null(err)) paste0(":\n", err),
      "\nCheck your connection or set `options(odsp.microdata_url = ...)`.",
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
#' distributed by Metrô-SP. The data is returned without aggregation. Pass the
#' result to [od_survey_design()] to build a weighted survey design.
#'
#' If `path` is `NULL` (default), the microdata is downloaded from Metrô-SP and
#' cached via [download_od_microdata()]. Pass a `path` to read a `.sav` file you
#' have already downloaded yourself.
#'
#' @param path Path to the POD microdata `.sav` file. If `NULL` (default), the
#'   file is downloaded and cached via [download_od_microdata()].
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param labelled If `TRUE` (default), convert SPSS labelled columns to factors
#'   with ASCII-transliterated labels. The first-record flags (`f_dom`, `f_fam`,
#'   `f_pess`) become plain numbers. Columns without value labels, such as
#'   weights, ids, ages, and zones, are left as they are.
#'
#' @details
#' Column types differ between waves. In 2023, `id_fam` and `id_pess` are
#' numeric (character in 2017), and some numeric fields such as individual
#' income (`vl_ren_i`) are stored as text with `"NULL"` for missing values. A
#' few 2023 text columns code yes/no as `"S"`/`"N"`; with `labelled = TRUE` they
#' are mapped to their `Sim`/`Nao` labels, and `""` or `"NULL"` become `NA`.
#'
#' @return A [tibble][tibble::tibble] of microdata, one row per trip record,
#'   with lower-case ASCII column names in every survey year.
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
  # The 2023 file mixes case (Fe_dom, DATA) and has a column named RAÇA.
  names(pod) <- stringi::stri_trans_general(tolower(names(pod)), "Latin-ASCII")
  pod <- repair_id_dom(pod)

  if (labelled) {
    rlang::check_installed("forcats", "to convert SPSS value labels.")
    flags <- c("f_dom", "f_fam", "f_pess")
    pod <- dplyr::mutate(
      pod,
      dplyr::across(dplyr::any_of(flags), haven::zap_labels),
      dplyr::across(dplyr::where(haven::is.labelled), labelled_ascii)
    )
  }

  tibble::as_tibble(pod)
}

# The first record of the 2023 file has a blank id_dom. Fill it from another
# record of the same family, so each household keeps one id.
repair_id_dom <- function(pod) {
  if (!all(c("id_dom", "id_fam") %in% names(pod))) {
    return(pod)
  }
  blank <- pod$id_dom == ""
  if (any(blank)) {
    known <- !blank
    pod$id_dom[blank] <- pod$id_dom[known][
      match(pod$id_fam[blank], pod$id_fam[known])
    ]
  }
  pod
}

# Convert an SPSS labelled vector to an ASCII-clean factor.
labelled_ascii <- function(x) {
  if (is.character(x)) {
    x <- recode_sim_nao(x)
  }
  x <- haven::as_factor(x)
  forcats::fct_relabel(x, stringi::stri_trans_general, id = "Latin-ASCII")
}

# Some 2023 text columns store "S"/"N" and use "" or "NULL" for missing, while
# their value labels key Sim/Não on other codes. Map them onto the labels.
recode_sim_nao <- function(x) {
  labels <- attr(x, "labels")
  x[x %in% c("", "NULL")] <- NA
  names_ascii <- stringi::stri_trans_general(names(labels), "Latin-ASCII")
  if (!setequal(names_ascii, c("Sim", "Nao"))) {
    return(x)
  }
  sim <- labels[[which(names_ascii == "Sim")]]
  nao <- labels[[which(names_ascii == "Nao")]]
  x[x %in% "S"] <- sim
  x[x %in% "N"] <- nao
  x
}

#' Build a survey design from POD microdata
#'
#' Wraps [survey::svydesign()] with the expansion weights and strata of
#' the requested analysis level. The POD design is stratified by survey zone
#' (`zona`) and clustered by household (`id_dom`), because the survey samples
#' households and interviews everyone in them. The person, household, and family
#' levels keep one record per unit (`id_pess`, `id_dom`, `id_fam`), so a filtered
#' subset still counts every unit it contains. The trip level keeps every record
#' with a positive trip weight, which drops people who made no trips. Their
#' households still count in the standard errors.
#'
#' To estimate for a subpopulation, build the design from the full microdata and
#' then call [subset()] on it. Filtering the data first can leave a zone with a
#' single household, and `survey` then stops by default. The household and family
#' levels keep the first record of each unit, so personal traits such as `idade`
#' describe one member only. To select units by a trait of any member, compute an
#' indicator on the full microdata first, as in the example.
#'
#' The standard errors take the expansion weights as fixed. Metrô also
#' stratified both samples by household income, but the microdata does not
#' identify those strata, so the design cannot use them.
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
#' design <- od_survey_design(md, level = "person")
#' survey::svymean(~idade, design, na.rm = TRUE)
#'
#' # Households with any member aged 60 or older
#' md$one <- 1
#' md$has_elder <- ave(md$idade >= 60, md$id_dom, FUN = any)
#' households <- od_survey_design(md, level = "household")
#' survey::svytotal(~one, subset(households, has_elder))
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
    person = list(weight = "fe_pess", id = "id_pess"),
    household = list(weight = "fe_dom", id = "id_dom"),
    family = list(weight = "fe_fam", id = "id_fam"),
    trip = list(weight = "fe_via", id = NULL)
  )

  missing_cols <- setdiff(
    unique(c(spec$weight, spec$id, "zona", "id_dom")),
    names(data)
  )
  if (length(missing_cols) > 0) {
    stop(
      "`data` is missing expected column(s): ",
      paste(missing_cols, collapse = ", "),
      ". Did you read it with `read_od_microdata()`?",
      call. = FALSE
    )
  }

  n_blank <- sum(is.na(data$id_dom) | !nzchar(trimws(data$id_dom)))
  if (n_blank > 0) {
    cli::cli_abort(
      c(
        "{.arg data} has {n_blank} record{?s} with no household id ({.field id_dom}).",
        "i" = "{.fn read_od_microdata} fills the blank ids in Metr\u00f4's files."
      ),
      class = "odsp_design_error"
    )
  }

  if (is.null(spec$id)) {
    # People without trips have no trip weight: NA in 2017, 0 in 2023.
    data[[spec$weight]][is.na(data[[spec$weight]])] <- 0
  } else {
    data <- data[!duplicated(data[[spec$id]]), ]
  }

  design <- survey::svydesign(
    ids = ~id_dom,
    weights = stats::reformulate(spec$weight),
    strata = ~zona,
    data = data
  )

  if (is.null(spec$id)) {
    # Drop the people without trips only now: the design must first count their
    # households, which are part of the sample.
    design <- design[data[[spec$weight]] > 0, ]
  }

  return(design)
}
