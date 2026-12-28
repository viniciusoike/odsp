# odsp — Project Brief

_Last updated: 2026-12-25_

Durable context for the odsp project: what it is for, how its repositories fit
together, and what comes next. Working conventions for the package live in
`.claude/CLAUDE.md`.

## Goal

Build the reference R package for the **São Paulo Origin-Destination Survey**
(*Pesquisa Origem-Destino*, "POD"), run by Metrô-SP: a "geobr for the POD". It
serves three audiences:

1. The author's urban-economics and real-estate work, which needs fast access to
   the zone tables and boundaries.
2. The R and open-data community, which needs a clean, citable public package.
3. A public Shiny dashboard, which uses odsp as its data layer.

The CRAN package **ODBR** also covers the SP POD. odsp differs in three ways:
weighted `survey` designs built from the microdata, more depth on São Paulo, and
(planned) harmonization across survey waves.

## Repositories

```
Metrô-SP open-data portal
  │                     └── microdata .sav ───────────────┐
  ▼ raw tables, SQLite, Excel, shapefiles                  │
T7 drive: $DATA_ROOT/odsp/raw/                             │
  ▼                                                        │
odsp-data  (build pipeline → GitHub Releases)              │
  ▼ release assets, md5-checked                            ▼
odsp  (R package: downloads, caches, reads) ◄──────────────┘
  ▼
shiny-pod-dashboard
```

| Repo | Visibility | Role |
|---|---|---|
| [`odsp`](https://github.com/viniciusoike/odsp) | Public | The R package. Reads the release assets, bundles the 2017 boundaries and `od_dictionary`, streams the microdata from Metrô. Ships no build code. |
| [`odsp-data`](https://github.com/viniciusoike/odsp-data) | Public | Builds the zone tables from the raw inputs (`build/`) and publishes them as one Release per wave (`data-2017`, `data-2023`). |
| [`shiny-pod-dashboard`](https://github.com/viniciusoike/shiny-pod-dashboard) | Public | Dashboard on tmap v4. Still reads its own copy of the data in `data/`. |
| [`tidypod`](https://github.com/viniciusoike/tidypod) | Archived | The 2024 predecessor. Its code moved into odsp. |
| `odsp-data-wip` | Archived, private | October 2026 backup of the 2023 build, superseded by `odsp-data`. |

The raw inputs live on the T7 external drive under `$DATA_ROOT/odsp/raw/`
(`DATA_ROOT` is set in `~/.Renviron`). It holds every wave from 1977 to 2023,
the 2017 SQLite database and the 2023 site tables. The drive is the only copy;
the Metrô portal can re-supply most of it. Old local tidypod working copies,
including unpublished 2023 prep scripts, are archived on the same drive under
`odsp/archive/tidypod-local-2025/`.

## How data reaches users

- **Zone tables**: built in `odsp-data`, published as Release assets, downloaded
  by `read_od_table()` on first use and cached under `tools::R_user_dir()`. A
  bundled md5 manifest (`od_data_manifest()` in `R/cache.R`) is the contract
  between the two repos: odsp refuses a file whose md5 does not match.
- **Boundaries**: the 2017 `sf` objects are bundled in `data/`. Later waves
  download from their Release to keep the installed package small.
- **Microdata**: `download_od_microdata()` fetches the official `.sav` from
  Metrô's portal. odsp never re-hosts it, because Metrô has not stated a license.

Adding a wave takes four steps: build it in `odsp-data`, cut a `data-<year>`
Release, add the year's entries to `od_data_manifest()`, and extend
`od_available_years()`.

## Decisions

- Every public reader takes `year` and validates it with `check_od_year()`, so
  adding a wave never breaks the API.
- `read_od_table()` returns derived, editorial aggregations (age groups, broad
  job sectors, income bands), documented in `od_dictionary`. The microdata is
  the faithful, unaggregated layer.
- The build pipeline is a plain numbered script (`build/run.R`), not targets. A
  wave is processed once every few years.
- odsp is public. The raw inputs stay off GitHub; the T7 drive is their backup.

## Status

- odsp 0.1.0 was released on 2026-12-10. The development version fixes the
  2017 boundary readers when odsp is not attached.
- **2017** is complete: tables, travel tables, boundaries, microdata and survey
  design. `R CMD check` is clean.
- **2023** zone tables, travel tables and boundaries are served from the
  `data-2023` Release (`read_od_table(year = 2023)` returns 527 zones × 77
  columns), and `read_od_microdata(year = 2023)` reads Metrô's microdata.
- **Crosswalk 2017 ↔ 2023**: `read_od_crosswalk()` serves Metrô's official
  zone pairs. The 8 zones that split in 2023 get census 2022 population
  weights and 2023 jobs weights. The method comparison behind these weights
  lives in odsp-data `analysis/crosswalk-2017-2023/`, and a Portuguese article
  for the EKIO site is in draft.
- **Crosswalk 2007 ↔ 2017**: same method and reader, with census 2010 and 2017
  jobs weights. The file is hosted in the `data-2017` Release. 2007 is not in
  `od_available_years()`, because odsp serves no other 2007 data.
- **Areas 1997 ↔ 2007**: `read_od_harmonized_areas()` merges the 1997 zones that
  exchanged 5% or more of their residents, trips or jobs. 165 of 389 zones lose
  their detail and about 20 of the 287 areas stay off by more than 5%. The 1997
  data cannot test the method. The options are in odsp-data
  `analysis/crosswalk-1997-2017/`.
- `vignette("microdata")` shows `od_survey_design()` on commute time by family
  income in 2023. Its results are precomputed by
  `data-raw/precompute-vignettes.R`.
- `shiny-pod-dashboard` reads odsp on its `odsp-data-layer` branch, which
  waits for the boundary fix to be released.

## Next steps

1. Consider harmonizing 1977 and 1987, which have zone maps but no
   correspondence.
2. Prepare for CRAN or rOpenSci: `cran-comments.md` and a submission pass.
3. Consider exposing Metrô's original, unaggregated tables as a faithful layer
   next to the derived ones.

## Key facts

- Survey weights: `fe_pess` (person), `fe_dom` (household), `fe_fam` (family),
  `fe_via` (trip). Strata: `zona`. The 2023 `.sav` capitalizes them (`Fe_dom`);
  `read_od_microdata()` lowercases all names.
- 2017 boundaries: 517 zones, 134 districts, 39 municipalities, EPSG:4326, with
  `is_cbd` and region metadata. 2023 has 527 zones.
- Income price base: 2017 values are inflated by 1.1609 (IPC-FIPE); 2023 values
  are nominal, October 2023.
- Source: <https://www.metro.sp.gov.br/pesquisa-od/>.
