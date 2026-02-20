\name{scenario3a_loglik_reference}
\alias{scenario3a_logconv_grid}
\alias{scenario3a_logconv_integrate}
\alias{scenario3a_loglik_reference}
\title{Reference Convolution Utilities for Scenario 3a Gamma}
\description{Deterministic R reference implementations of the scenario3a gamma convolution and total log-likelihood.}
\usage{
scenario3a_logconv_grid(
  x,
  alpha1,
  beta1,
  alpha2,
  beta2,
  offset,
  max_shed,
  width
)

scenario3a_logconv_integrate(
  x,
  alpha1,
  beta1,
  alpha2,
  beta2,
  offset,
  max_shed
)

scenario3a_loglik_reference(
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
)
}
\arguments{
  \item{x}{Serial interval value.}
  \item{si}{Observed serial interval values.}
  \item{si_vec}{Grid over serial interval values used for normalization.}
  \item{alpha1,beta1}{TOST gamma shape/rate.}
  \item{alpha2,beta2}{Incubation gamma shape/rate.}
  \item{offset}{Left integration shift.}
  \item{max_shed}{Upper bound on infection time.}
  \item{width}{Grid width for the \code{"grid"} method.}
  \item{method}{Convolution method: \code{"grid"} or \code{"integrate1d"}.}
}
\value{A numeric log-density or total log-likelihood.}
