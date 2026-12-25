# Precompute the vignettes that need the microdata
# Run from the package root after installing the current odsp:
#   Rscript data-raw/precompute-vignettes.R
#
# Knits vignettes/microdata.Rmd.orig into vignettes/microdata.Rmd, which has the
# results and no code to run, so the package builds without the microdata or a
# network connection. The source stops if a number its text states has changed.
#
# Needs ggplot2 and ekioplot, and the 2023 microdata and zone table (downloaded
# on first use).

withr::with_dir(
  here::here("vignettes"),
  knitr::knit("microdata.Rmd.orig", "microdata.Rmd", envir = new.env())
)

static <- readLines(here::here("vignettes", "microdata.Rmd"))
if (any(grepl("^```\\{r|^#> Error|^## Error", static))) {
  cli::cli_abort("{.file microdata.Rmd} still has code to run or an error.")
}
