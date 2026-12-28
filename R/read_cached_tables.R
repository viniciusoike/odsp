# Cached table readers ---------------------------------------------------------
# odsp is a serving layer: these readers fetch the pre-built POD artifacts
# (downloading + verifying on first use, see R/cache.R) and shape them for the
# public read_od_*() functions. The artifacts are produced from the Metro-SP
# sources by the build pipeline in the odsp-data repo, not by this package.

# Hosted assets for each survey year. File names are unique across years, so
# the years never share a cache file. The 2017 boundaries are bundled with the
# package; the 2023 ones are hosted.
od_assets <- function(year) {
  switch(
    as.character(year),
    `2017` = list(
      table = "tbl_pod.csv.gz",
      geo = "geo_pod.rds",
      travel = "tbl_pod_travel.rds",
      geo_travel = "geo_pod_travel.rds",
      crosswalk = "crosswalk_2007_2017.csv.gz",
      areas = "harmonized_areas_1997_2007.csv.gz"
    ),
    `2023` = list(
      table = "tbl_pod_2023.csv.gz",
      geo = "geo_pod_2023.rds",
      zones = "zones_2023.rds",
      districts = "districts_2023.rds",
      municipalities = "cities_2023.rds",
      travel = "tbl_pod_travel_2023.rds",
      geo_travel = "geo_pod_travel_2023.rds",
      crosswalk = "crosswalk_2017_2023.csv.gz"
    )
  )
}

# Boundaries: bundled for 2017, downloaded and cached for later years.
read_od_boundaries <- function(layer, year) {
  if (year == 2017L) {
    bundled <- switch(
      layer,
      zones = odsp::zones,
      districts = odsp::districts,
      municipalities = odsp::cities
    )
    return(sf::st_as_sf(bundled))
  }
  file <- od_assets(year)[[layer]]
  readr::read_rds(od_cache_fetch(file, year))
}

# Abort when a year has zone tables but no travel tables.
check_od_travel_year <- function(year, call = rlang::caller_env()) {
  if (!is.null(od_assets(year)$travel)) {
    return(invisible(year))
  }
  travel_years <- Filter(
    function(y) !is.null(od_assets(y)$travel),
    od_available_years()
  )
  cli::cli_abort(
    c(
      "{year} travel tables are not available yet.",
      "i" = "Travel tables are available for {.or {travel_years}}.",
      "i" = "Use {.code read_od_table(year = {year})} for the {year} zone tables."
    ),
    class = "odsp_unavailable_error",
    call = call
  )
}

# Zone-level tables: a single wide frame, or an sf object when geo = TRUE.
read_cached_pod_tables <- function(year, geo = FALSE, refresh = FALSE) {
  assets <- od_assets(year)
  if (geo) {
    readr::read_rds(od_cache_fetch(assets$geo, year, refresh = refresh))
  } else {
    vroom::vroom(
      od_cache_fetch(assets$table, year, refresh = refresh),
      show_col_types = FALSE
    )
  }
}

# Travel tables: a named list; honour the requested subset.
read_cached_pod_travel_tables <- function(
  year,
  geo = FALSE,
  tables = "all",
  refresh = FALSE
) {
  all_tables <- c("motive", "mode", "od", "time")
  if (identical(tables, "all")) {
    name_tables <- all_tables
  } else {
    stopifnot(all(tables %in% all_tables))
    name_tables <- tables
  }

  assets <- od_assets(year)
  file <- if (geo) assets$geo_travel else assets$travel
  dat <- readr::read_rds(od_cache_fetch(file, year, refresh = refresh))

  keep <- intersect(paste0("travel_", name_tables), names(dat))
  if (length(keep) > 0) {
    dat <- dat[keep]
  }
  dat
}

# Zone crosswalk between `year` and the wave before it: both directions in one
# file, hosted with the newer wave.
read_cached_crosswalk <- function(year, refresh = FALSE) {
  vroom::vroom(
    od_cache_fetch(od_assets(year)$crosswalk, year, refresh = refresh),
    col_types = "iiddcccdd",
    show_col_types = FALSE
  )
}

# Areas that compare 1997 with 2007, hosted with 2017: neither year has a
# release of its own.
read_cached_areas <- function(refresh = FALSE) {
  vroom::vroom(
    od_cache_fetch(od_assets(2017)$areas, 2017, refresh = refresh),
    col_types = "idcdl",
    show_col_types = FALSE
  )
}
