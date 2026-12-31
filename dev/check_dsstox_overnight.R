# Offline check for a completed or partial overnight build. No API key required.
# RStudio: Source, then select the OLDER ZIP when prompted.
# CLI: Rscript check_dsstox_overnight.R older.zip [path/to/incomplete-....duckdb]
# Leave progress.duckdb beside the output and close any running builder first.
# Only the returned summary counts go into the shareable log.

ds_check_overnight <- function(snapshot, older, expected = 1386492L) {
  dir <- dirname(snapshot)
  progress <- file.path(dir, "progress.duckdb")
  if (!file.exists(snapshot) || !file.exists(progress)) {
    stop("Keep the built database and progress.duckdb together.")
  }
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  sql <- function(q) DBI::dbGetQuery(con, q)
  count <- function(q) sql(q)[[1L]][1L]
  DBI::dbExecute(con, "SET threads=3")
  DBI::dbExecute(con, "SET memory_limit='2GB'")
  DBI::dbExecute(con, sprintf("ATTACH %s AS result (READ_ONLY)", DBI::dbQuoteString(con, snapshot)))
  DBI::dbExecute(con, sprintf("ATTACH %s AS checkpoint_db (READ_ONLY)", DBI::dbQuoteString(con, progress)))
  info <- sql("SELECT * FROM checkpoint_db.source_info")
  meta <- sql("SELECT * FROM result._metadata")
  value <- function(key) meta$value[match(key, meta$key)]
  if (!identical(info$older, value("older_zip_sha256")) || !identical(info$newer, value("newer_zip_sha256"))) {
    stop("The checkpoint and database were built from different snapshots.")
  }
  if (!identical(digest::digest(file = older, algo = "sha256"), info$older)) {
    stop("Select the original older ZIP used for this build.")
  }

  message("Checking the saved database against its checkpoint.")
  queue <- sql(
    "SELECT q.DTXSID, c.CASRN, c.DTXCID, r.DTXSID IS NOT NULL AS confirmed
                FROM checkpoint_db.queue q JOIN checkpoint_db.current_ccd c USING (DTXSID)
                LEFT JOIN checkpoint_db.completed r USING (DTXSID)"
  )
  pending <- !queue$confirmed
  if (sum(pending) != as.numeric(value("ctx_pending")) || sum(!pending) != as.numeric(value("ctx_completed"))) {
    stop("The checkpoint has advanced since this database was built. Use the latest offline build.")
  }
  properties <- count("SELECT count(*) FROM result.dsstox_properties")
  if (properties != expected || count("SELECT count(*) FROM checkpoint_db.current_ccd") != expected) {
    stop("Unexpected number of current substances.")
  }
  differences <- count(
    "SELECT count(*) FROM checkpoint_db.current_ccd c
     FULL JOIN result.dsstox_properties p USING (DTXSID)
     WHERE c.DTXSID IS NULL OR p.DTXSID IS NULL OR c.DTXCID IS DISTINCT FROM p.DTXCID
       OR c.AVERAGE_MASS IS DISTINCT FROM p.AVERAGE_MASS
       OR c.MONOISOTOPIC_MASS IS DISTINCT FROM p.MONOISOTOPIC_MASS
       OR c.QSAR_READY_SMILES IS DISTINCT FROM p.QSAR_READY_SMILES
       OR c.MS_READY_SMILES IS DISTINCT FROM p.MS_READY_SMILES
       OR c.SUBSTANCE_LAST_UPDATED IS DISTINCT FROM p.SUBSTANCE_LAST_UPDATED"
  )
  if (differences) {
    stop("Property values or IDs differ from the checkpoint.")
  }
  check <- sql(
    "SELECT count(*) AS lookup_rows, count(DISTINCT DTXSID) AS ids,
    count(*) FILTER (WHERE values IS NULL OR values='' OR sort_order IS NULL) AS invalid,
    count(*) FILTER (WHERE parent_col='IDENTIFIER') AS aliases,
    count(*) FILTER (WHERE parent_col='SMILES') AS smiles
    FROM result.dsstox"
  )
  missing_cas <- count(
    "SELECT count(*) FROM checkpoint_db.current_ccd c
     ANTI JOIN (SELECT DTXSID, values FROM result.dsstox WHERE parent_col='CASRN') d
     ON d.DTXSID=c.DTXSID AND d.values=c.CASRN"
  )
  if (check$ids != expected || check$invalid || missing_cas) {
    stop("Lookup coverage or CASRN check failed.")
  }

  # Count actual indexed aliases. A confirmed record may have only a CASRN or deleted synonyms.
  coverage <- sql("SELECT DISTINCT DTXSID FROM result.dsstox WHERE parent_col='IDENTIFIER'")$DTXSID
  indexed <- queue$DTXSID %in% coverage
  inherited <- count("SELECT count(DISTINCT DTXSID) FROM checkpoint_db.inherited")
  if (inherited + nrow(queue) != expected || any(pending & indexed) || length(coverage) != inherited + sum(indexed)) {
    stop("Saved synonym coverage does not match the queue.")
  }

  message("Reading the older aggregate CSV directly from the verified ZIP.")
  entries <- utils::unzip(older, list = TRUE)
  entries <- entries[grepl("[.]csv$", entries$Name, ignore.case = TRUE), ]
  if (!nrow(entries) || sum(entries$Length == max(entries$Length)) != 1L) {
    stop("Ambiguous older aggregate.")
  }
  stream <- unz(older, entries$Name[which.max(entries$Length)], open = "r")
  # Audited old header starts DTXSID, PREFERRED_NAME, CASRN, DTXCID.
  old <- tryCatch(
    utils::read.csv(
      stream,
      colClasses = c("character", "NULL", "character", "character", rep("NULL", 9)),
      na.strings = "",
      check.names = FALSE,
      fill = FALSE
    ),
    finally = close(stream)
  )
  names(old) <- sub("^\ufeff", "", names(old))
  if (!identical(names(old), c("DTXSID", "CASRN", "DTXCID")) || anyNA(old$DTXSID) || anyDuplicated(old$DTXSID)) {
    stop("Unexpected old CSV layout or duplicate IDs.")
  }
  idx <- match(queue$DTXSID, old$DTXSID)
  shared <- !is.na(idx)
  old_cid <- old$DTXCID[idx]
  reasons <- list(
    "New substances" = !shared,
    "Shared, CASRN changed" = shared & queue$CASRN != old$CASRN[idx],
    "Shared, gained DTXCID" = shared & is.na(old_cid) & !is.na(queue$DTXCID),
    "Shared, lost DTXCID" = shared & !is.na(old_cid) & is.na(queue$DTXCID),
    "Shared, replaced DTXCID" = shared & !is.na(old_cid) & !is.na(queue$DTXCID) & old_cid != queue$DTXCID,
    "Shared, unchanged keys without usable aliases" = rep(TRUE, nrow(queue))
  )
  lines <- c(
    "DSSTox offline verification passed",
    paste("Substances with verified properties and CASRN", properties),
    paste("Lookup rows", check$lookup_rows),
    paste("Ordinary SMILES rows", check$smiles),
    paste("Indexed original-case synonym rows", check$aliases),
    paste("IDs with inherited synonyms", inherited),
    paste("IDs with indexed CTX synonyms", sum(indexed)),
    paste("Confirmed CTX IDs without an indexed synonym", sum(!pending & !indexed)),
    paste("IDs awaiting a CTX record", sum(pending)),
    paste("IDs with no indexed synonym", properties - length(coverage)),
    "",
    "Queue by first applicable reason | requested | confirmed | pending"
  )
  remaining <- rep(TRUE, nrow(queue))
  for (label in names(reasons)) {
    hit <- remaining & reasons[[label]]
    lines <- c(lines, paste(label, sum(hit), sum(hit & !pending), sum(hit & pending), sep = " | "))
    remaining <- remaining & !hit
  }
  stopifnot(!any(remaining))
  lines <- c(lines, paste("Total", nrow(queue), sum(!pending), sum(pending), sep = " | "))
  log <- tempfile("dsstox-coverage-", tmpdir = dir, fileext = ".log")
  writeLines(lines, log)
  cat(lines, sep = "\n")
  message("Counts-only report: ", log)
  invisible(log)
}

