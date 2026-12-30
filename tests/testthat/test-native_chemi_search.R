test_that("search dry runs honor the configured base path without sending requests", {
  withr::local_envvar(chemi_burl = NA)
  withr::local_options(list(comptoxr_native.dry_run = TRUE))
  local_mocked_bindings(req_perform = function(...) stop("unexpected HTTP"), .package = "httr2")
  rlang::local_bindings(probe_observer = function(...) stop("unexpected response"), .env = .ComptoxREnv)

  for (base in list(NULL, "https://example.invalid/api", "https://example.invalid/custom/base")) {
    withr::local_options(list(ComptoxR.chemi_burl = base))
    request <- chemi_search(search_type = "mass", mass_type = "mono", min_mass = 100, max_mass = 101, limit = 1)
    expect_s3_class(request, "httr2_request")
    expect_identical(request$method, "POST")
    expected <- if (is.null(base)) "https://cim.epa.gov/api" else base
    expect_identical(request$url, paste0(expected, "/search"))
  }
})

test_that("hook updates preserve post-response state without overriding all_pages", {
  local_mocked_bindings(
    run_hook = function(name, stage, data) {
      if (stage == "pre_request") override else data
    },
    .package = "ComptoxR"
  )
  local_mocked_bindings(
    req_perform = function(req, ...) {
      offsets <<- c(offsets, req$body$data$offset)
      body <- list(
        totalRecordsCount = 2L,
        recordsCount = 1L,
        offset = req$body$data$offset,
        records = list(list(sid = paste0("sid", req$body$data$offset)))
      )
      httr2::response(
        status_code = 200L,
        headers = list(`Content-Type` = "application/json"),
        body = charToRaw(jsonlite::toJSON(body, auto_unbox = TRUE))
      )
    },
    .package = "httr2"
  )

  for (value in list(FALSE, NULL)) {
    offsets <- numeric()
    override <- list(
      params = list(query = "changed", all_pages = value),
      marker = "keep",
      request = list(body = list(searchType = "MASS", params = list(limit = 1)), options = list(limit = 1))
    )
    state <- chemi_search(all_pages = TRUE)
    expect_equal(offsets, c(0, 1))
    expect_identical(state[names(override)], override)
    expect_identical(state$result, list(list(sid = "sid0"), list(sid = "sid1")))
  }
})
