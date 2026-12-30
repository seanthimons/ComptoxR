test_that("descriptor calls preserve output and report HTTP responses to the observer", {
  ns <- asNamespace("ComptoxR")
  directory <- tempfile('ownership49-')
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE), add = TRUE)
  reply <- list(
    status = 200L,
    media = 'application/json',
    body = charToRaw('{"chemicals":[{"smiles":"CCO","ordinal":0,"descriptors":[1,2]}],"headers":["a","b"]}')
  )
  saveRDS(reply, file.path(directory, 'reply.rds'))
  server <- callr::r_bg(
    function(directory) {
      count <- 0L
      port <- httpuv::randomPort()
      httpuv::startServer(
        '127.0.0.1',
        port,
        list(call = function(req) {
          if (file.exists(file.path(directory, 'reset'))) {
            count <<- 0L
            unlink(file.path(directory, 'reset'))
          }
          count <<- count + 1L
          saveRDS(
            list(
              method = req$REQUEST_METHOD,
              path = req$PATH_INFO,
              query = req$QUERY_STRING,
              accept = req$HTTP_ACCEPT,
              content_type = req$CONTENT_TYPE,
              body = req$rook.input$read()
            ),
            file.path(directory, paste0('wire-', count, '.rds'))
          )
          r <- readRDS(file.path(directory, 'reply.rds'))
          list(status = r$status, headers = list('Content-Type' = r$media, Connection = 'close'), body = r$body)
        })
      )
      saveRDS(port, file.path(directory, 'ready'))
      repeat {
        httpuv::service(20)
      }
    },
    list(directory),
    supervise = TRUE
  )
  on.exit(server$kill(), add = TRUE)
  for (i in 1:400) {
    if (file.exists(file.path(directory, 'ready'))) {
      break
    }
    Sys.sleep(0.05)
  }
  expect_true(file.exists(file.path(directory, 'ready')))
  base <- paste0('http://127.0.0.1:', readRDS(file.path(directory, 'ready')), '/api')
  withr::local_options(list(ComptoxR.chemi_burl = base, comptoxr_native.request = list(timeout = 3, max_retries = 0L)))
  observed <- list()
  rlang::local_bindings(probe_observer = function(response) {
    observed[[length(observed) + 1L]] <<- list(status = response$status_code, url = response$url)
  }, .env = .ComptoxREnv)
  invoke <- function(fn, args) {
    unlink(list.files(directory, pattern = '^wire-', full.names = TRUE))
    file.create(file.path(directory, 'reset'))
    observed <<- list()
    warnings <- character()
    value <- withCallingHandlers(tryCatch(do.call(fn, args), error = identity), warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart('muffleWarning')
    })
    list(
      value = value,
      warnings = warnings,
      observed = observed,
      wires = lapply(list.files(directory, pattern = '^wire-', full.names = TRUE), readRDS)
    )
  }
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
    for (output in c('wide', 'raw')) {
      args <- list('CCO', type = 'padel', output = output)
      result <- invoke(get(name, ns), args)
      expect_length(result$warnings, 0L)
      expect_length(result$observed, 1L)
      expect_identical(result$observed[[1]]$status, 200L)
      expect_identical(result$observed[[1]]$url, paste0(base, "/descriptors", result$wires[[1]]$query))
      if (output == "wide") {
        expect_identical(result$value$status, "ok")
        expect_identical(result$value$source_server, base)
        expect_equal(c(result$value$a, result$value$b), c(1, 2))
      } else {
        expect_identical(attr(result$value, "source_server"), base)
        expect_identical(result$value$chemicals[[1]]$descriptors, list(1L, 2L))
      }
      expect_length(result$wires, 1L)
      expect_identical(result$wires[[1]]$path, '/api/descriptors')
      expect_identical(result$wires[[1]]$method, if (name == 'chemi_descriptors') 'GET' else 'POST')
    }
  }
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
    for (input in list(c(NA_character_, ''), character(), NULL)) {
      args <- list(type = 'padel')
      args[if (name == 'chemi_descriptors') 'smiles' else 'query'] <- list(input)
      result <- invoke(get(name, ns), args)
      if (name == "chemi_descriptors_bulk" && length(input)) {
        expect_identical(result$value$status, c("error", "error"))
        expect_identical(result$value$query, input)
      } else {
        expect_s3_class(result$value, "comptoxr_pre_request_hook_error")
        expect_match(conditionMessage(result$value), "must contain")
      }
      expect_length(result$wires, 0L)
    }
  }
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
    for (status in c(404L, 500L, 401L)) {
      r <- list(status = status, media = 'application/json', body = charToRaw('{"error":"sentinel"}'))
      saveRDS(r, file.path(directory, 'reply.rds'))
      result <- invoke(get(name, ns), list('CCO', type = 'padel'))
      expect_s3_class(result$value, if (status == 401L) 'specmill_call_error' else paste0('httr2_http_', status))
      expect_length(result$wires, 1L)
      if (status != 401L) expect_identical(httr2::resp_body_raw(result$value$resp), r$body)
    }
  }
  # Evaluate the unchanged pre-hook chain on the production default without HTTP.
  local({
    withr::local_envvar(chemi_burl = NA)
    withr::local_options(list(ComptoxR.chemi_burl = NULL))
    for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
      params <- list(type = 'rdkit', headers = FALSE, format = 'JSON', timeout = NULL, output = c('wide', 'raw'))
      params[if (name == 'chemi_descriptors') 'smiles' else 'query'] <- list('CCO')
      if (name == 'chemi_descriptors_bulk') {
        params$chemIdType <- 'AnyId'
      }
      expect_warning(pre <- get('run_hook', ns)(name, 'pre_request', list(params = params)), 'dedicated RDKit')
      expect_identical(pre$request$endpoint, 'rdkit')
      expect_identical(pre$request$server, 'https://cim.epa.gov/api')
      expect_true(pre$params$.route$fallback_used)
      expect_identical(pre$params$.engine_options$bits, 1024L)
    }
  })
  withr::local_options(list(comptoxr_native.request = list(timeout = 0)))
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
    result <- invoke(get(name, ns), list('CCO', type = 'padel'))
    expect_s3_class(result$value, 'specmill_call_error')
    expect_length(result$wires, 0L)
  }
  options(comptoxr_native.request = list(timeout = 1, max_retries = 0L))
  server$kill()
  for (name in c('chemi_descriptors', 'chemi_descriptors_bulk')) {
    expect_error(do.call(get(name, ns), list('CCO', type = 'padel')), class = 'httr2_failure')
  }
})
