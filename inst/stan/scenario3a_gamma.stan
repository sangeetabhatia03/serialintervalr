functions {
  real log_validgamma_grid(real x, real max_shed, real alpha1,
                           real beta1, real tost_offset, real alpha2,
                           real beta2, real width) {
    real lower = -tost_offset;
    real upper = fmin(x, max_shed);
    real s = lower;
    real log_out = negative_infinity();

    if (upper <= lower) {
      return negative_infinity();
    }

    while (s < upper) {
      real log_term = gamma_lpdf(s + tost_offset | alpha1, beta1)
                    + gamma_lpdf(x - s | alpha2, beta2)
                    + log(width);
      log_out = log_sum_exp(log_out, log_term);
      s += width;
    }

    return log_out;
  }
}

data {
  int<lower=1> N;
  array[N] real si;
  real max_shed;
  real tost_offset;
  real<lower=0> alpha2;
  real<lower=0> beta2;
  real<lower=0> width;
  int<lower=1> M;
  array[M] real si_vec;
}

parameters {
  real<lower=0, upper=100> alpha1;
  real<lower=0, upper=100> beta1;
}

model {
  real log_denominator_valid = negative_infinity();

  for (m in 1:M) {
    log_denominator_valid = log_sum_exp(
      log_denominator_valid,
      log_validgamma_grid(si_vec[m], max_shed, alpha1, beta1, tost_offset,
                          alpha2, beta2, width)
    );
  }

  for (n in 1:N) {
    target += log_validgamma_grid(si[n], max_shed, alpha1, beta1, tost_offset,
                                  alpha2, beta2, width)
              - log_denominator_valid;
  }
}
