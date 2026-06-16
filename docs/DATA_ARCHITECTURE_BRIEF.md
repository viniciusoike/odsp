# odsp — Data Architecture Brief

_Last updated: 2026-06-15_

How `odsp` should separate **data processing** from **data serving**, grounded
in how comparable CRAN/rOpenSci packages are built. For strategic context see
`PROJECT_BRIEF.md`; for working conventions see `CLAUDE.md`.

## The question

`odsp` ships code, but the POD data is large and changes only once per ~5-year
survey wave. Where should processing live, how should data reach users, and what
should the package itself contain?

## What comparable packages do

R data packages fall into three archetypes:

1. **Bundled-data** (`palmerpenguins`, `nycflights13`) — data in `data/*.rda`,
   build scripts in `data-raw/`. Only viable under CRAN's ~5 MB tarball limit.
2. **Code + companion data package** (`rnaturalearth` +
   `rnaturalearthhires`, off-CRAN on r-universe) — heavy data is a *separate*
   installable package.
3. **Download-on-demand + cache** (`geobr`, `tidycensus`, `WDI`, `ramlegacy`,
   `tigris`) — package ships only code + a small manifest; data is hosted
   remotely and cached on first use.

**odsp is archetype 3, which is correct.** The reference implementation is
**geobr** (same problem: official Brazilian spatial data served to R, by IPEA,
on CRAN).

## Findings

- **Separate processing from serving — hard separation.** Mature packages keep
  the build pipeline *entirely out of* the served package. geobr is a thin
  reader: it fetches a metadata CSV mapping `(geography, year) → URL`, downloads,
  caches. Its shapefile-building pipeline lives in a *separate processing repo*.
  odsp currently straddles this — the `import_pod_*` engines and `cached/run.R`
  (which need the raw Metrô SQLite DB) live inside the code package, where a user
  can never run them.

- **targets is overkill — confirmed.** targets earns its keep on evolving DAGs
  re-run frequently during development. A wave processed once per 5 years has
  none of that pressure. A linear, numbered script driven by `run.R` (what
  `cached/run.R` already is) is the idiomatic, lowest-maintenance choice.
  rOpenSci's `DataPackageR` is a lighter option *if* documented reproducibility
  is wanted later — optional, not needed now.

- **Supply download functions — both implicit and explicit.** Best practice is
  to offer both: implicit download-and-cache in the readers (the convenient
  default), plus an explicit `download_*()` for prefetch / offline / scripted
  reproducibility. odsp has this for microdata (`download_od_microdata()`) but
  **not for the aggregated tables** — an asymmetry to close.

- **Cache layer is already correct.** `tools::R_user_dir("odsp", "cache")` with
  option/env override is the CRAN/rOpenSci-blessed pattern; `od_cache_*` is the
  right management surface. No change needed.

- **Bundled boundaries are within budget — for now.** `data/` is 3.1 MB (zones
  1.6 MB), under the ~5 MB limit. Adding years/geographies could blow it; if so,
  demote boundaries to download-on-demand too.

## Recommended structure

odsp is ~80% at the geobr standard. The gaps, by priority:

1. **Relocate processing into `odsp-data`.** Move the `import_pod_*` engines,
   `cached/run.R`, and raw-DB-dependent `data-raw` scripts to the data repo.
   `odsp` then ships only: readers, cache layer, manifest, bundled boundaries.
   Smaller tarball, no dead code, clean mental model.

2. **Add a checksummed manifest.** Extend the `od_microdata_manifest()` idea to
   the tables: a small (bundle-able) manifest mapping `file → {md5, bytes}`.
   md5 (base `tools::md5sum`) rather than sha256 keeps it dependency-free on
   R >= 4.1 — `tools::sha256sum` only arrived in R 4.6. Gives integrity checks
   and makes a new wave a *data-only* release with no code change.

3. **Close the download-function asymmetry.** Expose an explicit prefetch for
   tables to match `download_od_microdata()` (or document `od_cache_fetch()` as
   the public prefetch path).

4. **Verify CRAN network safety.** Examples that download must be guarded
   (`@examplesIf curl::has_internet()` / `\donttest`); tests `skip_if_offline()`
   + `skip_on_cran()`; downloading vignettes pre-evaluated. Hard CRAN
   requirement.