ds_check_main <- function() {
  args <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
  dir <- Sys.getenv("DSSTOX_WORK_DIR", file.path(tools::R_user_dir("ComptoxR", "data"), "overnight"))
  if (!interactive() && !length(args)) {
    stop("Supply older.zip and optionally the built database path.")
  }
  if (length(args) > 1L) {
    snapshot <- args[2]
  } else {
    files <- list.files(dir, pattern = "^(dsstox|incomplete-.*)[.]duckdb$", full.names = TRUE)
    if (length(files)) {
      snapshot <- files[which.max(file.mtime(files))]
    } else {
      if (!interactive()) {
        stop("No built database found. Finish the offline build first.")
      }
      message("Select the built incomplete-*.duckdb or dsstox.duckdb.")
      snapshot <- file.choose()
    }
  }
  message("Checking database: ", snapshot)
  if (interactive()) {
    message("Choose the OLDER snapshot ZIP.")
    older <- if (.Platform$OS.type == "windows") {
      utils::choose.files(caption = "Choose OLDER snapshot ZIP", multi = FALSE)
    } else {
      file.choose()
    }
    if (!length(older)) stop("No archive selected.")
  } else {
    older <- args[1]
  }
  ds_check_overnight(snapshot, older)
}

if (interactive() || sys.nframe() == 0L) {
  ds_check_main()
}
