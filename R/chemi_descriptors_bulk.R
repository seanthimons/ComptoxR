#' Descriptors
#'
#' @md
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Sends at most 1,000 inputs per request. Wide results retain the original input positions. For multiple requests, raw output is a list of payloads in input order.
#' @param query Chemical identifiers or structures
#' @param type Descriptor engine: padel, rdkit, mordred, or webtest
#' @param chemIdType Input identifier type: DTXSID, DTXCID, SMILES, MOL, CAS, Name, InChI, InChIKey, InChIKey_1 or AnyId.
#' @param headers Request descriptor headers.
#' @param format Deprecated; responses are always JSON.
#' @param timeout Optional upstream calculation timeout.
#' @param output Output contract: validated wide tibble or raw payload.
#' @return Returns a tibble with results
#' @apiStage public
#' @export
#' @examples
#' \dontrun{
#' chemi_descriptors_bulk(query = "CCO", type = "rdkit")
#' }
# Generated with specmill; do not edit by hand.
chemi_descriptors_bulk <- function(
  query,
  type,
  chemIdType = "AnyId",
  headers = FALSE,
  format = "JSON",
  timeout = NULL,
  output = c("wide", "raw")
) {
  params <- base::c(
    base::list(
      "query" = query,
      "type" = type,
      "chemIdType" = chemIdType,
      "headers" = headers,
      "format" = format,
      "timeout" = timeout,
      "output" = output
    ),
    list(.collect_batches = TRUE)
  )
  send <- function(params) {
    state <- run_hook("chemi_descriptors_bulk", "pre_request", base::list(params = params))
    changed <- base::intersect(base::names(params), base::names(state$params))
    params[changed] <- state$params[changed]
    if (base::isTRUE(state$skip_request)) {
      result <- state$result
    } else {
      result <- .ct_request(
        "method" = "POST",
        "path" = state[["request"]][["endpoint"]],
        "path_params" = structure(list(), names = character(0)),
        "query" = structure(list(), names = character(0)),
        "body" = state[["request"]][["body"]],
        "headers" = base::list("Accept" = state[["request"]][["content_type"]]),
        "server" = base::list("url" = state[["request"]][["server"]]),
        "auth" = list(),
        "response_policy" = function(response, context, decode) {
          if (context$status >= 400L) {
            decode()
          }
          context$endpoint <- state$request$endpoint
          .ct_chemi_result(response, context, decode, tidy = FALSE)
        },
        "request_controls" = list(preserve_errors = TRUE)
      )
    }
    state["result"] <- base::list(result)
    result <- run_hook("chemi_descriptors_bulk", "post_response", state)
    result
  }
  result <- .ct_request_each(
    function(chunk) {
      params["query"] <- base::list(chunk)
      send(params)
    },
    params[["query"]],
    1000L,
    on_error = "stop"
  )
  result
  if (base::inherits(result, "httr2_request")) {
    base::return(result)
  }
  base::get(
    "format_calculation_batches",
    envir = base::parent.env(base::environment()),
    mode = "function",
    inherits = FALSE
  )(base::list(result = result, params = params))
}
