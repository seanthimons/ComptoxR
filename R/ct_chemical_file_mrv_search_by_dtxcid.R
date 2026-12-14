#' Get mrv file by DTXCID
#'
#' @noMd
#' @param dtxcid dtxcid
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_file_mrv_search_by_dtxcid <- function(dtxcid) {
  if (base::is.null(dtxcid)) {
    base::stop("Required input: dtxcid")
  }
  .api_validation$parameter_values(
    base::list("dtxcid" = dtxcid),
    list(dtxcid = list(type = "string")),
    .api_validation$body_value,
    c(dtxcid = "path")
  )
  params <- base::list("dtxcid" = dtxcid)
  result <- .ct_request(
    method = "GET",
    path = "/chemical/file/mrv/search/by-dtxcid/{dtxcid}",
    path_params = base::list("dtxcid" = params[["dtxcid"]]),
    query = base::list(),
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
