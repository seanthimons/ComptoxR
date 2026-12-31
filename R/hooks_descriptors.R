# Descriptor request hooks
#
# These wrappers have incompatible aggregate and dedicated service contracts.
# Pre-request hooks normalize those contracts into generic-helper request state;
# post-response hooks validate and format the successful helper result.

descriptor_selected_server <- function() {
  sub('/+$', '', .endpoint_target('chemi_burl'))
}

descriptor_scalar_chr <- function(x, default = NA_character_) {
  if (is.null(x) || length(x) == 0 || is.na(x[[1]])) {
    return(default)
  }
  as.character(x[[1]])
}

descriptor_scalar_num <- function(x, default = NA_real_) {
  if (is.null(x) || length(x) == 0 || is.na(x[[1]])) {
    return(default)
  }
  as.numeric(x[[1]])
}

descriptor_error_text <- function(x) {
  if (is.null(x) || length(x) == 0) {
    return(NA_character_)
  }
  if (is.list(x) && !is.null(names(x))) {
    parts <- unlist(x[c("code", "errorCode", "error", "message")], recursive = TRUE, use.names = FALSE)
  } else {
    parts <- unlist(x, recursive = TRUE, use.names = FALSE)
  }
  parts <- unique(as.character(parts[!is.na(parts) & nzchar(as.character(parts))]))
  if (length(parts) == 0) NA_character_ else paste(parts, collapse = ": ")
}

descriptor_validate_choice <- function(value, choices, arg) {
  value <- descriptor_scalar_chr(value)
  if (is.na(value) || !nzchar(value)) {
    cli::cli_abort("{.arg {arg}} must be a non-empty string.")
  }
  match_index <- match(tolower(value), tolower(choices))
  if (is.na(match_index)) {
    cli::cli_abort(
      "{.arg {arg}} must be one of {paste(choices, collapse = ', ')}; received {.val {value}}."
    )
  }
  choices[[match_index]]
}

descriptor_validate_logical <- function(value, arg) {
  if (length(value) != 1 || is.na(value) || !is.logical(value)) {
    cli::cli_abort("{.arg {arg}} must be one TRUE or FALSE value.")
  }
  value
}

descriptor_input_param <- function(fn_name) {
  switch(
    fn_name,
    chemi_descriptors = "smiles",
    chemi_descriptors_bulk = "query",
    chemi_padel = "smiles",
    chemi_padel_bulk = "query",
    chemi_rdkit = "smiles",
    chemi_rdkit_bulk = "chemicals",
    chemi_mordred = "smiles",
    chemi_mordred_bulk = "chemicals",
    chemi_webtest = "smiles",
    chemi_webtest_bulk = "query",
    cli::cli_abort("Unknown descriptor wrapper {.fn {fn_name}}.")
  )
}

descriptor_is_bulk <- function(fn_name) {
  grepl("_bulk$", fn_name)
}

descriptor_engine <- function(fn_name, params) {
  switch(
    fn_name,
    chemi_descriptors = tolower(params$type),
    chemi_descriptors_bulk = tolower(params$type),
    chemi_padel = "padel",
    chemi_padel_bulk = "padel",
    chemi_rdkit = "rdkit",
    chemi_rdkit_bulk = "rdkit",
    chemi_mordred = "mordred",
    chemi_mordred_bulk = "mordred",
    chemi_webtest = "webtest",
    chemi_webtest_bulk = "webtest",
    NA_character_
  )
}

