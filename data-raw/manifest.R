# Regenerate the integrity manifest -------------------------------------------
# Prints the md5 + byte size for each hosted table asset in `cached/`. Run this
# after rebuilding the artifacts (cached/run.R) and paste the result into
# `od_data_manifest()` in R/cache.R, then re-upload the assets to the matching
# odsp-data release. Keep the manifest, the cached/ files, and the release in
# sync.

files <- c(
  "geo_pod.rds",
  "tbl_pod.csv.gz",
  "geo_pod_travel.rds",
  "tbl_pod_travel.rds"
)

paths <- file.path("cached", files)
stopifnot(all(file.exists(paths)))

entries <- vapply(
  seq_along(files),
  function(i) {
    sprintf(
      '    "%s" = list(md5 = "%s", bytes = %dL),',
      files[i],
      unname(tools::md5sum(paths[i])),
      as.integer(file.info(paths[i])$size)
    )
  },
  character(1)
)

cat("od_data_manifest() entries:\n\n", paste(entries, collapse = "\n"), "\n", sep = "")
