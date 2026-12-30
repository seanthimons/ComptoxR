calculation_wire <- readRDS(test_path("fixtures/calculation-http.rds"))
calculation_names <- c(
  "chemi_descriptors", "chemi_descriptors_bulk",
  "chemi_padel", "chemi_padel_bulk",
  "chemi_rdkit", "chemi_rdkit_bulk",
  "chemi_webtest", "chemi_webtest_bulk",
  "chemi_mordred", "chemi_mordred_bulk",
  "chemi_webtest_predict", "chemi_webtest_predict_bulk"
)

calculation_args <- function(name, output = 'wide') {
  args <- list('CCO', output = output)
  if (grepl('rdkit', name)) {
    args$bits <- 2L
  }
  if (grepl('^chemi_descriptors', name)) {
    args$type <- 'padel'
  }
  if (grepl("predict", name)) {
    args[[if (endsWith(name, "_bulk")) "endpoints" else "endpoint"]] <- "LC50"
  }
  args
}

test_that("calculations retain output, input mapping, request options and hook stages", {
  cases <- readRDS(test_path("fixtures/calculation-responses.rds"))
  expect_length(cases, 222L)
  expect_setequal(names(calculation_wire), calculation_names)
  expect_setequal(unique(vapply(cases, `[[`, "", "name")), calculation_names)
  withr::local_options(list(ComptoxR.chemi_burl = "https://calculation.invalid/api"))
  original_hook <- get("run_hook", asNamespace("ComptoxR"))
  local_mocked_bindings(
    chemi_resolver_lookup_bulk = function(ids, ...) {
      lapply(ids, function(id) list(result = "FOUND", chemical = list(canonicalSmiles = "CCO")))
    },
    run_hook = function(name, stage, data) {
      stages <<- c(stages, stage)
      original_hook(name, stage, data)
    },
    .package = "ComptoxR"
  )
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(
        url = req$url,
        accept = req$headers$Accept,
        body = req$body$data
      )
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = "application/json"),
        body = charToRaw(case$payload)
      )
    },
    .package = "httr2"
  )

  for (case in cases) {
    requests <- list()
    warnings <- stages <- character()
    info <- paste(case$name, deparse1(case$args), substr(case$payload, 1, 35))
    value <- withCallingHandlers(
      tryCatch(do.call(getExportedValue("ComptoxR", case$name), case$args), error = identity),
      warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w))
        invokeRestart("muffleWarning")
      }
    )
    if (is.null(case$expected$error)) {
      expect_identical(value, case$expected$value, info = info)
    } else {
      error <- case$expected$error
      expected_class <- if ("missingArgError" %in% error$class) "missingArgError" else error$class[[1]]
      expect_true(inherits(value, expected_class), info = info)
      expect_identical(value$location, error$location, info = info)
      expect_identical(class(value$parent), error$parent, info = info)
    }
    expect_identical(warnings, case$expected$warnings, info = info)
    expect_identical(requests, case$wire, info = info)
    if (!is.null(case$stages)) expect_identical(stages, case$stages, info = info)
  }
})

test_that('calculation HTTP and transport errors keep received conditions and hard 401', {
  withr::local_options(list(ComptoxR.chemi_burl = 'https://calculation.invalid/api'))
  for (name in calculation_names) {
    for (status in c(404L, 500L, 401L, 0L)) {
      local({
        sentinel <- errorCondition('transport sentinel', class = 'httr2_failure')
        local_mocked_bindings(
          req_perform = function(req, ...) {
            if (!status) {
              stop(sentinel)
            }
            response <- httr2::response(
              status_code = status,
              headers = list(`Content-Type` = 'application/json'),
              body = charToRaw('{"error":"received"}')
            )
            policy <- req$policies$error_is_error
            if (is.null(policy) || isTRUE(policy(response))) {
              httr2::resp_check_status(response)
            }
            response
          },
          .package = 'httr2'
        )
        native <- get(name, asNamespace('ComptoxR'))
        args <- calculation_args(name)
        if (status == 401L) {
          expect_error(do.call(native, args), class = 'specmill_call_error')
        } else if (!status) {
          expect_error(do.call(native, args), class = "httr2_failure")
        } else {
          expect_error(do.call(native, args), class = paste0("httr2_http_", status))
        }
      })
    }
  }
})

