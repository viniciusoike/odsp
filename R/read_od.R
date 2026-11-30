# Public API ------------------------------------------------------------------
# Thin wrappers over the internal cached-table readers (see
# read_cached_tables.R). Keeping the public surface here lets the serving layer
# evolve without breaking the user-facing contract.

#' Available POD survey years
#'
#' Returns the survey years currently supported by `odsp`. The Origin-Destination
#' Survey has been conducted roughly every decade since the 1960s; coverage here
#' will expand over time.
#'
#' @return An integer vector of available years.
#' @export
#'
#' @examples
#' od_available_years()
od_available_years <- function() {
  2017L
}

# Validate a requested year against what the package currently ships.
check_od_year <- function(year) {
  years <- od_available_years()
  if (length(year) != 1L || !year %in% years) {
    stop(
      sprintf(
        "`year` must be one of: %s. Only these POD years are available so far.",
        paste(years, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  invisible(as.integer(year))
}

#' Read the São Paulo Origin-Destination survey tables
#'
#' Imports the aggregated, zone-level POD tables (population, demographics,
#' education, income, cars, and jobs). The pre-built tables are downloaded and
#' cached on disk on first use (see [od_cache_dir()]); pre-fetch them explicitly
#' with [download_od_table()].
#'
#' Note that these tables are *curated, derived* aggregations: the underlying
#' Metro-SP categories are collapsed into editorial groupings (e.g. age into
#' young/adult/elder, jobs into broad sectors). The exact definitions are
#' recorded in [od_dictionary]. For the original, unaggregated survey tables use
#' the microdata via [read_od_microdata()].
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param geo If `TRUE`, returns an `sf` object joined to the OD zone geometry.
#' @param tables Which tables to include. Defaults to `"all"`. See
#'   [list_od_tables()] for the available table names. [read_od_travel_table()]
#'   honours this; [read_od_table()] returns the full cached zone table (a single
#'   wide frame that cannot be subset).
#' @param refresh If `TRUE`, ignore any cached copy and re-download.
#'
#' @return Either a [tibble][tibble::tibble] or an `sf` object with one row per
#'   OD zone.
#' @export
#'
#' @examples
#' \dontrun{
#' read_od_table()
#' read_od_table(geo = TRUE)
#' }
read_od_table <- function(
  year = 2017,
  geo = FALSE,
  tables = "all",
  refresh = FALSE
) {
  check_od_year(year)
  if (!identical(tables, "all")) {
    rlang::warn(
      "`tables` does not apply to `read_od_table()`; the full cached zone table is returned."
    )
  }
  read_cached_pod_tables(geo = geo, refresh = refresh)
}

#' Read the São Paulo Origin-Destination travel tables
#'
#' Imports the travel-level POD tables: trip motive, transport mode,
#' origin-destination flows, and travel time.
#'
#' @inheritParams read_od_table
#'
#' @return A named `list` of [tibble][tibble::tibble]s (or `sf` objects when
#'   `geo = TRUE`).
#' @export
#'
#' @examples
#' \dontrun{
#' travel <- read_od_travel_table()
#' names(travel)
#' }
read_od_travel_table <- function(
  year = 2017,
  geo = FALSE,
  tables = "all",
  refresh = FALSE
) {
  check_od_year(year)
  read_cached_pod_travel_tables(geo = geo, tables = tables, refresh = refresh)
}

#' Pre-download the POD aggregated tables
#'
#' Downloads and caches the pre-built table assets so later calls to
#' [read_od_table()] / [read_od_travel_table()] run offline. Each download is
#' verified against a bundled checksum manifest. This is the explicit counterpart
#' to the automatic download those readers perform on first use, and mirrors
#' [download_od_microdata()] for scripted, offline, or air-gapped workflows.
#'
#' `download_od_table()` fetches both the plain and geometry-joined zone tables;
#' `download_od_travel_table()` does the same for the travel tables.
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param refresh If `TRUE`, re-download even when a cached copy exists.
#' @param quiet If `TRUE`, suppress the download progress messages.
#'
#' @return Invisibly, a character vector of cached file paths.
#' @export
#'
#' @examples
#' \dontrun{
#' download_od_table()
#' download_od_travel_table()
#' }
download_od_table <- function(year = 2017, refresh = FALSE, quiet = FALSE) {
  check_od_year(year)
  od_prefetch(
    c("tbl_pod.csv.gz", "geo_pod.rds"),
    refresh = refresh,
    quiet = quiet
  )
}

#' @rdname download_od_table
#' @export
download_od_travel_table <- function(
  year = 2017,
  refresh = FALSE,
  quiet = FALSE
) {
  check_od_year(year)
  od_prefetch(
    c("tbl_pod_travel.rds", "geo_pod_travel.rds"),
    refresh = refresh,
    quiet = quiet
  )
}

# Fetch a set of cached assets, returning their local paths invisibly.
od_prefetch <- function(files, refresh = FALSE, quiet = FALSE) {
  paths <- vapply(
    files,
    function(f) od_cache_fetch(f, refresh = refresh, quiet = quiet),
    character(1)
  )
  invisible(unname(paths))
}

#' List available POD tables
#'
#' Returns a catalogue of the tables that can be requested via [read_od_table()]
#' and [read_od_travel_table()].
#'
#' @return A [tibble][tibble::tibble] with columns `table`, `kind`
#'   (`"zone"` or `"travel"`), and `description`.
#' @export
#'
#' @examples
#' list_od_tables()
list_od_tables <- function() {
  tibble::tribble(
    ~table         , ~kind    , ~description                                                           ,
    "overall"      , "zone"   , "Households, families, population, jobs, and cars per zone."           ,
    "demographic"  , "zone"   , "Population by age group (IBGE young/adult/elder) and ageing indices." ,
    "education"    , "zone"   , "Population by education attainment."                                  ,
    "income"       , "zone"   , "Average, median, and per-capita family income."                       ,
    "income_group" , "zone"   , "Population by family income bracket."                                 ,
    "cars"         , "zone"   , "Families by number of private cars."                                  ,
    "jobs"         , "zone"   , "Jobs by broad activity sector."                                       ,
    "jobs_sector"  , "zone"   , "Jobs by secondary/tertiary sector."                                   ,
    "motive"       , "travel" , "Daily trips attracted by trip motive."                                ,
    "mode"         , "travel" , "Daily trips attracted by main transport mode."                        ,
    "od"           , "travel" , "Daily origin-destination trip flows."                                 ,
    "time"         , "travel" , "Average travel time by trip type."
  )
}

# Spatial boundaries -----------------------------------------------------------

#' Read POD spatial boundaries
#'
#' Returns the Origin-Destination survey boundaries as `sf` objects: OD zones,
#' districts, or municipalities. These are bundled with the package; the `year`
#' argument is accepted for forward compatibility as more survey waves are added.
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#'
#' @return An `sf` object.
#' @export
#'
#' @examples
#' \dontrun{
#' zones <- read_od_zones()
#' plot(sf::st_geometry(zones))
#' }
read_od_zones <- function(year = 2017) {
  check_od_year(year)
  sf::st_as_sf(zones)
}

#' @rdname read_od_zones
#' @export
read_od_districts <- function(year = 2017) {
  check_od_year(year)
  sf::st_as_sf(districts)
}

#' @rdname read_od_zones
#' @export
read_od_municipalities <- function(year = 2017) {
  check_od_year(year)
  sf::st_as_sf(cities)
}
