# Precompute the vignettes that need the microdata
# Run from the package root after installing the current odsp:
#   Rscript data-raw/precompute-vignettes.R
#
# Knits vignettes/microdata.Rmd.orig into vignettes/microdata.Rmd, which has the
# results and no code to run, so the package builds without the microdata or a
# network connection. The source stops if a regional number its text states has
# changed. It does not recheck the zone rows of Metrô's Tables 5 and 20.
#
# Needs ggplot2 and ekioplot, and the 2023 microdata and zone table (downloaded
# on first use).

# Knit in a temporary folder, so a failed check leaves the tracked files alone.
build_dir <- withr::local_tempdir()
file.copy(here::here("vignettes", "microdata.Rmd.orig"), build_dir)
withr::with_dir(
  build_dir,
  knitr::knit("microdata.Rmd.orig", "microdata.Rmd", envir = new.env())
)

static <- readLines(file.path(build_dir, "microdata.Rmd"))
if (any(grepl("^```\\{r|^#> Error|^## Error", static))) {
  cli::cli_abort("{.file microdata.Rmd} still has code to run or an error.")
}

copied <- file.copy(
  file.path(build_dir, c("microdata.Rmd", "microdata-chart-1.png")),
  here::here("vignettes"),
  overwrite = TRUE
)
stopifnot(all(copied))
