straight <- function(length = 60) {
  cbind(c(0, length), c(10, 10))
}

# The number of cells in each column that are at least half painted, for a
# stroke with the default opacity of 0.7.
painted_widths <- function(stroke) {
  colSums(stroke$alpha >= 0.35)
}

test_that("densify_path() spaces points evenly and finds the tangent", {
  line <- densify_path(rbind(c(0, 0), c(3, 0), c(3, 4)), spacing = 0.5)

  expect_equal(line$s, seq(0, 7, by = 0.5))
  expect_equal(line$x[1:7], seq(0, 3, by = 0.5))
  expect_equal(c(line$tx[[1]], line$ty[[1]]), c(1, 0))
  expect_equal(c(line$tx[[15]], line$ty[[15]]), c(0, 1))
})

test_that("densify_path() drops repeated and missing points", {
  repeated <- rbind(c(0, 0), c(0, 0), c(2, 0), c(NA, 1), c(4, 0))
  line <- densify_path(repeated, spacing = 1)

  expect_equal(line$s, 0:4)
  expect_null(densify_path(rbind(c(1, 1), c(1, 1)), spacing = 1))
  expect_null(densify_path(matrix(c(1, 1), nrow = 1), spacing = 1))
})

test_that("end_taper() narrows only the ends", {
  s <- seq(0, 100, by = 10)

  expect_equal(end_taper(s, taper = 0), rep(1, 11))
  taper <- end_taper(s, taper = 20)
  expect_equal(taper[c(1, 11)], c(0.35, 0.35))
  expect_equal(taper[4:8], rep(1, 5))
  expect_lt(taper[[2]], 1)
})

test_that("wander() gives smooth values between -1 and 1", {
  values <- withr::with_seed(1, wander(seq(0, 500), size = 50))

  expect_length(values, 501)
  expect_gte(min(values), -1)
  expect_lte(max(values), 1)
  expect_lt(max(abs(diff(values))), 0.2)
})

test_that("stroke_field() measures distance to, along and across a line", {
  line <- densify_path(straight(20), spacing = 0.5)
  field <- stroke_field(line, reach = 4)

  # The cell centre 2.5 above the line and 5.5 along it.
  row <- nrow(field$d) - (12 - field$ymin)
  col <- 5 - field$xmin + 1
  expect_equal(field$d[row, col], 2.5)
  expect_equal(field$s[row, col], 5.5)
  expect_equal(field$u[row, col], 2.5)

  # Below the line the offset is negative, and far cells are missing.
  expect_equal(field$u[row + 5, col], -2.5)
  expect_true(is.na(field$d[1, 1]))
})

test_that("brush_alpha() paints a stroke of about the requested width", {
  stroke <- brush_alpha(
    straight(),
    width = 8,
    width_variation = 0,
    taper = 0,
    rim = 0,
    wobble = 0,
    granulation = 0,
    seed = 1
  )
  widths <- painted_widths(stroke)
  middle <- widths[widths > 0][10:50]

  expect_equal(unique(middle), 8, tolerance = 0.15)
  expect_gte(min(stroke$alpha), 0)
  expect_lte(max(stroke$alpha), 1)
})

test_that("brush_alpha() varies the width and tapers the ends", {
  even <- brush_alpha(
    straight(400),
    width = 8,
    width_variation = 0,
    taper = 0,
    wobble = 0,
    seed = 1
  )
  varied <- brush_alpha(
    straight(400),
    width = 8,
    width_variation = 0.35,
    variation_size = 60,
    taper = 40,
    wobble = 0,
    seed = 1
  )
  even_widths <- painted_widths(even)
  varied_widths <- painted_widths(varied)

  expect_gt(stats::sd(varied_widths[100:300]), stats::sd(even_widths[100:300]))
  expect_lt(mean(varied_widths[12:20]), mean(even_widths[12:20]))
})

test_that("brush_alpha() thins the pigment and adds streaks on request", {
  settings <- list(path = straight(400), width = 10, wobble = 0, seed = 2)
  plain <- rlang::inject(brush_alpha(!!!settings))
  thinned <- rlang::inject(brush_alpha(!!!settings, pigment_variation = 0.45))
  streaked <- rlang::inject(
    brush_alpha(!!!settings, pigment_variation = 0.45, dry_brush = 0.8)
  )
  centre <- function(stroke) stroke$alpha[nrow(stroke$alpha) %/% 2, 50:350]

  expect_gt(stats::sd(centre(thinned)), stats::sd(centre(plain)))
  expect_lt(sum(streaked$alpha), sum(thinned$alpha))
  expect_equal(
    rlang::inject(brush_alpha(!!!settings, dry_brush = 0.8)),
    plain
  )
})

test_that("brush_alpha() is reproducible and handles empty paths", {
  expect_equal(
    brush_alpha(straight(), width = 6, seed = 5),
    brush_alpha(straight(), width = 6, seed = 5)
  )
  expect_null(brush_alpha(rbind(c(1, 1), c(1, 1)), width = 6))
})
