logsumexp <- function(x) {
  x_max <- max(x)
  if (!is.finite(x_max)) {
    return(x_max)
  }
  x_max + log(sum(exp(x - x_max)))
}

#' Reference log-convolution for scenario3a gamma (grid)
#'
#' @param x Serial interval value.
#' @param alpha1,beta1 TOST gamma shape/rate.
#' @param alpha2,beta2 Incubation gamma shape/rate.
#' @param offset Left integration shift.
#' @param max_shed Upper bound on infection time.
#' @param width Grid step width.
#' @return Log convolution density at `x`.
#' @export
scenario3a_logconv_grid <- function(
  x, alpha1, beta1, alpha2, beta2, offset, max_shed, width
) {
  lower <- -offset
  upper <- min(x, max_shed)
  if (upper <= lower) {
    return(-Inf)
  }

  s <- seq(lower, upper - .Machine$double.eps, by = width)
  log_terms <- dgamma(s + offset, shape = alpha1, rate = beta1, log = TRUE) +
    dgamma(x - s, shape = alpha2, rate = beta2, log = TRUE) +
    log(width)
  logsumexp(log_terms)
}

#' Reference log-convolution for scenario3a gamma (adaptive integration)
#'
#' @param x Serial interval value.
#' @param alpha1,beta1 TOST gamma shape/rate.
#' @param alpha2,beta2 Incubation gamma shape/rate.
#' @param offset Left integration shift.
#' @param max_shed Upper bound on infection time.
#' @return Log convolution density at `x`.
#' @export
scenario3a_logconv_integrate <- function(
  x, alpha1, beta1, alpha2, beta2, offset, max_shed
) {
  lower <- -offset
  upper <- min(x, max_shed)
  if (upper <= lower) {
    return(-Inf)
  }

  val <- stats::integrate(
    f = function(s) {
      dgamma(s + offset, shape = alpha1, rate = beta1) *
        dgamma(x - s, shape = alpha2, rate = beta2)
    },
    lower = lower,
    upper = upper,
    rel.tol = 1e-8,
    abs.tol = 0
  )$value

  if (val <= 0) {
    return(-Inf)
  }
  log(val)
}

#' Reference total log-likelihood for scenario3a gamma
#'
#' @param si Observed serial intervals.
#' @param si_vec Grid over SI values used for normalization.
#' @param alpha1,beta1 TOST gamma shape/rate.
#' @param alpha2,beta2 Incubation gamma shape/rate.
#' @param offset Left integration shift.
#' @param max_shed Upper bound on infection time.
#' @param width Grid step width, used only for `method = "grid"`.
#' @param method Convolution method: `"grid"` or `"integrate1d"`.
#' @return Scalar total log-likelihood.
#' @export
scenario3a_loglik_reference <- function(
  si,
  si_vec,
  alpha1,
  beta1,
  alpha2,
  beta2,
  offset,
  max_shed,
  width,
  method = c("grid", "integrate1d")
) {
  method <- match.arg(method)

  conv <- switch(
    method,
    grid = function(x) scenario3a_logconv_grid(
      x = x,
      alpha1 = alpha1,
      beta1 = beta1,
      alpha2 = alpha2,
      beta2 = beta2,
      offset = offset,
      max_shed = max_shed,
      width = width
    ),
    integrate1d = function(x) scenario3a_logconv_integrate(
      x = x,
      alpha1 = alpha1,
      beta1 = beta1,
      alpha2 = alpha2,
      beta2 = beta2,
      offset = offset,
      max_shed = max_shed
    )
  )

  log_denom <- logsumexp(vapply(si_vec, conv, numeric(1)))
  sum(vapply(si, conv, numeric(1)) - log_denom)
}
