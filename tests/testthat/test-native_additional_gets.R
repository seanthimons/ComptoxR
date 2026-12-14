test_that("OPSIN accepts unquoted identifiers labelled as JSON and preserves HTTP errors", {
  withr::local_envvar(ctx_api_key = "local-ctx-key")
  status <- 200L
  body <- ""
  local_mocked_bindings(req_perform = function(req, ...) {
    httr2::response(status_code = status, headers = list(`Content-Type` = "application/json"),
      body = charToRaw(body))
  }, .package = "httr2")

  expect_null(ct_chemical_opsin_to_inchi("no match"))
  body <- "InChI=1/C2H5NO/c1-2(3)4/h1H3,(H2,3,4)/f/h3H2"
  expect_identical(ct_chemical_opsin_to_inchi("acetamide"), body)
  body <- "DLFVBJFMPXGRIB-UHFFFAOYSA-N"
  expect_identical(ct_chemical_opsin_to_inchikey("acetamide"), body)
  body <- "C(C)(=O)N"
  expect_identical(ct_chemical_opsin_to_smiles("acetamide"), body)
  body <- '"C(C)(=O)N"'
  expect_identical(ct_chemical_opsin_to_smiles("acetamide"), "C(C)(=O)N")
  status <- 500L
  expect_error(ct_chemical_opsin_to_smiles("acetamide"), "HTTP 500")
})

test_that("native CTX list and range GETs preserve all path parameters", {
  withr::local_envvar(ctx_api_key = "local-ctx-key")
  requests <- list()
  testthat::local_mocked_bindings(req_perform = function(req, ...) {
    requests[[length(requests) + 1L]] <<- req
    httr2::response(status_code = 200, headers = list(`Content-Type` = "application/json"),
      body = charToRaw('[{"id":1}]'))
  }, .package = "httr2")
  result <- ct_chemical_list_chemicals_search_contain(c("list one", "list/two"), "bisphenol")
  expect_equal(nrow(result), 2L)
  expect_true(endsWith(requests[[1]]$url, "/contain/list%20one/bisphenol"))
  expect_true(endsWith(requests[[2]]$url, "/contain/list%2Ftwo/bisphenol"))
  expect_true("x-api-key" %in% names(requests[[1]]$headers))
  ct_chemical_property_experimental_search_by_range("Melting Point", 0, 100)
  expect_true(endsWith(requests[[3]]$url, "/by-range/Melting%20Point/0/100"))
  expect_error(ct_chemical_property_experimental_search_by_range("Melting Point", 0), "end")
  expect_error(ct_chemical_property_predicted_search_by_range("1", "0", 100), "Invalid")
  expect_length(requests, 3L)
})

test_that("native AMOS PDF requests retain binary response bytes", {
  requests <- list()
  bytes <- charToRaw("%PDF-test\n")
  testthat::local_mocked_bindings(req_perform = function(req, ...) {
    requests[[length(requests) + 1L]] <<- req
    httr2::response(status_code = 200, headers = list(`Content-Type` = "application/pdf"), body = bytes)
  }, .package = "httr2")
  expect_identical(chemi_amos_get_pdf("method", "id/one"), list(bytes))
  expect_true(endsWith(requests[[1]]$url, "/api/amos/get_pdf/method/id%2Fone"))
  expect_error(chemi_amos_get_pdf("method"), "internal_id")
  expect_length(requests, 1L)
})
