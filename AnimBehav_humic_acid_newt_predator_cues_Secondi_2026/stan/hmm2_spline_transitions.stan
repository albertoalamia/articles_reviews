// hmm2_spline_transitions.stan — Secondi et al. 2026 (P003), step D of
// notes/04_analysis_plan.md
//
// Response: the distance d (cm) of each sequence, through a hidden state per sequence:
//           1 low (still or nearly so), 2 active.
// States:   Pr(active at slot 1) = inv_logit(eta + u + kappa_0);
//           Pr(active at t | state at t - 1) = inv_logit(eta + u + kappa * [active at t - 1]).
//           eta = X * beta is the spline of plan section 3 on the logit scale (X has the
//           columns of M0, M1, M2 or M3, chosen in R); u is the newt intercept (SD tau),
//           sampled, non-centred.
// Emissions: low: d = 0 with probability pi_0, otherwise ln d ~ normal(mu_1, sigma_1);
//           active: ln d ~ normal(mu_1 + g[cell], sigma_2), g > 0, so the states keep their
//           labels; a zero has probability 0 in the active state; an untracked sequence has
//           emission 1 in both states. ln g = X_g * lambda: X_g gives one g per colour (M0),
//           colour plus cue (M1), one per cell (M2, M3), or one in all (sensitivity).
// Likelihood: the forward algorithm, one transition matrix per hour, written here because
//           hmm_marginal takes one transition matrix for the whole series (plan 3b.2).
// Priors:   plan section 5.
// Estimands (plan section 1), from the cell means m[cell, slot] in cm:
//           m = (1 - p) (1 - pi_0) exp(mu_1 + sigma_1^2 / 2) + p exp(mu_1 + g + sigma_2^2 / 2),
//           p the probability of the active state carried forward hour by hour and averaged
//           over newts by Gauss-Hermite quadrature (nodes and weights are data).
// Coding:   cell 1 clear no fish, 2 clear fish, 3 medium no fish, 4 medium fish, 5 dark no
//           fish, 6 dark fish; row of X = (cell - 1) * T + slot; slot = t + 1.
//           The priors of beta are set on the values of each broken line at the hours
//           t = 0, 8, 13, 21 (start, the two knots, end): knot_value = knot_design * beta, a
//           linear change of variables with a constant Jacobian. term: 1 a value of the
//           curve of a colour, 2 a value of a cue term (gamma, delta).
//           g_term: 1 a level of ln g, 2 the shift of ln g with the cue (M1 only).
// Switches: prior_only (no likelihood), prior_scale (multiplies the SD of the cue-term
//           priors), holdout_fold (the newts of that fold are left out of the likelihood;
//           0 leaves none out).
functions {
  // Log density of each sequence of one newt in each state: column 1 low, column 2 active.
  matrix log_emissions(row_vector distance_newt, array[] int tracked_newt, real pi_0,
                       real mu_low, real sigma_low, real mu_active, real sigma_active) {
    int T = num_elements(distance_newt);
    matrix[T, 2] log_emission;
    for (t in 1:T) {
      if (tracked_newt[t] == 0) {
        log_emission[t, 1] = 0;
        log_emission[t, 2] = 0;
      } else if (distance_newt[t] == 0) {
        log_emission[t, 1] = log(pi_0);
        log_emission[t, 2] = negative_infinity();
      } else {
        log_emission[t, 1] = log1m(pi_0)
                             + lognormal_lpdf(distance_newt[t] | mu_low, sigma_low);
        log_emission[t, 2] = lognormal_lpdf(distance_newt[t] | mu_active, sigma_active);
      }
    }
    return log_emission;
  }
  // Forward algorithm: log density of a newt's series given its intercept u, the states
  // summed out. low and active hold the log of Pr(series up to t, state at t).
  real forward_log_density(vector eta_newt, real u, real kappa_0, real kappa,
                           matrix log_emission) {
    int T = num_elements(eta_newt);
    real logit_first = eta_newt[1] + u + kappa_0;
    real low = log1m_inv_logit(logit_first) + log_emission[1, 1];
    real active = log_inv_logit(logit_first) + log_emission[1, 2];
    for (t in 2:T) {
      real logit_after_low = eta_newt[t] + u;
      real logit_after_active = logit_after_low + kappa;
      real low_next = log_sum_exp(low + log1m_inv_logit(logit_after_low),
                                  active + log1m_inv_logit(logit_after_active))
                      + log_emission[t, 1];
      real active_next = log_sum_exp(low + log_inv_logit(logit_after_low),
                                     active + log_inv_logit(logit_after_active))
                         + log_emission[t, 2];
      low = low_next;
      active = active_next;
    }
    return log_sum_exp(low, active);
  }
  // Probability of the active state at each slot for a newt with intercept u, whatever it did
  // before: the recursion p_t of plan 3b.2.
  vector active_probability(vector eta_newt, real u, real kappa_0, real kappa) {
    int T = num_elements(eta_newt);
    vector[T] p;
    p[1] = inv_logit(eta_newt[1] + u + kappa_0);
    for (t in 2:T) {
      p[t] = (1 - p[t - 1]) * inv_logit(eta_newt[t] + u)
             + p[t - 1] * inv_logit(eta_newt[t] + u + kappa);
    }
    return p;
  }
  // One simulated series of distances for a newt with intercept u.
  vector simulate_series_rng(vector eta_newt, real u, real kappa_0, real kappa, real pi_0,
                             real mu_low, real sigma_low, real mu_active,
                             real sigma_active) {
    int T = num_elements(eta_newt);
    vector[T] simulated;
    int is_active = bernoulli_logit_rng(eta_newt[1] + u + kappa_0);
    for (t in 1:T) {
      if (t > 1) {
        is_active = bernoulli_logit_rng(eta_newt[t] + u + kappa * is_active);
      }
      if (is_active == 1) {
        simulated[t] = lognormal_rng(mu_active, sigma_active);
      } else if (bernoulli_rng(pi_0) == 1) {
        simulated[t] = 0;
      } else {
        simulated[t] = lognormal_rng(mu_low, sigma_low);
      }
    }
    return simulated;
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
  matrix[6 * T, K] X;                            // design of the 132 cells, logit scale
  matrix[K, K] knot_design;                      // beta -> values at t = 0, 8, 13, 21
  array[K] int<lower=1, upper=2> term;           // kind of each value, for its prior
  int<lower=1> K_g;                              // parameters of the active-state mean
  matrix[6, K_g] X_g;                            // design of ln g for the six cells
  array[K_g] int<lower=1, upper=2> g_term;       // kind of each column, for its prior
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
  array[J] int in_likelihood;
  if (T != 22) {
    reject("the windows of the estimands are written for T = 22");
  }
  for (j in 1:J) {
    in_likelihood[j] = (prior_only == 0) && (fold[j] != holdout_fold);
  }
}
parameters {
  vector[K] beta;                                // spline coefficients, logit scale
  real kappa;                                    // persistence: shift after an active hour
  real kappa_0;                                  // shift for the first sequence
  real<lower=0> tau;                             // SD of the newt intercept
  vector[J] z_u;                                 // standardised newt intercepts
  real<lower=0, upper=1> pi_0;                   // Pr(d = 0) in a low sequence
  real mu_1;                                     // mean of ln d, low sequence with d > 0
  real<lower=0> sigma_1;                         // SD of ln d, low sequence with d > 0
  real<lower=0> sigma_2;                         // SD of ln d, active sequence
  vector[K_g] lambda;                            // coefficients of ln g
}
transformed parameters {
  vector[6 * T] eta = X * beta;                  // logit Pr(active | low before), u = 0
  vector[K] knot_value = knot_design * beta;     // each line at t = 0, 8, 13, 21
  vector[J] u = tau * z_u;                       // newt intercepts
  vector<lower=0>[6] g = exp(X_g * lambda);      // active mean of ln d minus the low mean
}
model {
  for (k in 1:K) {
    if (term[k] == 1) {
      knot_value[k] ~ normal(0, 1.5);
    } else {
      knot_value[k] ~ normal(0, 1.5 * prior_scale);
    }
  }
  kappa ~ normal(0, 2);
  kappa_0 ~ normal(0, 2);
  tau ~ normal(0, 1.5);
  z_u ~ std_normal();
  pi_0 ~ beta(1, 4);
  mu_1 ~ normal(log(50), 1);
  sigma_1 ~ normal(0, 1.5);
  sigma_2 ~ normal(0, 1.5);
  for (k in 1:K_g) {
    if (g_term[k] == 1) {
      lambda[k] ~ normal(log(3), 0.5);
    } else {
      lambda[k] ~ normal(0, 0.5);
    }
  }
  for (j in 1:J) {
    if (in_likelihood[j] == 1) {
      matrix[T, 2] log_emission = log_emissions(distance[j], tracked[j], pi_0, mu_1, sigma_1,
                                                mu_1 + g[cell[j]], sigma_2);
      target += forward_log_density(segment(eta, (cell[j] - 1) * T + 1, T), u[j], kappa_0,
                                    kappa, log_emission);
    }
  }
}
generated quantities {
  matrix[6, T] p_active;                         // Pr(active), averaged over newts
  matrix[6, T] m;                                // mean distance, cm, m[cell, slot]
  matrix[6, 4] m_window;                         // its mean over the four reported windows
  matrix[3, 4] R;                                // E1: R[colour, window]
  matrix[2, 4] Q;                                // E2: medium and dark against clear
  vector[3] F;                                   // E3a: log R(late) - log R(evening)
  vector[2] G;                                   // E3a: F of medium and dark minus F of clear
  matrix[3, T] R_hour;                           // E3b: R_c(t)
  array[3] int t_star;                           // E3b: hour at which R_c(t) is lowest
  matrix[3, 4] low_difference;                   // E4: Pr(low) with cue minus without
  vector[3] R_active;                            // E4: ratio of the active-state medians
  real bout_length;                              // E5: expected hours of an active bout
  vector[J] log_lik;                             // density of each newt's series of d
  matrix[6, T] d_new;                            // a new newt of each cell, cm
  matrix[holdout_fold == 0 ? J : 0, T] d_rep;    // the same newts again, cm
  {
    real mean_low = (1 - pi_0) * exp(mu_1 + 0.5 * square(sigma_1));
    for (c in 1:6) {
      vector[T] eta_cell = segment(eta, (c - 1) * T + 1, T);
      real mean_active = exp(mu_1 + g[c] + 0.5 * square(sigma_2));
      vector[T] p = rep_vector(0, T);
      for (k in 1:n_nodes) {
        p += weight[k] * active_probability(eta_cell, tau * node[k], kappa_0, kappa);
      }
      p_active[c] = p';
      m[c] = (1 - p_active[c]) * mean_low + p_active[c] * mean_active;
      for (w in 1:4) {
        m_window[c, w] = mean(m[c, window_first[w]:window_last[w]]);
      }
      d_new[c] = simulate_series_rng(eta_cell, normal_rng(0, tau), kappa_0, kappa, pi_0, mu_1,
                                     sigma_1, mu_1 + g[c], sigma_2)';
    }
  }
  for (c in 1:3) {
    for (w in 1:4) {
      R[c, w] = cue_ratio(m, c, window_first[w], window_last[w]);
      low_difference[c, w] = mean(p_active[2 * c - 1, window_first[w]:window_last[w]])
                             - mean(p_active[2 * c, window_first[w]:window_last[w]]);
    }
    F[c] = log(cue_ratio(m, c, window_first[5], window_last[5]))
           - log(cue_ratio(m, c, window_first[1], window_last[1]));
    R_hour[c] = m[2 * c] ./ m[2 * c - 1];
    t_star[c] = first_minimum(R_hour[c]) - 1;
    R_active[c] = exp(g[2 * c] - g[2 * c - 1]);
  }
  for (c in 2:3) {
    Q[c - 1] = R[c] ./ R[1];
    G[c - 1] = F[c] - F[1];
  }
  bout_length = 1 / (1 - inv_logit(mean(eta) + kappa));
  for (j in 1:J) {
    vector[T] eta_newt = segment(eta, (cell[j] - 1) * T + 1, T);
    real mu_active = mu_1 + g[cell[j]];
    matrix[T, 2] log_emission = log_emissions(distance[j], tracked[j], pi_0, mu_1, sigma_1,
                                              mu_active, sigma_2);
    // The newt's intercept integrated out by quadrature.
    vector[n_nodes] node_log_density;
    for (k in 1:n_nodes) {
      node_log_density[k] = log(weight[k])
                            + forward_log_density(eta_newt, tau * node[k], kappa_0, kappa,
                                                  log_emission);
    }
    log_lik[j] = log_sum_exp(node_log_density);
    // The same newt again: its own intercept, new states and distances.
    if (holdout_fold == 0) {
      d_rep[j] = simulate_series_rng(eta_newt, u[j], kappa_0, kappa, pi_0, mu_1, sigma_1,
                                     mu_active, sigma_2)';
    }
  }
}
