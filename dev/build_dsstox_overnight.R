# Local Windows build for the two audited CCD CSV archives. No installation or publication.
# RStudio: Source this file. Choose OLD then NEW once. On subsequent runs
# choose whether to build immediately from the checkpoint or resume requests.
# CLI: Rscript build_dsstox_overnight.R old.zip new.zip [local-work-folder]
#      Rscript build_dsstox_overnight.R --resume [local-work-folder]
#      Rscript build_dsstox_overnight.R --finish-only [local-work-folder]
# Requires ComptoxR 4.0.9+ and its dependencies, including DuckDB >= 1.5.
# Configure ctx_api_key in the R environment or use the RStudio password prompt.
# Keep the computer awake, plugged in and connected to the network. Use
# a private local work folder (avoid cloud sync). Only build.log is for sharing.
# The default is file.path(tools::R_user_dir("ComptoxR", "data"), "overnight").
# To override it, set DSSTOX_WORK_DIR before sourcing the script.
#
# Keep progress.duckdb and its WAL together. Use the same DuckDB version to
# resume. If stopped during initial import, reselect both original ZIPs.
# Completed queries, including explicit empty synonym records, are durable.
# Omitted IDs stay pending and are retried on two more passes. After that,
# incomplete-*.duckdb is usable for inspection. Source again to retry gaps.
# Only dsstox.duckdb is final. No need to install a database to query it:
# con <- DBI::dbConnect(duckdb::duckdb(), file.choose(), read_only = TRUE)
# ComptoxR::dss_query("71-43-2", con = con)
# DBI::dbDisconnect(con, shutdown = TRUE)

ds_log <- function(dir, ...) {
  line <- paste(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), paste(..., collapse = " "))
  cat(line, "\n", file = file.path(dir, "build.log"), append = TRUE, sep = "")
  message(line)
}

ds_scalar <- function(con, sql) DBI::dbGetQuery(con, sql)[[1]][[1]]

# The audit verified one full table and multiple partitions in each ZIP.
# Never unpack archive-controlled paths, or silently substitute a partial split.
ds_extract <- function(path, dest) {
  entries <- utils::unzip(path, list = TRUE)
  csv <- entries[grepl("[.]csv$", entries$Name, ignore.case = TRUE), ]
  if (!nrow(csv) || anyDuplicated(csv$Name) || sum(csv$Length == max(csv$Length)) != 1L) {
    stop("Expected one largest aggregate CSV in each ZIP.")
  }
  entry <- csv[which.max(csv$Length), ]
  input <- unz(path, entry$Name, open = "rb")
  on.exit(close(input))
  output <- file(dest, open = "wb")
  on.exit(close(output), add = TRUE)
  total <- 0
  repeat {
    bytes <- readBin(input, "raw", n = 1048576L)
    if (!length(bytes)) {
      break
    }
    writeBin(bytes, output)
    total <- total + length(bytes)
  }
  if (total != entry$Length) stop("Incomplete aggregate extraction.")
}