descriptor_validate_common_request <- function(data) {
  params <- data$params
  fn_name <- data$fn_name
  input_param <- descriptor_input_param(fn_name)
  inputs <- params[[input_param]]

  if (is.null(inputs) || length(inputs) == 0) {
    cli::cli_abort("{.arg {input_param}} must contain at least one input.")
  }
  if (!descriptor_is_bulk(fn_name) && length(inputs) != 1) {
    cli::cli_abort("{.arg {input_param}} must contain exactly one input.")
  }

  params$output <- match.arg(params$output %||% c("wide", "raw"), c("wide", "raw"))
  params$.inputs <- as.character(inputs)
  params$.input_param <- input_param

  if (fn_name %in% c("chemi_descriptors", "chemi_descriptors_bulk")) {
    params$type <- descriptor_validate_choice(
      params$type,
      c("padel", "rdkit", "mordred", "webtest"),
      "type"
    )
  }

  format_wrappers <- c("chemi_descriptors", "chemi_descriptors_bulk", "chemi_webtest_bulk")
  if (fn_name %in% format_wrappers) {
    format <- descriptor_validate_choice(
      params$format %||% "JSON",
      c("JSON", "CSV", "TSV"),
      "format"
    )
    # ponytail: CSV/TSV never worked end to end; revisit with #343 if a consumer appears.
    if (!identical(format, "JSON")) {
      lifecycle::deprecate_warn(
        "3.0.0",
        paste0(fn_name, "(format)"),
        details = "Responses are always JSON; CSV/TSV output is no longer supported.",
        # Raised inside a hook; attribute to the caller, not to ComptoxR.
        user_env = globalenv()
      )
    }
  }
  params$format <- "JSON"

  if ("headers" %in% names(params)) {
    params$headers <- descriptor_validate_logical(params$headers %||% FALSE, "headers")
  }
  params$.request_headers <- identical(params$output, "wide") || isTRUE(params$headers)

  if (fn_name %in% c("chemi_descriptors_bulk", "chemi_webtest_bulk")) {
    params$chemIdType <- descriptor_validate_choice(
      params$chemIdType %||% "AnyId",
      c(
        "DTXSID",
        "DTXCID",
        "SMILES",
        "MOL",
        "CAS",
        "Name",
        "InChI",
        "InChIKey",
        "InChIKey_1",
        "AnyId"
      ),
      "chemIdType"
    )
  } else {
    params$chemIdType <- "AnyId"
  }

  if (fn_name %in% c("chemi_padel", "chemi_padel_bulk")) {
    params$x2d <- descriptor_validate_logical(params$x2d %||% TRUE, "x2d")
    params$x3d <- descriptor_validate_logical(params$x3d %||% FALSE, "x3d")
    params$fp <- descriptor_validate_logical(params$fp %||% FALSE, "fp")
  }

  if (fn_name %in% c("chemi_rdkit", "chemi_rdkit_bulk")) {
    options <- params$options %||% list()
    if (!is.list(options) || (length(options) > 0 && is.null(names(options)))) {
      cli::cli_abort("{.arg options} must be a named list.")
    }
    params$type <- params$type %||% options$type %||% "ecfp"
    params$radius <- params$radius %||% options$radius %||% 3L
    params$bits <- params$bits %||% options$bits %||% 1024L
    params$type <- descriptor_scalar_chr(params$type)
    if (is.na(params$type) || !nzchar(params$type)) {
      cli::cli_abort("{.arg type} must be a non-empty RDKit fingerprint type.")
    }
    params$radius <- as.integer(params$radius)
    params$bits <- as.integer(params$bits)
    if (length(params$radius) != 1 || is.na(params$radius) || params$radius < 0) {
      cli::cli_abort("{.arg radius} must be one non-negative integer.")
    }
    if (length(params$bits) != 1 || is.na(params$bits) || params$bits < 1) {
      cli::cli_abort("{.arg bits} must be one positive integer.")
    }
    options[c("type", "radius", "bits")] <- NULL
    params$.engine_options <- c(
      options,
      list(type = params$type, radius = params$radius, bits = params$bits)
    )
  }

  if (fn_name %in% c("chemi_mordred", "chemi_mordred_bulk")) {
    options <- params$options %||% list()
    if (!is.list(options) || (length(options) > 0 && is.null(names(options)))) {
      cli::cli_abort("{.arg options} must be a named list.")
    }
    params$headers <- params$headers %||% options$headers %||% FALSE
    params$inchi <- params$inchi %||% options$inchi %||% TRUE
    params$headers <- descriptor_validate_logical(params$headers, "headers")
    params$inchi <- descriptor_validate_logical(params$inchi, "inchi")
    params$.request_headers <- identical(params$output, "wide") || isTRUE(params$headers)
    options[c("headers", "inchi")] <- NULL
    params$.engine_options <- c(
      options,
      list(headers = params$.request_headers, inchi = params$inchi)
    )
  }

  data$params <- params
  data
}

validate_descriptor_request <- function(data) {
  descriptor_validate_common_request(data)
}

