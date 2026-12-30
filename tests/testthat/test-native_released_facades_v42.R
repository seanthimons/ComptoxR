test_that('resolver and ToxPrint requests handle mixed inputs and HTTP failures', {
  skip_if_not_installed('httpuv')
  skip_if_not_installed('callr')
  directory <- tempfile('resolver-toxprints-'); dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  reply <- list(status = 200L, body = '{"data":[{"value":1,"empty":null}]}')
  saveRDS(reply, file.path(directory, 'reply.rds'))
  server <- callr::r_bg(function(directory) {
    count <- 0L; port <- httpuv::randomPort()
    httpuv::startServer('127.0.0.1', port, list(call = function(req) {
      count <<- count + 1L
      body <- req$rook.input$read()
      saveRDS(list(path = req$PATH_INFO, query = req$QUERY_STRING, method = req$REQUEST_METHOD,
        accept = req$HTTP_ACCEPT, body = body), file.path(directory, paste0(count, '.rds')))
      reply <- readRDS(file.path(directory, 'reply.rds'))
      list(status = reply$status, headers = list(`Content-Type` = 'application/json', Connection = 'close', `Retry-After` = '0'), body = reply$body)
    }))
    saveRDS(port, file.path(directory, 'ready.rds'))
    repeat httpuv::service(20)
  }, args = list(directory), supervise = TRUE)
  on.exit(server$kill(), add = TRUE)
  for (i in seq_len(200L)) {
    if (file.exists(file.path(directory, 'ready.rds')) || !server$is_alive()) break
    Sys.sleep(0.05)
  }
  expect_true(file.exists(file.path(directory, 'ready.rds')), info = server$read_error())
  url <- paste0('http://127.0.0.1:', readRDS(file.path(directory, 'ready.rds')))
  withr::local_options(list(ComptoxR.chemi_burl = paste0(url, '/api'), ComptoxR.ctx_burl = url,
    comptoxr_native.request = list(max_retries = 2L, retry_writes = TRUE, retry_policy = 'is_transient_error', timeout = 2)))
  withr::local_envvar(c(ctx_api_key = 'localhost-only', batch_limit = '1'))
  ns <- asNamespace('ComptoxR')
  responses <- readRDS(test_path('fixtures/resolver-toxprints-responses.rds'))
  expect_length(responses, 87L)
  cases <- list(
    chemi_resolver_resolve = list('one', list(list(query = 'x'))),
    chemi_toxprints_chemicals_categories = list('one'),
    chemi_toxprints_toxprints_categories = list('one'))
  count <- 0L
  signature <- function(e) {
    if (is.null(e)) return(NULL)
    list(class = class(e), message = conditionMessage(e), parent = signature(e$parent), location = e$location)
  }
  capture <- function(fn, args) {
    warnings <- character()
    value <- withCallingHandlers(tryCatch(suppressMessages(do.call(fn, args)), error = identity), warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w)); invokeRestart('muffleWarning')
    })
    wires <- list()
    while (file.exists(file.path(directory, paste0(count + 1L, '.rds')))) {
      count <<- count + 1L
      wire <- readRDS(file.path(directory, paste0(count, '.rds')))
      wires[[length(wires) + 1L]] <- wire
    }
    list(value = if (!inherits(value, 'error')) value,
      error = if (inherits(value, 'error')) signature(value), warnings = warnings, wire = wires)
  }
  for (name in names(cases)) {
    fn <- get(name, ns)
    args <- cases[[name]]
    expect_true(name %in% getNamespaceExports('ComptoxR'))
    for (case in Filter(function(x) x$name == name, responses)) {
      reply$status <- case$status
      reply$body <- case$body
      saveRDS(reply, file.path(directory, 'reply.rds'))
      expect_identical(capture(fn, case$args), case$expected,
        info = paste(name, case$status, case$body, deparse(case$args)))
    }
    reply$body <- '{"data":[{"value":1,"empty":null}]}'
    reply$status <- 401L; saveRDS(reply, file.path(directory, 'reply.rds'))
    expect_error(do.call(fn, args), class = 'specmill_call_error', info = name)
    # Drain the real request made by the hard-401 assertion.
    capture(function() NULL, list())
    reply$status <- 200L; saveRDS(reply, file.path(directory, 'reply.rds'))
    withr::with_options(list(comptoxr_native.request = list(timeout = -1)), {
      before <- count
      expect_error(do.call(fn, args), class = 'specmill_call_error', info = name)
      expect_false(file.exists(file.path(directory, paste0(before + 1L, '.rds'))))
    })
    # Real connection-refused transport retains the received httr2 failure class.
    withr::with_options(list(ComptoxR.chemi_burl = 'http://127.0.0.1:1', ComptoxR.ctx_burl = 'http://127.0.0.1:1'), {
      expect_error(do.call(fn, args), class = "httr2_failure", info = name)
    })
  }
})
