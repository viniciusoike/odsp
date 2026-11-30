# Local data source for network-free tests --------------------------------------
# Writes small stand-ins for the hosted zone-table assets of each survey year to
# a temporary directory, points `odsp.data_url` at it, and swaps the integrity
# manifest for one matching these files. Reads then go through the real
# download, verification, and caching path without touching the network.

fixture_zone_table <- function(year) {
  tibble::tibble(
    code_zone = 1:3,
    name_zone = c("A", "B", "C"),
    pop = c(1, 2, 3) * year
  )
}

fixture_zone_geo <- function(year) {
  points <- lapply(1:3, function(i) sf::st_point(c(-46.6 + i / 100, -23.5)))
  sf::st_sf(
    fixture_zone_table(year),
    geom = sf::st_sfc(points, crs = 4326)
  )
}

local_od_data_source <- function(env = parent.frame()) {
  source_dir <- withr::local_tempdir(.local_envir = env)
  cache_dir <- withr::local_tempdir(.local_envir = env)

  assets <- list(
    `2017` = c(table = "tbl_pod.csv.gz", geo = "geo_pod.rds"),
    `2023` = c(table = "tbl_pod_2023.csv.gz", geo = "geo_pod_2023.rds")
  )

  for (year in names(assets)) {
    files <- assets[[year]]
    vroom::vroom_write(
      fixture_zone_table(as.integer(year)),
      file.path(source_dir, files[["table"]])
    )
    readr::write_rds(
      fixture_zone_geo(as.integer(year)),
      file.path(source_dir, files[["geo"]])
    )
  }

  manifest <- lapply(assets, function(files) {
    specs <- lapply(unname(files), function(file) {
      path <- file.path(source_dir, file)
      list(
        md5 = unname(tools::md5sum(path)),
        bytes = as.integer(file.info(path)$size)
      )
    })
    stats::setNames(specs, unname(files))
  })

  withr::local_options(
    odsp.data_url = source_dir,
    odsp.cache_dir = cache_dir,
    .local_envir = env
  )
  testthat::local_mocked_bindings(
    od_data_manifest = function() manifest,
    .env = env
  )

  invisible(source_dir)
}