descriptor_found_record <- function(item) {
  is.list(item) &&
    # DUPLICATE (a second identifier for an already-listed substance) and
    # CONVERTED (a structure not in DSSTox) still carry a usable chemical record.
    toupper(descriptor_scalar_chr(item$result, "")) %in%
      c("FOUND", "DUPLICATE", "CONVERTED") &&
    is.list(item$chemical)
}

descriptor_resolved_smiles <- function(item) {
  if (!descriptor_found_record(item)) {
    return(NA_character_)
  }
  descriptor_scalar_chr(item$chemical$canonicalSmiles, descriptor_scalar_chr(item$chemical$smiles))
}

descriptor_resolved_sid <- function(item) {
  # A CONVERTED structure has no DSSTox record; its chemId is an InChIKey.
  converted <- identical(toupper(descriptor_scalar_chr(item$result, "")), "CONVERTED")
  if (!descriptor_found_record(item) || converted) {
    return(NA_character_)
  }
  descriptor_scalar_chr(
    item$chemical$sid,
    descriptor_scalar_chr(item$chemical$chemId, descriptor_scalar_chr(item$chemical$id))
  )
}

#' Map resolver items back to the identifiers that were looked up
#'
#' The resolver returns one or more items per identifier, in input order, and
#' may normalize the query it echoes ("0000080-05-7" comes back as "80-05-7").
#' Runs of items with the same echo are one input. When the run count doesn't
#' match `lookup` (two inputs that normalize to the same echo), only exact
#' echoes are matched, so a normalized input goes unresolved rather than
#' taking another input's record.
#'
#' @param resolved Untidied `chemi_resolver_lookup_bulk()` result.
#' @param lookup Unique identifiers sent to the resolver.
#' @return List named by `lookup`; each element is the first item with SMILES
#'   for that identifier (or its first item), or NULL.
#' @noRd
descriptor_resolver_items <- function(resolved, lookup) {
  out <- stats::setNames(vector("list", length(lookup)), lookup)
  if (!is.list(resolved) || length(resolved) == 0) {
    return(out)
  }
  if (!is.null(names(resolved)) && any(names(resolved) %in% lookup)) {
    for (name in intersect(names(resolved), lookup)) {
      out[name] <- list(resolved[[name]])
    }
    return(out)
  }
  queries <- vapply(
    resolved,
    function(item) descriptor_scalar_chr(if (is.list(item)) item$query, ""),
    character(1)
  )
  n <- length(queries)
  # Items without an echo each count as one input.
  group <- cumsum(c(TRUE, queries[-1] == "" | queries[-1] != queries[-n]))
  groups <- unname(split(resolved, group))
  keys <- if (length(groups) == length(lookup)) {
    lookup
  } else {
    queries[!duplicated(group)]
  }
  for (i in seq_along(groups)) {
    key <- keys[[i]]
    if (!key %in% lookup || !is.null(out[[key]])) {
      next
    }
    usable <- Filter(
      function(item) !is.na(descriptor_resolved_smiles(item)),
      groups[[i]]
    )
    out[key] <- list(if (length(usable) > 0) usable[[1]] else groups[[i]][[1]])
  }
  out
}

descriptor_should_resolve <- function(value, chem_id_type) {
  if (is.na(value) || !nzchar(trimws(value))) {
    return(FALSE)
  }
  if (chem_id_type %in% c("DTXSID", "DTXCID", "CAS")) {
    return(TRUE)
  }
  looks_like_smiles_identifier(value)
}

