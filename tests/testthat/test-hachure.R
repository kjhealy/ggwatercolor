# A cone that peaks in the middle of the matrix.
cone <- function(n = 41, height = 100) {
  centre <- (n + 1) / 2
  distance <- sqrt(outer(
    seq_len(n) - centre,
    seq_len(n) - centre,
    \(row, col) row^2 + col^2
  ))
  height - distance * height / centre
}

test_that("slope_field() finds the slope and the downhill direction", {
  # Height falls by 1 for each cell to the right.
  ramp <- matrix(rep(10:1, each = 5), nrow = 5)
  field <- slope_field(ramp, cell_size = 1)

  expect_equal(field$slope[3, 5], 45)
  expect_equal(field$dx[3, 5], 1)
  expect_equal(field$dy[3, 5], 0)

  # Height falls towards the top of the matrix.
  north_ramp <- matrix(rep(1:10, times = 5), nrow = 10)
  field <- slope_field(north_ramp, cell_size = 2)
  expect_equal(field$dy[5, 3], 1)
  expect_equal(field$slope[5, 3], atan(0.5) * 180 / pi)
})

test_that("slope_field() has no direction on level or missing ground", {
  level <- matrix(5, nrow = 4, ncol = 4)
  field <- slope_field(level, cell_size = 1)
  expect_true(all(is.na(field$slope)))

  holed <- cone(11)
  holed[6, 6] <- NA
  expect_true(is.na(slope_field(holed, 1)$slope[6, 5]))
})

test_that("hachure_lines() runs lines down and away from a peak", {
  lines <- hachure_lines(cone(), cell_size = 1, seed = 1)
  centre <- 41 / 2

  from_peak <- sqrt((lines$x - centre)^2 + (lines$y - centre)^2)
  to_peak <- sqrt((lines$xend - centre)^2 + (lines$yend - centre)^2)

  expect_gt(nrow(lines), 100)
  expect_gt(mean(to_peak > from_peak), 0.98)
  expect_true(all(lines$slope > 60))
  expect_named(lines, c("x", "y", "xend", "yend", "slope", "line"))
})

test_that("hachure_lines() draws nothing on level or gentle ground", {
  level <- matrix(5, nrow = 20, ncol = 20)
  gentle <- cone(height = 0.5)

  expect_equal(nrow(hachure_lines(level, cell_size = 1)), 0)
  expect_equal(nrow(hachure_lines(gentle, cell_size = 1, min_slope = 3)), 0)
})

test_that("hachure_lines() draws fewer lines with more separation", {
  close <- hachure_lines(cone(), cell_size = 1, separation = 2, seed = 1)
  apart <- hachure_lines(cone(), cell_size = 1, separation = 6, seed = 1)

  expect_gt(length(unique(close$line)), length(unique(apart$line)))
})

test_that("hachure_lines() drops short lines", {
  lines <- hachure_lines(cone(), cell_size = 1, min_length = 5, seed = 1)
  steps <- table(lines$line)

  expect_gte(min(steps), 10)
})

test_that("hachure_lines() is reproducible with a seed", {
  expect_equal(
    hachure_lines(cone(), cell_size = 1, seed = 3),
    hachure_lines(cone(), cell_size = 1, seed = 3)
  )
})

test_that("hachure_lines() keeps off missing cells", {
  half <- cone()
  half[, 1:20] <- NA
  lines <- hachure_lines(half, cell_size = 1, seed = 1)

  expect_gt(nrow(lines), 0)
  expect_true(all(lines$x >= 20))
})

test_that("auto_exaggeration() brings the steepest ground to the steep slope", {
  # A plane that rises 1 unit per cell to the east: a slope of 45 degrees.
  ramp <- matrix(rep(1:30, each = 20), nrow = 20)

  expect_equal(auto_exaggeration(ramp, 1, steep_slope = 45), 1)
  expect_equal(auto_exaggeration(ramp, 10, steep_slope = 45), 10)
  expect_equal(
    auto_exaggeration(ramp, 1, steep_slope = 30),
    tan(30 * pi / 180)
  )
})

test_that("auto_exaggeration() is 1 for a surface with no slopes", {
  level <- matrix(5, nrow = 10, ncol = 10)
  missing <- matrix(NA_real_, nrow = 10, ncol = 10)

  expect_equal(auto_exaggeration(level, 1, steep_slope = 35), 1)
  expect_equal(auto_exaggeration(missing, 1, steep_slope = 35), 1)
})

test_that("light_weight() lightens slopes that face the light", {
  # Segments that run down to the north, east, south, and west.
  lines <- data.frame(
    x = 0,
    y = 0,
    xend = c(0, 1, 0, -1),
    yend = c(1, 0, -1, 0)
  )

  expect_equal(light_weight(lines, 0, 0.6), c(0.4, 1, 1.6, 1))
  expect_equal(light_weight(lines, 90, 0.5), c(1, 0.5, 1, 1.5))
  expect_equal(light_weight(lines, 450, 0.5), light_weight(lines, 90, 0.5))
  expect_equal(light_weight(lines, 315, 0), rep(1, 4))
})

test_that("light_weight() leaves segments of no length alone", {
  lines <- data.frame(x = 1, y = 1, xend = 1, yend = 1)

  expect_equal(light_weight(lines, 315, 0.6), 1)
})

test_that("smooth_matrix() blurs, keeps the mean, and keeps missing cells", {
  spike <- matrix(0, nrow = 21, ncol = 21)
  spike[11, 11] <- 100
  smooth <- smooth_matrix(spike, sigma = 2)

  expect_lt(max(smooth), 100)
  expect_gt(smooth[11, 13], 0)
  expect_equal(sum(smooth), 100, tolerance = 0.01)
  expect_equal(smooth_matrix(spike, sigma = 0), spike)

  holed <- matrix(10, nrow = 9, ncol = 9)
  holed[5, 5] <- NA
  smooth <- smooth_matrix(holed, sigma = 1)
  expect_true(is.na(smooth[5, 5]))
  expect_equal(smooth[5, 4], 10)
})
