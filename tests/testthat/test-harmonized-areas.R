area_types <- c(
  year = "integer",
  code_zone = "numeric",
  name_zone = "character",
  code_area = "numeric",
  is_merged = "logical"
)

test_that("read_od_harmonized_areas returns one area per zone and year", {
  local_od_data_source()
  areas <- read_od_harmonized_areas()
  expect_s3_class(areas, "tbl_df")
  expect_identical(vapply(areas, class, character(1)), area_types)
  expect_equal(as.data.frame(areas), as.data.frame(fixture_areas()))
})

test_that("the areas are cached and refresh downloads them again", {
  source_dir <- local_od_data_source()
  read_od_harmonized_areas()
  file.remove(file.path(
    source_dir,
    "data-2017",
    "harmonized_areas_1997_2007.csv.gz"
  ))
  expect_equal(nrow(read_od_harmonized_areas()), 7L)
  expect_error(
    suppressWarnings(read_od_harmonized_areas(refresh = TRUE)),
    "Failed to download"
  )
})

test_that("a corrupted areas download fails its integrity check", {
  source_dir <- local_od_data_source()
  writeLines(
    "corrupted",
    file.path(source_dir, "data-2017", "harmonized_areas_1997_2007.csv.gz")
  )
  expect_error(read_od_harmonized_areas(), class = "odsp_checksum_error")
})

test_that("a 1997 crosswalk points to the harmonized areas", {
  local_no_download()
  for (year in list(1997, 1997L, "1997", factor("1997"))) {
    expect_error(
      read_od_crosswalk(from = year, to = 2007),
      "read_od_harmonized_areas",
      class = "odsp_year_error"
    )
    expect_error(
      read_od_crosswalk(from = 2017, to = year),
      "read_od_harmonized_areas",
      class = "odsp_year_error"
    )
  }
})

test_that("other invalid years keep their own message next to 1997", {
  local_no_download()
  for (year in list(NULL, NA, c(1997, 2007), 1987)) {
    expect_error(
      read_od_crosswalk(from = year, to = 1997),
      "`from` must be one of",
      class = "odsp_year_error"
    )
  }
})

# Real artifact ----------------------------------------------------------------
# fixtures/ has a copy of the published file, so CI checks the bundled manifest.

test_that("the real areas pass the bundled manifest", {
  withr::local_options(
    odsp.data_url = test_path("fixtures"),
    odsp.cache_dir = withr::local_tempdir()
  )
  file <- "harmonized_areas_1997_2007.csv.gz"
  expect_true(file %in% names(od_data_manifest()[["2017"]]))
  areas <- read_od_harmonized_areas()
  expect_identical(vapply(areas, class, character(1)), area_types)
  expect_false(anyNA(areas))

  old <- areas[areas$year == 1997, ]
  new <- areas[areas$year == 2007, ]
  expect_setequal(old$code_zone, 1:389)
  expect_setequal(new$code_zone, 1:460)
  expect_setequal(old$code_area, new$code_area)
  # The counts that the help page states.
  expect_length(unique(old$code_area), 287L)
  expect_equal(sum(old$is_merged), 165L)
  expect_length(unique(old$code_area[old$is_merged]), 63L)
})

test_that("2017 zones reach every area through the 2007 zones", {
  data_dir <- Sys.getenv("ODSP_DATA_DIR")
  skip_if(data_dir == "", "ODSP_DATA_DIR is not set")
  withr::local_options(
    odsp.data_url = data_dir,
    odsp.cache_dir = withr::local_tempdir()
  )
  areas <- read_od_harmonized_areas()
  new <- areas[areas$year == 2007, ]
  to_2007 <- read_od_crosswalk(from = 2017, to = 2007)
  area <- new$code_area[match(to_2007$code_zone_to, new$code_zone)]
  expect_setequal(area, areas$code_area)
})
