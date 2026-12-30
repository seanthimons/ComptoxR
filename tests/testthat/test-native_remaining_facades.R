test_that('remaining safety facade preserves lazy inputs and uses the Chemical array body', {
  skip_if_not_installed('httpuv')
  skip_if_not_installed('callr')
  directory <- tempfile('remaining-safety-')
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  saveRDS(list(status = 200L, body = '{"flags":[{"value":1}],"empty":null}'), file.path(directory, 'reply.rds'))
  server <- callr::r_bg(function(directory) {
    port <- httpuv::randomPort()
    httpuv::startServer('127.0.0.1', port, list(call = function(request) {
      saveRDS(list(path = request$PATH_INFO, query = request$QUERY_STRING,
        method = request$REQUEST_METHOD, body = request$rook.input$read()), file.path(directory, 'request.rds'))
      reply <- readRDS(file.path(directory, 'reply.rds'))
      list(status = reply$status, headers = list(`Content-Type` = 'application/json', Connection = 'close'), body = reply$body)
    }))
    saveRDS(port, file.path(directory, 'ready.rds'))
    repeat httpuv::service(100)
  }, args = list(directory), supervise = TRUE)
  on.exit(server$kill(), add = TRUE)
  for (i in seq_len(400L)) {
    if (file.exists(file.path(directory, 'ready.rds')) || !server$is_alive()) break
    Sys.sleep(0.05)
  }
  expect_true(file.exists(file.path(directory, 'ready.rds')), info = server$read_error())
  withr::local_options(list(ComptoxR.chemi_burl = paste0('http://127.0.0.1:', readRDS(file.path(directory, 'ready.rds'))),
    comptoxr_native.request = list(max_retries = 0L, timeout = 5)))
  local_mocked_bindings(is_transient_error = function(...) FALSE)
  args <- list(additionalProps = list(source = 'test'), sid = 'DTXSID7020182', smiles = 'C=O', cid = '712', averageMass = 30)
  expect_identical(do.call(chemi_resolver_safety_flags_bulk, args),
    list(flags = list(list(value = 1L)), empty = NULL))
  chemi_resolver_safety_flags_bulk(additionalProps = list(source = 'test'), sid = 'ONE', request.filesInfo = stop('ignored'))
  req <- readRDS(file.path(directory, 'request.rds'))
  expect_identical(req$path, '/api/resolver/safety-flags')
  expect_identical(req$method, 'POST')
  expect_identical(req$query, '')
  body <- jsonlite::fromJSON(rawToChar(req$body), simplifyVector = FALSE)
  expect_length(body, 1L)
  expect_identical(body[[1L]], list(sid = 'ONE', additionalProps = list(source = 'test')))
  expect_null(body[[1L]]$chemicals)
  expect_null(body[[1L]]$options)
  for (input in list(NULL, character(), '', NA_character_)) {
    expect_error(chemi_resolver_safety_flags_bulk(additionalProps = input),
      "Either query or chemicals parameter must be provided", class = "rlang_error")
  }
  expect_error(chemi_resolver_safety_flags_bulk(additionalProps = stop('primary'), averageMass = stop('options first')), 'options first')
  for (reply in list(list(status = 204L, body = ''), list(status = 200L, body = 'null'), list(status = 200L, body = '[]'), list(status = 200L, body = '{}'),
    list(status = 200L, body = '{'), list(status = 404L, body = '{"error":"received"}'),
    list(status = 500L, body = '{"error":"received"}'), list(status = 401L, body = '{}'))) {
    saveRDS(reply, file.path(directory, 'reply.rds'))
    if (reply$status == 401L) {
      expect_error(do.call(chemi_resolver_safety_flags_bulk, args), class = 'specmill_call_error')
    } else if (reply$status >= 400L) {
      expect_error(do.call(chemi_resolver_safety_flags_bulk, args), class = paste0('httr2_http_', reply$status))
    } else if (reply$status == 204L) {
      expect_error(do.call(chemi_resolver_safety_flags_bulk, args), 'empty body')
    } else if (reply$body == '{') {
      expect_error(do.call(chemi_resolver_safety_flags_bulk, args), 'parse error')
    } else {
      expect_identical(do.call(chemi_resolver_safety_flags_bulk, args), list())
    }
  }
})
