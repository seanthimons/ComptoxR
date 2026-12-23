# Tests for release database asset workflow launchers

asset_project_root <- function() {
  cwd <- getwd()
  if (file.exists(file.path(cwd, "DESCRIPTION")) && dir.exists(file.path(cwd, "R"))) {
    return(normalizePath(cwd, winslash = "/"))
  }

  root <- testthat::test_path("..", "..")
  if (file.exists(file.path(root, "DESCRIPTION")) && dir.exists(file.path(root, "R"))) {
    return(normalizePath(root, winslash = "/"))
  }

  normalizePath(getwd(), winslash = "/")
}

asset_project_path <- function(...) {
  file.path(asset_project_root(), ...)
}

asset_load_defs <- function(path, skip_calls) {
  env <- new.env(parent = globalenv())
  for (expr in parse(path)) {
    if (is.call(expr)) {
      call_name <- as.character(expr[[1]])[1]
      if (call_name %in% skip_calls) {
        next
      }
    }
    eval(expr, envir = env)
  }
  env
}

dsstox_build_defs <- function() {
  path <- asset_project_path("inst", "dsstox", "dsstox_build.R")
  if (!file.exists(path)) {
    path <- system.file("dsstox", "dsstox_build.R", package = "ComptoxR")
  }
  asset_load_defs(path, ".build_dsstox_db")
}

ecotox_build_script_path <- function() {
  source_path <- asset_project_path("inst", "ecotox", "ecotox_build.R")
  if (file.exists(source_path)) {
    return(source_path)
  }

  installed_path <- system.file("ecotox", "ecotox_build.R", package = "ComptoxR")
  testthat::skip_if(!nzchar(installed_path), "ECOTOX build script not available")
  installed_path
}

test_that("ToxVal data-raw launcher resolves the checkout build script", {
  launcher <- asset_project_path("data-raw", "toxval.R")
  testthat::skip_if_not(file.exists(launcher), "data-raw launcher is excluded from source tarballs")

  withr::local_dir(asset_project_root())
  env <- asset_load_defs(launcher, skip_calls = "source")
  expected <- asset_project_path("inst", "toxval", "toxval_build.R")

  testthat::expect_equal(
    normalizePath(env$.toxval_build_script(), winslash = "/"),
    normalizePath(expected, winslash = "/")
  )
})

test_that("ECOTOX release selector defaults to the newest ASCII release", {
  testthat::skip_if_not_installed("lubridate")
  testthat::skip_if_not_installed("stringr")
  env <- asset_load_defs(ecotox_build_script_path(), skip_calls = ".build_ecotox_db")
  withr::local_envvar(c(COMPTOXR_ECOTOX_RELEASE_ZIP = NA))

  selected <- env$.ecotox_select_ascii_zip(c(
    "ecotox_ascii_03_12_2026.zip",
    "ecotox_ascii_06_11_2026.zip"
  ))

  testthat::expect_equal(selected$file, "ecotox_ascii_06_11_2026.zip")
  testthat::expect_equal(as.character(selected$date), "2026-06-11")
  testthat::expect_false(selected$requested)
})

test_that("ECOTOX release selector honors explicit asset workflow release", {
  testthat::skip_if_not_installed("lubridate")
  testthat::skip_if_not_installed("stringr")
  env <- asset_load_defs(ecotox_build_script_path(), skip_calls = ".build_ecotox_db")
  withr::local_envvar(c(COMPTOXR_ECOTOX_RELEASE_ZIP = "ecotox_ascii_03_12_2026.zip"))

  selected <- env$.ecotox_select_ascii_zip(c(
    "ecotox_ascii_03_12_2026.zip",
    "ecotox_ascii_06_11_2026.zip"
  ))

  testthat::expect_equal(selected$file, "ecotox_ascii_03_12_2026.zip")
  testthat::expect_equal(as.character(selected$date), "2026-03-12")
  testthat::expect_true(selected$requested)
})

