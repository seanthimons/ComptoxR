#' Get mrv file by DTXSID
#'
#' @noMd
#' @param dtxsid dtxsid
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_file_mrv_search_by_dtxsid <- function(dtxsid) {
  if (base::is.null(dtxsid)) {
    base::stop("Required input: dtxsid")
  }
  .api_validation$parameter_values(
    base::list("dtxsid" = dtxsid),
    list(dtxsid = list(type = "string")),
    .api_validation$body_value,
    c(dtxsid = "path")
  )
  params <- base::list("dtxsid" = dtxsid)
  result <- .ct_request(
    method = "GET",
    path = "/chemical/file/mrv/search/by-dtxsid/{dtxsid}",
    path_params = base::list("dtxsid" = params[["dtxsid"]]),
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
