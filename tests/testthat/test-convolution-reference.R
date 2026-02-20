test_that("grid and integrate reference convolutions agree", {
  x <- c(1.2, 2.5, 4.0, 6.5)
  params <- list(
    alpha1 = 2.3,
    beta1 = 0.55,
    alpha2 = 3.1,
    beta2 = 0.7,
    offset = 1.0,
    max_shed = 12,
    width = 0.02
  )

  lg <- vapply(
    x,
    function(xx) do.call(scenario3a_logconv_grid, c(list(x = xx), params)),
    numeric(1)
  )
  li <- vapply(
    x,
    function(xx) do.call(
      scenario3a_logconv_integrate,
      c(list(x = xx), params[setdiff(names(params), "width")])
    ),
    numeric(1)
  )

  expect_equal(lg, li, tolerance = 0.08)
})

test_that("total log-likelihood agrees across methods", {
  si <- c(1.5, 2.8, 3.6, 5.2)
  si_vec <- seq(0.2, 10, by = 0.2)

  ll_grid <- scenario3a_loglik_reference(
    si = si,
    si_vec = si_vec,
    alpha1 = 2.0,
    beta1 = 0.5,
    alpha2 = 3.0,
    beta2 = 0.75,
    offset = 1.0,
    max_shed = 12,
    width = 0.02,
    method = "grid"
  )

  ll_int <- scenario3a_loglik_reference(
    si = si,
    si_vec = si_vec,
    alpha1 = 2.0,
    beta1 = 0.5,
    alpha2 = 3.0,
    beta2 = 0.75,
    offset = 1.0,
    max_shed = 12,
    width = 0.02,
    method = "integrate1d"
  )

  expect_equal(ll_grid, ll_int, tolerance = 0.2)
})
