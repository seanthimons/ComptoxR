# DSSTox Database Build Pipeline
# ================================
# Stores DSSTox properties and a long-form lookup in DuckDB.
# Output: tools::R_user_dir("ComptoxR", "data") / dsstox.duckdb
#
# Usage:
#   Rscript data-raw/dsstox.R
#   — or —
#   dss_install()  (from within ComptoxR)

.dsstox_load_db_version_helpers <- function() {
  env <- parent.frame()
  helper_path <- file.path(getwd(), "R", "z_db_version.R")
  if (file.exists(helper_path)) {
    sys.source(helper_path, envir = env)
    return(invisible(TRUE))
  }

  if ("ComptoxR" %in% loadedNamespaces()) {
    ns <- asNamespace("ComptoxR")
    for (fn in c(
      ".DB_STORAGE_VERSION",
      ".dsstox_latest_upstream_entry",
      ".dsstox_upstream_version_from_entry",
      ".db_is_missing_string",
      ".db_local_recorded_version",
      ".db_write_version_sidecar"
    )) {
      assign(fn, get(fn, envir = ns), envir = env)
    }
    return(invisible(TRUE))
  }

  cli::cli_abort("Shared database version helper layer not available.")
}

.build_dsstox_db <- function() {
  # -- Configuration ----------------------------------------------------------

  .dsstox_load_db_version_helpers()

  output_dir <- tools::R_user_dir("ComptoxR", "data")
  output_path <- file.path(output_dir, "dsstox.duckdb")

  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }

  # -- Staleness check --------------------------------------------------------

  if (file.exists(output_path)) {
    file_age_days <- as.numeric(
      difftime(Sys.time(), file.info(output_path)$mtime, units = "days")
    )
    if (file_age_days <= 180) {
      cli::cli_alert_success(
        "DSSTox database is up-to-date ({round(file_age_days)} days old). Skipping rebuild."
      )
      existing_version <- tryCatch(
        .db_local_recorded_version("dsstox", path = output_path),
        error = function(e) NA_character_
      )
      if (!.db_is_missing_string(existing_version)) {
        .db_write_version_sidecar(output_path, existing_version)
      }
      return(invisible(output_path))
    } else {
      cli::cli_alert_warning(
        "DSSTox database is {round(file_age_days)} days old. Rebuilding."
      )
    }
  }

  # -- Download from Clowder -------------------------------------------------

  cli::cli_alert_info("Fetching file list from Clowder...")

  dss_entry <- .dsstox_latest_upstream_entry()
  dss_version <- .dsstox_upstream_version_from_entry(dss_entry)

  # -- Download & extract -----------------------------------------------------

  raw_dir <- tempfile("dsstox_raw_")
  if (!dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)) {
    cli::cli_abort(c(
      "Failed to create temporary work directory.",
      "x" = "Path: {.path {raw_dir}}",
      "i" = "Check Windows temp directory permissions or antivirus settings.",
      "i" = "You can also provide a pre-built file: {.code dss_install(source = 'path/to/dsstox.duckdb')}"
    ))
  }
  on.exit(unlink(raw_dir, recursive = TRUE), add = TRUE)

  zip_path <- file.path(raw_dir, "dsstox.zip")
  old_timeout <- getOption("timeout")
  options(timeout = 3600)
  on.exit(options(timeout = old_timeout), add = TRUE)
  download.file(
    url = paste0("https://clowder.edap-cluster.com/api/files/", dss_entry$id, "/blob"),
    destfile = zip_path,
    mode = "wb",
    quiet = FALSE
  )

  utils::unzip(zip_path, exdir = raw_dir)
  file.remove(zip_path)

  # -- Resolve data files -----------------------------------------------------

  all_data_files <- list.files(
    raw_dir,
    pattern = "\\.(csv|xlsx?|tsv)$",
    full.names = TRUE,
    recursive = TRUE,
    ignore.case = TRUE
  )

  if (length(all_data_files) == 0) {
    cli::cli_abort("No data files found in extracted archive.")
  }

  # Prefer split files over monolithic dump to avoid double-counting
  file_basenames <- tools::file_path_sans_ext(basename(all_data_files))
  is_split <- grepl("\\d+$", file_basenames)

  if (any(is_split) && !all(is_split)) {
    cli::cli_alert_info(
      "Found both aggregate and split files. Using {sum(is_split)} split files."
    )
    data_files <- all_data_files[is_split]
  } else {
    data_files <- all_data_files
  }

  # -- DuckDB pipeline --------------------------------------------------------

  # Remove existing DB if present (we're rebuilding)
  if (file.exists(output_path)) {
    file.remove(output_path)
  }

  dsstox_db <- DBI::dbConnect(
    duckdb::duckdb(),
    dbdir = output_path,
    read_only = FALSE,
    config = list(storage_compatibility_version = .DB_STORAGE_VERSION)
  )
  on.exit(DBI::dbDisconnect(dsstox_db, shutdown = TRUE), add = TRUE)

  .dsstox_ingest(dsstox_db, data_files)
  raw_count <- DBI::dbGetQuery(dsstox_db, "SELECT count(*) AS n FROM dsstox_raw")$n
  cli::cli_alert_success("Loaded {format(raw_count, big.mark = ',')} raw rows.")

  expected_min <- length(data_files) * 10000L
  if (raw_count < expected_min) {
    cli::cli_abort(c(
      "Row count sanity check failed.",
      "x" = "Loaded {format(raw_count, big.mark=',')} rows from {length(data_files)} files.",
      "i" = "Expected at least {format(expected_min, big.mark=',')}."
    ))
  }

  .dsstox_properties(dsstox_db)
  .dsstox_lookup(dsstox_db)
  final_count <- DBI::dbGetQuery(dsstox_db, "SELECT count(*) AS n FROM dsstox")$n
  cli::cli_alert_success("Built dsstox table: {format(final_count, big.mark = ',')} rows.")

  metadata <- data.frame(
    key = c("build_date", "dsstox_release_date", "dsstox_clowder_id", "builder", "builder_version"),
    value = c(
      as.character(Sys.Date()),
      dss_entry$date_created[[1]],
      dss_entry$id[[1]],
      "ComptoxR",
      as.character(utils::packageVersion("ComptoxR"))
    ),
    stringsAsFactors = FALSE
  )
  DBI::dbWriteTable(dsstox_db, "_metadata", metadata, overwrite = TRUE)
  .db_write_version_sidecar(output_path, dss_version)

  cli::cli_alert_success("DSSTox database saved to {.path {output_path}}")

  invisible(output_path)
}