test_that("ECOTOX release selector rejects a missing explicit release", {
  testthat::skip_if_not_installed("lubridate")
  testthat::skip_if_not_installed("stringr")
  env <- asset_load_defs(ecotox_build_script_path(), skip_calls = ".build_ecotox_db")
  withr::local_envvar(c(COMPTOXR_ECOTOX_RELEASE_ZIP = "ecotox_ascii_03_12_2026.zip"))

  testthat::expect_error(
    env$.ecotox_select_ascii_zip("ecotox_ascii_06_11_2026.zip"),
    "Requested ECOTOX release was not found"
  )
})

test_that("DSSTox indexes literal names and identifiers but omits missing values", {
  skip_if_not_installed("readxl")
  skip_if_not_installed("readr")
  builder <- dsstox_build_defs()
  con <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))

  dir <- withr::local_tempdir()
  csv <- file.path(dir, "DSSToxCCDdump13.csv")
  tsv <- file.path(dir, "other.tsv")
  header <- "DTXSID,PREFERRED_NAME,CASRN,INCHIKEY,IUPAC_NAME,SMILES,MOLECULAR_FORMULA,IDENTIFIER"
  writeLines(
    c(
      header,
      "DTXSID3,Polymer,3-00-3,NA,NA,NA,NA,NA",
      "DTXSID4,NA,4-00-4,-,,NULL,Na,4-00-4 | Na | NA",
      "DTXSID5,No CAS,,key,control,,,Alias",
      "DTXSID7,CAS only,7-00-7,,,,,7-00-7 | 7-00-7"
    ),
    csv
  )
  tsv_rows <- c(paste0(header, ",MS_READY_SMILES"), "DTXSID6,Other,6-00-6,,NA,-,,NA,NULL")
  writeLines(chartr(",", "\t", tsv_rows), tsv)
  xlsx <- testthat::test_path("fixtures", "dsstox1.xlsx")
  builder$.dsstox_ingest(con, c(csv, tsv, xlsx))
  raw <- DBI::dbGetQuery(con, "SELECT * FROM dsstox_raw ORDER BY DTXSID")
  expect_identical(raw$IUPAC_NAME, c(NA, "NA", NA, NA, "control", "NA", NA))
  expect_identical(raw$IDENTIFIER, c(NA, "Na | NA", NA, "4-00-4 | Na | NA", "Alias", "NA", "7-00-7 | 7-00-7"))
  expect_identical(raw$SMILES, c(NA, "[Na]", NA, NA, NA, NA, NA))
  builder$.dsstox_properties(con)
  properties <- DBI::dbGetQuery(con, "SELECT * FROM dsstox_properties ORDER BY DTXSID")
  expect_identical(properties$DTXSID, raw$DTXSID)
  expect_identical(properties$MS_READY_SMILES, c(NA, NA, NA, NA, NA, "NULL", NA))
  expect_true(all(is.na(properties[c("DTXCID", "AVERAGE_MASS", "MONOISOTOPIC_MASS", "QSAR_READY_SMILES")])))

  builder$.dsstox_lookup(con)
  lookup <- DBI::dbReadTable(con, "dsstox")
  expect_setequal(lookup$values[lookup$DTXSID == "DTXSID1"], c("Excel blank", "1-00-1"))
  expect_setequal(lookup$values[lookup$DTXSID == "DTXSID3"], c("Polymer", "3-00-3"))
  expect_setequal(lookup$DTXSID[lookup$values == "NA"], c("DTXSID2", "DTXSID4", "DTXSID6"))
  expect_setequal(lookup$DTXSID[lookup$values == "Na"], c("DTXSID2", "DTXSID4"))
  expect_setequal(lookup$values[lookup$DTXSID == "DTXSID7"], c("CAS only", "7-00-7"))
  expect_true("Alias" %in% lookup$values)
  expect_equal(sum(lookup$values == "4-00-4"), 1L)
})