test_that('format = CSV/TSV is deprecated and still requests JSON', {
  withr::local_options(list(ComptoxR.chemi_burl = 'https://calculation.invalid/api', lifecycle_verbosity = 'warning'))
  accepts <- character()
  local_mocked_bindings(
    req_perform = function(req, ...) {
      accepts <<- c(accepts, req$headers$Accept)
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = 'application/json'),
        body = charToRaw('{"chemicals":[{"smiles":"CCO","descriptors":[1,2]}],"headers":["a","b"]}')
      )
    },
    .package = 'httr2'
  )
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk', 'chemi_webtest_bulk')) {
    fn <- get(name, asNamespace('ComptoxR'))
    args <- calculation_args(name)
    json <- do.call(fn, args)
    for (format in c('CSV', 'TSV')) {
      accepts <- character()
      lifecycle::expect_deprecated(value <- do.call(fn, c(args, format = format)))
      expect_identical(value, json, info = paste(name, format))
      expect_identical(accepts, 'application/json', info = paste(name, format))
    }
  }
})

test_that('calculation facades preserve actual localhost wire and received HTTP errors', {
  skip_if_not_installed('httpuv')
  skip_if_not_installed('callr')
  directory <- tempfile('calculation-wire-')
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  saveRDS(200L, file.path(directory, 'status.rds'))
  saveRDS('{}', file.path(directory, 'payload.rds'))
  server <- callr::r_bg(
    function(directory) {
      port <- httpuv::randomPort()
      httpuv::startServer(
        '127.0.0.1',
        port,
        list(call = function(request) {
          saveRDS(
            list(
              method = request$REQUEST_METHOD,
              path = request$PATH_INFO,
              query = request$QUERY_STRING,
              accept = request$HTTP_ACCEPT,
              content_type = request$CONTENT_TYPE,
              body = request$rook.input$read()
            ),
            file.path(directory, 'request.rds')
          )
          list(
            status = readRDS(file.path(directory, 'status.rds')),
            headers = list(`Content-Type` = 'application/json'),
            body = readRDS(file.path(directory, 'payload.rds'))
          )
        })
      )
      saveRDS(port, file.path(directory, 'ready.rds'))
      repeat {
        httpuv::service(100)
      }
    },
    args = list(directory),
    supervise = TRUE
  )
  on.exit(server$kill(), add = TRUE)
  for (i in seq_len(400L)) {
    if (file.exists(file.path(directory, 'ready.rds')) || !server$is_alive()) {
      break
    }
    Sys.sleep(0.05)
  }
  expect_true(file.exists(file.path(directory, 'ready.rds')), info = server$read_error())
  withr::local_options(list(
    ComptoxR.chemi_burl = paste0('http://127.0.0.1:', readRDS(file.path(directory, 'ready.rds')), '/api'),
    comptoxr_native.request = list(max_retries = 0L, timeout = 5)
  ))
  local_mocked_bindings(is_transient_error = function(...) FALSE)
  for (name in calculation_names) {
    args <- calculation_args(name)
    native <- get(name, asNamespace('ComptoxR'))
    payload <- if (grepl('predict', name)) {
      jsonlite::toJSON(list(chemicals = list(webtest_contract_prediction(smiles = 'CCO'))), auto_unbox = TRUE)
    } else if (grepl("mordred", name)) {
      '{"chemicals":[{"smiles":"CCO","descriptors":[null,2]}],"headers":["a","b"]}'
    } else {
      '{"chemicals":[{"smiles":"CCO","descriptors":[1,2]}],"headers":["a","b"]}'
    }
    saveRDS(as.character(payload), file.path(directory, 'payload.rds'))
    saveRDS(200L, file.path(directory, 'status.rds'))
    result <- do.call(native, args)
    expect_true(nrow(result) > 0L, info = name)
    expect_true(all(result$status == "ok"), info = name)
    expect_identical(readRDS(file.path(directory, 'request.rds')), calculation_wire[[name]], info = name)
    for (status in c(404L, 500L, 401L)) {
      saveRDS(status, file.path(directory, 'status.rds'))
      value <- tryCatch(do.call(native, args), error = identity)
      if (status == 401L) {
        expect_s3_class(value, 'specmill_call_error')
      } else {
        expect_s3_class(value, paste0('httr2_http_', status))
        expect_identical(httr2::resp_status(value$resp), status)
        expect_identical(httr2::resp_body_raw(value$resp), charToRaw(as.character(payload)))
      }
    }
  }
})

test_that('invalid native request controls stop calculations before HTTP', {
  withr::local_options(list(comptoxr_native.request = list(max_retries = -1)))
  local_mocked_bindings(req_perform = function(...) stop('unexpected HTTP'), .package = 'httr2')
  for (name in calculation_names) {
    expect_error(do.call(get(name, asNamespace('ComptoxR')), calculation_args(name)), class = 'specmill_call_error')
  }
})
