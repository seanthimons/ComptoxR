# Request bodies now follow their declared schema; native_resolved_payloads asserts those fields.
test_that("similarity map preserves private pre state, partial updates and public post state", {
  variants <- list(
    identity = function(data) data,
    partial = function(data) {
      data$params <- list(section = 'reviewed')
      data
    },
    private = function(data) {
      data$params$chemicals <- list(list(sid = 'flat-one'), list(sid = 'flat-two'))
      data
    },
    skip = function(data) list(skip_request = TRUE, result = list(skipped = TRUE)),
    nullquery = function(data) {
      data$params$query <- NULL
      data$params$chemicals <- list(list(sid = 'resolved'))
      data
    },
    nullparams = function(data) {
      data$params <- NULL
      data
    },
    unknown = function(data) {
      data$params$unknown <- 'ignored'
      data
    }
  )
  for (v in names(variants)) {
    for (args in list(
      list(query = 'CCO'),
      list(query = c('one', 'one', NA, ''), sort = TRUE, format = 'raw'),
      list(query = 'CCO', section = NULL, sort = NULL),
      list(query = 'CCO', section = 'x', sort = 'TRUE'),
      list(query = NULL),
      list(query = character())
    )) {
      local({
        trace <- list()
        wire <- list()
        testthat::local_mocked_bindings(
          run_hook = function(name, stage, data) {
            trace[[length(trace) + 1L]] <<- list(name = name, stage = stage, data = data)
            if (stage == 'pre_request') variants[[v]](data) else list(post_result = data$result)
          },
          .package = 'ComptoxR'
        )
        testthat::local_mocked_bindings(
          req_perform = function(req, ...) {
            wire[[length(wire) + 1L]] <<- list(url = req$url, accept = req$headers$Accept, body = NULL)
            httr2::response(
              status_code = 200L,
              headers = list(`Content-Type` = 'application/json'),
              body = charToRaw('{"order":[],"similarity":[]}')
            )
          },
          .package = 'httr2'
        )
        fn <- chemi_resolver_getsimilaritymap
        if (v == "skip") {
          expect_identical(do.call(fn, args), list(skipped = TRUE))
          expect_length(wire, 0L)
          expect_length(trace, 1L)
        } else if (!length(args$query) && !v %in% c("private", "nullquery")) {
          expect_error(do.call(fn, args), "Either query or chemicals")
          expect_length(wire, 0L)
          expect_length(trace, 1L)
        } else {
          result <- do.call(fn, args)
          expect_identical(result, list(post_result = list(order = list(), similarity = list())))
          expect_identical(vapply(trace, `[[`, "", "stage"), c("pre_request", "post_response"))
          params <- trace[[1]]$data$params
          expect_true("chemicals" %in% names(params))
          params$chemicals <- NULL
          if (v == "partial") {
            params$section <- "reviewed"
          }
          expect_identical(trace[[2]]$data$params, params)
          expect_length(wire, 1L)
          expect_identical(wire[[1]]$accept, "application/json")
          suffix <- if (!is.null(params$sort)) paste0("?sort=", tolower(params$sort)) else ""
          expect_true(endsWith(wire[[1]]$url, paste0("/resolver/getsimilaritymap", suffix)))
        }
      })
    }
  }
})

test_that("similarity map keeps real resolution and format hooks around native HTTP", {
  local_mocked_bindings(
    chemi_resolver_lookup_bulk = function(...) {
      list(
        list(result = 'FOUND', chemical = list(chemId = 'ONE', canonicalSmiles = 'C')),
        list(result = 'FOUND', chemical = list(chemId = 'TWO', canonicalSmiles = 'CC'))
      )
    },
    .package = 'ComptoxR'
  )
  json <- '{"order":[{"chemical":{"sid":"ONE","name":"A"}},{"chemical":{"sid":"TWO","name":"B"}}],"similarity":[[{"sim":0},{"sim":0.25}],[{"sim":0.25},{"sim":0}]]}'
  requests <- list()
  local_mocked_bindings(
    req_perform = function(req, ...) {
      requests[[length(requests) + 1L]] <<- list(url = req$url, body = NULL)
      httr2::response(status_code = 200L, headers = list(`Content-Type` = 'application/json'), body = charToRaw(json))
    },
    .package = 'httr2'
  )
  ids <- c("ONE", "TWO")
  query <- c("one", "two")
  cluster <- chemi_resolver_getsimilaritymap(query, format = "cluster")
  expect_identical(cluster$mol_names, tibble::tibble(dtxsid = ids, name = c("A", "B")))
  expect_identical(cluster$similarity, matrix(c(0, 0.25, 0.25, 0), 2, dimnames = list(ids, ids)))
  expect_s3_class(cluster$hc, "hclust")
  expect_equal(cluster$hc$height, 0.75)
  expect_identical(cluster$hc$method, "complete")
  expect_identical(
    chemi_resolver_getsimilaritymap(query, format = "long"),
    tibble::tibble(parent = ids, child = rev(ids), value = c(0.25, 0.25))
  )
  expect_identical(
    chemi_resolver_getsimilaritymap(query, format = "raw"),
    jsonlite::fromJSON(json, simplifyVector = FALSE)
  )
  expect_error(chemi_resolver_getsimilaritymap(query, format = "invalid"), class = "comptoxr_post_response_hook_error")
  expect_length(requests, 4L)
  for (request in requests) {
    expect_true(endsWith(request$url, "/resolver/getsimilaritymap?sort=false"))
  }
})
