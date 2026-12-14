#' Check for link for a batch of DTXSIDs
#'
#' @noMd
#' @param body Request body. Arrays longer than 100 items are sent in chunks of that size and the results are combined.
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_wikipedia_by_dtxsid_bulk <- function(body) {
  if (base::missing(body)) {
    base::stop("Required body")
  }
  if (!base::missing(body)) {
    body <- base::tryCatch(
      .api_validation$body_value(body, list(items = list(type = "string"), type = "array")),
      error = function(e) base::stop("Invalid body: ", base::conditionMessage(e), call. = FALSE)
    )
    if (base::is.null(body)) body <- jsonlite::unbox(NA)
  }
  params <- base::list("body" = body)
  send <- function(params) {
    result <- .ct_request(
      method = "POST",
      path = "/chemical/wikipedia/by-dtxsid/",
      path_params = base::list(),
      query = base::list(),
      body = params[["body"]],
      server = list(url = "https://comptox.epa.gov/ctx-api"),
      server_resolver = list(name = ".ct_server_url", key = "ctx_burl"),
      auth = list(list(list(
        scheme = "ctx",
        type = "apiKey",
        location = "header",
        name = "x-api-key",
        envvar = "ctx_api_key"
      ))),
      batch = list(max_items = 100L)
    )
    result
  }
  .ct_request_each(
    function(chunk) {
      params["body"] <- base::list(chunk)
      send(params)
    },
    params[["body"]],
    100L,
    on_error = "drop"
  )
}
