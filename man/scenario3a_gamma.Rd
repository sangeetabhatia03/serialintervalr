\name{scenario3a_gamma_model}
\alias{scenario3a_gamma_model}
\alias{scenario3a_gamma_stan_file}
\alias{fit_scenario3a_gamma}
\title{Scenario 3a Gamma Stan Model Interface}
\description{Compile and fit bundled scenario3a gamma Stan models with either grid-based or integrate_1d convolution.}
\usage{
scenario3a_gamma_stan_file(method = c("grid", "integrate1d"))

scenario3a_gamma_model(
  method = c("grid", "integrate1d"),
  force_recompile = FALSE,
  ...
)

fit_scenario3a_gamma(
  data,
  method = c("grid", "integrate1d"),
  chains = 4,
  parallel_chains = min(chains, 4),
  iter_warmup = 1000,
  iter_sampling = 1000,
  seed = NULL,
  refresh = 100,
  force_recompile = FALSE,
  ...
)
}
\arguments{
  \item{method}{Convolution method: \code{"grid"} or \code{"integrate1d"}.}
  \item{force_recompile}{Logical; force Stan model recompilation.}
  \item{...}{Additional arguments forwarded to \code{cmdstan_model()} or \code{$sample()}.}
  \item{data}{Named list matching the selected Stan data block.}
  \item{chains}{Number of MCMC chains.}
  \item{parallel_chains}{Number of chains run in parallel.}
  \item{iter_warmup}{Warmup iterations per chain.}
  \item{iter_sampling}{Sampling iterations per chain.}
  \item{seed}{Optional RNG seed.}
  \item{refresh}{Sampling progress refresh interval.}
}
\value{
\code{scenario3a_gamma_stan_file()} returns a file path.
\code{scenario3a_gamma_model()} returns a \code{cmdstanr} model object.
\code{fit_scenario3a_gamma()} returns a \code{cmdstanr} fit object.
}
\examples{
\dontrun{
mod_grid <- scenario3a_gamma_model(method = "grid")
mod_integrate <- scenario3a_gamma_model(method = "integrate1d")
}
}
