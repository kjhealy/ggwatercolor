test_that("noise fields have the requested dimensions and range", {
  dims <- c(20, 30)
  fields <- list(
    reach_field(dims, 15),
    grain_field(dims, 3),
    grain_field(dims, 1)
  )

  for (field in fields) {
    expect_equal(dim(field), dims)
    expect_gte(min(field), -1)
    expect_lte(max(field), 1)
  }
})

test_that("with_optional_seed() makes noise reproducible", {
  first <- with_optional_seed(42, grain_field(c(10, 10), 3))
  second <- with_optional_seed(42, grain_field(c(10, 10), 3))
  other <- with_optional_seed(43, grain_field(c(10, 10), 3))

  expect_equal(first, second)
  expect_false(isTRUE(all.equal(first, other)))
})

test_that("with_optional_seed() leaves the global RNG state alone", {
  set.seed(1)
  expected <- runif(1)

  set.seed(1)
  with_optional_seed(42, reach_field(c(10, 10), 5))

  expect_equal(runif(1), expected)
})
