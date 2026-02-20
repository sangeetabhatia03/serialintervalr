functions {
  real conv_integrand(real s, real x,
                      array[] real theta,
                      array[] real x_r,
                      array[] int x_i) {
    return exp(
      gamma_lpdf(s + theta[5] | theta[1], theta[2])
      + gamma_lpdf(x - s | theta[3], theta[4])
    );
  }

  real log_validgamma_integrate(real x, real max_shed, real alpha1,
                                real beta1, real tost_offset, real alpha2,
                                real beta2) {
    real lower = -tost_offset;
    real upper = fmin(x, max_shed);
    array[5] real theta = {alpha1, beta1, alpha2, beta2, tost_offset};
    array[0] real x_r;
    array[0] int x_i;
    real out;

    if (upper <= lower) {
      return negative_infinity();
    }

    out = integrate_1d(conv_integrand, lower, upper, theta, x_r, x_i, 1e-8);
    if (out <= 0) {
      return negative_infinity();
    }
    return log(out);
  }
}

data {
  int<lower=1> N;
  array[N] real si;
  real max_shed;
  real tost_offset;
  real<lower=0> alpha2;
  real<lower=0> beta2;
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
      log_validgamma_integrate(si_vec[m], max_shed, alpha1, beta1,
                               tost_offset, alpha2, beta2)
    );
  }

  for (n in 1:N) {
    target += log_validgamma_integrate(si[n], max_shed, alpha1, beta1,
                                       tost_offset, alpha2, beta2)
              - log_denominator_valid;
  }
}
