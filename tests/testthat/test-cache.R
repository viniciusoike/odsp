test_that("od_cache_dir respects the odsp.cache_dir option", {
  tmp <- file.path(tempdir(), "odsp-cache-opt")
  withr::local_options(odsp.cache_dir = tmp)
  expect_identical(od_cache_dir(), tmp)
  expect_true(dir.exists(tmp))
})

test_that("each year downloads from its own release by default", {
  withr::local_options(odsp.data_url = NULL)
  withr::local_envvar(ODSP_DATA_URL = NA)
  base <- "https://github.com/viniciusoike/odsp-data/releases/download"
  expect_identical(
    od_cache_url("tbl_pod.csv.gz", 2017),
    paste0(base, "/data-2017/tbl_pod.csv.gz")
  )
  expect_identical(
    od_cache_url("tbl_pod_2023.csv.gz", 2023),
    paste0(base, "/data-2023/tbl_pod_2023.csv.gz")
  )
})

test_that("the data source URL is configurable", {
  withr::local_options(odsp.data_url = "https://example.com/data")
  expect_identical(
    od_cache_url("foo.csv", 2017),
    "https://example.com/data/foo.csv"
  )
  expect_identical(
    od_cache_url("foo.csv", 2023),
    "https://example.com/data/foo.csv"
  )
})

test_that("a {year} placeholder in the data source selects the year", {
  withr::local_options(odsp.data_url = "https://example.com/data-{year}")
  expect_identical(
    od_cache_url("foo.csv", 2023),
    "https://example.com/data-2023/foo.csv"
  )
})

test_that("the data source can be set with the ODSP_DATA_URL variable", {
  withr::local_options(odsp.data_url = NULL)
  withr::local_envvar(ODSP_DATA_URL = "https://example.com/env")
  expect_identical(
    od_cache_url("foo.csv", 2023),
    "https://example.com/env/foo.csv"
  )
})

test_that("the data manifest lists every hosted table asset by year", {
  m <- od_data_manifest()
  expect_setequal(names(m), c("2017", "2023"))
  expect_setequal(
    names(m[["2017"]]),
    c(
      "geo_pod.rds",
      "tbl_pod.csv.gz",
      "geo_pod_travel.rds",
      "tbl_pod_travel.rds",
      "crosswalk_2007_2017.csv.gz",
      "harmonized_areas_1997_2007.csv.gz"
    )
  )
  expect_setequal(
    names(m[["2023"]]),
    c(
      "geo_pod_2023.rds",
      "tbl_pod_2023.csv.gz",
      "zones_2023.rds",
      "districts_2023.rds",
      "cities_2023.rds",
      "geo_pod_travel_2023.rds",
      "tbl_pod_travel_2023.rds",
      "crosswalk_2017_2023.csv.gz"
    )
  )
  for (spec in unlist(m, recursive = FALSE)) {
    expect_match(spec$md5, "^[0-9a-f]{32}$")
    expect_true(spec$bytes > 0)
  }
})

test_that("od_verify_file passes a matching file and skips unknown files", {
  tmp <- withr::local_tempfile()
  writeLines("x", tmp)
  # Not in the manifest: returns the path invisibly, no error.
  expect_identical(od_verify_file(tmp, "not-a-manifest-file", 2017), tmp)
})

test_that("od_verify_file rejects a file that does not match the manifest", {
  tmp <- withr::local_tempfile(fileext = ".csv.gz")
  writeLines("corrupted", tmp)
  expect_error(
    od_verify_file(tmp, "tbl_pod.csv.gz", 2017),
    class = "odsp_checksum_error"
  )
  expect_error(
    od_verify_file(tmp, "tbl_pod_2023.csv.gz", 2023),
    class = "odsp_checksum_error"
  )
})

test_that("od_cache_fetch aborts and cleans up on a checksum mismatch", {
  tmp <- file.path(tempdir(), "odsp-cache-checksum")
  withr::local_options(odsp.cache_dir = tmp)
  withr::defer(unlink(tmp, recursive = TRUE))

  # Mock the download to write a file whose checksum will not match the manifest.
  testthat::local_mocked_bindings(
    download.file = function(url, destfile, ...) {
      writeLines("not the real data", destfile)
      0L
    },
    .package = "utils"
  )

  expect_error(
    od_cache_fetch("tbl_pod.csv.gz", 2017, quiet = TRUE),
    class = "odsp_checksum_error"
  )
  # The corrupt download must not be left in the cache.
  expect_false(file.exists(file.path(tmp, "tbl_pod.csv.gz")))
})

test_that("od_cache_clear removes cached files", {
  tmp <- file.path(tempdir(), "odsp-cache-clear")
  withr::local_options(odsp.cache_dir = tmp)
  dir.create(tmp, showWarnings = FALSE, recursive = TRUE)
  file.create(file.path(tmp, "a.csv"), file.path(tmp, "b.csv"))
  expect_length(od_cache_list(), 2)
  removed <- od_cache_clear()
  expect_equal(removed, 2)
  expect_length(od_cache_list(), 0)
})

test_that("a cached file that fails the manifest is downloaded again", {
  source_dir <- local_od_data_source()
  read_od_table(year = 2023)
  cached <- file.path(od_cache_dir(), "tbl_pod_2023.csv.gz")
  writeLines("stale or truncated", cached)

  expect_message(pod <- read_od_table(year = 2023), "Downloading")
  expect_equal(pod$pop, c(1, 2, 3) * 2023)
  expect_identical(
    unname(tools::md5sum(cached)),
    unname(tools::md5sum(file.path(
      source_dir,
      "data-2023",
      "tbl_pod_2023.csv.gz"
    )))
  )
})

test_that("a cached file that passes the manifest is not downloaded again", {
  local_od_data_source()
  read_od_table(year = 2023)
  local_no_download()
  expect_no_message(read_od_table(year = 2023))
})

test_that("a local data source with a space and # in its path works", {
  source_dir <- local_od_data_source()
  expect_match(basename(source_dir), "od data #1", fixed = TRUE)
  expect_match(
    od_cache_url("x.rds", 2023),
    "/od%20data%20%231/data-2023/x.rds$"
  )
  expect_equal(read_od_table(year = 2017)$pop, c(1, 2, 3) * 2017)
  expect_equal(read_od_table(year = 2023)$pop, c(1, 2, 3) * 2023)
})

test_that("every hosted asset of every year has a manifest entry", {
  manifest <- od_data_manifest()
  for (year in od_available_years()) {
    files <- unlist(od_assets(year), use.names = FALSE)
    expect_true(length(files) > 0)
    expect_setequal(names(manifest[[as.character(year)]]), files)
  }
})

test_that("a local data source that does not exist fails clearly", {
  missing <- file.path(withr::local_tempdir(), "no such folder")
  withr::local_options(
    odsp.data_url = missing,
    odsp.cache_dir = withr::local_tempdir()
  )
  local_no_download()
  expect_error(
    read_od_table(year = 2023),
    "directory not found",
    class = "odsp_source_error"
  )
})

test_that("ODSP_DATA_URL accepts a {year} placeholder", {
  withr::local_options(odsp.data_url = NULL)
  withr::local_envvar(ODSP_DATA_URL = "https://example.com/data-{year}")
  expect_identical(
    od_cache_url("foo.csv", 2017),
    "https://example.com/data-2017/foo.csv"
  )
  expect_identical(
    od_cache_url("foo.csv", 2023),
    "https://example.com/data-2023/foo.csv"
  )
})