ds_prepare <- function(con, paths, hashes, dir, expected) {
  csv <- tempfile("aggregate-", tmpdir = dir, fileext = ".csv")
  on.exit(unlink(csv))
  for (i in 1:2) {
    ds_log(dir, "Reading aggregate", i, "of 2")
    ds_extract(paths[i], csv)
    table <- c("previous", "current_ccd")[i]
    fields <- c(
      "DTXSID, CASRN, DTXCID, IDENTIFIER",
      paste(
        "DTXSID, PREFERRED_NAME, CASRN, DTXCID, INCHIKEY, IUPAC_NAME, MOLECULAR_FORMULA,",
        "AVERAGE_MASS, MONOISOTOPIC_MASS, SUBSTANCE_LAST_UPDATED,",
        "NULLIF(SMILES,'NULL') AS SMILES, NULLIF(QSAR_READY_SMILES,'NULL') AS QSAR_READY_SMILES,",
        "NULLIF(MS_READY_SMILES,'NULL') AS MS_READY_SMILES"
      )
    )[i]
    DBI::dbExecute(
      con,
      sprintf(
        "CREATE %s TABLE %s AS SELECT %s FROM read_csv(%s, header=true, delim=',',
       all_varchar=true, nullstr='', parallel=false, max_line_size=16777216)",
        if (i == 1) "TEMP" else "",
        table,
        fields,
        DBI::dbQuoteString(con, csv)
      )
    )
    unlink(csv)
    checks <- DBI::dbGetQuery(
      con,
      sprintf(
        "SELECT count(*) AS n, count(DISTINCT DTXSID) AS ids,
       count(*) FILTER (WHERE NOT regexp_full_match(DTXSID, 'DTXSID[0-9]+') OR CASRN IS NULL) AS bad
       FROM %s",
        table
      )
    )
    ds_log(dir, "Rows", checks$n, "distinct IDs", checks$ids, "invalid", checks$bad)
    if (checks$n != expected[i] || checks$ids != checks$n || checks$bad != 0) {
      stop("Unexpected aggregate. Verify the audited old/new ZIPs and their order.")
    }
  }
  if (ds_scalar(con, "SELECT count(*) FROM current_ccd JOIN previous USING (DTXSID)") != expected[3]) {
    stop("Snapshot overlap differs from the audit.")
  }
  ds_log(dir, "Selecting existing aliases for unchanged IDs.")
  DBI::dbExecute(
    con,
    "CREATE TABLE inherited AS
    WITH eligible AS (
      SELECT n.DTXSID, n.CASRN, o.IDENTIFIER
      FROM current_ccd n JOIN previous o USING (DTXSID)
      WHERE n.CASRN IS NOT DISTINCT FROM o.CASRN AND n.DTXCID IS NOT DISTINCT FROM o.DTXCID
    ), expanded AS (
      SELECT DTXSID, CASRN, trim(unnest(string_split(IDENTIFIER,'|'))) AS alias FROM eligible
    )
    SELECT DISTINCT DTXSID, alias FROM expanded
    WHERE alias NOT IN ('','-') AND CASRN IS DISTINCT FROM alias AND CASRN IS DISTINCT FROM upper(alias)"
  )
  DBI::dbExecute(con, "DROP TABLE previous")
  DBI::dbExecute(
    con,
    "CREATE TABLE queue AS
    SELECT DTXSID FROM current_ccd ANTI JOIN inherited USING (DTXSID) ORDER BY DTXSID"
  )
  DBI::dbExecute(con, "CREATE TABLE completed (DTXSID VARCHAR PRIMARY KEY, fetched_at TIMESTAMP)")
  DBI::dbExecute(con, "CREATE TABLE fetched (DTXSID VARCHAR, alias VARCHAR)")
  DBI::dbWriteTable(con, "source_info", data.frame(older = hashes[1], newer = hashes[2], format_version = 1L))
}

# ComptoxR's tidy output joins array elements using semicolons. Use its response
# observer so punctuation inside an individual identifier survives unchanged.
ds_fetch <- function(ids) {
  env <- get(".ComptoxREnv", asNamespace("ComptoxR"))
  observer <- env$probe_observer
  on.exit({
    env$probe_observer <- observer
  })
  response <- NULL
  env$probe_observer <- function(r) response <<- r
  result <- tryCatch(ComptoxR::ct_chemical_synonym_search_by_dtxsid_bulk(ids), error = identity)
  if (is.null(response)) {
    if (inherits(result, "specmill_call_error")) {
      stop("Check ComptoxR configuration and ctx_api_key.")
    }
    return(list(status = 0L))
  }
  status <- httr2::resp_status(response)
  wait <- tryCatch(suppressWarnings(httr2::resp_retry_after(response)), error = function(e) NA_real_)
  records <- if (status == 200L) {
    tryCatch(httr2::resp_body_json(response, simplifyVector = FALSE), error = function(e) NULL)
  }
  list(status = status, wait = wait, records = records)
}

# An explicit, correctly shaped record can have no aliases. An omitted ID
# remains pending, including when the server responds with an empty array.
ds_parse <- function(records, requested) {
  types <- c("valid", "good", "other", "beilstein", "alternate", "pcCode")
  if (!is.list(records) || is.null(records) || !is.null(names(records))) {
    return(NULL)
  }
  ids <- character(length(records))
  values <- vector("list", length(records))
  for (i in seq_along(records)) {
    x <- records[[i]]
    if (!is.list(x) || !all(c("dtxsid", types) %in% names(x)) || anyDuplicated(names(x))) {
      return(NULL)
    }
    id <- x[["dtxsid"]]
    if (!is.character(id) || length(id) != 1L || !id %in% requested) {
      return(NULL)
    }
    ids[i] <- id
    for (field in types) {
      a <- x[[field]]
      if (
        !is.null(a) &&
          (!is.list(a) ||
            !is.null(names(a)) ||
            !all(vapply(a, function(s) is.character(s) && length(s) == 1L && !is.na(s), logical(1))))
      ) {
        return(NULL)
      }
    }
    a <- unique(trimws(as.character(unlist(x[types], use.names = FALSE))))
    values[[i]] <- a[!a %in% c("", "-")]
  }
  if (anyDuplicated(ids)) {
    return(NULL)
  }
  list(
    ids = ids,
    aliases = data.frame(DTXSID = rep(ids, lengths(values)), alias = as.character(unlist(values, use.names = FALSE)))
  )
}

