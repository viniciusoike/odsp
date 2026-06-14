test_that("read_od_microdata requires a real .sav path", {
  expect_error(read_od_microdata(), "must point to the POD microdata")
  expect_error(read_od_microdata("does-not-exist.sav"), "must point to the POD microdata")
})

test_that("od_microdata_levels lists the four levels", {
  expect_setequal(od_microdata_levels(), c("person", "household", "family", "trip"))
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
