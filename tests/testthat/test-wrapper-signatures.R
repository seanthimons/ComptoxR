test_that("public wrappers retain argument order and defaults", {
  signatures <- readRDS(test_path("fixtures/wrapper-signatures.rds"))
  expect_length(signatures, 47L)
  for (name in names(signatures)) {
    fn <- getExportedValue("ComptoxR", name)
    expect_equal(formals(fn), signatures[[name]], info = name)
  }
})
