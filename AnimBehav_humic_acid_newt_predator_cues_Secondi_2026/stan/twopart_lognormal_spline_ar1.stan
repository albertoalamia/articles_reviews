// twopart_lognormal_spline_ar1.stan — Secondi et al. 2026 (P003), step C of
// notes/04_analysis_plan.md
//
// Response: the distance d (cm) of a tracked sequence, in two parts that share no parameter.
// Zero part:     Pr(d = 0), logit = Z * zeta + q[newt]; Z holds, for the 132 cells, intercept,
//                medium, dark, cue and t / 10; q is the newt intercept (SD tau_z), sampled,
//                non-centred. Same model as glmmTMB(is_zero ~ colour + cue + t10 + (1 | newt)).
// Positive part: ln d for d > 0, mean eta = X * beta (the spline of plan section 3; X has the
//                columns of M0, M1, M2 or M3, chosen in R), newt intercept (SD tau), AR(1)
//                within newt (SD omega, correlation rho per hour), residual (SD sigma), the
//                first two integrated out: the positive hours of a newt are multivariate
//                normal with covariance tau^2 J + omega^2 R(rho) + sigma^2 I (plan 3b.2).
// Priors:   plan section 5, natural-log scale.
// Estimands (plan section 1), from the cell means m[cell, slot] in cm:
//           m = (1 - pi_zero) * exp(eta + v2 / 2), v2 = tau^2 + omega^2 + sigma^2, pi_zero the
//           probability of a zero averaged over newts by Gauss-Hermite quadrature (nodes and
//           weights are data, the same as at stage 3).
// Coding:   cell 1 clear no fish, 2 clear fish, 3 medium no fish, 4 medium fish, 5 dark no
//           fish, 6 dark fish; row of X and of Z = (cell - 1) * T + slot; slot = t + 1.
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
  // Log density of ln d over the given slots of one newt: multivariate normal.
  real series_log_density(vector y_newt, vector eta_newt, matrix covariance,
                          array[] int slots) {
    return multi_normal_lpdf(y_newt[slots] | eta_newt[slots], covariance[slots, slots]);
  }
  // Log probability of a newt's zeros and non-zeros with its intercept integrated out:
  // sum over the quadrature nodes of weight * Bernoulli probability at q = tau_z * node.
  real zero_part_marginal(array[] int is_zero, vector logit_zero, real tau_z,
                          vector node, vector weight) {
    int n_nodes = num_elements(node);
    vector[n_nodes] node_log_probability;
    for (k in 1:n_nodes) {
      node_log_probability[k] = log(weight[k])
                                + bernoulli_logit_lpmf(is_zero | logit_zero + tau_z * node[k]);
    }
    return log_sum_exp(node_log_probability);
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
  matrix[6 * T, K] X;                            // design of the 132 cells, positive part
  matrix[K, K] knot_design;                      // beta -> values at t = 0, 8, 13, 21
  array[K] int<lower=1, upper=2> term;           // kind of each value, for its prior
  matrix[6 * T, 5] Z;                            // design of the 132 cells, zero part
  array[J] int<lower=1, upper=6> cell;           // cell of each newt
  array[J, T] int<lower=0, upper=1> tracked;     // 1 if the sequence has a distance
  matrix[J, T] distance;                         // cm; -1 where untracked (never read)
  array[J] int<lower=1> fold;                    // fold of each newt
  int<lower=0> holdout_fold;                     // fold left out; 0 for none
  int<lower=1> n_nodes;                          // Gauss-Hermite nodes (21)
  vector[n_nodes] node;                          // for a standard normal variable
  vector<lower=0>[n_nodes] weight;
  int<lower=0, upper=1> prior_only;
  real<lower=0> prior_scale;
}
transformed data {
  // Windows of slots (plan section 1): evening, night, morning, whole run, late.
  array[5] int window_first = {1, 9, 14, 1, 9};
  array[5] int window_last = {8, 13, 22, 22, 22};
  matrix[J, T] y = rep_matrix(0, J, T);          // ln d where d > 0
  array[J, T] int is_zero = rep_array(0, J, T);  // 1 if tracked and d = 0
  array[J] int n_tracked = rep_array(0, J);
  array[J, T] int tracked_slot = rep_array(0, J, T);
  array[J] int n_positive = rep_array(0, J);
  array[J, T] int positive_slot = rep_array(0, J, T);
  array[J] int in_likelihood;
  if (T != 22) {
    reject("the windows of the estimands are written for T = 22");
  }
  for (j in 1:J) {
    for (t in 1:T) {
      if (tracked[j, t] == 1) {
        n_tracked[j] += 1;
        tracked_slot[j, n_tracked[j]] = t;
        if (distance[j, t] > 0) {
          n_positive[j] += 1;
          positive_slot[j, n_positive[j]] = t;
          y[j, t] = log(distance[j, t]);
        } else {
          is_zero[j, t] = 1;
        }
      }
    }
    in_likelihood[j] = (prior_only == 0) && (fold[j] != holdout_fold);
  }
}
parameters {
  vector[K] beta;                                // spline coefficients, ln scale
  real<lower=0> tau;                             // SD of the newt intercept, positive part
  real<lower=0> omega;                           // SD of the AR(1) term
  real<lower=-1, upper=1> rho;                   // AR(1) correlation per hour
  real<lower=0> sigma;                           // residual SD
  vector[5] zeta;                                // zero part: intercept, medium, dark, cue, t/10
  real<lower=0> tau_z;                           // SD of the newt intercept, zero part
  vector[J] z_q;                                 // standardised newt intercepts, zero part
}
transformed parameters {
  vector[6 * T] eta = X * beta;                  // mean of ln d, d > 0, in the 132 cells
  vector[K] knot_value = knot_design * beta;     // each line at t = 0, 8, 13, 21
  vector[6 * T] logit_zero = Z * zeta;           // logit Pr(d = 0) at q = 0, in the 132 cells
  vector[J] q = tau_z * z_q;                     // newt intercepts, zero part
}
model {
  for (k in 1:K) {
    if (term[k] == 1) {
      knot_value[k] ~ normal(log(100), 2);
    } else {
      knot_value[k] ~ normal(0, 1.5 * prior_scale);
    }
  }
  tau ~ normal(0, 1.5);
  omega ~ normal(0, 1.5);
  sigma ~ normal(0, 1.5);
  rho ~ uniform(-1, 1);
  zeta[1] ~ normal(-3, 1.5);
  zeta[2:5] ~ normal(0, 1);
  tau_z ~ normal(0, 1.5);
  z_q ~ std_normal();
  {
    matrix[T, T] covariance = series_covariance(T, tau, omega, rho, sigma);
    for (j in 1:J) {
      if (in_likelihood[j] == 1) {
        array[n_tracked[j]] int slots = tracked_slot[j, 1:n_tracked[j]];
        vector[T] logit_zero_newt = segment(logit_zero, (cell[j] - 1) * T + 1, T);
        is_zero[j, slots] ~ bernoulli_logit(logit_zero_newt[slots] + q[j]);
        if (n_positive[j] > 0) {
          target += series_log_density(y[j]', segment(eta, (cell[j] - 1) * T + 1, T),
                                       covariance, positive_slot[j, 1:n_positive[j]]);
        }
      }
    }
  }
}
generated quantities {
  real v2 = square(tau) + square(omega) + square(sigma);
  matrix[6, T] pi_zero;                          // Pr(d = 0), averaged over newts
  matrix[6, T] m_positive;                       // mean distance of a sequence with d > 0, cm
  matrix[6, T] m;                                // mean distance, cm, m[cell, slot]
  matrix[6, 4] m_window;                         // its mean over the four reported windows
  matrix[3, 4] R;                                // E1: R[colour, window]
  matrix[2, 4] Q;                                // E2: medium and dark against clear
  vector[3] F;                                   // E3a: log R(late) - log R(evening)
  vector[2] G;                                   // E3a: F of medium and dark minus F of clear
  matrix[3, T] R_hour;                           // E3b: R_c(t)
  array[3] int t_star;                           // E3b: hour at which R_c(t) is lowest
  matrix[3, 4] zero_difference;                  // E4: Pr(d = 0) with cue minus without
  matrix[3, 4] R_positive;                       // E4: ratio of the means of sequences with d > 0
  vector[J] log_lik;                             // density of each newt's series of d
  matrix[6, T] d_new;                            // a new newt of each cell, cm
  matrix[holdout_fold == 0 ? J : 0, T] d_rep;    // the same newts again, cm
  for (c in 1:6) {
    for (t in 1:T) {
      int row = (c - 1) * T + t;
      pi_zero[c, t] = dot_product(weight, inv_logit(logit_zero[row] + tau_z * node));
      m_positive[c, t] = exp(eta[row] + 0.5 * v2);
      m[c, t] = (1 - pi_zero[c, t]) * m_positive[c, t];
    }
    for (w in 1:4) {
      m_window[c, w] = mean(m[c, window_first[w]:window_last[w]]);
    }
  }
  for (c in 1:3) {
    for (w in 1:4) {
      R[c, w] = cue_ratio(m, c, window_first[w], window_last[w]);
      R_positive[c, w] = cue_ratio(m_positive, c, window_first[w], window_last[w]);
      zero_difference[c, w] = mean(pi_zero[2 * c, window_first[w]:window_last[w]])
                              - mean(pi_zero[2 * c - 1, window_first[w]:window_last[w]]);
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
      array[n_tracked[j]] int slots = tracked_slot[j, 1:n_tracked[j]];
      vector[T] eta_newt = segment(eta, (cell[j] - 1) * T + 1, T);
      vector[T] logit_zero_newt = segment(logit_zero, (cell[j] - 1) * T + 1, T);
      // Zero part with q integrated out; positive part; from the density of ln d to that of d.
      log_lik[j] = zero_part_marginal(is_zero[j, slots], logit_zero_newt[slots], tau_z,
                                      node, weight);
      if (n_positive[j] > 0) {
        array[n_positive[j]] int positive = positive_slot[j, 1:n_positive[j]];
        log_lik[j] += series_log_density(y[j]', eta_newt, covariance, positive)
                      - sum(y[j, positive]);
      }
      // The same newt again: zeros with its own q, positive part with new random terms.
      if (holdout_fold == 0) {
        vector[T] ln_d = multi_normal_cholesky_rng(eta_newt, covariance_factor);
        for (t in 1:T) {
          d_rep[j, t] = bernoulli_logit_rng(logit_zero_newt[t] + q[j]) == 1 ? 0 : exp(ln_d[t]);
        }
      }
    }
    for (c in 1:6) {
      real q_new = normal_rng(0, tau_z);
      vector[T] ln_d = multi_normal_cholesky_rng(segment(eta, (c - 1) * T + 1, T),
                                                 covariance_factor);
      for (t in 1:T) {
        int is_zero_new = bernoulli_logit_rng(logit_zero[(c - 1) * T + t] + q_new);
        d_new[c, t] = is_zero_new == 1 ? 0 : exp(ln_d[t]);
      }
    }
  }
}
