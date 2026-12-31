test_that("ToxPrint GET keeps the response envelope and accepts an optional profile", {
  withr::local_options(list(ComptoxR.chemi_burl = "https://example.invalid"))
  fixture <- test_path("fixtures/toxprints-canonical-response.json")
  payload <- readBin(fixture, "raw", file.size(fixture))
  requests <- list()
  local_mocked_bindings(req_perform = function(req, ...) {
    requests[[length(requests) + 1L]] <<- req
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "application/json"), body = payload)
  }, .package = "httr2")

  expect_identical(names(formals(chemi_toxprints_bulk)), "query")
  result <- chemi_toxprints("CCO")
  expect_identical(result, list(structure(jsonlite::read_json(fixture), query = "_static_")))
  expect_identical(requests[[1]]$method, "GET")
  expect_identical(requests[[1]]$url, "https://example.invalid/api/toxprints?smiles=CCO&headers=false")
  chemi_toxprints("CCO", headers = TRUE, profile = "toxprint_V2_0_r711")
  query <- httr2::url_parse(requests[[2]]$url)$query
  expect_identical(query$smiles, "CCO")
  expect_identical(query$headers, "true")
  expect_identical(query$profile, "toxprint_V2_0_r711")
  expect_error(chemi_toxprints(NULL), "Required input")
  expect_error(chemi_toxprints(""), "Empty query parameter")
  expect_length(requests, 2L)
})

test_that('ToxPrint bulk builds cleaned canonical chunks without CTX authentication', {
  withr::local_options(comptoxr_native.dry_run = TRUE,
    ComptoxR.chemi_burl = "https://cim.epa.gov")
  withr::local_envvar(c(batch_limit = '2', ctx_api_key = 'unused-test-key'))
  requests <- chemi_toxprints_bulk(c('CCO', 'CCCO', 'CCCCO', 'CCO', NA, ''))
  expect_length(requests, 2L)
  expect_identical(requests[[1L]]$body$data, list(chemicals = list('CCO', 'CCCO')))
  expect_identical(requests[[2L]]$body$data, list(chemicals = list('CCCCO')))
  for (request in requests) {
    expect_s3_class(request, 'httr2_request')
    expect_identical(request$method, 'POST')
    expect_identical(request$url, 'https://cim.epa.gov/api/toxprints')
    expect_false('x-api-key' %in% tolower(names(request$headers)))
  }
  expect_error(chemi_toxprints_bulk(c('', NA_character_)), 'Query must')
  expect_error(chemi_toxprints_bulk(12))
  withr::local_envvar(batch_limit = '0')
  expect_error(chemi_toxprints_bulk('CCO'), 'batch_limit')
})

test_that('ToxPrint bulk preserves descriptor vectors from a real service response', {
  fixture <- jsonlite::read_json(test_path('fixtures/toxprints-canonical-response.json'))
  local_mocked_bindings(req_perform = function(...) {
    httr2::response(status_code = 200L,
      headers = list(`Content-Type` = 'application/json'),
      body = charToRaw(jsonlite::toJSON(fixture, auto_unbox = TRUE)))
  }, .package = 'httr2')
  result <- chemi_toxprints_bulk('CCO')
  expect_s3_class(result, 'tbl_df')
  expect_identical(result$smiles, 'CCO')
  expect_identical(result$descriptors[[1L]], unlist(fixture$chemicals[[1L]]$descriptors))
  expect_identical(result$info[[1L]], fixture$info)
})
