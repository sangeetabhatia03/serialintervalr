normalize_scenario3a_data <- function(data, method) {
  if (!is.list(data)) {
    stop("`data` must be a named list for Stan.", call. = FALSE)
  }

  required <- c("N", "si", "max_shed", "tost_offset", "alpha2", "beta2", "M", "si_vec")
  if (identical(method, "grid")) {
    required <- c(required, "width")
  }

  missing <- setdiff(required, names(data))
  if (length(missing) > 0) {
    stop("Missing required data fields: ", paste(missing, collapse = ", "), call. = FALSE)
  }

  data
}

#' Path to a scenario3a gamma Stan file
#'
#' @param method Convolution method: `"grid"` (default) or `"integrate1d"`.
#' @return Absolute path to the bundled Stan model.
#' @export
scenario3a_gamma_stan_file <- function(method = c("grid", "integrate1d")) {
  method <- match.arg(method)
  fname <- switch(
    method,
    grid = "scenario3a_gamma.stan",
    integrate1d = "scenario3a_gamma_integrate1d.stan"
  )
  system.file("stan", fname, package = "serialintervalr")
}

#' Compile a scenario3a gamma Stan model
#'
#' @param method Convolution method: `"grid"` (default) or `"integrate1d"`.
#' @param force_recompile Logical; force recompilation.
#' @param ... Additional arguments passed to `cmdstanr::cmdstan_model()`.
#' @return A `cmdstanr` model object.
#' @export
scenario3a_gamma_model <- function(
  method = c("grid", "integrate1d"),
  force_recompile = FALSE,
  ...
) {
  method <- match.arg(method)
  stan_file <- scenario3a_gamma_stan_file(method = method)
  if (!nzchar(stan_file)) {
    stop("Bundled Stan file not found. Is serialintervalr installed correctly?", call. = FALSE)
  }

  exe_name <- paste0(tools::file_path_sans_ext(basename(stan_file)), "-", Sys.getpid())
  exe_file <- file.path(tempdir(), exe_name)

  cmdstanr::cmdstan_model(
    stan_file = stan_file,
    include_paths = system.file("stan", package = "serialintervalr"),
    exe_file = exe_file,
    force_recompile = force_recompile,
    ...
  )
}

#' Fit a scenario3a gamma Stan model
#'
#' @param data Named list matching the selected Stan model data block.
#' @param method Convolution method: `"grid"` (default) or `"integrate1d"`.
#' @param chains Number of Markov chains.
#' @param parallel_chains Number of parallel chains.
#' @param iter_warmup Number of warmup iterations per chain.
#' @param iter_sampling Number of post-warmup iterations per chain.
#' @param seed Optional RNG seed.
#' @param refresh Progress refresh interval.
#' @param force_recompile Logical; force recompilation.
#' @param ... Additional arguments passed to `$sample()`.
#' @return A `cmdstanr` fit object.
#' @export
fit_scenario3a_gamma <- function(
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
) {
  method <- match.arg(method)
  data <- normalize_scenario3a_data(data = data, method = method)

  model <- scenario3a_gamma_model(
    method = method,
    force_recompile = force_recompile
  )

  model$sample(
    data = data,
    chains = chains,
    parallel_chains = parallel_chains,
    iter_warmup = iter_warmup,
    iter_sampling = iter_sampling,
    seed = seed,
    refresh = refresh,
    ...
  )
}
