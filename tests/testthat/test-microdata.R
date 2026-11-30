test_that("read_od_microdata rejects a non-existent path", {
  expect_error(
    read_od_microdata("does-not-exist.sav"),
    "must point to the POD microdata"
  )
})

test_that("the microdata manifest resolves a year to a zip + .sav", {
  spec <- od_microdata_manifest()[["2017"]]
  expect_match(spec$url, "^https://.*\\.zip$")
  expect_match(spec$sav, "\\.sav$")
})

test_that("the microdata URL is configurable", {
  withr::local_options(odsp.microdata_url = "https://example.com/od.zip")
  expect_identical(od_microdata_url(2017), "https://example.com/od.zip")
})

test_that("download_od_microdata validates the year", {
  expect_error(download_od_microdata(1999), "`year` must be one of")
})

test_that("od_microdata_levels lists the four levels", {
  expect_setequal(
    od_microdata_levels(),
    c("person", "household", "family", "trip")
  )
})

test_that("od_survey_design validates required columns", {
  skip_if_not_installed("survey")
  expect_error(
    od_survey_design(data.frame(x = 1), level = "person"),
    "missing expected column"
  )
})

test_that("od_survey_design builds a weighted, stratified design", {
  skip_if_not_installed("survey")
  df <- data.frame(
    id_pess = 1:4,
    fe_pess = c(10, 20, 30, 40),
    zona = c(1, 1, 2, 2)
  )
  des <- od_survey_design(df, level = "person")
  expect_s3_class(des, "survey.design")
  expect_equal(sum(stats::weights(des)), 100)
})
