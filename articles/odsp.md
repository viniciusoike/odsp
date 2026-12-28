# Getting started with odsp

`odsp` provides tidy access to the **São Paulo Origin-Destination
Survey** (*Pesquisa Origem-Destino*, POD), conducted roughly every
decade by Metrô-SP. The package covers three layers of the survey.

1.  Aggregated tables are curated summaries by zone and by trip.
2.  Spatial boundaries are OD zones, districts, and municipalities as
    `sf` objects.
3.  Microdata is the household-travel survey file, which
    [`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
    turns into a `survey` design with the expansion weights and strata
    of each level.

``` r

library(odsp)
```

Every reader takes a `year` argument, and two survey years are
available. 2023 has zone tables, travel tables, boundaries, and
microdata.

``` r

od_available_years()
#> [1] 2017 2023
```

## Discovering what’s available

[`list_od_tables()`](https://viniciusoike.github.io/odsp/reference/list_od_tables.md)
lists the zone tables, which
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
always returns together, and the travel tables, which you can select in
[`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md).

``` r

list_od_tables()
#> # A tibble: 12 × 3
#>    table        kind   description                                              
#>    <chr>        <chr>  <chr>                                                    
#>  1 overall      zone   Households, families, population, jobs, and cars per zon…
#>  2 demographic  zone   Population by age group (IBGE young/adult/elder) and age…
#>  3 education    zone   Population by education attainment.                      
#>  4 income       zone   Average, median, and per-capita family income.           
#>  5 income_group zone   Population by family income bracket.                     
#>  6 cars         zone   Families by number of private cars.                      
#>  7 jobs         zone   Jobs by broad activity sector.                           
#>  8 jobs_sector  zone   Jobs by secondary/tertiary sector.                       
#>  9 motive       travel Daily trips attracted by trip motive.                    
#> 10 mode         travel Daily trips attracted by main transport mode.            
#> 11 od           travel Daily origin-destination trip flows.                     
#> 12 time         travel Average travel time by trip type and origin zone.
```

## Aggregated tables

