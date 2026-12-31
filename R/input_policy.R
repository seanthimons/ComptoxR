# Match the input cleanup of the retired generic_request facade before validation.
.ct_legacy_query <- function(query) {
  if (purrr::is_list(query) && !is.data.frame(query)) {
    query <- as.character(unlist(query, use.names = FALSE))
  }
  query <- unique(as.vector(query))
  query <- query[!is.na(query) & query != ""]
  if (!length(query)) cli::cli_abort("Query must be a character vector.")
  query
}

# Normalize before splitting so duplicates cannot straddle requests.
.ct_lookup_ids <- function(ids) {
  if (is.null(ids) || !length(ids)) {
    cli::cli_abort("ids must be a non-empty character vector")
  }
  ids <- unique(as.character(ids))
  ids[!is.na(ids) & ids != ""]
}

 .ct_lookup_body <- function(params) {
    if (!length(params$ids))
        cli::cli_abort("Either query or chemicals parameter must be provided.")
    c(list(ids = as.list(params$ids)), params[c("idsType", "fuzzy", "mol")], Filter(Negate(is.null),
        params[c("filters", "format")]))
}

.ct_single_path_query <- function(query) {
    query <- .ct_legacy_query(query)
    if (length(query) > 1L) cli::cli_abort("Cannot use path_params with batching. Path parameter endpoints do not support batch queries.")
    query
}
