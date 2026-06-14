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
