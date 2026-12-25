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

test_that("the 2007-2017 crosswalk works in both directions", {
  local_od_data_source()
  forward <- read_od_crosswalk(from = 2007, to = 2017)
  expect_identical(vapply(forward, class, character(1)), crosswalk_types)
  expect_true(all(forward$year_from == 2007L & forward$year_to == 2017L))
  expect_equal(forward$weight_pop, c(1, 1, 0.6, 0.4))

  backward <- read_od_crosswalk(from = 2017, to = 2007)
  expect_true(all(backward$year_from == 2017L & backward$year_to == 2007L))
  expect_equal(backward$code_zone_to, c(1, 2, 3, 3))
})

test_that("read_od_crosswalk validates from and to", {
  local_no_download()
  expect_error(read_od_crosswalk(from = 1997), class = "odsp_year_error")
  expect_error(
    read_od_crosswalk(to = 2030),
    "`to` must be one of 2007, 2017, or 2023",
    class = "odsp_year_error"
  )
  expect_error(
    read_od_crosswalk(from = 2023, to = 2023),
    class = "odsp_crosswalk_error"
  )
  expect_error(
    read_od_crosswalk(from = 2007, to = 2023),
    "2017",
    class = "odsp_crosswalk_error"
  )
})

test_that("a year given as a factor counts by its label", {
  local_od_data_source()
  expect_equal(
    read_od_crosswalk(factor("2007"), factor("2017")),
    read_od_crosswalk(2007, 2017)
  )
  expect_error(
    read_od_crosswalk(factor("2007"), 2023),
    "between 2007 and 2023",
    class = "odsp_crosswalk_error"
  )
})

test_that("2007 is a crosswalk year only", {
  local_no_download()
  expect_error(read_od_table(year = 2007), class = "odsp_year_error")
  expect_error(read_od_zones(year = 2007), class = "odsp_year_error")
})

test_that("a corrupted crosswalk download fails its integrity check", {
  source_dir <- local_od_data_source()
  writeLines(
    "corrupted",
    file.path(source_dir, "data-2023", "crosswalk_2017_2023.csv.gz")
  )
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

test_that("the real 2007-2017 crosswalk passes the bundled manifest", {
  data_dir <- Sys.getenv("ODSP_DATA_DIR")
  skip_if(data_dir == "", "ODSP_DATA_DIR is not set")
  withr::local_options(
    odsp.data_url = data_dir,
    odsp.cache_dir = withr::local_tempdir()
  )
  file <- "crosswalk_2007_2017.csv.gz"
  expect_true(od_file_matches(file.path(data_dir, file), file, 2017))

  forward <- read_od_crosswalk(from = 2007, to = 2017)
  backward <- read_od_crosswalk(from = 2017, to = 2007)
  expect_equal(nrow(forward), 517L)
  expect_length(unique(forward$code_zone_from), 460L)
  expect_setequal(forward$code_zone_to, odsp::zones$code_zone)
  expect_equal(
    c(table(forward$relation)),
    c(renumbered = 349, split = 105, unchanged = 63)
  )
  expect_false(anyNA(forward))
  expect_false(anyDuplicated(backward$code_zone_from) > 0)
  expect_true(all(backward$weight_pop == 1 & backward$weight_jobs == 1))

  # Totals survive the trip to the 2007 zones and back.
  jobs <- read_od_table(2017)[c("code_zone", "pop", "jobs")]
  old <- merge(jobs, backward, by.x = "code_zone", by.y = "code_zone_from")
  old <- stats::aggregate(cbind(pop, jobs) ~ code_zone_to, old, sum)
  new <- merge(old, forward, by.x = "code_zone_to", by.y = "code_zone_from")
  expect_equal(sum(old$pop), sum(jobs$pop))
  expect_equal(sum(new$pop * new$weight_pop), sum(jobs$pop))
  # The jobs weights come from this table, so jobs return to their zones.
  returned <- new$jobs * new$weight_jobs
  expect_equal(
    returned[match(jobs$code_zone, new$code_zone_to.y)],
    jobs$jobs
  )
})
