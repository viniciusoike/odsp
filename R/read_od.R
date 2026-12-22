# Public API ------------------------------------------------------------------
# Thin wrappers over the internal cached-table readers (see
# read_cached_tables.R). Keeping the public surface here lets the serving layer
# evolve without breaking the user-facing contract.

#' Available POD survey years
#'
#' Returns the survey years currently supported by `odsp`. The Origin-Destination
#' Survey has been conducted roughly every decade since the 1960s.
#'
#' @return An integer vector of available years.
#' @export
#'
#' @examples
#' od_available_years()
od_available_years <- function() {
  c(2017L, 2023L)
}

# Validate a requested year against what the package currently ships.
check_od_year <- function(
  year,
  arg = rlang::caller_arg(year),
  call = rlang::caller_env()
) {
  years <- od_available_years()
  if (length(year) != 1L || !year %in% years) {
    cli::cli_abort(
      c(
        "`{arg}` must be one of {.or {years}}.",
        "x" = "You supplied {.val {year}}."
      ),
      class = "odsp_year_error",
      call = call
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
#' These tables are derived: the underlying Metrô-SP categories are collapsed
#' into editorial groupings (e.g. age into
#' young/adult/elder, jobs into broad sectors). The exact definitions are
#' recorded in [od_dictionary]. For the original, unaggregated survey tables use
#' the microdata via [read_od_microdata()].
#'
#' Both survey years share the same columns, and shares (`share_*`) are
#' percentages in both. Some values are not comparable across years:
#'
#' * Age shares (`share_young`, `share_adult`, `share_elder`): in 2017, each
#'   is the zone's population in that age group as a share of the whole
#'   region's population, so the three columns together sum to 100 over all
#'   zones (about 20.0, 65.5, and 14.5 individually). In 2023 they are
#'   within-zone shares that sum to 100 in each zone. Use the age totals
#'   (`total_young`, ...) to compare years.
#' * Income has different price bases. 2017 income is inflated by IPC-FIPE,
#'   FIPE's consumer price index for the city of São Paulo, from April 2018 to
#'   January 2021 prices (a factor of 1.1609). 2023 income is in nominal reais
#'   of October 2023.
#' * Zones that Metrô did not survey (parks, airports, campuses, and other
#'   low-density zones) have `0` households, population, and income in 2017 and
#'   `NA` in 2023.
#' * 2017 has 517 zones and 2023 has 527, so zone codes do not match across
#'   years.
#'
#' The 2023 table is built from Metrô's revised site tables of 19 February
#' 2025.
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#' @param geo If `TRUE`, returns an `sf` object joined to the OD zone geometry.
#' @param tables Travel tables to return: `"all"` (default) or names of travel
#'   tables from [list_od_tables()]. Ignored by [read_od_table()], which always
#'   returns the full zone table.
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
  read_cached_pod_tables(year, geo = geo, refresh = refresh)
}

#' Read the São Paulo Origin-Destination travel tables
#'
#' Imports the travel-level POD tables: trip motive, transport mode,
#' origin-destination flows, and travel time. Both survey years have travel
#' tables with the same structure. 2023 covers 527 zones and 2017 covers 517.
#'
#' Travel time (`travel_time`) is the trip-weighted mean trip duration, in
#' minutes, by origin zone and trip type (`transport_mode`). A zone with no
#' trips of a type has `0`.
#'
#' @inheritParams read_od_table
#'
#' @return A named `list` of [tibble][tibble::tibble]s. With `geo = TRUE`,
#'   `travel_time` is an `sf` object.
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
  check_od_travel_year(year)
  read_cached_pod_travel_tables(
    year,
    geo = geo,
    tables = tables,
    refresh = refresh
  )
}

#' Pre-download the POD aggregated tables
#'
#' Downloads and caches the pre-built table assets so later calls to
#' [read_od_table()] / [read_od_travel_table()] run offline. Each download is
#' verified against a bundled checksum manifest. Use it to fill the cache before
#' working offline.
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
  assets <- od_assets(year)
  od_prefetch(
    c(assets$table, assets$geo),
    year,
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
  check_od_travel_year(year)
  assets <- od_assets(year)
  od_prefetch(
    c(assets$travel, assets$geo_travel),
    year,
    refresh = refresh,
    quiet = quiet
  )
}

# Fetch a set of cached assets, returning their local paths invisibly.
od_prefetch <- function(files, year, refresh = FALSE, quiet = FALSE) {
  paths <- vapply(
    files,
    function(f) od_cache_fetch(f, year, refresh = refresh, quiet = quiet),
    character(1)
  )
  invisible(unname(paths))
}

#' List available POD tables
#'
#' Lists the zone tables, which [read_od_table()] always returns together, and
#' the travel tables, which you can select in [read_od_travel_table()].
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
    "time"         , "travel" , "Average travel time by trip type and origin zone."
  )
}

# Spatial boundaries -----------------------------------------------------------

#' Read POD spatial boundaries
#'
#' Returns the Origin-Destination survey boundaries as `sf` objects: OD zones,
#' districts, or municipalities. The 2017 boundaries are bundled with the
#' package as [zones], [districts], and [cities]. The 2023 boundaries are
#' downloaded on first use from the `data-2023` release and cached on disk
#' (see [od_cache_dir()]).
#'
#' The 2023 boundaries have the columns of the 2017 ones. Zone codes are not
#' comparable across years: Metrô redrew the zones for 2023 (527 zones,
#' against 517 in 2017).
#'
#' @param year Survey year. See [od_available_years()] for supported values.
#'
#' @return An `sf` object.
#' @export
#'
#' @examples
#' \dontrun{
#' zones <- read_od_zones()
#' zones_2023 <- read_od_zones(2023)
#' plot(sf::st_geometry(zones))
#' }
read_od_zones <- function(year = 2017) {
  year <- check_od_year(year)
  read_od_boundaries("zones", year)
}

