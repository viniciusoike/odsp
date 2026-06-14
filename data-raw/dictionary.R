# Build the `od_dictionary` dataset ----
# Documents the variables produced by `read_od_table()`. Most of these are
# *derived* aggregations (see the `derived` column): editorial groupings built
# on top of the original Metro-SP tables (e.g. age collapsed into young/adult/
# elder, jobs collapsed into broad sectors). The dictionary is the canonical
# place where those editorial choices are recorded.

library(dplyr)

raw <- readxl::read_excel(here::here("data-raw", "dictionary.xlsx"))

od_dictionary <- raw |>
  transmute(
    variable = .data$var_name,
    label_pt = .data$var_label_pt,
    label_en = .data$var_label_en,
    digits = as.integer(.data$digits),
    # `include` flagged the variables surfaced in the dashboard; reuse it as a
    # rough "derived indicator" flag and keep it explicit.
    highlighted = !is.na(.data$include)
  ) |>
  as_tibble()

usethis::use_data(od_dictionary, overwrite = TRUE, compress = "xz")
