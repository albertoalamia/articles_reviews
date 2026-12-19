library(testthat)

test_that("t from summary reproduces a textbook paired t", {
  r <- t_from_summary(mean_diff = 2, sd_diff = 4, n = 16)
  expect_equal(r$t, 2)
  expect_equal(r$df, 15)
  expect_equal(r$p_two_sided, 2 * pt(-2, 15))
})

test_that("Bukhari 2026 positive-treatment SBR: descriptives imply t ~ 17, not p = 0.002", {
  r <- t_from_summary(19.0, 6.6, 34)
  expect_gt(r$t, 16)
  expect_lt(r$p_two_sided, 1e-10)
  expect_lt(t_needed_for_p(0.002, 33), 3.5)
})

test_that("GRIM accepts possible and rejects impossible means", {
  expect_true(grim_consistent(2.50, n = 10))
  expect_false(grim_consistent(2.53, n = 10))
  expect_true(grim_consistent(3.33, n = 3))
})

test_that("GRIM accepts a mean exactly on a rounding half, in both directions", {
  # 548 / 32 = 17.125: printed 17.13 (half up) or 17.12 (half to even)
  expect_true(grim_consistent(17.13, n = 32))
  expect_true(grim_consistent(17.12, n = 32))
  expect_false(grim_consistent(17.14, n = 32))
  # several items: 25 participants, 4 items, 100 values
  expect_true(grim_consistent(3.47, n = 25, items = 4))
  expect_false(grim_consistent(3.475, n = 25, decimals = 3, items = 4))
})

test_that("Student t from summaries agrees with t.test on data with those summaries", {
  group_1 <- c(12, 15, 11, 18, 14, 16)
  group_2 <- c(10, 9, 13, 12, 8)
  reference <- t.test(group_1, group_2, var.equal = TRUE)
  r <- t_student_from_summary(mean(group_1), sd(group_1), 6, mean(group_2), sd(group_2), 5)
  expect_equal(r$t, unname(reference$statistic))
  expect_equal(r$df, 9)
  expect_equal(r$p_two_sided, reference$p.value)
  # equal sizes and SDs: Student and Welch give the same t
  welch <- t_welch_from_summary(10, 2, 20, 8, 2, 20)
  student <- t_student_from_summary(10, 2, 20, 8, 2, 20)
  expect_equal(student$t, welch$t)
})

test_that("Student t range brackets the t of the printed summaries and of any unrounded ones", {
  printed <- t_student_from_summary(17.13, 2.41, 32, 15.92, 2.68, 30)
  range <- t_student_range(17.13, 2.41, 32, 15.92, 2.68, 30, decimals = 2)
  expect_lt(range$t_abs_low, abs(printed$t))
  expect_gt(range$t_abs_high, abs(printed$t))
  unrounded <- t_student_from_summary(17.134, 2.406, 32, 15.916, 2.684, 30)
  expect_gte(abs(unrounded$t), range$t_abs_low)
  expect_lte(abs(unrounded$t), range$t_abs_high)
  # the sign of the difference does not matter
  swapped <- t_student_range(15.92, 2.68, 30, 17.13, 2.41, 32, decimals = 2)
  expect_equal(swapped$t_abs_low, range$t_abs_low)
})

test_that("check_delta flags absolute-value deltas", {
  # control 47.3, negative 57.4, change defined control - treatment, reported as +10.1
  d <- check_delta(47.3, 57.4, 10.1, "a_minus_b", tol = 0.05)
  expect_false(d$matches_signed)
  expect_true(d$matches_absolute)
  expect_true(d$sign_lost)
  # a correctly signed report
  d2 <- check_delta(47.3, 57.4, -10.1, "a_minus_b")
  expect_true(d2$matches_signed)
})

test_that("p_consistent handles thresholds and exact values", {
  expect_true(p_consistent(0.001, 1e-5, "less_than"))
  expect_false(p_consistent(0.002, 1e-5, "exact"))
  expect_true(p_consistent(0.045, 0.0451, "exact", decimals = 3))
})
