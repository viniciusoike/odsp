# Zone tables ------------------------------------------------------------------

test_that("od_available_years includes 2023", {
  expect_identical(od_available_years(), c(2017L, 2023L))
})

test_that("read_od_table serves the 2023 zone table", {
  local_od_data_source()
  pod <- read_od_table(year = 2023)
  expect_s3_class(pod, "tbl_df")
  expect_equal(pod$pop, c(1, 2, 3) * 2023)
})

test_that("read_od_table serves the 2023 zone geometry when geo = TRUE", {
  local_od_data_source()
  pod <- read_od_table(year = 2023, geo = TRUE)
  expect_s3_class(pod, "sf")
  expect_equal(pod$pop, c(1, 2, 3) * 2023)
})

test_that("cached years stay apart", {
  local_od_data_source()
  expect_equal(read_od_table(year = 2017)$pop, c(1, 2, 3) * 2017)
  expect_equal(read_od_table(year = 2023)$pop, c(1, 2, 3) * 2023)
  # Both are now cached; each year still returns its own table.
  expect_equal(read_od_table(year = 2017)$pop, c(1, 2, 3) * 2017)
  expect_equal(read_od_table(year = 2023, geo = TRUE)$pop, c(1, 2, 3) * 2023)
  expect_length(od_cache_list(), 3)
})

test_that("download_od_table fetches the 2023 assets", {
  local_od_data_source()
  paths <- download_od_table(year = 2023, quiet = TRUE)
  expect_setequal(
    basename(paths),
    c("tbl_pod_2023.csv.gz", "geo_pod_2023.rds")
  )
  expect_true(all(file.exists(paths)))
})

test_that("a corrupted 2023 download fails its integrity check", {
  source_dir <- local_od_data_source()
  writeLines(
    "corrupted",
    file.path(source_dir, "data-2023", "tbl_pod_2023.csv.gz")
  )
  expect_error(
    read_od_table(year = 2023),
    class = "odsp_checksum_error"
  )
})

# Travel tables ----------------------------------------------------------------

test_that("read_od_travel_table serves the 2023 travel tables", {
  local_od_data_source()
  travel <- read_od_travel_table(year = 2023)
  expect_named(
    travel,
    c("travel_motive", "travel_mode", "travel_od", "travel_time")
  )
  expect_equal(travel$travel_time$travel_time, c(1, 2, 3) * 2023)
  expect_equal(travel$travel_od$origin_destination$ntravel, 2023)

  subset <- read_od_travel_table(year = 2023, tables = c("mode", "time"))
  expect_named(subset, c("travel_mode", "travel_time"))
})

test_that("read_od_travel_table serves the 2023 geometry when geo = TRUE", {
  local_od_data_source()
  travel <- read_od_travel_table(year = 2023, geo = TRUE, tables = "time")
  expect_s3_class(travel$travel_time, "sf")
  expect_equal(travel$travel_time$travel_time, c(1, 2, 3) * 2023)
})

test_that("download_od_travel_table fetches the 2023 assets", {
  local_od_data_source()
  paths <- download_od_travel_table(year = 2023, quiet = TRUE)
  expect_setequal(
    basename(paths),
    c("tbl_pod_travel_2023.rds", "geo_pod_travel_2023.rds")
  )
  expect_true(all(file.exists(paths)))
})

test_that("a year without travel tables fails with a clear error", {
  local_no_download()
  testthat::local_mocked_bindings(
    od_assets = function(year) {
      if (year == 2023) {
        list(table = "tbl_pod_2023.csv.gz")
      } else {
        list(travel = "x")
      }
    }
  )
  expect_error(
    read_od_travel_table(year = 2023),
    "2023 travel tables are not available yet",
    class = "odsp_unavailable_error"
  )
  expect_error(
    download_od_travel_table(year = 2023),
    "2023 travel tables are not available yet",
    class = "odsp_unavailable_error"
  )
})

# Boundaries -------------------------------------------------------------------

test_that("boundary readers download and cache the 2023 boundaries", {
  local_od_data_source()
  zones <- read_od_zones(2023)
  expect_s3_class(zones, "sf")
  expect_equal(zones$pop, c(1, 2, 3) * 2023)
  expect_equal(read_od_districts(2023)$code_district, 1)
  expect_equal(read_od_municipalities(2023)$code_muni, c(1, 2))
  expect_setequal(
    basename(od_cache_list()),
    c("zones_2023.rds", "districts_2023.rds", "cities_2023.rds")
  )
})

test_that("the 2017 boundaries stay bundled", {
  local_no_download()
  expect_equal(nrow(read_od_zones(2017)), 517L)
})

# Microdata --------------------------------------------------------------------

