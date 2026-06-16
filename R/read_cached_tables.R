# Cached table readers ---------------------------------------------------------
# odsp is a serving layer: these readers fetch the pre-built POD artifacts
# (downloading + verifying on first use, see R/cache.R) and shape them for the
# public read_od_*() functions. The artifacts are produced from the raw Metro-SP
# database by the build pipeline in the odsp-data repo, not by this package.

# Zone-level tables: a single wide frame, or an sf object when geo = TRUE.
read_cached_pod_tables <- function(geo = FALSE, refresh = FALSE) {
  if (geo) {
    readr::read_rds(od_cache_fetch("geo_pod.rds", refresh = refresh))
  } else {
    vroom::vroom(
      od_cache_fetch("tbl_pod.csv.gz", refresh = refresh),
      show_col_types = FALSE
    )
  }
}

# Travel tables: a named list; honour the requested subset.
read_cached_pod_travel_tables <- function(geo = FALSE, tables = "all",
                                          refresh = FALSE) {
  all_tables <- c("motive", "mode", "od", "time")
  if (identical(tables, "all")) {
    name_tables <- all_tables
  } else {
    stopifnot(all(tables %in% all_tables))
    name_tables <- tables
  }

  file <- if (geo) "geo_pod_travel.rds" else "tbl_pod_travel.rds"
  dat <- readr::read_rds(od_cache_fetch(file, refresh = refresh))

  keep <- intersect(paste0("travel_", name_tables), names(dat))
  if (length(keep) > 0) dat <- dat[keep]
  dat
}
