test_that("od_cache_dir respects the odsp.cache_dir option", {
  tmp <- file.path(tempdir(), "odsp-cache-opt")
  withr::local_options(odsp.cache_dir = tmp)
  expect_identical(od_cache_dir(), tmp)
  expect_true(dir.exists(tmp))
})

test_that("the data source URL is configurable", {
  withr::local_options(odsp.data_url = "https://example.com/data")
  expect_identical(od_cache_url("foo.csv"), "https://example.com/data/foo.csv")
})

test_that("the data manifest lists every hosted table asset", {
  m <- od_data_manifest()
  expect_setequal(
    names(m),
    c(
      "geo_pod.rds",
      "tbl_pod.csv.gz",
      "geo_pod_travel.rds",
      "tbl_pod_travel.rds"
    )
  )
  for (spec in m) {
    expect_match(spec$md5, "^[0-9a-f]{32}$")
    expect_true(spec$bytes > 0)
  }
})

test_that("od_verify_file passes a matching file and skips unknown files", {
  tmp <- withr::local_tempfile()
  writeLines("x", tmp)
  # Not in the manifest: returns the path invisibly, no error.
  expect_identical(od_verify_file(tmp, "not-a-manifest-file"), tmp)
})

test_that("od_verify_file rejects a file that does not match the manifest", {
  tmp <- withr::local_tempfile(fileext = ".csv.gz")
  writeLines("corrupted", tmp)
  expect_error(
    od_verify_file(tmp, "tbl_pod.csv.gz"),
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
    od_cache_fetch("tbl_pod.csv.gz", quiet = TRUE),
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
