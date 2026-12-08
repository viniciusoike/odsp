test_that("read_od_microdata rejects a non-existent path", {
  expect_error(
    read_od_microdata("does-not-exist.sav"),
    "must point to the POD microdata"
  )
})

test_that("the microdata manifest resolves each year to a zip + .sav", {
  for (year in od_available_years()) {
    spec <- od_microdata_manifest()[[as.character(year)]]
    expect_match(spec$url, "^https://.*\\.zip$", info = year)
    expect_match(spec$sav, "\\.sav$", info = year)
  }
})

test_that("2023 microdata comes from the 19 Feb 2025 release", {
  # The 310125 release has wrong household and family weights.
  spec <- od_microdata_manifest()[["2023"]]
  expect_match(spec$url, "Site_190225_PesquisaOD2023\\.zip$")
  expect_identical(spec$sav, "Site_190225/Banco2023_divulgacao_190225.sav")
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
    f_pess = 1,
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
      f_dom = c(1, 0, 1, 1),
      Fe_dom = c(10, 10, 20, 30),
      id_fam = c(1, 1, 2, 3),
      f_fam = c(1, 0, 1, 1),
      Fe_fam = c(10, 10, 20, 30),
      id_pess = 1:4,
      f_pess = 1,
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

test_that("od_survey_design counts each unit once by its first-record flag", {
  skip_if_not_installed("survey")
  # The 2023 file's first record has a blank id_dom; the household's other
  # records carry "00100001". The flag still marks one record per household.
  df <- data.frame(
    zona = c(1, 1, 1, 2),
    id_dom = c("", "00100001", "00100001", "00200001"),
    f_dom = c(1, 0, 0, 1),
    fe_dom = c(32, 32, 32, 50)
  )
  des <- od_survey_design(df, level = "household")
  expect_equal(sum(stats::weights(des)), 82)
})

test_that("od_survey_design keeps only trip records at the trip level", {
  skip_if_not_installed("survey")
  # People without trips have no trip weight: NA in 2017, 0 in 2023.
  df <- data.frame(
    zona = c(1, 1, 2, 2),
    fe_via = c(5, NA, 0, 7)
  )
  des <- od_survey_design(df, level = "trip")
  expect_equal(nrow(des), 2L)
  expect_equal(sum(stats::weights(des)), 12)
})

test_that("read_od_microdata keeps the first-record flags numeric", {
  skip_if_not_installed("haven")
  skip_if_not_installed("survey")
  # 2017 stores the flags as labelled values.
  flag <- function(x) haven::labelled(x, c(Demais = 0, Primeiro = 1))
  sav <- withr::local_tempfile(fileext = ".sav")
  haven::write_sav(
    data.frame(
      zona = c(1, 1, 2),
      f_dom = flag(c(1, 0, 1)),
      fe_dom = c(10, 10, 20),
      f_fam = flag(c(1, 0, 1)),
      fe_fam = c(10, 10, 20),
      f_pess = flag(c(1, 1, 1)),
      fe_pess = c(10, 20, 30)
    ),
    sav
  )

  md <- read_od_microdata(sav, labelled = TRUE)
  expect_type(md$f_dom, "double")
  expect_equal(sum(stats::weights(od_survey_design(md, "household"))), 30)
  expect_equal(sum(stats::weights(od_survey_design(md, "person"))), 60)
})

test_that("read_od_microdata converts only labelled columns to factors", {
  skip_if_not_installed("haven")
  # The 2023 file stores the interview date (DATA) as a Date.
  sav <- withr::local_tempfile(fileext = ".sav")
  haven::write_sav(
    data.frame(
      DATA = as.Date(c("2023-03-01", "2023-03-02")),
      duracao = c(15, 40),
      sexo = haven::labelled(c(1, 2), c(Masculino = 1, Feminino = 2))
    ),
    sav
  )

  md <- read_od_microdata(sav, labelled = TRUE)
  expect_s3_class(md$data, "Date")
  expect_type(md$duracao, "double")
  expect_equal(levels(md$sexo), c("Masculino", "Feminino"))
})
