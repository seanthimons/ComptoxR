#' Get InChIKey by name
#'
#' @noMd
#' @param name name
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_opsin_to_inchikey <- function(name) {
  if (base::is.null(name)) {
    base::stop("Required input: name")
  }
  .api_validation$parameter_values(
    base::list("name" = name),
    list(name = list(type = "string")),
    .api_validation$body_value,
    c(name = "path")
  )
  params <- base::list("name" = name)
  result <- .ct_request(
    method = "GET",
    path = "/chemical/opsin/to-inchikey/{name}",
    path_params = base::list("name" = params[["name"]]),
    query = base::list(),
    body = NULL,
    response_policy = ".ct_opsin_response",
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
