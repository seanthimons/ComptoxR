test_that('search keeps transport-only all_pages lazy and preserves full skip state', {
  stages <- list()
  state <- list(params = list(query = 'partial'), request = list(body = 'kept'),
    marker = structure('kept', class = 'sentinel'), skip_request = TRUE, result = 'skip')
  local_mocked_bindings(run_hook = function(name, stage, data) {
    stages[[length(stages) + 1L]] <<- list(stage = stage, data = data)
    if (stage == 'pre_request') return(state)
    data
  }, .ct_request = function(...) stop('transport must be skipped'))
  result <- chemi_search(all_pages = stop('all_pages forced on skip'))
  expect_identical(vapply(stages, `[[`, '', 'stage'), c('pre_request', 'post_response'))
  expect_identical(names(stages[[1L]]$data$params), setdiff(names(formals(chemi_search)), 'all_pages'))
  expect_identical(result, state)
  state$result <- NULL
  stages <- list()
  result <- chemi_search(all_pages = stop('all_pages forced on NULL skip'))
  expect_identical(result, state)
  expect_false('result' %in% names(result))
})

test_that('search localhost requests preserve paging, partial failures and condition stages', {
  skip_if_not_installed('httpuv'); skip_if_not_installed('callr')
  directory <- tempfile('search-facade-'); dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  server <- callr::r_bg(function(directory) {
    port <- httpuv::randomPort()
    calls <- 0L
    httpuv::startServer('127.0.0.1', port, list(call = function(request) {
      if (file.exists(file.path(directory, 'reset'))) {
        calls <<- 0L; unlink(file.path(directory, 'reset'))
      }
      calls <<- calls + 1L
      saveRDS(list(method = request$REQUEST_METHOD, path = request$PATH_INFO,
        content_type = request$CONTENT_TYPE, body = rawToChar(request$rook.input$read())),
        file.path(directory, paste0('request-', calls, '.rds')))
      scenario <- readRDS(file.path(directory, 'scenario.rds'))
      response <- scenario[[min(calls, length(scenario))]]
      list(status = response$status, headers = list(`Content-Type` = 'application/json'), body = response$body)
    }))
    saveRDS(port, file.path(directory, 'ready.rds'))
    repeat httpuv::service(100)
  }, args = list(directory), supervise = TRUE)
  on.exit(server$kill(), add = TRUE)
  for (i in seq_len(100L)) {
    if (file.exists(file.path(directory, 'ready.rds')) || !server$is_alive()) break
    Sys.sleep(0.05)
  }
  expect_true(file.exists(file.path(directory, 'ready.rds')), info = server$read_error())
  withr::local_options(list(ComptoxR.chemi_burl = paste0('http://127.0.0.1:',
    readRDS(file.path(directory, 'ready.rds'))), comptoxr_native.request = list(max_retries = 0L, timeout = 5)))
  local_mocked_bindings(is_transient_error = function(...) FALSE)
  original_hook <- run_hook
  stages <- character()
  local_mocked_bindings(run_hook = function(name, stage, data) {
    stages <<- c(stages, stage)
    original_hook(name, stage, data)
  })
  rlang::local_bindings(probe_observer = function(response) {
    observed <<- c(observed, response$status_code)
    expect_identical(response$url, paste0(getOption("ComptoxR.chemi_burl"), "/search"))
  }, .env = .ComptoxREnv)
  observed <- integer()
  invoke <- function(scenario, all_pages = FALSE) {
    observed <<- integer()
    unlink(list.files(directory, pattern = '^request-', full.names = TRUE))
    saveRDS(scenario, file.path(directory, 'scenario.rds'))
    file.create(file.path(directory, 'reset'))
    stages <<- character()
    warnings <- character()
    value <- withCallingHandlers(tryCatch(suppressMessages(chemi_search(search_type = 'mass',
      mass_type = 'mono', min_mass = 100, max_mass = 101, limit = 1, all_pages = all_pages)),
      error = identity), warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w)); invokeRestart('muffleWarning')
      })
    requests <- lapply(list.files(directory, pattern = '^request-', full.names = TRUE), readRDS)
    expected <- vapply(scenario, `[[`, 0L, "status")
    expect_identical(observed, expected[seq_along(requests)])
    list(value = value, requests = requests, stages = stages, warnings = warnings)
  }
  page <- function(offset, total = 2L) list(status = 200L, body = jsonlite::toJSON(list(
    totalRecordsCount = total, recordsCount = 1L, offset = offset,
    records = list(list(sid = paste0('sid', offset)))), auto_unbox = TRUE))
  single <- invoke(list(page(0)))
  expect_identical(single$value, tibble::tibble(sid = 'sid0'))
  expect_identical(single$stages, c('pre_request', 'post_response'))
  expect_length(single$requests, 1L)
  expect_identical(single$requests[[1L]]$method, 'POST')
  expect_identical(single$requests[[1L]]$path, '/search')
  expect_match(single$requests[[1L]]$content_type, 'application/json')
  first <- jsonlite::fromJSON(single$requests[[1L]]$body, simplifyVector = FALSE)
  expect_identical(first$inputType, "MOL")
  expect_identical(first$searchType, 'MASS')
  expect_equal(first$params$limit, 1)
  expect_equal(first$params[['max-mass']], 101)
  expect_identical(first$params[['mass-type']], 'monoisotopic-mass')
  expect_equal(first$params[['min-mass']], 100)
  expect_null(first$offset)
  paged <- invoke(list(page(0), page(1)), TRUE)
  expect_length(paged$requests, 2L)
  expect_identical(paged$stages, c('pre_request', 'post_response'))
  initial <- jsonlite::fromJSON(paged$requests[[1L]]$body, simplifyVector = FALSE)
  expect_equal(initial$offset, 0)
  initial$offset <- NULL
  expect_identical(initial, first)
  second <- jsonlite::fromJSON(paged$requests[[2L]]$body, simplifyVector = FALSE)
  expect_equal(second$offset, 1)
  second$offset <- NULL
  expect_identical(second, first)
  # The retained post hook expects an envelope, while paging returns collected records.
  expect_identical(paged$value, tibble::tibble())
  for (status in c(404L, 500L)) {
    partial <- invoke(list(page(0), list(status = status, body = '{"error":"sentinel"}')), TRUE)
    expect_length(partial$requests, 2L)
    expect_identical(partial$stages, c('pre_request', 'post_response'))
    expect_identical(partial$value, tibble::tibble())
    failed <- invoke(list(list(status = status, body = '{"error":"sentinel"}')))
    expect_length(failed$requests, 1L)
    expect_identical(failed$stages, 'pre_request')
    expect_s3_class(failed$value, paste0('httr2_http_', status))
    expect_identical(httr2::resp_body_string(failed$value$resp), '{"error":"sentinel"}')
  }
  malformed <- invoke(list(list(status = 200L, body = '{broken')))
  expect_length(malformed$requests, 1L)
  expect_identical(malformed$stages, 'pre_request')
  expect_s3_class(malformed$value, 'error')
  malformed_records <- invoke(list(list(status = 200L, body = '{"records":[{"a":[1,2],"b":[1,2,3]}]}')))
  expect_length(malformed_records$requests, 1L)
  expect_identical(malformed_records$stages, c('pre_request', 'post_response'))
  expect_s3_class(malformed_records$value, 'rlang_error')
  expect_s3_class(malformed_records$value$parent, 'purrr_error_indexed')
  expect_identical(malformed_records$value$parent$location, 1L)
  expect_s3_class(malformed_records$value$parent$parent, 'tibble_error_incompatible_size')


  denied <- list(status = 401L, body = '{"error":"sentinel"}')
  expect_s3_class(invoke(list(denied))$value, "specmill_call_error")
  expect_s3_class(invoke(list(page(0), denied), TRUE)$value, "specmill_call_error")
  for (body in c('{broken', '{"records":[{"sid":"one"}],"offset":"bad","recordsCount":1,"totalRecordsCount":2}')) {
    bad <- invoke(list(list(status = 200L, body = body)), TRUE)
    expect_s3_class(bad$value, "error")
    expect_length(bad$requests, 1L)
  }
  withr::with_options(list(comptoxr_native.request = list(timeout = -1)), {
    invalid <- invoke(list(page(0)))
    expect_s3_class(invalid$value, "specmill_call_error")
    expect_length(invalid$requests, 0L)
  })
  server$kill()
  closed <- invoke(list(page(0)))
  expect_s3_class(closed$value, "httr2_failure")
  expect_length(closed$requests, 0L)
})
