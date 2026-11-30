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

test_that("read_od_microdata lowercases mixed-case column names", {
  skip_if_not_installed("haven")
  skip_if_not_installed("survey")
  # The 2023 .sav names some weights Fe_dom, Fe_fam and Fe_via.
  sav <- withr::local_tempfile(fileext = ".sav")
  haven::write_sav(
    data.frame(
      zona = c(1, 1, 2, 2),
      id_dom = c(1, 1, 2, 3),
      Fe_dom = c(10, 10, 20, 30),
      id_fam = c(1, 1, 2, 3),
      Fe_fam = c(10, 10, 20, 30),
      id_pess = 1:4,
      fe_pess = c(10, 20, 30, 40),
      Fe_via = c(5, 5, 5, 5),
      DATA = c(1, 2, 3, 4)
    ),
    sav
  )

  md <- read_od_microdata(sav, year = 2023)
  expect_true(all(names(md) == tolower(names(md))))
  expect_true(all(c("fe_dom", "fe_fam", "fe_via", "data") %in% names(md)))

  totals <- c(person = 100, household = 60, family = 60, trip = 20)
  for (level in names(totals)) {
    des <- od_survey_design(md, level = level)
    expect_equal(sum(stats::weights(des)), totals[[level]], info = level)
  }
})
