coast_distance <- function() {
  mask <- matrix(FALSE, nrow = 40, ncol = 60)
  mask[18:22, 25:35] <- TRUE
  distance_field(mask)
}

test_that("wash_alpha() without noise is a pure fade", {
  distance <- coast_distance()
  alpha <- wash_alpha(
    distance,
    width = 10,
    alpha = 0.8,
    fade = 2,
    roughness = 0,
    granulation = 0
  )

  expect_equal(alpha, 0.8 * pmax(1 - distance / 10, 0)^2)
  expect_equal(max(alpha), 0.8)
  expect_true(all(alpha[distance >= 10] == 0))
})

test_that("wash_alpha() stays between 0 and 1 with noise", {
  alpha <- wash_alpha(coast_distance(), width = 10, alpha = 1, granulation = 2)

  expect_equal(dim(alpha), c(40, 60))
  expect_gte(min(alpha), 0)
  expect_lte(max(alpha), 1)
})

test_that("wash_alpha() is reproducible with a seed", {
  distance <- coast_distance()

  expect_equal(
    wash_alpha(distance, width = 10, seed = 1929),
    wash_alpha(distance, width = 10, seed = 1929)
  )
  expect_false(isTRUE(all.equal(
    wash_alpha(distance, width = 10, seed = 1929),
    wash_alpha(distance, width = 10, seed = 1930)
  )))
})

test_that("wash_alpha() is zero everywhere for an empty shape", {
  distance <- matrix(Inf, nrow = 5, ncol = 5)

  expect_equal(wash_alpha(distance, width = 3), matrix(0, nrow = 5, ncol = 5))
})

test_that("wash_alpha() validates its arguments", {
  distance <- coast_distance()

  expect_snapshot(error = TRUE, {
    wash_alpha(1:10, width = 10)
    wash_alpha(distance, width = 0)
    wash_alpha(distance, width = 10, alpha = 1.5)
    wash_alpha(distance, width = 10, roughness = "a")
    wash_alpha(distance, width = 10, granulation = -1)
  })
})

test_that("wash_raster() applies colour and opacity", {
  alpha <- matrix(c(0, 0.5, 1, 0.25), nrow = 2)
  raster <- wash_raster(alpha, "#4E9DB5")

  expect_s3_class(raster, "raster")
  expect_equal(dim(raster), c(2, 2))
  expect_equal(
    as.matrix(raster),
    matrix(c("#4E9DB500", "#4E9DB580", "#4E9DB5FF", "#4E9DB540"), nrow = 2)
  )
})

test_that("wash_raster() validates its arguments", {
  expect_snapshot(error = TRUE, {
    wash_raster(matrix(0.5), c("red", "blue"))
    wash_raster("a", "red")
  })
})

test_that("shape_wash_alpha() paints only the requested side of the edge", {
  mask <- matrix(FALSE, nrow = 40, ncol = 60)
  mask[12:28, 20:40] <- TRUE
  settings <- list(width = 6, roughness = 0, granulation = 0)

  out <- rlang::inject(shape_wash_alpha(mask, direction = "out", !!!settings))
  inside <- rlang::inject(shape_wash_alpha(mask, direction = "in", !!!settings))
  both <- rlang::inject(shape_wash_alpha(mask, direction = "both", !!!settings))

  expect_true(all(out[mask] == 0))
  expect_gt(max(out[!mask]), 0)
  expect_true(all(inside[!mask] == 0))
  expect_gt(max(inside[mask]), 0)
  expect_equal(both, pmax(out, inside))
})

test_that("shape_wash_alpha() keeps an outward wash off blocked cells", {
  mask <- matrix(FALSE, nrow = 20, ncol = 40)
  mask[8:12, 10:19] <- TRUE
  neighbour <- matrix(FALSE, nrow = 20, ncol = 40)
  neighbour[8:12, 20:29] <- TRUE

  alpha <- shape_wash_alpha(
    mask,
    blocked = mask | neighbour,
    width = 6,
    roughness = 0,
    granulation = 0
  )

  expect_true(all(alpha[neighbour] == 0))
  expect_gt(alpha[7, 15], 0)
})

test_that("shape_wash_alpha() keeps an inward wash off edges shared with dry land", {
  mask <- matrix(FALSE, nrow = 20, ncol = 40)
  mask[6:14, 10:19] <- TRUE
  dry <- matrix(FALSE, nrow = 20, ncol = 40)
  dry[1:20, 20:40] <- TRUE

  plain <- shape_wash_alpha(
    mask,
    direction = "in",
    width = 3,
    roughness = 0,
    granulation = 0
  )
  masked <- shape_wash_alpha(
    mask,
    dry = dry,
    direction = "in",
    width = 3,
    roughness = 0,
    granulation = 0
  )

  # Column 19 is on the edge shared with the dry land. Column 10 is on the
  # open edge.
  expect_gt(plain[10, 19], 0)
  expect_equal(masked[10, 19], 0)
  expect_equal(masked[10, 10], plain[10, 10])
  expect_true(all(masked[!mask] == 0))
})