resolve_descriptor_inputs <- function(data) {
  params <- data$params
  inputs <- params$.inputs
  chem_id_type <- params$chemIdType %||% "AnyId"

  input_map <- lapply(seq_along(inputs), function(index) {
    value <- inputs[[index]]
    missing <- is.na(value) || !nzchar(trimws(value))
    list(
      query = value,
      input_index = as.integer(index),
      request_value = if (missing) NA_character_ else value,
      sid = NA_character_,
      status = if (missing) "error" else "pending",
      error = if (missing) "Input is missing or empty." else NA_character_,
      resolved = FALSE
    )
  })

  resolve_index <- which(vapply(
    input_map,
    function(item) descriptor_should_resolve(item$query, chem_id_type),
    logical(1)
  ))

  if (length(resolve_index) > 0) {
    identifiers <- vapply(input_map[resolve_index], `[[`, character(1), "query")
    unique_identifiers <- unique(identifiers)
    lookup_type <- if (chem_id_type %in% c("DTXSID", "DTXCID", "CAS")) chem_id_type else "AnyId"
    resolved <- tryCatch(
      chemi_resolver_lookup_bulk(ids = unique_identifiers, idsType = lookup_type, tidy = FALSE),
      error = function(e) e
    )

    if (inherits(resolved, "error")) {
      for (index in resolve_index) {
        input_map[[index]]$request_value <- NA_character_
        input_map[[index]]$status <- "error"
        input_map[[index]]$error <- paste0("Identifier resolution failed: ", conditionMessage(resolved))
      }
    } else {
      by_identifier <- descriptor_resolver_items(resolved, unique_identifiers)

      for (index in resolve_index) {
        identifier <- input_map[[index]]$query
        item <- by_identifier[[identifier]]
        smiles <- descriptor_resolved_smiles(item)
        if (is.na(smiles) || !nzchar(smiles)) {
          input_map[[index]]$request_value <- NA_character_
          input_map[[index]]$status <- "error"
          input_map[[index]]$error <- paste0(
            "Unable to resolve chemical identifier ",
            identifier,
            " to canonical SMILES."
          )
        } else {
          input_map[[index]]$request_value <- smiles
          input_map[[index]]$sid <- descriptor_resolved_sid(item)
          input_map[[index]]$resolved <- TRUE
        }
      }
    }
  }

  params$.input_map <- input_map
  params$.eligible_index <- which(vapply(
    input_map,
    function(item) identical(item$status, "pending"),
    logical(1)
  ))
  data$params <- params
  if (length(params$.eligible_index) == 0) {
    data$skip_request <- TRUE
    data$result <- list()
  }
  data
}

descriptor_padel_options <- function(params, post = FALSE) {
  if (isTRUE(post)) {
    list(
      compute2D = params$x2d,
      compute3D = params$x3d,
      computeFingerprints = params$fp,
      headers = params$.request_headers,
      timeout = params$timeout
    )
  } else {
    list(
      `2d` = params$x2d,
      `3d` = params$x3d,
      fp = params$fp,
      headers = params$.request_headers,
      timeout = params$timeout
    )
  }
}

descriptor_engine_options <- function(engine, params, post = FALSE) {
  options <- switch(
    engine,
    padel = descriptor_padel_options(params, post = post),
    rdkit = params$.engine_options %||%
      list(
        type = params$type %||% "ecfp",
        radius = params$radius %||% 3L,
        bits = params$bits %||% 1024L
      ),
    mordred = params$.engine_options %||%
      list(
        headers = params$.request_headers,
        inchi = params$inchi %||% TRUE
      ),
    webtest = list(headers = params$.request_headers),
    list(headers = params$.request_headers, timeout = params$timeout)
  )
  options[!vapply(options, is.null, logical(1))]
}

descriptor_request_chem_id_type <- function(params) {
  input_map <- params$.input_map[params$.eligible_index]
  all_resolved <- length(input_map) > 0 &&
    all(vapply(input_map, function(item) isTRUE(item$resolved), logical(1)))
  if (isTRUE(all_resolved) || identical(params$chemIdType, "SMILES")) {
    "SMILES"
  } else {
    params$chemIdType %||% "AnyId"
  }
}

descriptor_eligible_values <- function(params) {
  vapply(
    params$.input_map[params$.eligible_index],
    `[[`,
    character(1),
    "request_value"
  )
}

descriptor_refresh_request <- function(data) {
  params <- data$params
  fn_name <- data$fn_name
  route <- params$.route
  engine <- descriptor_engine(fn_name, params)
  eligible_values <- descriptor_eligible_values(params)
  scalar_value <- if (length(eligible_values) > 0) {
    eligible_values[[1]]
  } else {
    NA_character_
  }
  is_bulk <- descriptor_is_bulk(fn_name)
  request <- list(
    endpoint = route$endpoint,
    server = route$server,
    method = if (is_bulk) "POST" else "GET",
    content_type = "application/json",
    format = route$format,
    options = list(),
    body = NULL
  )

  if (identical(route$mode, "aggregate")) {
    if (is_bulk) {
      request$body <- list(
        chemicals = I(eligible_values),
        chemIdType = descriptor_request_chem_id_type(params),
        format = route$format,
        options = descriptor_engine_options(engine, params, post = TRUE),
        type = engine
      )
    } else {
      request$options <- c(
        list(
          smiles = scalar_value,
          type = engine,
          headers = params$.request_headers,
          format = route$format,
          timeout = params$timeout
        )
      )
      request$options <- request$options[!vapply(request$options, is.null, logical(1))]
    }
  } else if (is_bulk) {
    request$body <- list(
      chemicals = I(eligible_values),
      options = descriptor_engine_options(engine, params, post = TRUE)
    )
    if (identical(engine, "webtest")) {
      request$body$chemIdType <- descriptor_request_chem_id_type(params)
      request$body$format <- route$format
    }
  } else {
    request$options <- c(
      list(smiles = scalar_value),
      descriptor_engine_options(engine, params, post = FALSE)
    )
  }

  data$params <- params
  data$request <- request
  data
}

