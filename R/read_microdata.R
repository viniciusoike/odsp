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

#' Read the POD household-travel microdata
#'
#' Reads the Origin-Destination survey microdata from the SPSS (`.sav`) file
#' distributed by Metro-SP. The data is returned faithfully (no aggregation);
#' pass the result to [od_survey_design()] to build a weighted survey design.
#'
#' odsp does not redistribute the microdata. Download it from
#' <https://www.metro.sp.gov.br/pesquisa-od/> and pass the path to the `.sav`
#' file (e.g. `OD_2017_v1.sav`).
#'
#' @param path Path to the POD microdata `.sav` file.
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param labelled If `TRUE` (default), convert SPSS labelled columns to factors
#'   with ASCII-transliterated labels. Identifier, weight, income, quantity, age,
#'   and zone columns are left numeric.
#'
#' @return A [tibble][tibble::tibble] of microdata, one row per trip record.
#' @export
#'
#' @examples
#' \dontrun{
#' md <- read_od_microdata("OD_2017_v1.sav")
#' design <- od_survey_design(md, level = "person")
#' }
read_od_microdata <- function(path, year = 2017, labelled = TRUE) {
  check_od_year(year)

  if (missing(path) || !is.character(path) || !file.exists(path)) {
    stop(
      "`path` must point to the POD microdata '.sav' file. Download it from ",
      "https://www.metro.sp.gov.br/pesquisa-od/ .",
      call. = FALSE
    )
  }
  rlang::check_installed("haven", "to read the SPSS microdata.")

  pod <- haven::read_sav(path)

  if (labelled) {
    rlang::check_installed(
      c("forcats", "stringi"),
      "to transliterate SPSS value labels."
    )
    pod <- dplyr::mutate(
      pod,
      dplyr::across(
        -dplyr::contains(c("fe_", "renda_", "qt_", "idade", "zona", "co_", "id_")),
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
#' (`zona`); person, household, and family levels are de-duplicated to one record
#' per unit before weighting, while the trip level keeps every trip record.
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
#' md <- read_od_microdata("OD_2017_v1.sav")
#' design <- od_survey_design(md, level = "household")
#' survey::svymean(~idade, design, na.rm = TRUE)
#' }
od_survey_design <- function(data, level = c("person", "household", "family", "trip")) {
  level <- match.arg(level)
  stopifnot(is.data.frame(data))
  rlang::check_installed("survey", "to build survey designs.")

  spec <- switch(
    level,
    person    = list(weight = "fe_pess", id = "id_pess"),
    household = list(weight = "fe_dom",  id = "id_dom"),
    family    = list(weight = "fe_fam",  id = "id_fam"),
    trip      = list(weight = "fe_via",  id = NULL)
  )

  missing_cols <- setdiff(c(spec$weight, spec$id, "zona"), names(data))
  if (length(missing_cols) > 0) {
    stop(
      "`data` is missing expected column(s): ",
      paste(missing_cols, collapse = ", "),
      ". Did you read it with `read_od_microdata()`?",
      call. = FALSE
    )
  }

  if (!is.null(spec$id)) {
    data <- dplyr::distinct(data, .data[[spec$id]], .keep_all = TRUE)
  }

  survey::svydesign(
    ids = ~1,
    weights = stats::reformulate(spec$weight),
    strata = ~zona,
    data = data
  )
}
