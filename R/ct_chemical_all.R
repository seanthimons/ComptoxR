#' Get all data
#'
#' @noMd
#' @param next. next
#' @param projection projection
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_all <- function(next. = 1L, projection = NULL) {
  .api_validation$parameter_values(
    base::list("next." = next., "projection" = projection),
    list(next. = list(default = 1L, format = "int64", type = "integer"), projection = list(type = "string")),
    .api_validation$body_value,
    c(next. = "query", projection = "query")
  )
  params <- base::list("next." = next., "projection" = projection)
  if (base::is.character(params[["next."]]) && base::any(!base::nzchar(params[["next."]]))) {
    base::stop("Empty query parameter: next")
  }
  if (base::is.character(params[["projection"]]) && base::any(!base::nzchar(params[["projection"]]))) {
    base::stop("Empty query parameter: projection")
  }
  result <- .ct_request(
    method = "GET",
    path = "/chemical/all",
    path_params = base::list(),
    query = base::list("next" = params[["next."]], "projection" = params[["projection"]]),
    body = NULL,
    server = list(url = "https://comptox.epa.gov/ctx-api"),
    server_resolver = list(name = ".ct_server_url", key = "ctx_burl"),
    auth = list(list(list(
      scheme = "ctx",
      type = "apiKey",
      location = "header",
      name = "x-api-key",
      envvar = "ctx_api_key"
    )))
  )
  result
}
