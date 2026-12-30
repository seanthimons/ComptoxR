test_that('native hazard GET preserves scalar requests, formatting and hook failure stages', {
  ns <- asNamespace('ComptoxR')
  cases <- readRDS(test_path("fixtures/hazard-responses.rds"))
  expect_length(cases, 120L)
  trace <- wire <- list()
  original_hook <- get('run_hook', ns)
  local_mocked_bindings(
    run_hook = function(name, stage, data) {
      trace[[length(trace) + 1L]] <<- list(name = name, stage = stage, params = data$params)
      original_hook(name, stage, data)
    },
    .package = 'ComptoxR'
  )
  status <- 200L
  body <- NULL
  local_mocked_bindings(
    req_perform = function(req, ...) {
      wire[[length(wire) + 1L]] <<- list(url = req$url, accept = req$headers$Accept)
      response <- httr2::response(
        status_code = status,
        headers = list(`Content-Type` = 'application/json'),
        body = charToRaw(body)
      )
      predicate <- req$policies$error_is_error
      if (is.null(predicate) || predicate(response)) {
        httr2::resp_check_status(response)
      }
      response
    },
    .package = 'httr2'
  )
  invoke <- function(fn, args) {
    wire <<- trace <<- list()
    warnings <- character()
    value <- withCallingHandlers(
      tryCatch(suppressMessages(do.call(fn, args)), error = identity),
      warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w))
        invokeRestart('muffleWarning')
      }
    )
    list(
      value = if (!inherits(value, 'error')) value,
      error = if (inherits(value, 'error')) {
        list(class = class(value), location = value$location, parent = class(value$parent))
      },
      warnings = warnings,
      wire = wire,
      trace = trace
    )
  }
  for (case in cases) {
    status <- case$status
    body <- case$body
    expect_identical(
      invoke(chemi_hazard, case$args),
      case$expected,
      info = paste(status, substr(body, 1, 30), deparse(case$args))
    )
  }
  wire <- list()
  expect_error(chemi_hazard(c('one', 'two')))
  expect_length(wire, 0L)
})