.dsstox_ingest <- function(dsstox_db, data_files) {
  # Partition by format
  file_exts <- tolower(tools::file_ext(data_files))
  csv_files <- data_files[file_exts %in% c("csv", "tsv")]
  xlsx_files <- data_files[file_exts %in% c("xlsx", "xls")]

  # Convert XLSX/XLS to temp CSVs
  if (length(xlsx_files) > 0) {
    cli::cli_alert_info("Converting {length(xlsx_files)} Excel file(s) to CSV.")
    converted_csvs <- vapply(
      xlsx_files,
      function(f) {
        tmp <- tempfile(fileext = ".csv")
        df <- readxl::read_excel(f, col_types = "text", na = c("-", ""))
        readr::write_csv(df, tmp, na = "")
        tmp
      },
      character(1),
      USE.NAMES = FALSE
    )
    on.exit(unlink(converted_csvs), add = TRUE)
    csv_files <- c(csv_files, converted_csvs)
  }

  if (length(csv_files) == 0) {
    cli::cli_abort("No ingestible data files found after format resolution.")
  }

  cli::cli_alert_info("Ingesting {length(csv_files)} file(s) via DuckDB.")

  # The EPA CCD CSV dump uses whole-field NA for missing structure data
  # and identifier lists. Other exports and individual synonyms can contain
  # literal NA. Normalize before splitting or uppercasing (Na is sodium).
  csv_list_sql <- paste(DBI::dbQuoteString(dsstox_db, csv_files), collapse = ", ")
  DBI::dbExecute(
    dsstox_db,
    paste0(
      "CREATE TEMP TABLE dsstox_raw AS
       WITH source AS (
         SELECT *, regexp_full_match(parse_filename(__source_file), 'DSSToxCCDdump[0-9]*[.]csv', 'i') AS __ccd
         FROM read_csv(
           [",
      csv_list_sql,
      "],
           filename = '__source_file',
           all_varchar = true,
           union_by_name = true,
           parallel = false,
           null_padding = true,
           nullstr = ['-', '']
         )
         -- Supply typed NULLs for optional columns missing from every input file.
         UNION ALL BY NAME
         SELECT NULL::VARCHAR AS DTXCID, NULL::VARCHAR AS AVERAGE_MASS,
                NULL::VARCHAR AS MONOISOTOPIC_MASS, NULL::VARCHAR AS QSAR_READY_SMILES,
                NULL::VARCHAR AS MS_READY_SMILES
         WHERE false
       )
       SELECT DTXSID, PREFERRED_NAME, CASRN,
              CASE WHEN __ccd AND INCHIKEY = 'NA' THEN NULL ELSE INCHIKEY END AS INCHIKEY,
              CASE WHEN __ccd AND IUPAC_NAME = 'NA' THEN NULL ELSE IUPAC_NAME END AS IUPAC_NAME,
              CASE WHEN __ccd AND SMILES IN ('NA', 'NULL') THEN NULL ELSE SMILES END AS SMILES,
              CASE WHEN __ccd AND MOLECULAR_FORMULA = 'NA' THEN NULL ELSE MOLECULAR_FORMULA END AS MOLECULAR_FORMULA,
              CASE WHEN __ccd AND IDENTIFIER = 'NA' THEN NULL ELSE IDENTIFIER END AS IDENTIFIER,
              CASE WHEN __ccd AND DTXCID = 'NA' THEN NULL ELSE DTXCID END AS DTXCID,
              CASE WHEN __ccd AND AVERAGE_MASS = 'NA' THEN NULL ELSE AVERAGE_MASS END AS AVERAGE_MASS,
              CASE WHEN __ccd AND MONOISOTOPIC_MASS = 'NA' THEN NULL ELSE MONOISOTOPIC_MASS END AS MONOISOTOPIC_MASS,
              CASE WHEN __ccd AND QSAR_READY_SMILES IN ('NA', 'NULL') THEN NULL
                   ELSE QSAR_READY_SMILES END AS QSAR_READY_SMILES,
              CASE WHEN __ccd AND MS_READY_SMILES IN ('NA', 'NULL') THEN NULL
                   ELSE MS_READY_SMILES END AS MS_READY_SMILES
       FROM source"
    )
  )
}

.dsstox_properties <- function(dsstox_db) {
  DBI::dbExecute(
    dsstox_db,
    "CREATE TABLE dsstox_properties AS
     SELECT DTXSID, DTXCID, AVERAGE_MASS, MONOISOTOPIC_MASS, QSAR_READY_SMILES, MS_READY_SMILES
     FROM dsstox_raw
     ORDER BY DTXSID"
  )
}

.dsstox_lookup <- function(dsstox_db) {
  # Transform to long form
  DBI::dbExecute(
    dsstox_db,
    "CREATE TABLE dsstox AS
   WITH
   synonyms AS (
     SELECT DTXSID, CASRN, TRIM(unnest(string_split(IDENTIFIER, '|'))) AS ident
     FROM dsstox_raw
   ),
   unpivoted AS (
     SELECT DISTINCT DTXSID, parent_col, values
     FROM dsstox_raw
     UNPIVOT (
       values FOR parent_col IN (
         PREFERRED_NAME, CASRN, MOLECULAR_FORMULA, INCHIKEY, IUPAC_NAME, SMILES
       )
     )
     UNION ALL
     SELECT DISTINCT DTXSID, parent_col, values
     FROM (
       SELECT DTXSID, ident AS IDENTIFIER, UPPER(ident) AS ident_upper
       FROM synonyms
       WHERE ident NOT IN ('', '-')
         AND CASRN IS DISTINCT FROM ident
         AND CASRN IS DISTINCT FROM UPPER(ident)
     )
     UNPIVOT (values FOR parent_col IN (ident_upper, IDENTIFIER))
   )
   SELECT
     DTXSID, parent_col, values,
     CASE parent_col
       WHEN 'PREFERRED_NAME'    THEN 1
       WHEN 'CASRN'             THEN 2
       WHEN 'MOLECULAR_FORMULA' THEN 3
       WHEN 'INCHIKEY'          THEN 4
       WHEN 'IUPAC_NAME'        THEN 5
       WHEN 'SMILES'            THEN 6
       WHEN 'ident_upper'       THEN 7
       WHEN 'IDENTIFIER'        THEN 8
     END AS sort_order
   FROM unpivoted
   ORDER BY DTXSID, sort_order"
  )
}

.build_dsstox_db()