descriptor_prepare_request <- function(data, mode, endpoint, format = NULL) {
  params <- data$params
  params$.route <- list(
    server = descriptor_selected_server(),
    endpoint = endpoint,
    mode = mode,
    fallback_used = FALSE,
    format = format %||% params$format
  )
  data$params <- params
  descriptor_refresh_request(data)
}

prepare_aggregate_descriptor_request <- function(data) {
  descriptor_prepare_request(data, "aggregate", "descriptors")
}

prepare_padel_descriptor_request <- function(data) {
  descriptor_prepare_request(data, "dedicated", "padel", "JSON")
}

prepare_rdkit_descriptor_request <- function(data) {
  descriptor_prepare_request(data, "dedicated", "rdkit", "JSON")
}

prepare_mordred_descriptor_request <- function(data) {
  descriptor_prepare_request(data, "dedicated", "mordred", "JSON")
}

prepare_webtest_descriptor_request <- function(data) {
  descriptor_prepare_request(data, "dedicated", "webtest")
}

descriptor_apply_fallback <- function(
  data,
  server,
  endpoint,
  reason,
  engine_options = NULL
) {
  params <- data$params
  params$.route$server <- server
  params$.route$endpoint <- endpoint
  params$.route$mode <- "dedicated"
  params$.route$format <- "JSON"
  params$.route$fallback_used <- TRUE
  if (!is.null(engine_options)) {
    params$.engine_options <- engine_options
  }
  cli::cli_warn(reason)
  data$params <- params
  descriptor_refresh_request(data)
}

apply_aggregate_rdkit_fallback <- function(data) {
  params <- data$params
  production <- identical(sub('/+$', '', params$.route$server), sub('/+$', '', .endpoint_default('chemi_burl')))
  needs_headers <- identical(params$output, "wide") || isTRUE(params$.request_headers)
  if (
    identical(descriptor_engine(data$fn_name, params), "rdkit") &&
      (production && needs_headers)
  ) {
    return(descriptor_apply_fallback(
      data,
      params$.route$server,
      "rdkit",
      paste(
        "The selected aggregate RDKit route cannot provide a validated 1,024-bit header-bearing response;",
        "using its dedicated RDKit service."
      ),
      engine_options = list(type = "ecfp", radius = 3L, bits = 1024L)
    ))
  }
  data
}

descriptor_result_body <- function(result) {
  if (
    is.list(result) &&
      length(result) == 1 &&
      is.list(result[[1]]) &&
      !is.null(names(result[[1]])) &&
      any(c("chemicals", "headers", "error", "errors", "message") %in% names(result[[1]]))
  ) {
    return(result[[1]])
  }
  result
}

validate_descriptor_response <- function(data) {
  body <- descriptor_result_body(data$result)
  error <- NA_character_
  if (
    !isTRUE(data$skip_request) &&
      (is.null(body) ||
        length(body) == 0 ||
        (is.character(body) && length(body) == 1 && !nzchar(body)))
  ) {
    error <- "Descriptor service returned an empty response."
  }
  if (is.na(error) && is.list(body)) {
    embedded <- descriptor_error_text(body[c("error", "errors", "message")])
    if (!is.na(embedded) && is.null(body$chemicals)) {
      error <- paste0("Descriptor service returned an error: ", embedded)
    }
  }

  data$response_error <- error
  data
}

descriptor_json_records <- function(body) {
  records <- body$chemicals %||% list()
  if (is.data.frame(records)) {
    records <- lapply(seq_len(nrow(records)), function(i) as.list(records[i, , drop = FALSE]))
  }
  if (
    is.list(records) &&
      length(records) > 0 &&
      !is.null(names(records)) &&
      any(c("ordinal", "id", "smiles", "descriptors") %in% names(records))
  ) {
    records <- list(records)
  }
  records
}

