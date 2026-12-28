# Estimating from the microdata

Do workers from poorer families take longer to get to work? The zone
tables cannot answer this, because they never cross commute time with
family income. The microdata can. This vignette builds a survey design
from the 2023 microdata with
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md),
estimates the answer with standard errors, and compares the design with
the tables Metrô published.

The results below were computed in advance, because the microdata is a
download of about 200 MB that odsp does not re-host. The code runs as
shown, and the first call to
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
fetches the file from Metrô.

## Read the microdata

``` r

library(odsp)
library(dplyr)
library(survey)

md <- read_od_microdata(year = 2023)
dim(md)
#> [1] 143038    147
```

Each row is a trip, and people who made no trips have one row. A person,
family or household therefore repeats across rows, and each has its own
weight.
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
picks the weight and removes the repetition for the level you ask for.

| Level         | Weight    | Use it to estimate              |
|---------------|-----------|---------------------------------|
| `"household"` | `fe_dom`  | Dwellings                       |
| `"family"`    | `fe_fam`  | Family income, car ownership    |
| `"person"`    | `fe_pess` | Residents, workers, students    |
| `"trip"`      | `fe_via`  | Trips, travel time, mode shares |

Create the variables you need before building the design. The income
bands are those of Metrô’s Table 5, in reais of October 2023. A commute
here is a trip that starts at home and ends at work, so it leaves out
workers who stop on the way, for example to drop a child at school.

``` r

bands <- c(0, 2640, 5280, 10560, 15840, Inf)
band_names <- c(
  "Up to 2,640",
  "2,640 to 5,280",
  "5,280 to 10,560",
  "10,560 to 15,840",
  "Over 15,840"
)
mode_names <- c(
  "Coletivo" = "Transit",
  "Individual" = "Car, taxi, motorcycle",
  "A pe" = "Walking",
  "Bicicleta" = "Bicycle"
)

md <- md |>
  mutate(
    one = 1,
    income = cut(renda_fa, bands, band_names, include.lowest = TRUE),
    mode = factor(mode_names[as.character(tipvg)], levels = mode_names),
    commute = motivo_o %in% "Residencia" & grepl("^Trabalho", motivo_d)
  )
```

## Build the design

``` r

trips <- od_survey_design(md, level = "trip")
commutes <- subset(trips, commute)
```

