# Package-level bindings -------------------------------------------------------

# Bundled datasets referenced by bare name inside the table builders.
utils::globalVariables(c("cities", "districts", "zones"))

# IPC-FIPE deflator applied to nominal income in `pod_table_income()`
# (price level, Apr-2018 to Jan-2021).
ipc_fipe_adjust <- 1.1609