descriptor_rdkit_headers <- function(params, records) {
  bits <- params$bits %||% params$.engine_options$bits
  if (is.null(bits) || length(bits) == 0 || is.na(bits)) {
    lengths <- vapply(records, function(record) length(record$descriptors %||% list()), integer(1))
    bits <- if (length(lengths) == 0) 0L else max(lengths)
  }
  if (bits < 1) {
    return(character())
  }
  width <- max(4L, nchar(as.character(bits)))
  prefix <- tolower(params$.engine_options$type %||% params$type %||% "rdkit")
  sprintf(paste0(prefix, "_%0", width, "d"), seq_len(bits))
}

descriptor_response_records <- function(data) {
  body <- descriptor_result_body(data$result)
  list(
    records = descriptor_json_records(body),
    headers = as.character(unlist(body$headers %||% character(), use.names = FALSE))
  )
}

recover_descriptor_rows <- function(data) {
  if (identical(data$params$output, "raw")) {
    return(data)
  }

  parsed <- descriptor_response_records(data)
  headers <- parsed$headers
  if (length(headers) == 0 && identical(descriptor_engine(data$fn_name, data$params), "rdkit")) {
    headers <- descriptor_rdkit_headers(data$params, parsed$records)
  }

  input_map <- data$params$.input_map
  eligible <- data$params$.eligible_index
  records <- parsed$records
  equal_counts <- length(records) == length(eligible)
  mapped <- stats::setNames(rep(list(NULL), length(input_map)), as.character(seq_along(input_map)))

  if (is.na(data$response_error)) {
    first_index <- function(keys) {
      keys <- as.character(keys)
      valid <- which(!is.na(keys) & nzchar(keys))
      if (length(valid) == 0) {
        return(integer())
      }
      unique_keys <- unique(keys[valid])
      stats::setNames(
        valid[match(unique_keys, keys[valid])],
        unique_keys
      )
    }
    ordinals <- vapply(
      records,
      function(record) {
        suppressWarnings(as.integer(descriptor_scalar_num(record$ordinal)))
      },
      integer(1)
    )
    ids <- vapply(
      records,
      function(record) {
        descriptor_scalar_chr(record$id)
      },
      character(1)
    )
    smiles <- vapply(
      records,
      function(record) {
        descriptor_scalar_chr(record$smiles)
      },
      character(1)
    )
    ordinal_index <- first_index(ifelse(is.na(ordinals), NA_character_, as.character(ordinals + 1L)))
    id_index <- first_index(ids)
    smiles_index <- first_index(smiles)

    for (eligible_position in seq_along(eligible)) {
      input_index <- eligible[[eligible_position]]
      input_item <- input_map[[input_index]]
      candidate_indices <- c(
        unname(ordinal_index[as.character(eligible_position)]),
        unname(id_index[input_item$request_value]),
        unname(smiles_index[input_item$request_value])
      )
      candidate_indices <- candidate_indices[!is.na(candidate_indices)]
      if (length(candidate_indices) == 0 && equal_counts) {
        candidate_indices <- eligible_position
      }
      if (length(candidate_indices) > 0 && candidate_indices[[1]] <= length(records)) {
        mapped[[as.character(input_index)]] <- records[[min(candidate_indices)]]
      }
    }
  }

  data$descriptor_headers <- headers
  data$descriptor_records <- mapped
  data
}

add_descriptor_provenance <- function(data) {
  route <- data$params$.route
  data$provenance <- list(
    source_server = route$server,
    source_endpoint = route$endpoint,
    fallback_used = isTRUE(route$fallback_used)
  )
  data
}

descriptor_raw_result <- function(data) {
  result <- descriptor_result_body(data$result)
  if (is.null(result)) {
    result <- list()
  }
  attr(result, "source_server") <- data$provenance$source_server
  attr(result, "source_endpoint") <- data$provenance$source_endpoint
  attr(result, "fallback_used") <- data$provenance$fallback_used
  attr(result, "input_map") <- data$params$.input_map
  if (!is.na(data$response_error)) {
    attr(result, "response_error") <- data$response_error
  }
  result
}

