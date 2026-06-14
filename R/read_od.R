# Public API ------------------------------------------------------------------
# Year-aware, geobr-style readers. These are thin wrappers over the internal
# `import_pod_*()` engines (see import_pod_tables.R, import_pod_travel_table.R).
# Keeping the public surface here lets the engines evolve without breaking the
# user-facing contract.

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
#' education, income, cars, and jobs). By default the pre-built tables are
#' downloaded and cached on disk (see [od_cache_dir()]); set `cached = FALSE` to
#' rebuild them from the local survey database.
#'
#' Note that these tables are *curated, derived* aggregations: the underlying
#' Metro-SP categories are collapsed into editorial groupings (e.g. age into
#' young/adult/elder, jobs into broad sectors). The exact definitions are
#' recorded in [od_dictionary]. For the original, unaggregated survey tables use
#' the microdata via [read_od_microdata()].
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param geo If `TRUE`, returns an `sf` object joined to the OD zone geometry.
#' @param cached If `TRUE` (default) downloads pre-built tables. If `FALSE`,
#'   rebuilds from the local survey database (requires the raw database in
#'   `data-raw/`).
#' @param tables Which tables to include. Defaults to `"all"`. See
#'   [list_od_tables()] for the available table names.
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
read_od_table <- function(year = 2017, geo = FALSE, cached = TRUE,
                          tables = "all", refresh = FALSE) {
  check_od_year(year)
  import_pod_tables(cached = cached, geo = geo, tables = tables, refresh = refresh)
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
read_od_travel_table <- function(year = 2017, geo = FALSE, cached = TRUE,
                                 tables = "all", refresh = FALSE) {
  check_od_year(year)
  import_pod_travel_tables(cached = cached, geo = geo, tables = tables, refresh = refresh)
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
    ~table,          ~kind,     ~description,
    "overall",       "zone",    "Households, families, population, jobs, and cars per zone.",
    "demographic",   "zone",    "Population by age group (IBGE young/adult/elder) and ageing indices.",
    "education",     "zone",    "Population by education attainment.",
    "income",        "zone",    "Average, median, and per-capita family income.",
    "income_group",  "zone",    "Population by family income bracket.",
    "cars",          "zone",    "Families by number of private cars.",
    "jobs",          "zone",    "Jobs by broad activity sector.",
    "jobs_sector",   "zone",    "Jobs by secondary/tertiary sector.",
    "motive",        "travel",  "Daily trips attracted by trip motive.",
    "mode",          "travel",  "Daily trips attracted by main transport mode.",
    "od",            "travel",  "Daily origin-destination trip flows.",
    "time",          "travel",  "Average travel time by trip type."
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
  zones
}

#' @rdname read_od_zones
#' @export
read_od_districts <- function(year = 2017) {
  check_od_year(year)
  districts
}

#' @rdname read_od_zones
#' @export
read_od_municipalities <- function(year = 2017) {
  check_od_year(year)
  cities
}
