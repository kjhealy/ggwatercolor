block_mask <- function() {
  mask <- matrix(FALSE, nrow = 40, ncol = 60)
  mask[11:30, 16:45] <- TRUE
  mask
}

test_that("paint_alpha() without noise is a flat fill with a rim", {
  mask <- block_mask()
  alpha <- paint_alpha(
    mask,
    alpha = 0.5,
    pooling = 0,
    rim = 0.2,
    rim_width = 2,
    wobble = 0,
    granulation = 0
  )

  expect_equal(dim(alpha), dim(mask))
  expect_equal(alpha[20, 30], 0.5 + 0.2 * exp(-10 / 2))
  expect_gt(alpha[11, 30], alpha[20, 30])
  expect_true(all(alpha[!mask] == 0))
})

test_that("paint_alpha() moves the edge of the paint when it wobbles", {
  mask <- block_mask()
  steady <- paint_alpha(mask, wobble = 0, granulation = 0, seed = 1)
  wobbly <- paint_alpha(mask, wobble = 4, granulation = 0, seed = 1)

  expect_false(identical(steady > 0, wobbly > 0))
  expect_gt(max(wobbly[!mask]), 0)
})

test_that("paint_alpha() stays between 0 and 1", {
  alpha <- paint_alpha(block_mask(), alpha = 1, rim = 1, granulation = 2)

  expect_gte(min(alpha), 0)
  expect_lte(max(alpha), 1)
})

test_that("paint_alpha() is reproducible with a seed", {
  mask <- block_mask()

  expect_equal(paint_alpha(mask, seed = 7), paint_alpha(mask, seed = 7))
  expect_false(isTRUE(all.equal(
    paint_alpha(mask, seed = 7),
    paint_alpha(mask, seed = 8)
  )))
})

test_that("paint_alpha() handles empty and full masks", {
  empty <- matrix(FALSE, nrow = 10, ncol = 10)
  full <- matrix(TRUE, nrow = 10, ncol = 10)

  expect_true(all(paint_alpha(empty) == 0))
  expect_equal(
    paint_alpha(full, alpha = 0.5, pooling = 0, granulation = 0),
    matrix(0.5, nrow = 10, ncol = 10)
  )
})

test_that("paint_alpha() validates its arguments", {
  expect_snapshot(error = TRUE, {
    paint_alpha(matrix(1:4, nrow = 2))
    paint_alpha(block_mask(), alpha = 2)
    paint_alpha(block_mask(), wobble = -1)
  })
})