#' @rdname read_od_zones
#' @export
read_od_districts <- function(year = 2017) {
  year <- check_od_year(year)
  read_od_boundaries("districts", year)
}

#' @rdname read_od_zones
#' @export
read_od_municipalities <- function(year = 2017) {
  year <- check_od_year(year)
  read_od_boundaries("municipalities", year)
}

# Zone crosswalk ---------------------------------------------------------------

#' Read the 2017-2023 zone crosswalk
#'
#' Returns the correspondence between the 2017 and 2023 OD zones, with weights
#' to carry zone totals from one survey year's zones to the other's. The pairs
#' come from Metrô's official correspondence table (`Corresp2017_2023`,
#' revision of 19 February 2025). The crosswalk is downloaded on first use from
#' the `data-2023` release and cached on disk (see [od_cache_dir()]).
#'
#' Metrô kept 298 zones unchanged, renumbered 211, and split 8 of the 2017
#' zones (299, 390, 413, 414, 415, 416, 453, and 475) into 18 zones in 2023.
#' Every 2023 zone lies inside exactly one 2017 zone.
#'
#' @section Weights:
#' From 2023 to 2017, every weight is 1: sum the 2023 zones into their 2017
#' zone. From 2017 to 2023, the weights are 1 except in the 18 rows of the
#' split zones (`relation == "split"`), where they share the 2017 zone among
#' its 2023 zones.
#'
#' * `weight_pop` is the 2023 zone's share of the 2017 zone's population in
#'   the IBGE 2022 census, with census tracts assigned to 2023 zones by a point
#'   on each tract. Use it for variables tied to where people live: households,
#'   population, families, cars, and income totals.
#' * `weight_jobs` is the 2023 zone's share of the 2017 zone's jobs in
#'   [read_od_table()] for 2023. Use it for variables tied to where people
#'   work: jobs and jobs by sector.
#'
#' Weights apply to totals only. To move a mean or a share, crosswalk its
#' numerator and denominator separately and divide afterwards: for income per
#' capita, carry `income_pc * pop` and `pop`, then take the ratio. Medians
#' cannot be crosswalked from zone tables; recompute them from the microdata
#' (see [read_od_microdata()]).
#'
#' In 2023, 35 zones have `NA` for resident variables (households,
#' population, income) in [read_od_table()]; jobs are published for every
#' zone. When you sum 2023 zones into 2017 zones, use `na.rm = TRUE` only if
#' you accept treating those zones as 0.
#'
#' @section Split zones in the 2023 tables:
#' The 2023 tables seem to count residents of some split zones differently. In
#' 299, 414, 415, 416, and 475, the 2023 zone with most residents holds about
#' the whole 2017 zone's population. In 390, 413, and 453, its population
#' matches the census population of that 2023 zone alone, so the 2023 tables
#' seem to omit the residents of the other 2023 zones. Metrô does not document this;
#' the pattern comes from comparing the 2023 tables with the 2022 census.
#' In all eight split zones, the 2023 tables publish no resident figures for
#' the other 2023 zones, only jobs. Compare residents of these areas at the
#' 2017-zone level (crosswalk 2023 into 2017) rather than zone by zone in
#' 2023. Even then, the 2023 totals for 390, 413, and 453 likely miss the
#' residents of the other 2023 zones, so growth computed for these three zones
#' understates the change.
#'
#' @param from,to Survey years to translate zones from and to. See
#'   [od_available_years()]; they must differ.
#' @param refresh If `TRUE`, ignore any cached copy and re-download.
#'
#' @return A [tibble][tibble::tibble] with one row per pair of zones and the
#'   columns `year_from`, `year_to`, `code_zone_from`, `code_zone_to`,
#'   `name_zone_from`, `name_zone_to`, `relation` (`"unchanged"`,
#'   `"renumbered"`, or `"split"`), `weight_pop`, and `weight_jobs`. Within each
#'   `code_zone_from`, each weight sums to 1.
#' @export
#'
#' @examples
#' \dontrun{
#' xw <- read_od_crosswalk(from = 2017, to = 2023)
#'
#' # 2017 totals on the 2023 zones
#' read_od_table(2017) |>
#'   dplyr::select(code_zone, hh, pop, jobs) |>
#'   dplyr::inner_join(xw, by = c(code_zone = "code_zone_from")) |>
#'   dplyr::group_by(code_zone_to) |>
#'   dplyr::summarise(
#'     hh = sum(hh * weight_pop),
#'     pop = sum(pop * weight_pop),
#'     jobs = sum(jobs * weight_jobs),
#'     .groups = "drop"
#'   )
#' }
read_od_crosswalk <- function(from = 2017, to = 2023, refresh = FALSE) {
  from <- check_od_year(from)
  to <- check_od_year(to)
  if (from == to) {
    cli::cli_abort(
      c(
        "`from` and `to` must be different years.",
        "x" = "You supplied {.val {from}} for both."
      ),
      class = "odsp_crosswalk_error"
    )
  }
  xw <- read_cached_crosswalk(refresh = refresh)
  xw[xw$year_from == from & xw$year_to == to, ]
}
