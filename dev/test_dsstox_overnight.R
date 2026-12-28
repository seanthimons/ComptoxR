# Rscript dev/test_dsstox_overnight.R from the checkout root. No API or credentials needed.
source("dev/build_dsstox_overnight.R")
source("dev/check_dsstox_overnight.R")

local({
  root <- tempfile("dsstox test ")
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE))
  make_zip <- function(name, rows) {
    csv <- file.path(root, paste0(name, ".csv"))
    writeLines(rows, csv)
    path <- paste0(csv, ".zip")
    zip::zipr(path, csv)
    path
  }
  paths <- c(
    make_zip(
      "older",
      c(
        paste0(
          "DTXSID,PREFERRED_NAME,CASRN,DTXCID,INCHIKEY,IUPAC_NAME,SMILES,MOLECULAR_FORMULA,",
          "AVERAGE_MASS,MONOISOTOPIC_MASS,QSAR_READY_SMILES,MS_READY_SMILES,IDENTIFIER"
        ),
        "DTXSID1,One,1-00-1,DTXCID1,,,,,,,,,1-00-1 | Na | NA | Salt | salt",
        "DTXSID2,Two,2-00-2,,,,,,,,,,Stale",
        "DTXSID3,Three,3-00-3,DTXCID3,,,,,,,,,Stale",
        "DTXSID4,Four,4-00-4,DTXCID4,,,,,,,,,Stale",
        "DTXSID5,Five,5-00-5,,,,,,,,,,5-00-5",
        "DTXSID6,Six,6-00-6,,,,,,,,,,Retired"
      )
    ),
    make_zip(
      "newer",
      c(
        paste0(
          "DTXSID,PREFERRED_NAME,CASRN,DTXCID,SMILES,INCHIKEY,IUPAC_NAME,MOLECULAR_FORMULA,",
          "AVERAGE_MASS,MONOISOTOPIC_MASS,QSAR_READY_SMILES,MS_READY_SMILES,SUBSTANCE_LAST_UPDATED"
        ),
        "DTXSID1,Sodium,1-00-1,DTXCID1,[Na],KEY,,Na,22.990,22.989,NULL,[Na],2026-01-01",
        "DTXSID2,Two,2-00-2,DTXCID2,,,,,,,,,2026-01-01",
        "DTXSID3,Three,3-00-3,,,,,,,,,,2026-01-01",
        "DTXSID4,Four,4-00-9,DTXCID4,,,,,,,,,2026-01-01",
        "DTXSID5,Five,5-00-5,,,,,,,,,,2026-01-01",
        "DTXSID7,Seven,7-00-7,,,,,,,,,,2026-01-01"
      )
    )
  )
  entry <- function(id) {
    list(
      dtxsid = id,
      valid = if (id != "DTXSID5") list("Name; unbroken", "Name; unbroken"),
      good = NULL,
      other = NULL,
      alternate = NULL,
      beilstein = NULL,
      pcCode = NULL,
      deleted = list("Bad")
    )
  }
  ok <- function(ids) list(status = 200L, records = lapply(ids, entry))
  stopifnot(
    is.null(ds_parse(list(entry("other")), "requested")),
    is.null(ds_parse(list(entry("a"), entry("a")), "a")),
    is.null(ds_parse(list(list(dtxsid = "a")), "a"))
  )
  sleeps <- numeric()
  pause <- function(n) sleeps <<- c(sleeps, n)
  work <- file.path(root, "checkpoints")
  step <- 0L
  first <- function(ids) {
    step <<- step + 1L
    switch(
      step,
      list(status = 0L),
      list(status = 503L),
      list(status = 429L, wait = 120),
      ok(ids[1:2]),
      stop("simulated interruption")
    )
  }
  run <- function(fetch, inputs = NULL) ds_run(work, inputs, c(6L, 6L, 5L), fetch, pause)
  fails <- function(f, pattern) {
    msg <- tryCatch(
      {
        f()
        ""
      },
      error = conditionMessage
    )
    stopifnot(grepl(pattern, msg, fixed = TRUE))
  }
  offline <- function() ds_main(c("--finish-only", work))
  fails(offline, "No progress.duckdb")
  stopifnot(!dir.exists(work))
  fails(function() run(first, paths), "simulated interruption")
  stopifnot(any(sleeps >= 120), !file.exists(file.path(work, "dsstox.duckdb")))
  # No key, no ZIPs, no network. The original pending queue must remain resumable.
  snapshot <- withr::with_envvar(c(ctx_api_key = NA, COMPTOXR_NATIVE_DRY_RUN = "true"), offline())
  stopifnot(startsWith(basename(snapshot), "incomplete-"))
  audit <- function(path, zip = paths[1]) ds_check_overnight(path, zip, expected = 6L)
  fails(function() audit(snapshot, paths[2]), "original older ZIP")
  before <- tools::md5sum(c(snapshot, file.path(work, "progress.duckdb")))
  summary <- readLines(audit(snapshot))
  stopifnot(
    identical(before, tools::md5sum(names(before))),
    "New substances | 1 | 0 | 1" %in% summary,
    "Shared, gained DTXCID | 1 | 1 | 0" %in% summary,
    "Shared, lost DTXCID | 1 | 1 | 0" %in% summary,
    "Total | 5 | 2 | 3" %in% summary,
    !any(grepl("DTXSID[0-9]|Name;|Stale", summary))
  )
  saved <- DBI::dbConnect(duckdb::duckdb(), snapshot, read_only = TRUE)
  tryCatch(
    {
      meta <- DBI::dbReadTable(saved, "_metadata")
      stopifnot(
        meta$value[meta$key == "status"] == "incomplete",
        meta$value[meta$key == "ctx_completed"] == "2",
        meta$value[meta$key == "ctx_pending"] == "3",
        ds_scalar(saved, "SELECT count(*) FROM dsstox_properties") == 6L,
        ds_scalar(saved, "SELECT count(*) FROM dsstox WHERE values = 'Name; unbroken'") == 2L,
        ds_scalar(saved, "SELECT count(*) FROM dsstox WHERE values = 'Salt'") == 1L
      )
    },
    finally = DBI::dbDisconnect(saved, shutdown = TRUE)
  )
  fails(function() run(ok, rev(paths)), "Different sources")
  fails(function() run(function(ids) list(status = 403L)), "rejected access")
  resumed <- function(ids) {
    stopifnot(all(ids %in% c("DTXSID4", "DTXSID5", "DTXSID7")))
    if (length(ids) > 1L) {
      return(list(status = 413L))
    }
    ok(setdiff(ids, "DTXSID7"))
  }
  fails(function() run(resumed), "remain unresolved")
  stopifnot(length(list.files(work, "^incomplete-.*duckdb$")) == 2L, !file.exists(file.path(work, "dsstox.duckdb")))
  final <- run(function(ids) {
    stopifnot(identical(ids, "DTXSID7"))
    ok(ids)
  })
  stopifnot(identical(final, offline()), identical(final, run(function(ids) stop("unnecessary call"), paths)))
  fails(function() audit(snapshot), "checkpoint has advanced")
  stopifnot("Total | 5 | 5 | 0" %in% readLines(audit(final)))
  db <- DBI::dbConnect(duckdb::duckdb(), final, read_only = TRUE)
  on.exit(DBI::dbDisconnect(db, shutdown = TRUE), add = TRUE, after = FALSE)
  d <- DBI::dbReadTable(db, "dsstox")
  p <- DBI::dbReadTable(db, "dsstox_properties")
  m <- DBI::dbReadTable(db, "_metadata")
  stopifnot(
    identical(names(d), c("DTXSID", "parent_col", "values", "sort_order")),
    nrow(p) == 6L,
    all(is.na(p$QSAR_READY_SMILES)),
    p$AVERAGE_MASS[p$DTXSID == "DTXSID1"] == "22.990",
    all(p$SUBSTANCE_LAST_UPDATED == "2026-01-01"),
    !any(d$values %in% c("Bad", "Stale", "Retired", "NULL", "1-00-1 | Na")),
    sum(d$values == "1-00-1") == 1L,
    sum(d$values == "SALT") == 1L,
    sum(d$values == "Name; unbroken") == 4L,
    "Na" %in% d$values,
    "NA" %in% d$values,
    m$value[m$key == "status"] == "complete",
    m$value[m$key == "ctx_completed"] == "5",
    !any(grepl("DTXSID[0-9]|Name;|Stale", readLines(file.path(work, "build.log"))))
  )
  message("Overnight recovery checks passed.")
})