ds_pending <- function(con) {
  DBI::dbGetQuery(con, "SELECT DTXSID FROM queue ANTI JOIN completed USING (DTXSID) ORDER BY DTXSID")$DTXSID
}

ds_checkpoint <- function(con, batch) {
  DBI::dbWithTransaction(con, {
    if (nrow(batch$aliases)) {
      DBI::dbAppendTable(con, "fetched", batch$aliases)
    }
    DBI::dbAppendTable(con, "completed", data.frame(DTXSID = batch$ids, fetched_at = Sys.time()))
  })
}

ds_collect <- function(con, dir, fetch = ds_fetch, pause = Sys.sleep) {
  # Requery outstanding IDs on each pass. Partial successes never get refetched.
  sizes <- c(100L, 100L, 50L)
  failures <- 0L
  rejected <- 0L
  last_success <- Sys.time()
  for (pass in seq_along(sizes)) {
    ids <- ds_pending(con)
    if (!length(ids)) {
      return(invisible(0L))
    }
    if (pass > 1L) {
      pause(c(0, 60, 300)[pass])
    }
    ds_log(dir, "Pass", pass, "pending IDs", length(ids), "batch size", sizes[pass])
    groups <- unname(split(ids, ceiling(seq_along(ids) / sizes[pass])))
    saved <- 0L
    for (i in seq_along(groups)) {
      todo <- list(groups[[i]])
      while (length(todo)) {
        batch <- todo[[1]]
        todo <- todo[-1]
        attempts <- 0L
        repeat {
          attempts <- attempts + 1L
          r <- fetch(batch)
          status <- r$status
          if (status %in% c(401L, 403L)) {
            ds_log(dir, "Access rejected. HTTP", status)
            stop("CTX rejected access (401/403). Check credentials and network, then resume.")
          }
          parsed <- if (status == 200L) ds_parse(r$records, batch)
          if (!is.null(parsed)) {
            failures <- 0L
            rejected <- 0L
            last_success <- Sys.time()
            if (length(parsed$ids)) {
              ds_checkpoint(con, parsed)
            }
            saved <- saved + length(parsed$ids)
            pause(2)
            break
          }
          if (status %in% c(400L, 413L, 422L)) {
            rejected <- rejected + 1L
            if (rejected >= 16L) {
              ds_log(dir, "Repeated request rejection. HTTP", status)
              stop("Too many consecutive rejected requests. Check the API before resuming.")
            }
            if (length(batch) > 1L) {
              halves <- unname(split(batch, seq_along(batch) > length(batch) %/% 2L))
              todo <- c(halves, todo)
            } else {
              ds_log(dir, "Single ID rejected, left pending. HTTP", status)
            }
            pause(2)
            break
          }
          if (status >= 400L && status < 500L && !status %in% c(408L, 429L)) {
            ds_log(dir, "Unexpected HTTP status", status)
            stop("Unexpected CTX HTTP status ", status)
          }
          failures <- failures + 1L
          delay <- max(min(600, 10 * 2^min(failures - 1L, 6L)) + runif(1, 0, 3), as.numeric(r$wait), na.rm = TRUE)
          if (as.numeric(difftime(Sys.time(), last_success, units = "secs")) + delay > 43200) {
            ds_log(dir, "12-hour outage budget reached. Finishing a partial build.")
            return(length(ds_pending(con)))
          }
          ds_log(dir, "HTTP", status, "(0 = network, 200 = invalid payload). Retrying in seconds", ceiling(delay))
          pause(ceiling(delay))
          # Move a persistently bad batch behind healthy ones. Never discard IDs.
          if (attempts >= 3L && status != 429L && (i < length(groups) || status == 200L)) break
        }
      }
      if (i == 1L || i %% 10L == 0L || i == length(groups)) {
        ds_log(dir, "Pass", pass, "batch", i, "of", length(groups), "remaining IDs", length(ids) - saved)
      }
    }
  }
  length(ds_pending(con))
}

