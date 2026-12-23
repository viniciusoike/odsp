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

test_that("the microdata URL override fills a {year} placeholder", {
  withr::local_options(odsp.microdata_url = "https://example.com/od-{year}.zip")
  expect_identical(od_microdata_url(2023), "https://example.com/od-2023.zip")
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
    id_dom = 1:4,
    id_pess = 1:4,
    f_pess = 1,
    fe_pess = c(10, 20, 30, 40),
    zona = c(1, 1, 2, 2)
  )
  des <- od_survey_design(df, level = "person")
  expect_s3_class(des, "survey.design")
  expect_equal(sum(stats::weights(des)), 100)
})

test_that("od_survey_design treats the household as the sampling unit", {
  skip_if_not_installed("survey")
  # Everyone in a household is alike, so each extra member adds no information
  # and the standard error must equal that of the household means.
  households <- data.frame(
    zona = c(1, 1, 1, 2, 2, 2),
    id_dom = 1:6,
    y = c(1, 4, 9, 2, 3, 8),
    fe_dom = 10
  )
  people <- households[rep(1:6, each = 3), ]
  people$id_fam <- 1:18
  people$id_pess <- 1:18
  people$fe_fam <- 10
  people$fe_pess <- 10
  people$fe_via <- 10

  se <- function(level) {
    des <- od_survey_design(people, level = level)
    as.numeric(survey::SE(survey::svymean(~y, des)))
  }
  # Two strata of 3 households: SE = sqrt(sum((1/2)^2 * var / 3)).
  expected <- sqrt((var(c(1, 4, 9)) + var(c(2, 3, 8))) / 12)
  for (level in od_microdata_levels()) {
    expect_equal(se(level), expected, info = level)
  }
})

test_that("od_survey_design requires the household id at every level", {
  skip_if_not_installed("survey")
  df <- data.frame(id_pess = 1:2, fe_pess = 10, fe_via = 5, zona = 1)
  expect_error(od_survey_design(df, level = "person"), "id_dom")
  expect_error(od_survey_design(df, level = "trip"), "id_dom")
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

test_that("od_survey_design counts each unit once after filtering", {
  skip_if_not_installed("survey")
  # Household 1 has three records; the filter drops its first one.
  df <- data.frame(
    zona = c(1, 1, 1, 2),
    id_dom = c("00100001", "00100001", "00100001", "00200001"),
    idade = c(30, 65, 70, 80),
    fe_dom = c(32, 32, 32, 50)
  )
  elder <- df[df$idade >= 60, ]
  des <- od_survey_design(elder, level = "household")
  expect_equal(sum(stats::weights(des)), 82)
})

test_that("read_od_microdata repairs a blank household id", {
  skip_if_not_installed("haven")
  skip_if_not_installed("survey")
  # The first record of the 2023 file has a blank id_dom.
  sav <- withr::local_tempfile(fileext = ".sav")
  haven::write_sav(
    data.frame(
      zona = c(1, 1, 1, 2),
      id_dom = c("", "00100001", "00100001", "00200001"),
      id_fam = c(1000011, 1000011, 1000011, 2000011),
      fe_dom = c(32, 32, 32, 50)
    ),
    sav
  )
  md <- read_od_microdata(sav, labelled = FALSE)
  expect_identical(md$id_dom[[1]], "00100001")
  expect_equal(sum(stats::weights(od_survey_design(md, "household"))), 82)
})

test_that("od_survey_design keeps only trip records at the trip level", {
  skip_if_not_installed("survey")
  # People without trips have no trip weight: NA in 2017, 0 in 2023.
  df <- data.frame(
    zona = c(1, 1, 2, 2),
    id_dom = 1:4,
    fe_via = c(5, NA, 0, 7)
  )
  des <- od_survey_design(df, level = "trip")
  expect_equal(nrow(des), 2L)
  expect_equal(sum(stats::weights(des)), 12)
})

test_that("od_survey_design counts households without trips in the trip variance", {
  skip_if_not_installed("survey")
  # Households 3 and 6 made no trips, but they are part of the sample.
  df <- data.frame(
    zona = c(1, 1, 1, 1, 2, 2, 2),
    id_dom = c(1, 1, 2, 3, 4, 5, 6),
    fe_via = c(10, 20, 10, NA, 5, 15, 0),
    trip = 1
  )
  des <- od_survey_design(df, level = "trip")
  total <- survey::svytotal(~trip, des)
  # Trips expanded by household; each zone adds n * var(household totals).
  expected <- sqrt(3 * var(c(30, 10, 0)) + 3 * var(c(5, 15, 0)))
  expect_equal(as.numeric(stats::coef(total)), 60)
  expect_equal(as.numeric(survey::SE(total)), expected)
})

test_that("od_survey_design rejects missing or blank household ids", {
  skip_if_not_installed("survey")
  df <- data.frame(zona = 1, id_pess = 1:3, fe_pess = 10)
  for (bad in list("", "  ", NA)) {
    df$id_dom <- c("a", "b", bad)
    expect_error(
      od_survey_design(df, level = "person"),
      class = "odsp_design_error"
    )
  }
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
      id_dom = c("a", "a", "b"),
      id_fam = c("a1", "a1", "b1"),
      id_pess = c("a11", "a12", "b11"),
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

test_that("read_od_microdata returns ASCII column names", {
  skip_if_not_installed("haven")
  # The 2023 file has a column named RA\u00c7A.
  sav <- withr::local_tempfile(fileext = ".sav")
  df <- data.frame(zona = 1, x = 1)
  names(df)[2] <- "RA\u00c7A"
  haven::write_sav(df, sav)
  md <- read_od_microdata(sav, labelled = FALSE)
  expect_identical(names(md), c("zona", "raca"))
})

test_that("read_od_microdata maps S/N codes to their Sim/Nao labels", {
  skip_if_not_installed("haven")
  # Some 2023 columns hold S/N/"" but label the codes 1 and 2.
  sav <- withr::local_tempfile(fileext = ".sav")
  haven::write_sav(
    data.frame(
      servir_o = haven::labelled(
        c("S", "N", "", "NULL"),
        c(Sim = "1", "N\u00e3o" = "2")
      )
    ),
    sav
  )
  md <- read_od_microdata(sav, labelled = TRUE)
  expect_equal(levels(md$servir_o), c("Sim", "Nao"))
  expect_equal(as.character(md$servir_o), c("Sim", "Nao", NA, NA))
})
