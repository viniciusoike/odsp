# List available POD tables

Lists the zone tables, which
[`read_od_table()`](https://viniciusoike.github.io/odsp/reference/read_od_table.md)
always returns together, and the travel tables, which you can select in
[`read_od_travel_table()`](https://viniciusoike.github.io/odsp/reference/read_od_travel_table.md).

## Usage

``` r
list_od_tables()
```

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble.html) with
columns `table`, `kind` (`"zone"` or `"travel"`), and `description`.

## Examples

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
#> 12 time         travel Average travel time by trip type.                        
```