ds_finish <- function(con, dir, pending) {
  # Build into a fresh file, checkpoint and reopen read-only before giving it a final name.
  draft <- tempfile("building-", tmpdir = dir, fileext = ".duckdb")
  target <- if (pending) tempfile("incomplete-", tmpdir = dir, fileext = ".duckdb") else file.path(dir, "dsstox.duckdb")
  if (file.exists(target)) {
    stop("Destination already exists. No files replaced.")
  }
  ds_log(dir, "Building lookup and properties. Unresolved IDs", pending)
  DBI::dbExecute(con, sprintf("ATTACH %s AS built (STORAGE_VERSION 'v1.0.0')", DBI::dbQuoteString(con, draft)))
  DBI::dbExecute(
    con,
    "CREATE TABLE built.dsstox_properties AS
    SELECT DTXSID, DTXCID, AVERAGE_MASS, MONOISOTOPIC_MASS, QSAR_READY_SMILES, MS_READY_SMILES,
           SUBSTANCE_LAST_UPDATED
    FROM current_ccd ORDER BY DTXSID"
  )
  DBI::dbExecute(
    con,
    "CREATE TABLE built.dsstox AS
    WITH base AS (
      SELECT DTXSID, PREFERRED_NAME, CASRN, MOLECULAR_FORMULA, INCHIKEY, IUPAC_NAME, SMILES FROM current_ccd
    ), synonyms AS (
      SELECT * FROM inherited UNION ALL
      SELECT DISTINCT f.DTXSID, f.alias FROM fetched f JOIN current_ccd c USING (DTXSID)
      WHERE c.CASRN IS DISTINCT FROM f.alias AND c.CASRN IS DISTINCT FROM upper(f.alias)
    ), lookup AS (
      SELECT DTXSID, parent_col, values FROM base
        UNPIVOT (values FOR parent_col IN (PREFERRED_NAME,CASRN,MOLECULAR_FORMULA,INCHIKEY,IUPAC_NAME,SMILES))
      UNION ALL
      SELECT DISTINCT DTXSID, parent_col, values FROM
        (SELECT DTXSID, alias AS IDENTIFIER, upper(alias) AS ident_upper FROM synonyms)
        UNPIVOT (values FOR parent_col IN (ident_upper,IDENTIFIER))
    )
    SELECT DTXSID, parent_col, values, CASE parent_col
      WHEN 'PREFERRED_NAME' THEN 1 WHEN 'CASRN' THEN 2 WHEN 'MOLECULAR_FORMULA' THEN 3
      WHEN 'INCHIKEY' THEN 4 WHEN 'IUPAC_NAME' THEN 5 WHEN 'SMILES' THEN 6
      WHEN 'ident_upper' THEN 7 WHEN 'IDENTIFIER' THEN 8 END AS sort_order
    FROM lookup ORDER BY DTXSID, sort_order"
  )
  info <- DBI::dbReadTable(con, "source_info")
  meta <- c(
    build_date = as.character(Sys.Date()),
    builder = "ComptoxR local overnight",
    builder_version = as.character(utils::packageVersion("ComptoxR")),
    older_zip_sha256 = info$older,
    newer_zip_sha256 = info$newer,
    synonym_source = "Prior CCD aliases with matching CASRN and DTXCID, otherwise CTX excluding deleted",
    ctx_completed = ds_scalar(con, "SELECT count(*) FROM completed"),
    ctx_pending = pending,
    status = if (pending) "incomplete" else "complete"
  )
  DBI::dbWriteTable(
    con,
    "meta_stage",
    data.frame(key = names(meta), value = unname(meta)),
    temporary = TRUE,
    overwrite = TRUE
  )
  DBI::dbExecute(con, "CREATE TABLE built._metadata AS SELECT * FROM meta_stage")
  DBI::dbExecute(con, "CHECKPOINT built")
  DBI::dbExecute(con, "DETACH built")
  check <- DBI::dbConnect(duckdb::duckdb(), draft, read_only = TRUE)
  tryCatch(
    {
      DBI::dbExecute(check, "SET threads=2")
      DBI::dbExecute(check, "SET memory_limit='2GB'")
      expected <- ds_scalar(con, "SELECT count(*) FROM current_ccd")
      n <- ds_scalar(check, "SELECT count(*) FROM dsstox")
      properties <- ds_scalar(check, "SELECT count(*) FROM dsstox_properties")
      ids <- ds_scalar(check, "SELECT count(DISTINCT DTXSID) FROM dsstox")
      bad <- ds_scalar(check, "SELECT count(*) FROM dsstox WHERE sort_order IS NULL OR values IS NULL OR values=''")
      version <- ds_scalar(
        check,
        "SELECT tags['storage_version'] FROM duckdb_databases() WHERE database_name=current_database()"
      )
      stopifnot(expected == properties, ids == expected, n >= ids, bad == 0, startsWith(version, "v1.0.0"))
      ds_log(dir, "Validated IDs", ids, "lookup rows", n, "storage", version)
    },
    finally = DBI::dbDisconnect(check, shutdown = TRUE)
  )
  if (file.exists(target) || !file.rename(draft, target)) {
    stop("Could not finalize the checked database.")
  }
  ds_log(dir, if (pending) "INCOMPLETE. Resume to retry." else "COMPLETE.", basename(target))
  message("Database: ", target)
  invisible(target)
}

