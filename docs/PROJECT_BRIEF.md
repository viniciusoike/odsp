# odsp — Project Brief

_Last updated: 2026-06-14_

A short, durable context document for continuing this project. For day-to-day
working conventions see `CLAUDE.md`.

## The goal

Build the de-facto R package for the **São Paulo Origin-Destination Survey**
(*Pesquisa Origem-Destino* / "POD"), run by Metrô-SP — a "geobr for the POD".
Three audiences in one package:

1. The author's own urban-economics / real-estate workflow (fast access to the
   tables and shapefiles they use constantly).
2. The broader R / open-data ecosystem (a clean, citable, public package).
3. A companion Shiny dashboard (the public exploration tool the POD lacks).

## History (why there are three repos)

- **tidypod** (2024) — the original package. Where all the working code came
  from: table builders, bundled `sf` boundaries, a GitHub-hosted cache, and
  half-built microdata wrappers. Name and metadata were never finished.
- **odsp** (this repo) — the clean, better-named restart. Was an empty skeleton;
  tidypod's code has now been migrated in.
- **shiny-pod-dashboard** (2023–24) — a ~60% prototype dashboard. Scatter tab
  works; map tab uses **tmap v3** (pre-v4 syntax, needs a rewrite to leaflet or
  tmap v4). Reads its own copy of the data, not the package.

## Competitive context

The CRAN package **ODBR** ("Origin-Destination Brazil") now exists but, despite
the name, only covers the SP POD. odsp's differentiators (the moat):
- **Survey microdata integration** — `read_od_microdata()` + `od_survey_design()`
  build correctly weighted `survey` designs. ODBR has nothing like this.
- **SP depth** rather than Brazil breadth.
- **Temporal harmonization** (see horizon) — nobody has done it.

## Agreed direction (decided 2026-06-14)

1. Consolidate into **odsp**; migrate tidypod's code; archive tidypod.
2. V1 flagship = **tables + shapefiles** (geobr-style fetch-and-cache);
   microdata/survey wrappers next.
3. **Three data layers, labelled honestly**: faithful canonical (microdata,
   official tables, shapefiles) vs derived aggregations (the author's editorial
   groupings — namespaced/documented as such, in `od_dictionary`) vs the
   dashboard consumer.
4. **Year-parameterize every function** from day one (`year =` + `check_od_year()`),
   so adding survey waves is non-breaking.
5. Bundle only lightweight shapefiles + dictionary; **host tabular data
   externally** with on-disk caching. **Microdata = stream from canonical
   source, not redistributor** (Metrô licensing). `download_od_microdata()`
   fetches the official `.sav` directly from Metrô's open-data (DKAN) portal and
   caches it; odsp never re-hosts it. The portal hosts every wave (1977–2017)
   under one stable URL pattern, so adding waves is a manifest entry.
6. Horizon: temporal harmonization, starting with a **2017 + 2022 crosswalk**.

## Status — what's done (branch `migrate-tidypod`)

Phases 0–3 implemented and tested (`devtools::test()` green):

- **Public API**: `read_od_table()`, `read_od_travel_table()`,
  `read_od_zones/districts/municipalities()`, `list_od_tables()`,
  `od_available_years()`, `od_dictionary`, `od_cache_dir/list/clear()`,
  `read_od_microdata()`, `od_survey_design()`, `od_microdata_levels()`.
- **Caching** (`R/cache.R`): download-once / read-offline; source + cache dir
  configurable via options/env vars. Validated end-to-end.
- **Consolidation**: tidypod code migrated; old engines made internal; buggy
  `import_mpod_tables.R` and `design_pod.R` removed.
- **Docs/tests**: roxygen NAMESPACE + man/ regenerated; README rewritten;
  NEWS.md; tests for the offline surface.
- **Public data hosting (done).** Data assets live in the `data-2017` Release on
  the public **[`odsp-data`](https://github.com/viniciusoike/odsp-data)** repo
  (separate from the package code). `od_data_source()` points there; verified
  anonymously downloadable. odsp itself can stay private until you choose to
  publish it.

## Open items / next steps

1. **Archive tidypod** on GitHub — it is no longer a data dependency. Add a
   README pointer to odsp first.
2. **DESCRIPTION**: replace the `YOUR-ORCID-ID` placeholder.
3. **Push/merge** the `migrate-tidypod` branch into odsp `master`.
4. **Faithful tables**: `read_od_table(cached = FALSE)` rebuilds from the SQLite
   DB (not in repo). Consider also exposing the *original* (unaggregated) Metrô
   tables as a faithful layer, distinct from the derived ones.
   _Decided 2026-06-15: microdata is streamed from Metrô's DKAN portal via
   `download_od_microdata()`, never mirrored (license unspecified; keeps the
   CRAN/rOpenSci posture clean)._ _Still open:_ move the internal build engines
   (`import_pod_*`, `pod_table_*`) out of `R/` into `data-raw/` so the shipped
   package contains consumer code only — no second package needed, the data
   already lives in the separate `odsp-data` repo.
5. **Dashboard rebuild**: re-point `shiny-pod-dashboard` at `odsp` as its data
   layer; modernize the map stack (leaflet or tmap v4).
6. **Temporal harmonization**: build the 2017 + 2022 crosswalk (questionnaire is
   consistent; zone shapefiles shift slightly). Author's position at Inspir/Ekio
   could enable a Metrô collaboration for the full 1960s→present harmonization.
7. **CRAN / rOpenSci** readiness. _In progress:_ a "Getting started" vignette
   (`vignettes/odsp.Rmd`), a pkgdown site (`_pkgdown.yml` + `pkgdown.yaml`
   workflow deploying to GitHub Pages), and a clean `R CMD check` (0/0/0) are
   done; examples are CRAN-safe (network/file/disk examples wrapped). Remaining:
   a second topic-specific vignette (e.g. survey microdata), `cran-comments`,
   and a submission pass.

## Key facts to remember

- Survey microdata weights: `fe_pess` (person), `fe_dom` (household),
  `fe_fam` (family), `fe_via` (trip); strata = `zona`.
- Boundaries: 517 zones, 134 districts, 39 municipalities (EPSG:4326), with
  `is_cbd` and region metadata.
- Data source: <https://www.metro.sp.gov.br/pesquisa-od/> (only 2017 supported
  so far; 2023 wave is the next obvious addition).