[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
returns the zone-level tables (population, demographics, education,
income, cars, jobs). The data is downloaded on first use and cached on
disk, so later calls work offline (see [Caching](#caching) below).

``` r

# One row per OD zone
pod <- read_od_table()

# Return an sf object joined to the zone geometry
pod_sf <- read_od_table(geo = TRUE)
```

Travel-level tables (trip motive, transport mode, origin-destination
flows, and travel time) come from
[`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md),
which returns a named list.

``` r

travel <- read_od_travel_table()
names(travel)
travel$travel_mode

# Request only some tables
read_od_travel_table(tables = c("mode", "od"))
```

### Derived tables and original data

The tables returned by
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
are *editorial aggregations*: the underlying Metrô-SP categories are
collapsed into broader groupings (age into young/adult/elder, jobs into
broad sectors, income into bands, and so on). These definitions are the
package author’s, and the bundled `od_dictionary` documents them.

``` r

head(od_dictionary)
#> # A tibble: 6 × 5
#>   variable      label_pt                    label_en          digits highlighted
#>   <chr>         <chr>                       <chr>              <int> <lgl>      
#> 1 hh            Número de Domicílios        Number of Househ…     NA FALSE      
#> 2 fami          Número de Famílias          Number of Famili…     NA FALSE      
#> 3 pop           População Total             Population            NA FALSE      
#> 4 jobs          Número de Empregos          Number of Jobs        NA FALSE      
#> 5 cars          Número de Carros            Number of Cars        NA FALSE      
#> 6 pop_household Pessoas por Família (média) Persons per Fami…     NA TRUE
```

When you need the original, unaggregated source, use the microdata
(below).

## Spatial boundaries

The 2017 boundaries are bundled with the package, so they work offline:
517 zones, 134 districts, and 39 municipalities, in EPSG:4326. The 2023
boundaries (527 zones) are downloaded on first use.

``` r

districts <- read_od_districts()
districts
#> Simple feature collection with 134 features and 9 fields
#> Geometry type: MULTIPOLYGON
#> Dimension:     XY
#> Bounding box:  xmin: -47.20853 ymin: -24.06423 xmax: -45.69483 ymax: -23.1834
#> Geodetic CRS:  WGS 84
#> First 10 features:
#>    code_district     name_district area_ha code_muni name_muni is_cbd
#> 1              1         Água Rasa  715.05        36 São Paulo      1
#> 2              2 Alto de Pinheiros  751.26        36 São Paulo      1
#> 3              3        Anhanguera 3339.95        36 São Paulo      0
#> 4              4        Aricanduva  686.26        36 São Paulo      0
#> 5              5       Artur Alvim  653.04        36 São Paulo      0
#> 6              6       Barra Funda  589.80        36 São Paulo      1
#> 7              7        Bela Vista  276.70        36 São Paulo      1
#> 8              8             Belém  613.55        36 São Paulo      1
#> 9              9        Bom Retiro  427.38        36 São Paulo      1
#> 10            10              Brás  364.61        36 São Paulo      1
#>     name_region region_simplified code_region                           geom
#> 1       Leste I           leste_i           2 MULTIPOLYGON (((-46.55407 -...
#> 2  Centro-Oeste      centro_oeste           4 MULTIPOLYGON (((-46.69236 -...
#> 3      Norte II          norte_ii           5 MULTIPOLYGON (((-46.76109 -...
#> 4       Leste I           leste_i           2 MULTIPOLYGON (((-46.5018 -2...
#> 5       Leste I           leste_i           2 MULTIPOLYGON (((-46.47327 -...
#> 6  Centro-Oeste      centro_oeste           4 MULTIPOLYGON (((-46.65397 -...
#> 7        Centro            centro           1 MULTIPOLYGON (((-46.63753 -...
#> 8       Leste I           leste_i           2 MULTIPOLYGON (((-46.57886 -...
#> 9        Centro            centro           1 MULTIPOLYGON (((-46.62517 -...
#> 10      Leste I           leste_i           2 MULTIPOLYGON (((-46.60447 -...
```

``` r

plot(sf::st_geometry(districts))
```

![Map of the 134 POD districts in the São Paulo metropolitan
region.](odsp_files/figure-html/plot-districts-1.png)

Tables and boundaries of the same year share zone codes, so you can join
them, or let `read_od_table(geo = TRUE)` do it. Zone codes differ
between survey years.

## Microdata and survey designs

Metrô-SP distributes the household-travel microdata under its own terms,
so `odsp` does not re-host it.
[`read_od_microdata()`](https://viniciusoike.github.io/odsp/reference/read_od_microdata.md)
downloads the official zip from Metrô’s open-data portal on first use
and caches the SPSS (`.sav`) file; the 2023 zip is about 200 MB. To read
a file you already have, pass its path.
[`od_survey_design()`](https://viniciusoike.github.io/odsp/reference/od_survey_design.md)
then wraps
[`survey::svydesign()`](https://rdrr.io/pkg/survey/man/svydesign.html)
with the expansion weights and strata of the level you want to analyse.

``` r

od_microdata_levels()
#> [1] "person"    "household" "family"    "trip"
```

``` r

md <- read_od_microdata(year = 2023)

# Build a weighted design at the person level, with zone strata and household
# clusters
design <- od_survey_design(md, level = "person")

# Estimate population quantities with the survey package
survey::svymean(~idade, design, na.rm = TRUE)

# Total population: sum a column of ones, since the design already has weights
design <- update(design, one = 1)
survey::svytotal(~one, design)
```

The microdata is unaggregated, so you can build your own groupings
instead of the derived ones in
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md).
[`vignette("microdata")`](https://viniciusoike.github.io/odsp/articles/microdata.md)
works through an example, with standard errors and a comparison with
Metrô’s tables.

## Caching

Tables, the 2023 boundaries, and the microdata are cached under a
standard per-user cache directory. You can inspect, relocate, or clear
it.

``` r

od_cache_dir()    # where data is stored
od_cache_list()   # files currently cached
od_cache_clear()  # remove everything

# Override the cache location or data source without touching code:
options(odsp.cache_dir = "~/my-od-cache")
options(odsp.data_url = "https://example.com/my-mirror/data-{year}")
```

## Citing the survey

When you use `odsp` in a publication, cite the original survey in
addition to the package. The survey data comes from the [Portal da
Transparência do
Metrô](https://transparencia.metrosp.com.br/dataset/pesquisa-origem-e-destino).
Metrô’s [rules of
use](https://transparencia.metrosp.com.br/regras-de-utiliza%C3%A7%C3%A3o.html)
let anyone reuse it, on two conditions. Cite the portal as the original
source, and add Metrô’s statement to edited content. The tables and
boundaries in `odsp` are edited content, so include both when you
publish or share them.

> Fonte: Companhia do Metropolitano de São Paulo – Metrô, Pesquisa
> Origem e Destino. Dados acessados por meio do Portal da Transparência
> do Metrô.
>
> O Metrô-SP não garante a autenticidade, qualidade, integridade e
> atualidade dos dados após terem sido disponibilizados para uso
> secundário.
