#' POD municipalities (2017)
#'
#' An `sf` object with the borders of the municipalities in the 2017 survey.
#' [read_od_municipalities()] also returns the 2023 borders.
#'
#' @format ## `cities`
#' An `sf` data frame with 39 rows and 4 columns.
#' \describe{
#'   \item{code_muni}{Numeric code identifying each municipality.}
#'   \item{name_muni}{Name of the municipality.}
#'   \item{code_muni_ibge}{7-digit code from IBGE, Brazil's statistics office.}
#'   \item{area_ha}{Area of the polygon in hectares (ha).}
#' }
#' @source <https://www.metro.sp.gov.br/pesquisa-od/>
"cities"

#' POD districts and regions (2017)
#'
#' An `sf` object with the district borders of all municipalities in the 2017
#' survey. [read_od_districts()] also returns the 2023 borders.
#'
#' @format ## `districts`
#' An `sf` data frame with 134 rows and 9 columns.
#' \describe{
#'   \item{code_district}{Numeric code identifying each district.}
#'   \item{name_district}{Name of the district.}
#'   \item{code_muni}{Numeric code identifying each municipality.}
#'   \item{name_muni}{Name of the municipality.}
#'   \item{area_ha}{Area of the polygon in hectares (ha).}
#'   \item{is_cbd}{Dummy equal to 1 if the district is inside São Paulo's central business district (CBD).}
#'   \item{name_region}{Name of the region. Applies only to the municipality of São Paulo.}
#'   \item{region_simplified}{Simplified name of each region.}
#'   \item{code_region}{Numeric code identifying each region.}
#' }
#' @source <https://www.metro.sp.gov.br/pesquisa-od/>
"districts"

#' POD zones (2017)
#'
#' An `sf` object with the borders of the 2017 OD zones. [read_od_zones()] also
#' returns the 2023 zones.
#'
#' @format ## `zones`
#' An `sf` data frame with 517 rows and 11 columns.
#' \describe{
#'   \item{code_zone}{Numeric code identifying each OD zone.}
#'   \item{name_zone}{Name of the OD zone.}
#'   \item{code_muni}{Numeric code identifying each municipality.}
#'   \item{name_muni}{Name of the municipality.}
#'   \item{code_district}{Numeric code identifying each district.}
#'   \item{name_district}{Name of the district.}
#'   \item{area_ha}{Area of the polygon in hectares (ha).}
#'   \item{is_cbd}{Dummy equal to 1 if the zone is inside São Paulo's central business district (CBD).}
#'   \item{name_region}{Name of the region. Applies only to the municipality of São Paulo.}
#'   \item{region_simplified}{Simplified name of each region.}
#'   \item{code_region}{Numeric code identifying each region.}
#' }
#' @source <https://www.metro.sp.gov.br/pesquisa-od/>
"zones"

#' POD variable dictionary
#'
#' A dictionary for the variables returned by [read_od_table()]. Most variables
#' are *derived* from the original Metrô-SP tables, and the dictionary records
#' how.
#'
#' Income variables (`income_avg`, `income_pc`, `income_med`) have different
#' price bases by year. 2017 values are inflated by IPC-FIPE, FIPE's consumer
#' price index for the city of São Paulo, from April 2018 to January 2021
#' prices (a factor of 1.1609). 2023 values are nominal reais of October 2023. See
#' [read_od_table()] for the other differences between years.
#'
#' @format ## `od_dictionary`
#' A `tibble` with one row per variable and 5 columns.
#' \describe{
#'   \item{variable}{Variable name as it appears in `read_od_table()` output.}
#'   \item{label_pt}{Human-readable label in Portuguese.}
#'   \item{label_en}{Human-readable label in English.}
#'   \item{digits}{Suggested number of decimal digits for display, if any.}
#'   \item{highlighted}{Logical; `TRUE` for the main variables.}
#' }
#' @source <https://www.metro.sp.gov.br/pesquisa-od/>
"od_dictionary"
