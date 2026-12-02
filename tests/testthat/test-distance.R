test_that("distance_field() matches a brute-force calculation", {
  mask <- matrix(FALSE, nrow = 7, ncol = 9)
  mask[2, 3] <- TRUE
  mask[6, 8] <- TRUE

  inside <- which(mask, arr.ind = TRUE)
  expected <- outer(
    seq_len(nrow(mask)),
    seq_len(ncol(mask)),
    Vectorize(\(row, col) {
      min(sqrt((inside[, "row"] - row)^2 + (inside[, "col"] - col)^2))
    })
  )

  expect_equal(distance_field(mask), expected)
})

test_that("distance_field() handles empty and full masks", {
  empty <- matrix(FALSE, nrow = 3, ncol = 4)
  full <- matrix(TRUE, nrow = 3, ncol = 4)

  expect_equal(distance_field(empty), matrix(Inf, nrow = 3, ncol = 4))
  expect_equal(distance_field(full), matrix(0, nrow = 3, ncol = 4))
})

test_that("distance_field() rejects masks that are not logical matrices", {
  expect_snapshot(error = TRUE, {
    distance_field(1:4)
    distance_field(matrix(c(TRUE, NA), nrow = 1))
  })
})
