# odsp

<!-- badges: start -->
[![R-CMD-check](https://github.com/viniciusoike/odsp/workflows/R-CMD-check/badge.svg)](https://github.com/viniciusoike/odsp/actions)
[![r-universe status badge](https://viniciusoike.r-universe.dev/badges/odsp)](https://viniciusoike.r-universe.dev)
<!-- badges: end -->

## Overview

The `odsp` package provides tools for accessing and analyzing São Paulo's Origin-Destination Survey data.

## Installation

You can install odsp from R-universe:

```r
# Enable repository
options(repos = c(
  viniciusoike = "https://viniciusoike.r-universe.dev",
  CRAN = "https://cloud.r-project.org"
))

# Install package
install.packages("odsp")
```

## Usage

```r
library(odsp)

# List available tables
list_od_tables()

# Import travel data
trips <- import_od("trips", year = 2023)
```