5. **Keep the override escape hatch.** `ODSP_DATA_URL` / `options(odsp.data_url)`
   is the right reliability valve; geobr's equivalent is its primary→GitHub
   fallback.

## Bottom line

Keep the architecture (download-on-demand + `R_user_dir` cache + year-tagged
GitHub releases). Two highest-value moves: **(a)** relocate the raw-DB pipeline
into `odsp-data` so the package is a pure serving layer like geobr, and **(b)**
add a checksummed manifest so future waves are data-only releases. Everything
else is polish.

## References

- geobr (ipeaGIT) — dual-hosting + `download_metadata()`:
  <https://github.com/ipeaGIT/geobr>
- R Packages (2e), ch. 7 "Data": <https://r-pkgs.org/data.html>
- rOpenSci `ramlegacy` — download + cache pattern:
  <https://ropensci.org/blog/2019/05/28/ramlegacy/>
- rOpenSci `DataPackageR`: <https://github.com/ropensci/DataPackageR>
- `pkgfilecache` — checksummed download-on-demand:
  <https://cran.r-project.org/web/packages/pkgfilecache/vignettes/pkgfilecache.html>

---

## Implementation prompt

> Copy the block below into a fresh session to execute this brief. Tackle the
> tasks in order; each is independently shippable.

```
Read docs/DATA_ARCHITECTURE_BRIEF.md, CLAUDE.md, and docs/PROJECT_BRIEF.md
first. Implement the recommended structure in priority order. After each task,
run devtools::document() + devtools::test() (with options(odsp.cache_dir =
tempdir())) and stop for review before the next. Follow the repo's R style:
RStudio section headers `# Section ----` filled to ~76 chars, no box-style
`====` borders, concise comments. Mark internals with `#' @keywords internal` +
`#' @noRd`. Do not add network-hitting tests to CI.

Task 1 — Checksummed manifest for tables.
- Define a manifest mapping (year, table) -> {url, sha256, size}, mirroring the
  existing od_microdata_manifest(). Decide whether to bundle it (it is tiny) or
  fetch it; prefer bundling so offline metadata works.
- Wire od_cache_fetch() / the table readers to verify sha256 after download and
  re-download on mismatch. Surface a clear cli error on integrity failure.
- Generate the checksums from the current cached/ artifacts; document the
  command in data-raw or cached/.
- Add network-free unit tests for manifest lookup and a mocked checksum-mismatch
  path.

Task 2 — Close the download-function asymmetry.
- Add an explicit prefetch for the aggregated tables so it parallels
  download_od_microdata() (e.g. download_od_table()/download_od_travel_table(),
  or a documented od_cache_fetch() public path). Match the microdata
  downloader's signature/behaviour (year, refresh, quiet).
- Document() and add a network-free test that the function resolves the right
  URL and respects refresh.

Task 3 — Verify and harden CRAN network safety.
- Audit every exported reader's @examples: guard live-download examples with
  @examplesIf curl::has_internet() or \donttest.
- Ensure tests use skip_if_offline()/skip_on_cran() wherever network is implied;
  confirm no read_*() example runs live on CRAN's check farm.
- Run devtools::check() and report/fix any NOTEs or WARNINGs related to this.

Task 4 — Relocate the processing pipeline to odsp-data (largest change; plan
before editing).
- Inventory what depends on the raw Metro SQLite DB: import_pod_tables.R,
  import_pod_travel_table.R, cached/run.R, and the raw-DB-dependent data-raw
  scripts.
- Propose the move: these become a build pipeline in the odsp-data repo; odsp
  keeps only readers, cache layer, manifest, R/data.R, and bundled boundaries.
  Confirm nothing on the public read path imports the internal engines at
  runtime before removing them.
- Output a concrete migration plan (files to move, files to keep, NAMESPACE/man
  impact, .Rbuildignore changes) and pause for approval before deleting
  anything from odsp.

Throughout: prefer cli for user-facing messages; keep the year-validation
(check_od_year()) and ODSP_DATA_URL/options(odsp.data_url) override intact.
```
