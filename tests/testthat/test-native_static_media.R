media_cases <- readRDS(test_path("fixtures/static-media-responses.rds"))
static_media_capture <- function(fn, args) {
  warnings <- character()
  value <- withCallingHandlers(tryCatch(suppressMessages(do.call(fn, args)), error = identity), warning = function(w) {
    warnings <<- c(warnings, conditionMessage(w))
    invokeRestart('muffleWarning')
  })
  canonical <- function(x) {
    if (inherits(x, 'magick-image')) {
      return(list(info = as.data.frame(magick::image_info(x)), pixels = magick::image_data(x)))
    }
    if (is.list(x)) {
      a <- attributes(x)
      x <- lapply(x, canonical)
      attributes(x) <- a
    }
    x
  }
  list(
    value = if (!inherits(value, 'error')) canonical(value),
    error = if (inherits(value, 'error')) {
      list(class = class(value), location = value$location, parent = class(value$parent))
    },
    warnings = warnings
  )
}

test_that('static GET projections preserve records, empty values and parse conditions', {
  expect_length(media_cases, 123L)
  requests <- list()
  payload <- NULL
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(url = req$url, accept = req$headers$Accept)
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = 'application/json'),
        body = charToRaw(payload)
      )
    },
    .package = 'httr2'
  )
  for (name in c('chemi_resolver_safety_flags', 'chemi_resolver_pubchem_section', 'chemi_toxprints_calculate')) {
    native <- get(name, asNamespace('ComptoxR'))
    for (case in Filter(function(x) x$name == name, media_cases)) {
      payload <- case$payload
      requests <- list()
      expect_identical(static_media_capture(native, case$args), case$expected, info = name)
      expect_identical(requests, case$wire, info = name)
    }
    requests <- list()
    expect_error(native(c('one', 'two')))
    expect_length(requests, 0L)
  }
})

test_that('ChET image requests preserve media handling and public input behavior', {
  images <- Filter(function(x) x$name == "image", media_cases)
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(url = req$url, accept = req$headers$Accept)
      httr2::response(status_code = 200L, headers = list(`Content-Type` = content$type), body = content$body)
    },
    .package = 'httr2'
  )
  for (case in images) {
    content <- case$media
    requests <- list()
    expect_identical(
      static_media_capture(chemi_chet_chemicals_image, case$args),
      case$expected,
      info = paste(content$type, deparse(case$args))
    )
    expect_identical(requests, case$wire)
  }
  content <- images[[1]]$media
  requests <- list()
  chemi_chet_chemicals_image('one/two')
  expect_match(requests[[1L]]$url, '/one%2Ftwo/image', fixed = TRUE)
})

test_that('ChET batch search preserves normalized identifiers and flat body options', {
  requests <- list()
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(url = req$url, accept = req$headers$Accept, body = req$body$data)
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = 'application/json'),
        body = charToRaw('{"data":[]}')
      )
    },
    .package = 'httr2'
  )
  for (case in Filter(function(x) x$name == "batch", media_cases)) {
    requests <- list()
    expect_identical(static_media_capture(chemi_chet_reaction_batchsearch, case$args), case$expected)
    expect_identical(requests, case$wire)
  }
  expect_error(chemi_chet_reaction_batchsearch(), class = 'missingArgError')
})

test_that('static and ChET requests preserve transport and ordinary HTTP failures with hard 401', {
  for (name in c(
    "chemi_resolver_safety_flags",
    "chemi_resolver_pubchem_section",
    "chemi_toxprints_calculate",
    "chemi_chet_chemicals_image",
    "chemi_chet_reaction_batchsearch"
  )) {
    for (mode in c('transport', '404', '500', '401')) {
      local({
        original <- structure(
          list(message = 'transport sentinel', call = NULL, resp = NULL),
          class = c('httr2_failure', 'httr2_error', 'rlang_error', 'error', 'condition')
        )
        local_mocked_bindings(
          req_perform = function(req, ...) {
            if (mode == 'transport') {
              stop(original)
            }
            response <- httr2::response(
              status_code = as.integer(mode),
              headers = list(`Content-Type` = 'application/json'),
              body = charToRaw('{"error":"failed"}')
            )
            policy <- req$policies$error_is_error
            if (is.null(policy) || isTRUE(policy(response))) {
              httr2::resp_check_status(response)
            }
            response
          },
          .package = 'httr2'
        )
        args <- if (name == 'chemi_chet_reaction_batchsearch') list('one', 'chemical') else list('one')
        native <- get(name, asNamespace('ComptoxR'))
        if (mode == '401') {
          expect_error(do.call(native, args), class = 'specmill_call_error')
        } else {
          expected <- if (mode == "transport") "httr2_failure" else paste0("httr2_http_", mode)
          expect_error(do.call(native, args), class = expected, info = name)
        }
      })
    }
  }
})
