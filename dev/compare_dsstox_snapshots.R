# Offline DSSTox snapshot audit, base R only.
# Windows: source this file in RStudio, then select the older and newer ZIPs.
# CLI: Rscript --vanilla dev/compare_dsstox_snapshots.R old.zip new.zip
# A single CLI path runs an inventory only. CSV and TSV also work directly.
# Logs contain headers and counts. Review the log before sharing it.
local({
  choose <- function(label) {
    message("Choose the ", label, " DSSTox ZIP, CSV or TSV.")
    if (.Platform$OS.type == "windows") {
      return(utils::choose.files(caption = paste("Choose", label, "DSSTox snapshot"), multi = FALSE))
    }
    file.choose()
  }
  paths <- if (interactive()) {
    first <- choose("OLDER")
    if (!length(first)) {
      stop("No snapshot selected.")
    }
    c(first, choose("NEWER (Cancel for inventory only)"))
  } else {
    commandArgs(trailingOnly = TRUE)
  }
  if (!length(paths) || length(paths) > 2L) {
    stop("Supply one or two snapshots, older first.")
  }

  log_dir <- if (file.access(getwd(), 2L) == 0L) getwd() else path.expand("~")
  log_file <- tempfile(format(Sys.time(), "dsstox-audit-%Y%m%d-%H%M%S-"), log_dir, ".log")
  message("Audit log: ", log_file)
  log_line <- function(...) {
    line <- paste(format(Sys.time(), "%H:%M:%S"), paste(c(...), collapse = " "))
    cat(line, "\n", file = log_file, append = TRUE, sep = "")
    message(line)
  }

  # Never copy raw parser messages (which can contain a complete CSV row) into the log.
  diagnostic <- function(e) {
    hints <- c(
      "permission denied|access is denied" = "access denied",
      "cannot open|cannot be opened|cannot be read" = "cannot open input",
      "invalid multibyte|invalid UTF|invalid input" = "encoding problem",
      "embedded nul" = "embedded NUL",
      "allocate|memory" = "memory allocation failed",
      "did not have|columns|fields|line .* elements" = "inconsistent columns",
      "quote|quoted" = "quoting problem",
      "incomplete final line" = "missing final newline",
      "crc|unzip|compressed" = "archive error"
    )
    for (i in seq_along(hints)) {
      if (grepl(names(hints)[i], conditionMessage(e), ignore.case = TRUE)) return(hints[[i]])
    }
    class(e)[1]
  }

  # Match the CCD lookup rules: exclude the primary CAS number and whole-field
  # placeholders. Preserve case-sensitive Na and NA embedded in synonym lists.
  has_alias <- function(x, cas) {
    x <- trimws(x)
    idx <- which(!is.na(x) & !x %in% c("", "-", "NA"))
    ok <- logical(length(x))
    if (!length(idx)) {
      return(ok)
    }
    tokens <- strsplit(x[idx], "|", fixed = TRUE)
    row <- rep.int(seq_along(idx), lengths(tokens))
    value <- trimws(unlist(tokens, use.names = FALSE))
    rn <- cas[idx][row]
    keep <- !value %in% c("", "-") & (is.na(rn) | value != rn)
    ok[idx] <- tabulate(row[keep], nbins = length(idx)) > 0L
    ok
  }

  clean <- function(x) {
    x <- trimws(x)
    x[x %in% c("", "-", "NA", "NULL")] <- NA_character_
    x
  }
  # Diagnose split-file NA tokens without keeping or logging chemical names.
  iupac_kind <- function(x) {
    trimmed <- trimws(x)
    kind <- rep("other text", length(x))
    kind[which(trimmed == "Na")] <- "mixed-case Na"
    kind[which(trimmed == "NA")] <- "padded NA"
    kind[which(trimmed == "")] <- "whitespace"
    kind[which(x == "")] <- "blank"
    kind[which(x == "NA")] <- "NA text"
    kind[is.na(x)] <- "column unavailable"
    kind
  }
  extract_keys <- function(d, keys) {
    field <- function(options) {
      i <- which(keys %in% options)
      if (length(i) > 1L) {
        log_line("Ambiguous mapping to", options[1])
        stop("More than one column matches the same field.")
      }
      if (!length(i)) {
        return(rep(NA_character_, nrow(d)))
      }
      d[[i]]
    }
    rn <- clean(field(c("CASRN", "CAS", "CASNUMBER", "CASREGISTRYNUMBER")))
    synonyms <- field(alias_keys)
    data.frame(
      id = trimws(field("DTXSID")),
      cas = rn,
      cid = clean(field("DTXCID")),
      aliases = has_alias(synonyms, rn),
      iupac_kind = iupac_kind(field("IUPACNAME")),
      stringsAsFactors = FALSE
    )
  }

  alias_keys <- c("IDENTIFIER", "IDENTIFIERS", "SYNONYM", "SYNONYMS", "SYNONYMLIST")

  report_tokens <- function(tables, label) {
    schemas <- vapply(tables, function(x) x$schema, character(1))
    for (schema in unique(schemas)) {
      group <- tables[schemas == schema]
      stats <- Reduce("+", lapply(group, function(x) x$stats))
      log_line(label, "whole-field token counts before normalization", schema)
      fields <- strsplit(schema, ", ", fixed = TRUE)[[1]]
      for (i in seq_along(fields)) {
        log_line(fields[i], paste(rownames(stats), stats[, i], sep = "="))
      }
    }
  }

  # Archive names vary between releases. Equal row counts only identify a
  # candidate aggregate. Check both sides independently before dropping it.
  select_records <- function(tables) {
    records <- lapply(tables, function(x) x$records)
    sizes <- vapply(records, nrow, integer(1))
    largest <- which.max(sizes)
    if (length(tables) >= 3L && sizes[largest] == sum(sizes[-largest])) {
      full <- records[[largest]]
      parts <- do.call(rbind, records[-largest])
      m <- match(parts$id, full$id)
      if (!anyNA(m) && !anyDuplicated(full$id) && !anyDuplicated(parts$id)) {
        log_line(
          "Table",
          tables[[largest]]$index,
          "and",
          length(tables) - 1L,
          "splits cover the same unique DTXSIDs",
          nrow(parts)
        )
        report_tokens(tables[largest], "Aggregate")
        report_tokens(tables[-largest], "Splits")
        aggregate_kind <- full$iupac_kind[m]
        split_kind <- parts$iupac_kind
        counts <- table(aggregate_kind[split_kind == "NA text"])
        for (kind in names(counts)) {
          log_line("IUPAC_NAME NA text in splits, aggregate category", kind, counts[[kind]])
        }
        log_line(
          "IUPAC_NAME NA text in aggregate and blank in splits",
          sum(aggregate_kind == "NA text" & split_kind == "blank")
        )
        for (key in c("cas", "cid", "aliases")) {
          a <- full[[key]][m]
          b <- parts[[key]]
          mismatches <- sum(xor(is.na(a), is.na(b)) | (!is.na(a) & !is.na(b) & a != b))
          if (mismatches) {
            log_line("Aggregate and splits disagree on", key, "for IDs", mismatches)
            stop("Conflicting copies. Check the audit log.")
          }
        }
        log_line("CASRN, DTXCID and alias availability agree. Using splits once.")
        return(parts)
      }
      log_line("Sizes suggest an aggregate but unique ID sets do not match. Checking all rows.")
    }
    report_tokens(tables, "All tables")
    do.call(rbind, records)
  }

  snapshot <- function(path, label) {
    log_line(label, "snapshot, bytes", file.size(path))
    zipped <- tolower(tools::file_ext(path)) == "zip"
    members <- if (zipped) utils::unzip(path, list = TRUE)$Name else path
    members <- members[!grepl("(^|/)__MACOSX/|(^|/)[.]_", members)]
    ext <- tolower(tools::file_ext(members))
    files <- members[ext %in% c("csv", "tsv")]
    log_line(
      "CSV",
      sum(ext == "csv"),
      "TSV",
      sum(ext == "tsv"),
      "workbooks",
      sum(ext %in% c("xlsx", "xls")),
      "nested ZIPs",
      sum(ext == "zip")
    )
    if (!length(files)) {
      log_line("No CSV/TSV files. Check the archive format.")
      stop("No CSV or TSV found.")
    }
    if (any(ext %in% c("xls", "xlsx", "zip"))) {
      log_line("Only CSV/TSV members are included. Check for additional data in other formats.")
    }
    if (anyDuplicated(files)) {
      log_line("Duplicate archive member names.")
      stop("Cannot safely distinguish ZIP entries.")
    }
    # Keep counts separate until we know which tables describe the same IDs.
    schemas <- character()
    tables <- lapply(seq_along(files), function(k) {
      member <- files[k]
      log_line("Opening table", k, "of", length(files))
      con <- if (zipped) unz(path, member, open = "r") else file(path, open = "r")
      on.exit(close(con))
      rows <- 0L
      finished <- FALSE
      on.exit(
        {
          if (!finished) log_line("Stopped at table", k, "after", rows, "complete rows")
        },
        add = TRUE
      )
      read_chunk <- function(...) {
        utils::read.csv(
          con,
          sep = if (grepl("[.]tsv$", member, ignore.case = TRUE)) "\t" else ",",
          check.names = FALSE,
          row.names = NULL,
          na.strings = character(),
          encoding = "UTF-8",
          fill = FALSE,
          colClasses = "character",
          nrows = 25000L,
          ...
        )
      }
      d <- read_chunk()
      headers <- sub("^\ufeff", "", names(d))
      keys <- gsub("[^A-Z0-9]", "", toupper(headers))
      keys[keys == "DSSTOXSUBSTANCEID"] <- "DTXSID"
      keys[keys == "DSSTOXCOMPOUNDID"] <- "DTXCID"
      if (!"DTXSID" %in% keys) {
        log_line("Skipped table without a recognized DTXSID header. Columns", length(headers))
        finished <- TRUE
        return(NULL)
      }
      # Keep unexpected delimiters, control characters and long text out of the log.
      safe <- grepl("^[A-Za-z][A-Za-z0-9_ ./()-]{0,79}$", headers)
      headers[!safe] <- paste0("unknown_", which(!safe))
      schema <- paste(headers, collapse = ", ")
      if (!schema %in% schemas) {
        schemas <<- c(schemas, schema)
        log_line("Headers", schema)
        if (!any(keys %in% alias_keys)) {
          log_line("No recognized synonym column. Treating aliases as absent for this schema.")
        }
      }
      chunks <- list()
      totals <- NULL
      repeat {
        if (!nrow(d)) {
          break
        }
        chunks[[length(chunks) + 1L]] <- extract_keys(d, keys)
        stats <- vapply(
          d,
          function(x) {
            c(blank = sum(x == ""), dash = sum(x == "-"), NA_text = sum(x == "NA"), NULL_text = sum(x == "NULL"))
          },
          numeric(4)
        )
        totals <- if (is.null(totals)) stats else totals + stats
        rows <- rows + nrow(d)
        if (rows %% 100000L == 0L && nrow(d) == 25000L) {
          log_line("Rows parsed in table", k, rows)
        }
        if (nrow(d) < 25000L) {
          break
        }
        d <- read_chunk(header = FALSE, col.names = headers)
      }
      log_line("Completed table", k, "rows", rows)
      finished <- TRUE
      if (!rows) {
        return(NULL)
      }
      list(index = k, schema = schema, stats = totals, records = do.call(rbind, chunks))
    })
    tables <- Filter(Negate(is.null), tables)
    if (!length(tables)) {
      log_line("No nonempty table with a recognized DTXSID column.")
      stop("No DSSTox records recognized.")
    }
    log_line("Tables with records", length(tables), "of", length(files))
    x <- select_records(tables)
    x$iupac_kind <- NULL
    valid <- grepl("^DTXSID[0-9]+$", x$id)
    duplicates <- duplicated(x$id) | duplicated(x$id, fromLast = TRUE)
    log_line("Rows", nrow(x), "invalid DTXSID rows", sum(!valid))
    log_line("Distinct valid IDs", length(unique(x$id[valid])))
    log_line("Repeated valid IDs", length(unique(x$id[valid & duplicates])))
    log_line("Rows with usable aliases", sum(x$aliases))
    if (any(!valid | duplicates)) {
      return(NULL)
    }
    x
  }

  compare <- function(old, new) {
    if (is.null(old) || is.null(new)) {
      log_line("Join withheld. Check invalid or repeated DTXSIDs.")
      stop("Resolve invalid or repeated IDs before joining.")
    }
    m <- match(new$id, old$id)
    shared <- !is.na(m)
    changes <- function(field, label) {
      a <- old[[field]][m]
      b <- new[[field]]
      replaced <- !is.na(a) & !is.na(b) & a != b
      gained <- shared & is.na(a) & !is.na(b)
      lost <- shared & !is.na(a) & is.na(b)
      log_line("Changed", label, "(both populated)", sum(replaced))
      log_line("Shared IDs gaining", label, sum(gained))
      log_line("Shared IDs losing", label, sum(lost))
      list(replaced = replaced, transition = gained | lost)
    }
    log_line("Shared IDs", sum(shared))
    log_line("New IDs", sum(!shared))
    log_line("Retired IDs", nrow(old) - sum(shared))
    cas <- changes("cas", "CASRN")
    cid <- changes("cid", "DTXCID")
    # Preserve the v2 estimate, then isolate the additional IDs affected by
    # a missing-to-populated or populated-to-missing change in either key.
    reusable <- shared & old$aliases[m] & !cas$replaced & !cid$replaced
    needs <- !new$aliases & !reusable
    review <- !new$aliases & reusable & (cas$transition | cid$transition)
    log_line("Both populated keys changed on the same ID", sum(cas$replaced & cid$replaced))
    log_line("Already have aliases in newer snapshot", sum(new$aliases))
    log_line("Candidates to inherit older aliases", sum(!new$aliases & reusable))
    log_line("New IDs needing aliases", sum(needs & !shared))
    log_line("Shared IDs lacking aliases in both", sum(needs & shared & !old$aliases[m]))
    log_line("Withheld for changed CASRN or DTXCID", sum(needs & shared & old$aliases[m]))
    log_line("Total candidate synonym lookups", sum(needs))
    log_line("Batches at 100 IDs each", ceiling(sum(needs) / 100))
    log_line("Additional inheritance candidates gaining or losing a key", sum(review))
    log_line("Lookup total if those IDs are refreshed too", sum(needs | review))
    log_line("Batches including those IDs at 100 each", ceiling(sum(needs | review) / 100))
  }

  log_line("DSSTox audit v3", R.version.string, R.version$platform)
  tryCatch(
    withCallingHandlers(
      {
        if (anyDuplicated(normalizePath(paths, mustWork = TRUE))) {
          log_line("Same file selected twice.")
          stop("Choose two different snapshots.")
        }
        old <- snapshot(paths[1], if (length(paths) == 1L) "Single" else "Older")
        if (length(paths) == 2L) {
          new <- snapshot(paths[2], "Newer")
          compare(old, new)
        }
        log_line("COMPLETE")
      },
      warning = function(w) {
        hint <- diagnostic(w)
        log_line("WARNING", hint)
        if (hint != "missing final newline") {
          stop("Check parser warning before comparing snapshots.")
        }
        invokeRestart("muffleWarning")
      }
    ),
    error = function(e) {
      log_line("FAILED", diagnostic(e))
      stop(e)
    }
  )
})