test_that("download_od_microdata extracts the 2023 .sav from the zip", {
  skip_if_not_installed("haven")
  skip_if(Sys.which("zip") == "", "zip is not available")
  # A local stand-in for Metro's zip, served through a file:// URL.
  src <- withr::local_tempdir()
  sav_dir <- file.path(src, "Site_190225")
  dir.create(sav_dir)
  haven::write_sav(
    data.frame(zona = c(1, 2), Fe_dom = c(10, 20)),
    file.path(sav_dir, "Banco2023_divulgacao_190225.sav")
  )
  zip_path <- file.path(src, "od 2023.zip")
  withr::with_dir(src, utils::zip(zip_path, "Site_190225", flags = "-rq"))
  withr::local_options(
    odsp.microdata_url = paste0("file://", zip_path),
    odsp.cache_dir = withr::local_tempdir()
  )

  sav <- download_od_microdata(2023, quiet = TRUE)
  expect_identical(basename(sav), "Banco2023_divulgacao_190225.sav")
  md <- read_od_microdata(year = 2023)
  expect_equal(md$fe_dom, c(10, 20), ignore_attr = TRUE)
})

test_that("the real 2023 microdata matches Metro's published totals", {
  # Set ODSP_MICRODATA_ZIP_2023 to a local copy of Metro's 2023 zip.
  zip_path <- Sys.getenv(
    "ODSP_MICRODATA_ZIP_2023",
    file.path(
      Sys.getenv("DATA_ROOT"),
      "odsp/raw/2023/Site_190225_PesquisaOD2023.zip"
    )
  )
  skip_if_not(file.exists(zip_path), "2023 microdata zip not found")
  withr::local_options(
    odsp.microdata_url = paste0("file://", zip_path),
    odsp.cache_dir = withr::local_tempdir()
  )

  md <- read_od_microdata(year = 2023)
  expect_equal(nrow(md), 143038L)
  total <- function(data, level) {
    sum(stats::weights(od_survey_design(data, level)))
  }
  sp <- md[md$muni_dom == "Sao Paulo", ]
  # Totals from Metro's Tab1 (REV 190225), summed over zones.
  expect_equal(total(sp, "household"), 4428394, tolerance = 1e-7)
  expect_equal(total(sp, "person"), 11736546, tolerance = 1e-7)
  expect_equal(total(md, "household"), 7830108, tolerance = 1e-7)
  expect_equal(total(md, "person"), 21236852, tolerance = 1e-7)
  expect_equal(total(md, "trip"), 35661062, tolerance = 1e-7)
  expect_equal(total(sp, "family"), 4454685.5, tolerance = 1e-7)
  expect_equal(total(md, "family"), 7873143.9, tolerance = 1e-7)

  # A filtered subset still counts every household it touches.
  elder <- md[md$idade >= 60, ]
  expect_equal(
    total(elder, "household"),
    sum(md$fe_dom[!duplicated(md$id_dom) & md$id_dom %in% elder$id_dom])
  )
  expect_false(any(md$id_dom == ""))
  expect_equal(levels(md$servir_o), c("Sim", "Nao"))
})

# Real artifacts ---------------------------------------------------------------
# Set ODSP_DATA_DIR to a local odsp-data `data/` directory to check the real
# 2023 files against the bundled manifest.

test_that("the real 2023 artifacts pass the bundled manifest", {
  data_dir <- Sys.getenv("ODSP_DATA_DIR")
  skip_if(data_dir == "", "ODSP_DATA_DIR is not set")
  withr::local_options(
    odsp.data_url = data_dir,
    odsp.cache_dir = withr::local_tempdir()
  )

  pod <- read_od_table(year = 2023)
  expect_equal(nrow(pod), 527L)
  expect_named(pod, names(read_od_table(year = 2017)))
  expect_s3_class(read_od_table(year = 2023, geo = TRUE), "sf")

  zones <- read_od_zones(2023)
  expect_equal(nrow(zones), 527L)
  expect_equal(nrow(read_od_districts(2023)), 134L)
  expect_equal(nrow(read_od_municipalities(2023)), 39L)
  expect_named(zones, names(read_od_zones(2017)))
  expect_named(read_od_districts(2023), names(read_od_districts(2017)))
  expect_named(
    read_od_municipalities(2023),
    names(read_od_municipalities(2017))
  )

  zones <- sf::st_drop_geometry(zones)
  expect_false(anyNA(zones$code_district))
  sp <- zones[zones$code_muni == 36, ]
  expect_length(unique(sp$code_district), 96L)
})

test_that("the real 2023 travel tables pass the bundled manifest", {
  data_dir <- Sys.getenv("ODSP_DATA_DIR")
  skip_if(data_dir == "", "ODSP_DATA_DIR is not set")
  withr::local_options(
    odsp.data_url = data_dir,
    odsp.cache_dir = withr::local_tempdir()
  )

  travel <- read_od_travel_table(year = 2023)
  travel_2017 <- read_od_travel_table(year = 2017)
  expect_named(travel, names(travel_2017))
  n_zones <- function(x) length(unique(x$code_zone))
  expect_equal(n_zones(travel$travel_motive$motive), 527L)
  expect_equal(n_zones(travel$travel_mode$mode), 527L)
  expect_equal(n_zones(travel$travel_time), 527L)
  expect_equal(
    length(unique(travel$travel_od$origin_destination$code_zone_origin)),
    527L
  )
  expect_named(travel$travel_time, names(travel_2017$travel_time))

  geo <- read_od_travel_table(year = 2023, geo = TRUE, tables = "time")
  expect_s3_class(geo$travel_time, "sf")
  expect_equal(n_zones(geo$travel_time), 527L)
})
