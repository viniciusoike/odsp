# Fixture crosswalk ------------------------------------------------------------

crosswalk_types <- c(
  year_from = "integer",
  year_to = "integer",
  code_zone_from = "numeric",
  code_zone_to = "numeric",
  name_zone_from = "character",
  name_zone_to = "character",
  relation = "character",
  weight_pop = "numeric",
  weight_jobs = "numeric"
)

test_that("read_od_crosswalk returns the crosswalk schema", {
  local_od_data_source()
  xw <- read_od_crosswalk()
  expect_s3_class(xw, "tbl_df")
  expect_identical(vapply(xw, class, character(1)), crosswalk_types)
})

test_that("from and to select the direction", {
  local_od_data_source()
  forward <- read_od_crosswalk(from = 2017, to = 2023)
  expect_true(all(forward$year_from == 2017L & forward$year_to == 2023L))
  expect_equal(forward$code_zone_to, c(1, 3, 4, 5))
  expect_equal(forward$weight_pop, c(1, 1, 0.6, 0.4))
  expect_equal(forward$weight_jobs, c(1, 1, 0.9, 0.1))

  backward <- read_od_crosswalk(from = 2023, to = 2017)
  expect_true(all(backward$year_from == 2023L & backward$year_to == 2017L))
  expect_equal(backward$code_zone_from, c(1, 3, 4, 5))
  expect_equal(backward$code_zone_to, c(1, 2, 3, 3))
  expect_true(all(backward$weight_pop == 1 & backward$weight_jobs == 1))
})

test_that("read_od_crosswalk validates from and to", {
  local_no_download()
  expect_error(read_od_crosswalk(from = 1997), class = "odsp_year_error")
  expect_error(
    read_od_crosswalk(to = 2030),
    "`to` must be one of 2017 or 2023",
    class = "odsp_year_error"
  )
  expect_error(
    read_od_crosswalk(from = 2023, to = 2023),
    class = "odsp_crosswalk_error"
  )
})

test_that("a corrupted crosswalk download fails its integrity check", {
  source_dir <- local_od_data_source()
  writeLines("corrupted", file.path(source_dir, "crosswalk_2017_2023.csv.gz"))
  expect_error(read_od_crosswalk(), class = "odsp_checksum_error")
})

# Real artifact ----------------------------------------------------------------
# Set ODSP_DATA_DIR to a local odsp-data `data/` directory to check the real
# crosswalk against the bundled manifest.

test_that("the real crosswalk passes the bundled manifest", {
  data_dir <- Sys.getenv("ODSP_DATA_DIR")
  skip_if(data_dir == "", "ODSP_DATA_DIR is not set")
  withr::local_options(
    odsp.data_url = data_dir,
    odsp.cache_dir = withr::local_tempdir()
  )
  file <- "crosswalk_2017_2023.csv.gz"
  expect_true(od_file_matches(file.path(data_dir, file), file, 2023))

  forward <- read_od_crosswalk(from = 2017, to = 2023)
  backward <- read_od_crosswalk(from = 2023, to = 2017)
  expect_identical(vapply(forward, class, character(1)), crosswalk_types)
  expect_equal(nrow(forward), 527L)
  expect_equal(nrow(backward), 527L)
  expect_length(unique(forward$code_zone_from), 517L)
  expect_false(anyNA(forward))
  expect_false(anyDuplicated(backward$code_zone_from) > 0)

  sums <- tapply(forward$weight_pop, forward$code_zone_from, sum)
  expect_equal(as.vector(sums), rep(1, 517))
  sums <- tapply(forward$weight_jobs, forward$code_zone_from, sum)
  expect_equal(as.vector(sums), rep(1, 517))
  expect_true(all(backward$weight_pop == 1 & backward$weight_jobs == 1))

  split <- forward[forward$relation == "split", ]
  expect_setequal(
    unique(split$code_zone_from),
    c(299, 390, 413, 414, 415, 416, 453, 475)
  )
  expect_equal(nrow(split), 18L)
})
