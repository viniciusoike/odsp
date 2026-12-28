# Local data source for network-free tests --------------------------------------
# Writes small stand-ins for the hosted assets of each survey year to a
# temporary directory, points `odsp.data_url` at it, and swaps the integrity
# manifest for one matching these files. Reads then go through the real
# download, verification, and caching path without touching the network. The
# directory name has a space and a "#", so every test also covers path
# encoding.

fixture_zone_table <- function(year) {
  tibble::tibble(
    code_zone = c(1, 2, 3),
    name_zone = c("A", "B", "C"),
    pop = c(1, 2, 3) * year
  )
}

fixture_sf <- function(data) {
  points <- lapply(seq_len(nrow(data)), function(i) {
    sf::st_point(c(-46.6 + i / 100, -23.5))
  })
  sf::st_sf(data, geom = sf::st_sfc(points, crs = 4326))
}

# A travel-table list with the same shape as the hosted ones.
fixture_travel <- function(year, geo = FALSE) {
  time <- tibble::tibble(
    code_zone = c(1, 2, 3),
    travel_time = c(1, 2, 3) * year
  )
  if (geo) {
    time <- fixture_sf(time)
  }
  list(
    travel_motive = list(motive = fixture_zone_table(year)),
    travel_mode = list(mode = fixture_zone_table(year)),
    travel_od = list(
      origin_destination = tibble::tibble(
        code_zone_origin = 1,
        code_zone_destination = 2,
        ntravel = year
      )
    ),
    travel_time = time
  )
}

# A two-direction crosswalk: one unchanged, one renumbered, and one split zone.
fixture_crosswalk <- function(older, newer) {
  forward <- tibble::tibble(
    year_from = older,
    year_to = newer,
    code_zone_from = c(1, 2, 3, 3),
    code_zone_to = c(1, 3, 4, 5),
    name_zone_from = c("A", "B", "C", "C"),
    name_zone_to = c("A", "B", "C", "C2"),
    relation = c("unchanged", "renumbered", "split", "split"),
    weight_pop = c(1, 1, 0.6, 0.4),
    weight_jobs = c(1, 1, 0.9, 0.1)
  )
  backward <- tibble::tibble(
    year_from = newer,
    year_to = older,
    code_zone_from = forward$code_zone_to,
    code_zone_to = forward$code_zone_from,
    name_zone_from = forward$name_zone_to,
    name_zone_to = forward$name_zone_from,
    relation = forward$relation,
    weight_pop = 1,
    weight_jobs = 1
  )
  rbind(forward, backward)
}

# Harmonized areas: 1997 zones 1 and 2 are merged, and zone 3 split in 2007.
fixture_areas <- function() {
  tibble::tibble(
    year = c(1997L, 1997L, 1997L, 2007L, 2007L, 2007L, 2007L),
    code_zone = c(1, 2, 3, 1, 2, 3, 4),
    name_zone = c("A", "B", "C", "A", "B", "C", "C2"),
    code_area = c(1, 1, 3, 1, 1, 3, 3),
    is_merged = c(TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE)
  )
}

fixture_assets <- function() {
  list(
    `2017` = list(
      tbl_pod.csv.gz = fixture_zone_table(2017),
      geo_pod.rds = fixture_sf(fixture_zone_table(2017)),
      crosswalk_2007_2017.csv.gz = fixture_crosswalk(2007L, 2017L),
      harmonized_areas_1997_2007.csv.gz = fixture_areas()
    ),
    `2023` = list(
      tbl_pod_2023.csv.gz = fixture_zone_table(2023),
      geo_pod_2023.rds = fixture_sf(fixture_zone_table(2023)),
      zones_2023.rds = fixture_sf(fixture_zone_table(2023)),
      districts_2023.rds = fixture_sf(tibble::tibble(code_district = 1)),
      cities_2023.rds = fixture_sf(tibble::tibble(code_muni = c(1, 2))),
      tbl_pod_travel_2023.rds = fixture_travel(2023),
      geo_pod_travel_2023.rds = fixture_travel(2023, geo = TRUE),
      crosswalk_2017_2023.csv.gz = fixture_crosswalk(2017L, 2023L)
    )
  )
}

write_fixture <- function(x, path) {
  if (grepl("\\.csv\\.gz$", path)) {
    vroom::vroom_write(x, path)
  } else {
    readr::write_rds(x, path)
  }
}

local_od_data_source <- function(env = parent.frame()) {
  source_dir <- file.path(
    withr::local_tempdir(.local_envir = env),
    "od data #1"
  )
  dir.create(source_dir)
  cache_dir <- withr::local_tempdir(.local_envir = env)

  # One folder per year, like the releases, so a wrong year finds no file.
  assets <- fixture_assets()
  manifest <- lapply(stats::setNames(nm = names(assets)), function(year) {
    files <- assets[[year]]
    year_dir <- file.path(source_dir, paste0("data-", year))
    dir.create(year_dir)
    specs <- lapply(names(files), function(file) {
      path <- file.path(year_dir, file)
      write_fixture(files[[file]], path)
      list(
        md5 = unname(tools::md5sum(path)),
        bytes = as.integer(file.info(path)$size)
      )
    })
    stats::setNames(specs, names(files))
  })

  withr::local_options(
    odsp.data_url = file.path(source_dir, "data-{year}"),
    odsp.cache_dir = cache_dir,
    .local_envir = env
  )
  testthat::local_mocked_bindings(
    od_data_manifest = function() manifest,
    .env = env
  )

  invisible(source_dir)
}

# Fail the test if anything tries to download.
local_no_download <- function(env = parent.frame()) {
  testthat::local_mocked_bindings(
    download.file = function(...) stop("no download expected"),
    .package = "utils",
    .env = env
  )
}
