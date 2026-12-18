test_that("list_od_tables describes zone and travel tables", {
  tab <- list_od_tables()
  expect_s3_class(tab, "tbl_df")
  expect_setequal(names(tab), c("table", "kind", "description"))
  expect_setequal(unique(tab$kind), c("zone", "travel"))
})

test_that("year validation rejects unavailable years", {
  expect_error(read_od_zones(2099), "must be one of")
  expect_error(read_od_table(year = 1999), "must be one of")
})

test_that("the bad-year error names the available years and the input", {
  err <- expect_error(read_od_table(year = 1999))
  msg <- conditionMessage(err)
  expect_match(msg, "`year` must be one of 2017 or 2023", fixed = TRUE)
  expect_match(msg, "You supplied 1999", fixed = TRUE)
  expect_error(read_od_zones(c(2017, 2023)), "must be one of")
})

test_that("spatial readers return the bundled sf boundaries", {
  skip_if_not_installed("sf")
  zones <- read_od_zones()
  expect_s3_class(zones, "sf")
  expect_equal(nrow(zones), 517L)
  expect_equal(nrow(read_od_districts()), 134L)
  expect_equal(nrow(read_od_municipalities()), 39L)
})

test_that("download_od_table validates the year", {
  expect_error(download_od_table(1999), "must be one of")
  expect_error(download_od_travel_table(1999), "must be one of")
})

test_that("the table downloaders fetch the right assets and pass refresh", {
  calls <- list()
  testthat::local_mocked_bindings(
    od_cache_fetch = function(file, year, refresh = FALSE, quiet = FALSE) {
      calls[[length(calls) + 1L]] <<- list(file = file, refresh = refresh)
      file.path(tempdir(), file)
    }
  )

  paths <- download_od_table(refresh = TRUE, quiet = TRUE)
  expect_setequal(
    vapply(calls, `[[`, "", "file"),
    c("tbl_pod.csv.gz", "geo_pod.rds")
  )
  expect_true(all(vapply(calls, `[[`, logical(1), "refresh")))
  expect_length(paths, 2)

  calls <- list()
  download_od_travel_table(quiet = TRUE)
  expect_setequal(
    vapply(calls, `[[`, "", "file"),
    c("tbl_pod_travel.rds", "geo_pod_travel.rds")
  )
  expect_false(any(vapply(calls, `[[`, logical(1), "refresh")))
})

test_that("od_dictionary documents the aggregated variables", {
  expect_s3_class(od_dictionary, "tbl_df")
  expect_true(all(
    c("variable", "label_pt", "label_en") %in% names(od_dictionary)
  ))
  expect_gt(nrow(od_dictionary), 0)
})

test_that("2017 boundaries load when odsp is not attached", {
  # Fresh session: catches lookups that only resolve via the search path.
  # The child loads the installed odsp, which is the code under test only
  # inside R CMD check; under devtools::test() it may be a stale install.
  skip_on_cran()
  skip_if(
    Sys.getenv("_R_CHECK_PACKAGE_NAME_") != "odsp",
    "needs R CMD check, where the installed odsp is the source under test"
  )
  classes <- callr::r(function() {
    lapply(
      list(
        odsp::read_od_zones(2017),
        odsp::read_od_districts(2017),
        odsp::read_od_municipalities(2017)
      ),
      class
    )
  })
  for (cls in classes) expect_true("sf" %in% cls)
})
