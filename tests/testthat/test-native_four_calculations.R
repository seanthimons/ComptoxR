four_calculation_names <- c(
  'chemi_mordred',
  'chemi_mordred_bulk',
  'chemi_webtest_predict',
  'chemi_webtest_predict_bulk'
)

four_calculation_args <- function(name, output = 'wide') {
  args <- list('CCO', output = output)
  if (grepl('predict', name)) {
    args[[if (grepl('_bulk$', name)) 'endpoints' else 'endpoint']] <- 'LC50'
  }
  args
}

test_that('native hook lifecycle keeps private state, partial updates and skips', {
  withr::local_options(list(ComptoxR.chemi_burl = 'https://calculation.invalid/api'))
  original <- get('run_hook', asNamespace('ComptoxR'))
  requests <- list()
  skip <- FALSE
  local_mocked_bindings(
    run_hook = function(name, stage, data) {
      if (stage == 'post_response') {
        return(data)
      }
      state <- original(name, stage, data)
      state$params <- list(output = 'raw', .private = list(sentinel = 17L))
      state$.private <- list(sentinel = 'preserve')
      if (skip) {
        state$skip_request <- TRUE
        state$result <- list(skipped = TRUE)
      }
      state
    },
    .package = 'ComptoxR'
  )
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(url = req$url, method = req$method, body = req$body)
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = 'application/json'),
        body = charToRaw('{"chemicals":[]}')
      )
    },
    .package = 'httr2'
  )
  for (name in four_calculation_names) {
    for (skip in c(FALSE, TRUE)) {
      requests <- list()
      actual <- do.call(getExportedValue("ComptoxR", name), four_calculation_args(name))
      expect_length(requests, if (skip) 0L else 1L)
      expect_identical(actual$.private, list(sentinel = 'preserve'))
      expect_identical(actual$params$.private, list(sentinel = 17L))
      if (skip) expect_identical(actual$result, list(skipped = TRUE))
    }
  }
})

test_that('archived production Mordred rows and WebTEST orphan-endpoint predictions survive', {
  archive <- readRDS(test_path('fixtures/native-four-calculations-production.rds'))
  for (name in four_calculation_names) {
    local({
      evidence <- archive$results[[name]]
      response <- evidence$responses[[1L]]
      local_mocked_bindings(
        req_perform = function(req, ...) {
          httr2::response(
            status_code = response$status,
            headers = list(`Content-Type` = response$media),
            body = response$body
          )
        },
        .package = 'httr2'
      )
      native <- get(name, asNamespace('ComptoxR'))
      for (output in c('wide', 'raw')) {
        args <- evidence$args
        args$output <- output
        actual <- do.call(native, args)
        if (output == "raw") {
          body <- jsonlite::fromJSON(rawToChar(response$body), simplifyVector = FALSE)
          expect_identical(actual[names(body)], body)
        } else if (grepl("mordred", name)) {
          expect_identical(nrow(actual), 1L)
          expect_identical(ncol(actual) - 10L, 1613L)
          expect_identical(sum(vapply(actual[-seq_len(10L)], function(x) all(is.na(x)), FALSE)), 385L)
          expect_identical(actual$status, 'ok')
        } else {
          # The archived response carries endpoint-less failed models (#381); they are skipped.
          expect_true(all(actual$status == 'ok'))
          expect_true(all(actual$endpoint_id == 'LC50'))
          consensus <- actual$value[actual$method == 'consensus']
          expect_equal(consensus, 803.1927, tolerance = 1e-6)
        }
      }
    })
  }
})
