// normal_spline_ar1.stan — Secondi et al. 2026 (P003), step B of notes/04_analysis_plan.md
//
// Response: y = log10(distance + 1), the authors' response, on the tracked sequences.
// Mean:     eta = X * beta, the linear spline of plan section 3 (knots at t = 8 and t = 13).
//           X holds the 132 cells (6 cells x 22 slots); its columns are those of the mean
//           structure M0, M1, M2 or M3, chosen in R, so one program serves the four.
// Random:   newt intercept (SD tau), AR(1) within newt (SD omega, correlation rho per hour),
//           residual (SD sigma). The newt intercept and the AR(1) path are integrated out: the
//           tracked hours of a newt are multivariate normal with covariance
//           tau^2 J + omega^2 R(rho) + sigma^2 I (plan 3b.2), the same likelihood as
//           glmmTMB(y ~ 0 + X + (1 | newt) + ar1(0 + slot_f | newt)) at stage 3.
// Priors:   plan section 5, on the log10 scale (those of step C divided by ln 10).
// Estimands (plan section 1), from the cell means m[cell, slot] in cm:
//           m = 10^eta * exp((ln 10)^2 v2 / 2) - 1, with v2 = tau^2 + omega^2 + sigma^2.
// Coding:   cell 1 clear no fish, 2 clear fish, 3 medium no fish, 4 medium fish, 5 dark no
//           fish, 6 dark fish; row of X = (cell - 1) * T + slot; slot = t + 1.
//           The priors of beta are set on the values of each broken line at the hours
//           t = 0, 8, 13, 21 (start, the two knots, end): knot_value = knot_design * beta, a
//           linear change of variables with a constant Jacobian. term: 1 a value of the
//           curve of a colour, 2 a value of a cue term (gamma, delta).
// Switches: prior_only (no likelihood), prior_scale (multiplies the SD of the cue-term
//           priors), holdout_fold (the newts of that fold are left out of the likelihood;
//           0 leaves none out).
functions {
  // Covariance of a newt's series over the T slots: tau^2 + omega^2 rho^|s - t|, plus sigma^2
  // on the diagonal. The powers of rho are built by multiplication, so rho = 0 is safe.
  matrix series_covariance(int T, real tau, real omega, real rho, real sigma) {
    matrix[T, T] covariance;
    vector[T] rho_power;
    rho_power[1] = 1;
    for (t in 2:T) {
      rho_power[t] = rho_power[t - 1] * rho;
    }
    for (s in 1:T) {
      for (t in s:T) {
        covariance[s, t] = square(tau) + square(omega) * rho_power[t - s + 1];
        covariance[t, s] = covariance[s, t];
      }
      covariance[s, s] += square(sigma);
    }
    return covariance;
  }
  // Log density of the tracked hours of one newt: multivariate normal over its slots.
  real series_log_density(vector y_newt, vector eta_newt, matrix covariance,
                          array[] int slots) {
    return multi_normal_lpdf(y_newt[slots] | eta_newt[slots], covariance[slots, slots]);
  }
  // Position of the smallest element of a row; the first one if several are equal.
  int first_minimum(row_vector values) {
    int position = 1;
    for (t in 2:num_elements(values)) {
      if (values[t] < values[position]) {
        position = t;
      }
    }
    return position;
  }
  // R_c(W): mean of m with cue over mean of m without, colour c, slots first to last.
  real cue_ratio(matrix m, int colour, int first, int last) {
    return mean(m[2 * colour, first:last]) / mean(m[2 * colour - 1, first:last]);
  }
}
data {
  int<lower=1> J;                                // newts
  int<lower=1> T;                                // slots of a run (22)
  int<lower=1> K;                                // columns of the mean structure
  matrix[6 * T, K] X;                            // design of the 132 cells
  matrix[K, K] knot_design;                      // beta -> values at t = 0, 8, 13, 21
  array[K] int<lower=1, upper=2> term;           // kind of each value, for its prior
  array[J] int<lower=1, upper=6> cell;           // cell of each newt
  array[J, T] int<lower=0, upper=1> tracked;     // 1 if the sequence has a distance
  matrix[J, T] distance;                         // cm; -1 where untracked (never read)
  array[J] int<lower=1> fold;                    // fold of each newt
  int<lower=0> holdout_fold;                     // fold left out; 0 for none
  int<lower=0, upper=1> prior_only;
  real<lower=0> prior_scale;
}
transformed data {
  // Windows of slots (plan section 1): evening, night, morning, whole run, late.
  array[5] int window_first = {1, 9, 14, 1, 9};
  array[5] int window_last = {8, 13, 22, 22, 22};
  real ln10 = log(10);
  matrix[J, T] y = rep_matrix(0, J, T);          // log10(distance + 1) where tracked
  array[J] int n_tracked = rep_array(0, J);
  array[J, T] int tracked_slot = rep_array(0, J, T);
  array[J] int in_likelihood;
  if (T != 22) {
    reject("the windows of the estimands are written for T = 22");
  }
  for (j in 1:J) {
    for (t in 1:T) {
      if (tracked[j, t] == 1) {
        n_tracked[j] += 1;
        tracked_slot[j, n_tracked[j]] = t;
        y[j, t] = log10(distance[j, t] + 1);
      }
    }
    in_likelihood[j] = (prior_only == 0) && (fold[j] != holdout_fold);
  }
}
parameters {
  vector[K] beta;                                // spline coefficients, log10 scale
  real<lower=0> tau;                             // SD of the newt intercept
  real<lower=0> omega;                           // SD of the AR(1) term
  real<lower=-1, upper=1> rho;                   // AR(1) correlation per hour
  real<lower=0> sigma;                           // residual SD
}
transformed parameters {
  vector[6 * T] eta = X * beta;                  // mean of y in the 132 cells
  vector[K] knot_value = knot_design * beta;     // each line at t = 0, 8, 13, 21
}
model {
  for (k in 1:K) {
    if (term[k] == 1) {
      knot_value[k] ~ normal(log(100) / ln10, 2 / ln10);
    } else {
      knot_value[k] ~ normal(0, 1.5 * prior_scale / ln10);
    }
  }
  tau ~ normal(0, 1.5 / ln10);
  omega ~ normal(0, 1.5 / ln10);
  sigma ~ normal(0, 1.5 / ln10);
  rho ~ uniform(-1, 1);
  {
    matrix[T, T] covariance = series_covariance(T, tau, omega, rho, sigma);
    for (j in 1:J) {
      if (in_likelihood[j] == 1) {
        target += series_log_density(y[j]', segment(eta, (cell[j] - 1) * T + 1, T),
                                     covariance, tracked_slot[j, 1:n_tracked[j]]);
      }
    }
  }
}
generated quantities {
  real v2 = square(tau) + square(omega) + square(sigma);
  matrix[6, T] m;                                // mean distance, cm, m[cell, slot]
  matrix[6, 4] m_window;                         // its mean over the four reported windows
  matrix[3, 4] R;                                // E1: R[colour, window]
  matrix[2, 4] Q;                                // E2: medium and dark against clear
  vector[3] F;                                   // E3a: log R(late) - log R(evening)
  vector[2] G;                                   // E3a: F of medium and dark minus F of clear
  matrix[3, T] R_hour;                           // E3b: R_c(t)
  array[3] int t_star;                           // E3b: hour at which R_c(t) is lowest
  vector[J] log_lik;                             // density of each newt's series of y
  matrix[6, T] y_new;                            // a new newt of each cell, log10(d + 1)
  matrix[holdout_fold == 0 ? J : 0, T] y_rep;    // the same newts again, log10(d + 1)
  for (c in 1:6) {
    for (t in 1:T) {
      m[c, t] = exp(ln10 * eta[(c - 1) * T + t] + 0.5 * square(ln10) * v2) - 1;
    }
    for (w in 1:4) {
      m_window[c, w] = mean(m[c, window_first[w]:window_last[w]]);
    }
  }
  for (c in 1:3) {
    for (w in 1:4) {
      R[c, w] = cue_ratio(m, c, window_first[w], window_last[w]);
    }
    F[c] = log(cue_ratio(m, c, window_first[5], window_last[5]))
           - log(cue_ratio(m, c, window_first[1], window_last[1]));
    R_hour[c] = m[2 * c] ./ m[2 * c - 1];
    t_star[c] = first_minimum(R_hour[c]) - 1;
  }
  for (c in 2:3) {
    Q[c - 1] = R[c] ./ R[1];
    G[c - 1] = F[c] - F[1];
  }
  {
    matrix[T, T] covariance = series_covariance(T, tau, omega, rho, sigma);
    matrix[T, T] covariance_factor = cholesky_decompose(covariance);
    for (j in 1:J) {
      vector[T] eta_newt = segment(eta, (cell[j] - 1) * T + 1, T);
      log_lik[j] = series_log_density(y[j]', eta_newt, covariance,
                                      tracked_slot[j, 1:n_tracked[j]]);
      if (holdout_fold == 0) {
        y_rep[j] = multi_normal_cholesky_rng(eta_newt, covariance_factor)';
      }
    }
    for (c in 1:6) {
      y_new[c] = multi_normal_cholesky_rng(segment(eta, (c - 1) * T + 1, T),
                                           covariance_factor)';
    }
  }
}