The survey drew households separately in each zone and interviewed
everyone in them. The design follows that plan, with zones as strata and
households as clusters. Call
[`subset()`](https://rdrr.io/r/base/subset.html) on the design and leave
the data unfiltered. The standard errors then still count the sampled
households without a commute.

The standard errors rest on two simplifications. Metrô also stratified
the sample by household income, but the microdata does not identify
those strata. The design also treats the weights as fixed, although
Metrô seems to have adjusted them to known populations. The intervals
below are therefore approximate.

## Commute time by family income

``` r

time <- svyby(~duracao, ~income, commutes, svymean, covmat = TRUE)
time
#>                            income duracao     se
#> Up to 2,640           Up to 2,640   47.34 1.2069
#> 2,640 to 5,280     2,640 to 5,280   47.63 0.5973
#> 5,280 to 10,560   5,280 to 10,560   43.79 0.5946
#> 10,560 to 15,840 10,560 to 15,840   38.88 1.0041
#> Over 15,840           Over 15,840   35.82 0.9554
confint(time)
#>                  2.5 % 97.5 %
#> Up to 2,640      44.97  49.70
#> 2,640 to 5,280   46.46  48.80
#> 5,280 to 10,560  42.62  44.95
#> 10,560 to 15,840 36.91  40.85
#> Over 15,840      33.95  37.69
```

Commutes take 47 minutes on average in the lowest income band and 36 in
the highest. The averages are one way, door to door, and rest on 25,672
sampled commutes by 24,515 people. The estimates are almost equal in the
first two bands and fall from the third one on. The sample cannot tell
which of the first two is higher: their difference is -0.3 minutes, with
a 95% confidence interval from -2.9 to 2.4.

Overlapping intervals are a poor test of a difference.
[`svycontrast()`](https://rdrr.io/pkg/survey/man/svycontrast.html) gives
the difference between the first and last bands with its own standard
error.

``` r

gap <- svycontrast(time, c(1, 0, 0, 0, -1))
gap
#>          contrast   SE
#> contrast     11.5 1.54
confint(gap)
#>          2.5 % 97.5 %
#> contrast 8.496  14.53
```

The gap is 11.5 minutes, with a 95% confidence interval from 8.5 to
14.5.

## The gap depends on the mode

``` r

shares <- svyby(~mode, ~income, commutes, svymean, na.rm = TRUE)
matrix(
  round(100 * coef(shares), 1),
  nrow = 5,
  dimnames = list(band_names, mode_names)
)
#>                  Transit Car, taxi, motorcycle Walking Bicycle
#> Up to 2,640         48.5                  20.9    24.9     5.7
#> 2,640 to 5,280      48.9                  30.9    17.8     2.4
#> 5,280 to 10,560     38.3                  46.1    14.1     1.6
#> 10,560 to 15,840    26.6                  61.9    10.1     1.3
#> Over 15,840         16.6                  74.1     8.1     1.2
```

Transit carries 49% of the commutes in the lowest band and 17% in the
highest, where most go by car, taxi or motorcycle. Transit is also the
slowest way to commute in every band, so the mix of modes alone makes
the average higher in the lower bands. The chart shows the averages
within each mode.

![Dot plot of average commute time by family income band in 2023, with
95% confidence intervals. The average for all modes falls from 47
minutes in the lowest band to 36 in the highest. Transit commutes fall
from 74 to 62 minutes, trips by car, taxi or motorcycle rise from 29 to
33 minutes, and walking stays between 10 and 15
minutes.](microdata-chart-1.png)

The gap between the lowest and the highest band changes with the mode,
even in sign.

``` r

gap_in_mode <- function(m) {
  time <- svyby(~duracao, ~income, subset(commutes, mode == m), svymean, covmat = TRUE)
  gap <- svycontrast(time, c(1, 0, 0, 0, -1))
  c(gap = coef(gap)[[1]], low = confint(gap)[1], high = confint(gap)[2])
}
gaps <- sapply(c("Transit", "Car, taxi, motorcycle", "Walking"), gap_in_mode)
t(gaps)
#>                          gap    low   high
#> Transit               12.062  6.885 17.238
#> Car, taxi, motorcycle -4.474 -8.191 -0.757
#> Walking                4.908  2.442  7.373
```

By transit, commutes from the lowest band take 12 minutes longer than
those from the highest. By car, taxi or motorcycle they take 4.5 minutes
less.

A regression with income and mode sums this up in one number. It assumes
that the gap is the same in every mode, so read it as an average over
modes that differ.

``` r

same_mode <- svyglm(duracao ~ income + mode, design = commutes)
highest <- "incomeOver 15,840"
c(minutes = coef(same_mode)[[highest]], SE = SE(same_mode)[[highest]])
#> minutes      SE 
#>  -2.937   1.191
```

In this additive model the gap is 2.9 minutes, against 11.5 without the
modes. These are associations. A car would not necessarily save a poorer
worker that time, because richer and poorer families also live and work
in different places.

Two checks help before you report a result like this one.

- The trip weight `fe_via` adjusts each trip by a factor that depends on
  its mode. Weighting by the person weight `fe_pess` instead gives a gap
  of 12.6 minutes, so the conclusion does not depend on those factors.
  The article [Comparing the 2017 and 2023
  waves](https://viniciusoike.github.io/odsp/articles/comparing-2017-2023.html)
  describes them.
- Count the records behind each cell with
  `svyby(~one, ~mode + income, commutes, unwtd.count)`. The highest band
  has only 24 bicycle commutes, which is why the chart leaves bicycles
  out.

## Compare with Metrô’s tables

A design is worth trusting once it reproduces known totals. Metrô’s
Table 1 has the totals for the region, one for each level.

``` r

published <- c(
  household = 7830108,
  family = 7873144,
  person = 21236852,
  trip = 35661062
)

totals <- lapply(names(published), \(level) {
  svytotal(~one, od_survey_design(md, level))
})

tibble(
  level = names(published),
  published,
  estimate = sapply(totals, coef),
  se = sapply(totals, SE)
) |>
  mutate(across(-level, \(x) format(round(x), big.mark = ","))) |>
  as.data.frame()
#>       level  published   estimate      se
#> 1 household  7,830,108  7,830,108       0
#> 2    family  7,873,144  7,873,144   4,564
#> 3    person 21,236,852 21,236,852 105,301
#> 4      trip 35,661,062 35,661,062 272,860
```

Every total matches. The population can also be checked zone by zone
against
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md),
which is built from Metrô’s tables.

``` r

by_zone <- md |>
  distinct(id_pess, .keep_all = TRUE) |>
  summarise(estimate = sum(fe_pess), .by = zona)

read_od_table(year = 2023) |>
  sf::st_drop_geometry() |>
  full_join(by_zone, by = c(code_zone = "zona")) |>
  summarise(
    zones = n(),
    in_both = sum(!is.na(pop) & !is.na(estimate)),
    in_neither = sum(is.na(pop) & is.na(estimate)),
    largest_difference = max(abs(pop - estimate), na.rm = TRUE)
  ) |>
  as.data.frame()
#>   zones in_both in_neither largest_difference
#> 1   527     492         35           2.91e-11
```

The population matches in the 492 zones that have one. The other 35 have
no population in Metrô’s table and no people in the microdata.

The standard errors of these totals need care. All sampled households in
a zone have the same weight and the design takes the sample size of each
zone as fixed, so the standard error of the number of households is zero
by construction. The person weights add up to a whole number of
residents in every zone, which suggests that Metrô adjusted them to
known populations. If it did, the standard error of the total population
is too large, because the design does not use that adjustment. Use the
published totals as they are, and the design for means, shares and
differences.

The trips by type in Table 17 match as well, and so do the average times
in Table 20 for the region.

``` r

published_modes <- tibble(
  mode = mode_names[1:2],
  trips_published = c(12263797, 12868912),
  minutes_published = c(58.25, 27.51)
)

trips_by_mode <- svyby(~one, ~mode, trips, svytotal)
minutes_by_mode <- svyby(~duracao, ~mode, trips, svymean)

published_modes |>
  mutate(
    trips = coef(trips_by_mode)[mode],
    minutes = coef(minutes_by_mode)[mode],
    minutes_se = SE(minutes_by_mode)[1:2]
  ) |>
  as.data.frame()
#>                    mode trips_published minutes_published    trips minutes
#> 1               Transit        12263797             58.25 12263797   58.25
#> 2 Car, taxi, motorcycle        12868912             27.51 12868912   27.51
#>   minutes_se
#> 1     0.4069
#> 2     0.2723
```

### Where the tables differ

The microdata and the published tables disagree in two places.

**Table 20 swaps two columns.** It gives 23.4 minutes under “A pé”
(walking) and 12.9 under “Bicicleta”. The microdata gives 12.9 for
walking and 23.4 for bicycles, so the two headers are switched. The
table is also titled by zone of origin, but its rows match the microdata
only by zone of residence. `read_od_travel_table(year = 2023)`
recomputes travel time by zone of origin for this reason.

**Table 5 places 24 families in another income band.** The table below
compares the residents in each band.

``` r

table_5 <- c(3753636, 8137657, 6496267, 1546482, 1302809)

people <- od_survey_design(md, level = "person")
residents <- svytotal(~income, people)

data.frame(
  income = band_names,
  published = table_5,
  estimate = coef(residents),
  difference = coef(residents) - table_5,
  row.names = NULL
) |>
  format(big.mark = ",", digits = 1, scientific = FALSE)
#>             income published  estimate difference
#> 1      Up to 2,640 3,753,636 3,751,414     -2,222
#> 2   2,640 to 5,280 8,137,657 8,128,711     -8,946
#> 3  5,280 to 10,560 6,496,267 6,506,627     10,360
#> 4 10,560 to 15,840 1,546,482 1,547,553      1,071
#> 5      Over 15,840 1,302,809 1,302,546       -263
```

These families did not declare their income, and Metrô gave them the
average of their zone. The microdata has that average in `renda_fa`, but
Table 5 counts the families in a different band. The largest difference
is about 10,000 residents, or 0.2% of that band.

## Next steps

- [`vignette("odsp")`](https://viniciusoike.github.io/odsp/articles/odsp.md)
  introduces the zone tables and boundaries.
- [Comparing the 2017 and 2023
  waves](https://viniciusoike.github.io/odsp/articles/comparing-2017-2023.html)
  explains how to compare estimates across waves, and how little one
  zone can say.

The data comes from the [Portal da Transparência do
Metrô](https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino).

> Fonte: Companhia do Metropolitano de São Paulo – Metrô, Pesquisa
> Origem e Destino. Dados acessados por meio do Portal da Transparência
> do Metrô.
>
> O Metrô-SP não garante a autenticidade, qualidade, integridade e
> atualidade dos dados após terem sido disponibilizados para uso
> secundário.
