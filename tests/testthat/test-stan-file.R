test_that("bundled Stan files exist", {
  expect_true(file.exists(scenario3a_gamma_stan_file("grid")))
  expect_true(file.exists(scenario3a_gamma_stan_file("integrate1d")))
})

test_that("both Stan variants compile", {
  skip_if_not_installed("cmdstanr")

  can_run_cmdstan <- tryCatch({
    isTRUE(cmdstanr::cmdstan_version(error_on_NA = FALSE) >= "2.31")
  }, error = function(e) FALSE)
  skip_if_not(can_run_cmdstan)

  has_processx <- tryCatch({
    requireNamespace("processx", quietly = TRUE)
  }, error = function(e) FALSE)
  skip_if_not(has_processx)

  mod_grid <- scenario3a_gamma_model(method = "grid")
  mod_int <- scenario3a_gamma_model(method = "integrate1d")

  expect_s3_class(mod_grid, "CmdStanModel")
  expect_s3_class(mod_int, "CmdStanModel")
})
