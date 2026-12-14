#' Get structure image for SMILES
#'
#' @noMd
#' @param smiles smiles
#' @param Image.Format Image Format
#' @return Decoded response returned by the client request helper.
#' @export
# Generated with specmill; do not edit by hand.
ct_chemical_file_image_generate <- function(smiles, Image.Format = "PNG") {
  if (base::is.null(smiles)) {
    base::stop("Required input: smiles")
  }
  .api_validation$parameter_values(
    base::list("smiles" = smiles, "Image.Format" = Image.Format),
    list(
      smiles = list(type = "string"),
      Image.Format = list(enum = list("PNG", "SVG"), type = "string", default = "PNG")
    ),
    .api_validation$body_value,
    c(smiles = "query", Image.Format = "query")
  )
  params <- base::list("smiles" = smiles, "Image.Format" = Image.Format)
  if (base::is.character(params[["smiles"]]) && base::any(!base::nzchar(params[["smiles"]]))) {
    base::stop("Empty query parameter: smiles")
  }
  if (base::is.character(params[["Image.Format"]]) && base::any(!base::nzchar(params[["Image.Format"]]))) {
    base::stop("Empty query parameter: Image Format")
  }
  result <- .ct_request(
    method = "GET",
    path = "/chemical/file/image/generate",
    path_params = base::list(),
    query = base::list("smiles" = params[["smiles"]], "Image Format" = params[["Image.Format"]]),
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