ds_run <- function(
  dir,
  paths = NULL,
  expected = c(1246399L, 1386492L, 1246383L),
  fetch = ds_fetch,
  pause = Sys.sleep,
  finish_only = FALSE
) {
  if (finish_only && !file.exists(file.path(dir, "progress.duckdb"))) {
    stop("No progress.duckdb in this folder. Select the original build folder.")
  }
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  dir <- normalizePath(dir, mustWork = TRUE)
  message("Local build folder: ", dir)
  con <- DBI::dbConnect(
    duckdb::duckdb(),
    file.path(dir, "progress.duckdb"),
    config = list(storage_compatibility_version = "v1.0.0")
  )
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  DBI::dbExecute(con, "SET threads=3")
  DBI::dbExecute(con, "SET memory_limit='3GB'")
  DBI::dbExecute(con, "SET preserve_insertion_order=false")
  ds_log(
    dir,
    "Overnight build v2. R",
    as.character(getRversion()),
    "DuckDB",
    as.character(utils::packageVersion("duckdb"))
  )
  initialized <- DBI::dbExistsTable(con, "source_info")
  if (finish_only && !initialized) {
    stop("The snapshot import did not finish. Import both ZIPs first.")
  }
  if (!initialized && is.null(paths) && interactive()) {
    choose <- function(label) {
      message("Select ", label, " CCD ZIP.")
      if (.Platform$OS.type == "windows") {
        path <- utils::choose.files(caption = paste("Select", label, "CCD ZIP"), multi = FALSE)
        if (!length(path)) {
          stop("No ZIP selected.")
        }
        return(path)
      }
      file.choose()
    }
    paths <- c(choose("OLDER"), choose("NEWER"))
  }
  if (!is.null(paths)) {
    if (length(paths) != 2L || !all(file.exists(paths))) {
      stop("Select two ZIPs, older first.")
    }
    hashes <- unname(vapply(paths, function(p) digest::digest(file = p, algo = "sha256"), character(1)))
  }
  if (initialized) {
    info <- DBI::dbReadTable(con, "source_info")
    if (info$format_version != 1L || (!is.null(paths) && !identical(hashes, c(info$older, info$newer)))) {
      stop("Different sources or checkpoint version. Choose a fresh work folder.")
    }
    if (file.exists(file.path(dir, "dsstox.duckdb"))) {
      if (length(ds_pending(con))) {
        stop("An unrelated output file exists. Check the build folder.")
      }
      ds_log(dir, "Already complete. No API calls made.")
      return(invisible(file.path(dir, "dsstox.duckdb")))
    }
    ds_log(dir, "Resuming existing snapshot pair.")
  } else {
    if (is.null(paths)) {
      stop("No initialized checkpoint here. Supply the two ZIPs.")
    }
    if (file.exists(file.path(dir, "dsstox.duckdb"))) {
      stop("Use a separate empty build folder.")
    }
    DBI::dbWithTransaction(con, ds_prepare(con, paths, hashes, dir, expected))
    DBI::dbExecute(con, "CHECKPOINT")
  }
  goal <- ds_scalar(con, "SELECT count(*) FROM queue")
  completed <- ds_scalar(con, "SELECT count(*) FROM completed")
  ds_log(dir, "API queue", goal, "saved", completed, "pending", goal - completed)
  pending <- if (finish_only) {
    ds_log(dir, "Building from the saved checkpoint. No API calls.")
    length(ds_pending(con))
  } else {
    ds_collect(con, dir, fetch, pause)
  }
  stopifnot(ds_scalar(con, "SELECT count(*) FROM completed") + pending == goal)
  ds_log(
    dir,
    "Confirmed API records",
    goal - pending,
    "including records without active aliases",
    ds_scalar(con, "SELECT count(*) FROM completed ANTI JOIN fetched USING (DTXSID)"),
    "unresolved IDs",
    pending
  )
  DBI::dbExecute(con, "CHECKPOINT")
  out <- ds_finish(con, dir, pending)
  if (pending && !finish_only) {
    stop("Some IDs remain unresolved. Rerun to retry only pending IDs.")
  }
  invisible(out)
}

