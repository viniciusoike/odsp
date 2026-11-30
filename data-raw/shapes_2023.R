# Build the bundled 2023 boundaries ----
# `build_shapes_2023()` in the odsp-data repo builds the OD2023 zones,
# districts and municipalities from the raw Metrô shapefiles in its
# `data-raw/`. The same builder produces the geometry of `geo_pod_2023.rds`,
# so the bundled boundaries match the hosted 2023 zone table. Set
# ODSP_DATA_REPO to a local odsp-data checkout and run from the odsp root:
#   ODSP_DATA_REPO=~/GitHub/odsp-data Rscript data-raw/shapes_2023.R

odsp_data <- Sys.getenv("ODSP_DATA_REPO")
if (!nzchar(odsp_data)) {
  cli::cli_abort("Set {.envvar ODSP_DATA_REPO} to a local odsp-data checkout.")
}
odsp_data <- path.expand(odsp_data)

source(file.path(odsp_data, "build", "shapes_2023.R"))

shapes <- build_shapes_2023(
  dir_2023 = file.path(odsp_data, "data-raw", "2023"),
  dir_cbd = file.path(odsp_data, "data-raw", "shapesMiniAnel"),
  path_regions = file.path(odsp_data, "data-raw", "district_regions.csv")
)

zones_2023 <- shapes$zones
districts_2023 <- shapes$districts
cities_2023 <- shapes$municipalities

usethis::use_data(
  zones_2023,
  districts_2023,
  cities_2023,
  overwrite = TRUE,
  compress = "xz"
)
