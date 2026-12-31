test_that("loading development helpers leaves user request functions alone", {
  root <- generated_contract_package_root()
  skip_if(is.null(root), "Requires the package source tree")

  result <- callr::r(function(root) {
    user_request <- function() "user"
    assign("generic_request", user_request, envir = globalenv())
    pkgload::load_all(root, quiet = TRUE)

    list(
      preserved = identical(globalenv()$generic_request, user_request),
      visible = grep("^generic_.*request$", c(ls(globalenv()), ls("package:ComptoxR")), value = TRUE)
    )
  }, args = list(root))

  expect_true(result$preserved)
  expect_identical(result$visible, "generic_request")
})