ds_main <- function(args = if (interactive()) character() else commandArgs(trailingOnly = TRUE)) {
  dir <- Sys.getenv("DSSTOX_WORK_DIR", file.path(tools::R_user_dir("ComptoxR", "data"), "overnight"))
  paths <- NULL
  if (interactive() && !length(args) && file.exists(file.path(dir, "progress.duckdb"))) {
    choice <- utils::menu(
      c("Build now from saved results (offline)", "Resume CTX requests"),
      title = paste("Existing checkpoint in", dir)
    )
    if (!choice) {
      return(invisible(NULL))
    }
    args <- c("--finish-only", "--resume")[choice]
  }
  if (length(args) && args[1] %in% c("--resume", "--finish-only")) {
    if (length(args) > 2L) {
      stop("Usage: --resume or --finish-only followed by an optional work folder")
    }
    if (length(args) == 2L) dir <- args[2]
  } else if (length(args) %in% 2:3) {
    paths <- args[1:2]
    if (length(args) == 3L) dir <- args[3]
  } else if (length(args)) {
    stop("Supply old.zip new.zip, --resume or --finish-only followed by an optional work folder.")
  }
  for (pkg in c("ComptoxR", "DBI", "duckdb", "digest", "httr2")) {
    if (!requireNamespace(pkg, quietly = TRUE)) stop("Install required package: ", pkg)
  }
  if (utils::packageVersion("ComptoxR") < "4.0.9" || utils::packageVersion("duckdb") < "1.5.0") {
    stop("Use ComptoxR >= 4.0.9 and DuckDB >= 1.5.0.")
  }
  if (length(args) && args[1] == "--finish-only") {
    return(ds_run(dir, finish_only = TRUE))
  }
  if (!nzchar(Sys.getenv("ctx_api_key"))) {
    if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
      key <- rstudioapi::askForPassword("CTX API key for this run")
      if (length(key) == 1L && !is.na(key) && nzchar(key)) {
        Sys.setenv(ctx_api_key = key)
        on.exit(Sys.unsetenv("ctx_api_key"), add = TRUE)
      }
    }
    if (!nzchar(Sys.getenv("ctx_api_key"))) stop("Set ctx_api_key in your R environment before starting.")
  }
  if (
    isTRUE(getOption("comptoxr_native.dry_run")) ||
      tolower(Sys.getenv("COMPTOXR_NATIVE_DRY_RUN")) %in% c("true", "1", "yes")
  ) {
    stop("Disable ComptoxR dry-run mode before collecting synonyms.")
  }
  opts <- options(
    comptoxr_native.ct_request.batching = list(on_error = "stop"),
    comptoxr_native.request = list(timeout = 90, max_retries = 0L, preserve_errors = TRUE),
    ComptoxR.ctx_burl = "https://comptox.epa.gov/ctx-api/",
    comptoxr_native.run_verbose = FALSE
  )
  on.exit(options(opts), add = TRUE)
  old_limit <- Sys.getenv("batch_limit", unset = NA_character_)
  Sys.setenv(batch_limit = "100")
  on.exit(if (is.na(old_limit)) Sys.unsetenv("batch_limit") else Sys.setenv(batch_limit = old_limit), add = TRUE)
  tryCatch(ds_run(dir, paths), error = function(e) {
    if (dir.exists(dir)) {
      ds_log(dir, "Stopped. See the local console for details. Saved batches are retained.")
    }
    stop(e)
  })
}

if (interactive() || sys.nframe() == 0L) {
  ds_main()
}