test_that("DSSTox saves only the five additional properties per source record alongside the lookup", {
  builder <- dsstox_build_defs()
  output_dir <- withr::local_tempdir()
  local_mocked_bindings(R_user_dir = function(...) output_dir, .package = "tools")
  local_mocked_bindings(
    .dsstox_latest_upstream_entry = function() list(id = "test", date_created = "2025-12-09"),
    .package = "ComptoxR"
  )
  builder$download.file <- function(url, destfile, ...) file.create(destfile)
  local_mocked_bindings(
    unzip = function(zipfile, exdir, ...) {
      writeLines(
        c(
          paste0(
            "DTXSID,PREFERRED_NAME,CASRN,DTXCID,INCHIKEY,IUPAC_NAME,SMILES,MOLECULAR_FORMULA,",
            "AVERAGE_MASS,MONOISOTOPIC_MASS,QSAR_READY_SMILES,MS_READY_SMILES,IDENTIFIER,EXTRA"
          ),
          "DTXSID1,Sodium,7440-23-5,DTXCID01,,,[Na],Na,22.990,22.98976928,[Na+],[Na+].[Cl-],Alias | Na,001",
          sprintf("DTXSID%d,Sodium,7440-23-5,NA,,,[Na],Na,NA,NA,NA,NULL,,NA", 2:10000)
        ),
        file.path(exdir, "DSSToxCCDdump1.csv")
      )
    },
    .package = "utils"
  )
  db <- withr::with_dir(output_dir, builder$.build_dsstox_db())
  con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))
  expect_identical(.db_storage_version(con), "v1.0.0")
  expect_setequal(DBI::dbListTables(con), c("dsstox", "dsstox_properties", "_metadata"))
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM dsstox_properties")$n, 10000)
  properties <- DBI::dbGetQuery(
    con,
    "SELECT * FROM dsstox_properties WHERE DTXSID IN ('DTXSID1', 'DTXSID2') ORDER BY DTXSID"
  )
  expect_identical(
    names(properties),
    c("DTXSID", "DTXCID", "AVERAGE_MASS", "MONOISOTOPIC_MASS", "QSAR_READY_SMILES", "MS_READY_SMILES")
  )
  expect_identical(properties$DTXCID, c("DTXCID01", NA))
  expect_identical(properties$AVERAGE_MASS, c("22.990", NA))
  expect_identical(properties$MONOISOTOPIC_MASS, c("22.98976928", NA))
  expect_identical(properties$QSAR_READY_SMILES, c("[Na+]", NA))
  expect_identical(properties$MS_READY_SMILES, c("[Na+].[Cl-]", NA))
  expect_identical(DBI::dbListFields(con, "dsstox"), c("DTXSID", "parent_col", "values", "sort_order"))
  smiles <- DBI::dbGetQuery(
    con,
    "SELECT d.values FROM dsstox d JOIN dsstox_properties p USING (DTXSID)
     WHERE p.DTXCID = 'DTXCID01' AND d.parent_col = 'SMILES'"
  )
  expect_identical(smiles$values, "[Na]")
  expect_equal(nrow(dss_query(c("22.990", "DTXCID01", "[Na+]", "[Na+].[Cl-]", "001"), con = con)), 0L)
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM dsstox WHERE values = 'Na'")$n, 10001)
})

test_that("ToxVal persists blank and dash cells as NULL without changing literal text", {
  skip_if_not_installed("readxl")
  skip_if_not_installed("janitor")
  path <- asset_project_path("inst", "toxval", "toxval_build.R")
  if (!file.exists(path)) {
    path <- system.file("toxval", "toxval_build.R", package = "ComptoxR")
  }
  builder <- asset_load_defs(path, ".build_toxval_db")
  builder$.TOXVAL_MIN_ROWS <- 2L
  fixture <- testthat::test_path("fixtures", "toxval.xlsx")
  local_mocked_bindings(
    req_perform = function(req, path = NULL, ...) {
      if (!is.null(path)) file.copy(fixture, path)
    },
    resp_body_json = function(...) list(list(filename = "toxval_all_res_toxval_v97_0_test.xlsx", id = "test")),
    .package = "httr2"
  )
  db <- file.path(withr::local_tempdir(), "toxval.duckdb")
  builder$.build_toxval_db(db)
  con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))
  expect_identical(.db_storage_version(con), "v1.0.0")
  rows <- DBI::dbGetQuery(con, "SELECT * FROM toxval ORDER BY dtxsid")
  expect_identical(rows$casrn, c(NA, "2-00-2"))
  expect_identical(rows$name, c(NA, "Na"))
  expect_identical(rows$exposure_form, c(NA, "NA"))
  expect_equal(rows$year, c(NA, 2026))
})
