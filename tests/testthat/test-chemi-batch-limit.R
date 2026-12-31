test_that("ToxPrints caps larger batch settings at 1,000 after cleanup", {
  withr::local_options(comptoxr_native.dry_run = TRUE)
  withr::local_envvar(batch_limit = "5000")
  ids <- paste0("DTXSID", 1000000L + seq_len(1001L))

  requests <- chemi_toxprints_bulk(c(ids, ids[1], NA, ""))
  expect_length(requests, 2L)
  expect_identical(requests[[1]]$body$data$chemicals, as.list(ids[1:1000]))
  expect_identical(requests[[2]]$body$data$chemicals, as.list(ids[1001]))
})

test_that("Resolver cleans IDs once and returns one ordered set of matches across requests", {
  ids <- paste0("DTXSID", 1000000L + seq_len(1001L))
  sent <- list()
  local_mocked_bindings(req_perform = function(req, ...) {
    chunk <- req$body$data$ids
    sent[[length(sent) + 1L]] <<- chunk
    body <- lapply(chunk, function(id) list(query = id))
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"),
      body = charToRaw(jsonlite::toJSON(body, auto_unbox = TRUE)))
  }, .package = "httr2")

  matches <- chemi_resolver_lookup_bulk(c(ids[1:1000], "", NA, ids[1], ids[1001]), tidy = FALSE)
  expect_identical(lengths(sent), c(1000L, 1L))
  expect_identical(vapply(matches, `[[`, "", "query"), ids)
  sent <- list()
  expect_identical(chemi_resolver_lookup_bulk(ids[1:1000])$query, ids[1:1000])
  expect_identical(lengths(sent), 1000L)

  withr::local_options(comptoxr_native.ct_request.batching = list(max_items = 2L))
  expect_identical(chemi_resolver_lookup_bulk(ids[1:5])$query, ids[1:5])
})

test_that("bulk calculations split structures and keep the original input positions", {
  withr::local_options(ComptoxR.chemi_burl = "https://calculation.invalid/api")
  sizes <- integer()
  local_mocked_bindings(req_perform = function(req, ...) {
    body <- req$body$data
    sizes <<- c(sizes, length(body$chemicals))
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"),
      body = charToRaw('{"chemicals":[]}'))
  }, .package = "httr2")

  inputs <- rep("CCO", 1001)
  output <- chemi_descriptors_bulk(inputs, type = "padel")
  expect_identical(sizes, c(1000L, 1L))
  expect_identical(output$input_index, seq_along(inputs))
  expect_identical(output$query, inputs)
})

test_that("a failed calculation batch stops the call instead of returning partial rows", {
  withr::local_options(
    ComptoxR.chemi_burl = "https://calculation.invalid/api",
    comptoxr_native.ct_request.batching = list(max_items = 2L)
  )
  local_mocked_bindings(req_perform = function(req, ...) {
    if ("CCC" %in% req$body$data$chemicals) stop("second request failed")
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"),
      body = charToRaw('{"chemicals":[]}'))
  }, .package = "httr2")

  expect_error(chemi_mordred_bulk(c("CCO", "CCO", "CCC")), "second request failed")
})

test_that("dedicated descriptor wrappers preserve raw payloads and duplicates across batches", {
  withr::local_options(ComptoxR.chemi_burl = "https://calculation.invalid/api")
  sent <- list()
  local_mocked_bindings(req_perform = function(req, ...) {
    sent[[length(sent) + 1L]] <<- as.character(req$body$data$chemicals)
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"),
      body = charToRaw('{"chemicals":[]}'))
  }, .package = "httr2")

  inputs <- c(rep("CCO", 1000), "CCC")
  for (fn in list(chemi_rdkit_bulk, chemi_mordred_bulk, chemi_padel_bulk, chemi_webtest_bulk)) {
    sent <- list()
    raw <- fn(inputs, output = "raw")
    expect_identical(sent, list(inputs[1:1000], "CCC"))
    expect_length(raw, 2L)
    expect_identical(vapply(raw, function(x) length(attr(x, "input_map")), 0L), c(1000L, 1L))
  }
})

test_that("WebTEST preserves multiple predictions per input and skipped rows across chunks", {
  withr::local_options(
    ComptoxR.chemi_burl = "https://calculation.invalid/api",
    comptoxr_native.ct_request.batching = list(max_items = 2L)
  )
  sent <- list()
  local_mocked_bindings(req_perform = function(req, ...) {
    structures <- as.character(req$body$data$structures)
    sent[[length(sent) + 1L]] <<- structures
    predictions <- lapply(structures, function(x) webtest_contract_prediction(smiles = x))
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"),
      body = charToRaw(jsonlite::toJSON(list(chemicals = predictions), auto_unbox = TRUE)))
  }, .package = "httr2")

  result <- chemi_webtest_predict_bulk(c("CCO", NA, "CCC"), endpoints = "LC50")
  expect_identical(sent, list("CCO", "CCC"))
  expect_identical(result$input_index, c(1L, 1L, 2L, 3L, 3L))
})
