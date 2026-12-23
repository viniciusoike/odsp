# Comparing the 2017 and 2023 waves

The 2017 and 2023 surveys are independent samples of about 32,000
families each, drawn on different zone systems. To compare them, first
move one wave onto the zones of the other with
[`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md).
Four limits then remain. The weights that expand trips treat some modes
differently in each wave, which changes part of the mode shift. Family
income grows fastest at the top of the distribution, where the survey is
least reliable. The 2023 microdata and Metrô’s published Table 5
disagree for a few families. Each zone also rests on a small sample.

## Put both waves on the same zones

Metrô redrew the zones for 2023, and their number went from 517 to 527.
Its official correspondence, in the revision of 19 February 2025, links
every 2017 zone to its 2023 zones.

| Change     | 2017 zones | 2023 zones |
|------------|-----------:|-----------:|
| Unchanged  |        298 |        298 |
| Renumbered |        211 |        211 |
| Split      |          8 |         18 |
| Total      |        517 |        527 |

Every 2023 zone lies inside exactly one 2017 zone.
[`read_od_crosswalk()`](https://viniciusoike.github.io/odsp/reference/read_od_crosswalk.md)
returns one row per pair of zones, with the codes in `code_zone_from`
and `code_zone_to`, the type of change in `relation`, and two weights.
To move a zone table, join it to the crosswalk by `code_zone_from` and
sum by `code_zone_to`. The chunk below puts the 2023 households,
population and jobs on the 2017 zones.

``` r

library(odsp)
library(dplyr)

xw <- read_od_crosswalk(from = 2023, to = 2017)
zones_2023 <- read_od_table(2023)

zones_2023 |>
  select(code_zone, hh, pop, jobs) |>
  inner_join(xw, by = c(code_zone = "code_zone_from")) |>
  group_by(code_zone_to) |>
  summarise(across(c(hh, pop, jobs), sum), .groups = "drop")
```

This direction needs no weights. Each 2023 zone has one 2017 parent, so
every weight is 1. In the other direction, multiply each 2017 total by a
weight before summing, as in `sum(pop * weight_pop)`. The weights differ
from 1 only in the 18 rows of the split zones, where they share each
2017 zone among its 2023 zones.

- `weight_pop` is the 2023 zone’s share of the 2017 zone’s residents in
  the IBGE 2022 census. Use it for variables tied to where people live,
  such as households, population, families, cars and income totals.
- `weight_jobs` is the 2023 zone’s share of the 2017 zone’s jobs in the
  2023 survey. Use it for jobs and jobs by sector.

The weights apply to totals. To move a mean or a share, carry its
numerator and denominator separately and divide afterwards. Recompute
medians from the microdata.

### Split zones and missing residents

Estimates for the split zones on 2023 boundaries are modeled
allocations. The weights spread the 2017 residents of a split zone as
the 2022 census spreads its residents. Another allocation rule can
reverse the sign of growth in a split zone, so compare growth or
rankings in these areas on the 2017 zones.

The 2023 tables also lack estimates of households, population and income
for 35 of the 527 zones. Jobs are published for every zone. The chunk
above therefore returns `NA` residents for 33 of the 517 zones on 2017
boundaries. Use `na.rm = TRUE` only if you accept treating the missing
zones as zero.

In the eight split zones, the 2023 tables report residents for one 2023
zone only, the one with most residents. For zones 390, 413 and 453, that
figure seems to leave out the residents of the other 2023 zones, so
growth on these three 2017 zones understates the change.

## Limits to the comparison

### Trip weights changed for some modes

The trip weight `fe_via` is the person weight `fe_pess` times a factor
that depends on the main mode of the trip (`modoprin`). Metrô’s reports
for both waves say that it adjusted the trip estimates to the daily
passengers of Metrô, CPTM, EMTU and SPTrans. They do not give the
factors, but the ratio of the two weights in the microdata shows them.

| Main mode               | Factor, 2017 | Factor, 2023 |
|-------------------------|-------------:|-------------:|
| Train                   |        1.395 |        1.292 |
| São Paulo municipal bus |        1.233 |        1.247 |
| Metropolitan bus        |        0.795 |        0.359 |
| Bicycle                 |        1.644 |        2.495 |
| All other modes         |        1.133 |        1.181 |

The factors for metropolitan buses and bicycles changed most, and they
reverse the direction of change for both. Metropolitan bus trips fall
from 0.69 to 0.51 million a day with `fe_via` and rise from 0.86 to 1.43
million with `fe_pess`. Bicycle trips rise 25% with `fe_via` and fall
18% with `fe_pess`.

The mode shares below use each weight in turn. The last two columns give
the change in percentage points.

| Mode | 2017, `fe_via` | 2023, `fe_via` | 2017, `fe_pess` | 2023, `fe_pess` | Change, `fe_via` | Change, `fe_pess` |
|----|---:|---:|---:|---:|---:|---:|
| Collective | 36.4% | 34.4% | 35.9% | 36.2% | -2.0 | +0.3 |
| Individual | 30.9% | 36.1% | 31.3% | 35.5% | +5.2 | +4.2 |
| Walking | 31.8% | 28.2% | 32.2% | 27.7% | -3.6 | -4.4 |
| Bicycle | 0.9% | 1.3% | 0.6% | 0.6% | +0.4 | 0.0 |

The fall in total trips, the gain of individual transport and the loss
of walking hold with both weights. The fall of the collective share and
the rise of cycling depend on the factors. With `fe_pess`, the 95%
confidence interval for the change in the collective share runs from
-0.6 to +1.2 points.

Use `fe_via` to match Metrô’s published totals. For collective transport
it is probably the better weight, since it follows the operators’
passenger counts. The reports name no source for the bicycle factor.
When a result about modes matters, compute it with both weights and
report whether they agree, as in the chunk below.

``` r

mode_shares <- function(year) {
  modes <- c("collective", "individual", "walking", "bicycle")

  read_od_microdata(year = year, labelled = FALSE) |>
    filter(fe_via > 0) |>
    mutate(mode = modes[tipvg]) |>
    summarise(across(c(fe_via, fe_pess), sum), .by = mode) |>
    mutate(across(c(fe_via, fe_pess), \(x) 100 * x / sum(x)))
}

bind_rows(
  `2017` = mode_shares(2017),
  `2023` = mode_shares(2023),
  .id = "wave"
)
```

### Family income grows fastest at the top

`renda_fa` is the monthly income of the family. Metrô reports it in
reais of April 2018 for the 2017 wave and in reais of October 2023 for
the 2023 wave. The table converts 2017 to October 2023 reais with the
national IPCA, a factor of about 1.354, and weights families by
`fe_fam`. The 2023 microdata is the revision of 19 February 2025.

| Monthly family income |   2017 |   2023 | Change |
|-----------------------|-------:|-------:|-------:|
| Mean                  |  4,882 |  6,279 | +28.6% |
| Median                |  3,904 |  4,368 | +11.9% |
| 90th percentile       |  8,799 | 11,638 | +32.3% |
| 99th percentile       | 22,336 | 38,254 | +71.3% |

The higher the quantile, the larger the increase. Families above R\$
15,840 a month, the top band of the 2023 Table 5, go from 2.7% to 5.5%
of all families.

The socioeconomic class in `criteriobr` moves the other way. Critério
Brasil classifies a family by its assets and schooling, without using
declared income.

| Class | Share of families, 2017 | Share of families, 2023 | Mean income, 2017 | Mean income, 2023 |
|----|---:|---:|---:|---:|
| A | 5.1% | 4.1% | 16,217 | 29,629 |
| B1 | 7.5% | 6.8% | 8,929 | 13,234 |
| B2 | 27.0% | 23.6% | 5,578 | 7,683 |
| C1 | 27.4% | 27.3% | 3,684 | 4,653 |
| C2 | 22.0% | 29.0% | 2,675 | 3,033 |
| D-E | 8.8% | 9.1% | 1,929 | 2,125 |

The 2017 shares do not add up to 100% because 2.3% of the families in
that wave have no class.

By assets and schooling, the population moved slightly down between the
waves. Mean income still rose in every class and almost doubled in class
A. Metrô imputed the income of about half of the families in both waves,
but families who declared their income show the same pattern.

Treat this as a known limitation of the survey. An origin-destination
survey measures travel and records income mainly to classify families.
Household surveys in general, including IBGE’s PNAD Contínua, measure
the top of the income distribution poorly. A change in the share of
high-income families is therefore weak evidence of a real change. The
median and the lower bands are more stable, and comparisons between
zones within one wave are not affected.

The chunk below reproduces the two means.

``` r

# IPCA index, April 2018 to October 2023
ipca <- 6716.74 / 4961.84

family_income <- function(year, factor) {
  microdata <- read_od_microdata(year = year, labelled = FALSE)

  families <- microdata |>
    distinct(id_fam, fe_fam, renda_fa) |>
    mutate(income = renda_fa * factor) |>
    select(fe_fam, income)

  return(families)
}

families <- bind_rows(
  `2017` = family_income(2017, ipca),
  `2023` = family_income(2023, 1),
  .id = "wave"
)

families |>
  summarise(mean = weighted.mean(income, fe_fam), .by = wave)
```

### The 2023 microdata and Table 5 disagree for 24 families

Metrô’s Table 5 counts residents by family income band and zone. The
2017 microdata reproduces every cell of that table. The 2023 microdata
reproduces the population of every zone, but 28 zone and band cells
differ, in 14 zones. The 24 families behind the difference have
`cd_renfa` equal to 4, which marks an income imputed as the mean of the
zone, and Table 5 counts them in a different band. The affected zones
are 67, 68, 200, 220, 238, 250, 288, 403, 424, 431, 434, 445, 509 and
515.

The largest difference in one band is about 10,360 residents, out of
21.2 million in the region. Estimates built from the microdata follow
`renda_fa` and will not match Table 5 in these cells.

### Each zone rests on a small sample

Both waves interviewed at least 30 families in every zone with
residents.

| Sample per zone                    |       2017 |       2023 |
|------------------------------------|-----------:|-----------:|
| Zones with residents in the sample | 492 of 517 | 492 of 527 |
| Families, median                   |         54 |         53 |
| People, median                     |        152 |        141 |
| Trips by destination zone, median  |        263 |        191 |

A zone’s age or income distribution spreads about 50 families over
several categories. A change between waves in one category of one zone
is therefore often within the sampling error. Trips are also clustered
within people and families, which makes the effective sample smaller
than the number of trips.

Mode shares show how little a single zone can say. Among the 492 zones
with residents in both waves, on 2017 boundaries, the share of
individual transport in residents’ trips changes significantly at the 5%
level in 16%. Chance alone would give about 5%. After a
Benjamini-Hochberg correction for testing many zones, 3% remain. In a
typical zone, the share must change by about 26 percentage points to be
detected with 80% power. Rankings of zones by change in mode share are
therefore mostly noise.

For a comparison between waves, aggregate zones into districts,
municipalities or the whole region, or use broader categories.
Aggregation helps only in part: after the same correction, the
individual share changes significantly in 7% of the 134 districts and
21% of the 39 municipalities.
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
builds a `survey` design with the expansion weights, the strata and the
household clusters, and the `survey` package then gives standard errors
for each estimate. Use odsp 0.1.1 or later, because earlier versions
ignored the clusters and gave standard errors that were too small.