descriptor_record_error <- function(record, headers) {
  embedded <- descriptor_error_text(record[c("error", "errors", "message")])
  descriptors <- record$descriptors %||% list()
  if (!is.na(embedded)) {
    return(embedded)
  }
  if (length(descriptors) == 0) {
    return("No descriptor values were returned for this input.")
  }
  if (length(headers) == 0) {
    return("Descriptor headers are missing; values were not paired.")
  }
  if (length(descriptors) != length(headers)) {
    return(paste0(
      "Descriptor header/value count mismatch (",
      length(headers),
      " headers, ",
      length(descriptors),
      " values); values were not paired."
    ))
  }
  NA_character_
}

format_descriptor_result <- function(data) {
  result <- format_descriptor_result_payload(data)
  if (isTRUE(data$params$.collect_batches)) list(result) else result
}

format_descriptor_result_payload <- function(data) {
  if (identical(data$params$output, "raw")) {
    return(descriptor_raw_result(data))
  }

  headers <- data$descriptor_headers %||% character()
  row_count <- length(data$params$.input_map)
  fixed <- list(
    query = rep(NA_character_, row_count),
    input_index = seq_len(row_count),
    status = rep(NA_character_, row_count),
    error = rep(NA_character_, row_count),
    smiles = rep(NA_character_, row_count),
    inchi = rep(NA_character_, row_count),
    inchi_key = rep(NA_character_, row_count),
    source_server = rep(data$provenance$source_server, row_count),
    source_endpoint = rep(data$provenance$source_endpoint, row_count),
    fallback_used = rep(data$provenance$fallback_used, row_count)
  )
  descriptor_columns <- stats::setNames(
    rep(list(rep(list(NA), row_count)), length(headers)),
    headers
  )
  columns <- c(fixed, descriptor_columns)

  for (i in seq_along(data$params$.input_map)) {
    input <- data$params$.input_map[[i]]
    record <- data$descriptor_records[[as.character(i)]]
    row_error <- input$error
    if (identical(input$status, "pending")) {
      if (!is.na(data$response_error)) {
        row_error <- data$response_error
      } else if (is.null(record)) {
        row_error <- "No descriptor result was returned for this input."
      } else {
        row_error <- descriptor_record_error(record, headers)
      }
    }

    status <- if (is.na(row_error)) "ok" else "error"
    columns$query[[i]] <- input$query
    columns$input_index[[i]] <- input$input_index
    columns$status[[i]] <- status
    columns$error[[i]] <- row_error
    columns$smiles[[i]] <- if (is.null(record)) {
      if (isTRUE(input$resolved)) input$request_value else NA_character_
    } else {
      descriptor_scalar_chr(record$smiles, input$request_value)
    }
    columns$inchi[[i]] <- if (is.null(record)) NA_character_ else descriptor_scalar_chr(record$inchi)
    columns$inchi_key[[i]] <- if (is.null(record)) NA_character_ else descriptor_scalar_chr(record$inchiKey)

    descriptors <- if (!is.null(record) && is.na(row_error)) record$descriptors else NULL
    for (j in seq_along(headers)) {
      value <- if (is.null(descriptors)) NA else descriptors[[j]]
      if (is.null(value)) value <- NA
      columns[[10L + j]][[i]] <- value
    }
  }

  for (j in seq_along(headers)) {
    values <- columns[[10L + j]]
    atomic <- tryCatch(unlist(values, recursive = FALSE, use.names = FALSE), error = function(e) NULL)
    if (!is.null(atomic) && length(atomic) == length(values)) {
      columns[[10L + j]] <- atomic
    }
  }

  tibble::as_tibble(columns, .name_repair = "minimal")
}

# A raw payload can itself be an unnamed list (including an empty list).
# Keep it intact when Specmill combines the records from multiple requests.
format_calculation_batches <- function(data) {
  batches <- data$result
  if (!length(batches)) return(batches)
  if (length(batches) == 1L) return(batches[[1L]])
  if (!is.data.frame(batches[[1L]])) return(batches)

  # WebTEST can emit several rows for the same input. Each chunk numbers
  # its inputs from one, including unresolved inputs and missing values.
  offset <- 0L
  for (i in seq_along(batches)) {
    batches[[i]]$input_index <- batches[[i]]$input_index + offset
    offset <- max(batches[[i]]$input_index)
  }
  dplyr::bind_rows(batches)
}
