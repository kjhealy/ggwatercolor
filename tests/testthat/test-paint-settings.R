test_that("paint_settings() returns every setting with a seed", {
  settings <- paint_settings()

  expect_named(
    settings,
    c(
      "by",
      "blend",
      "monochrome",
      "pooling",
      "pooling_size",
      "rim",
      "rim_width",
      "wobble",
      "wobble_size",
      "granulation",
      "grain_size",
      "dpi",
      "seed"
    )
  )
  expect_equal(settings$by, "feature")
  expect_equal(settings$blend, "over")
  expect_true(rlang::is_integerish(settings$seed, n = 1))
  expect_equal(paint_settings(seed = 12)$seed, 12)
})

test_that("paint_settings() reports errors from the calling function", {
  painter <- function(...) paint_settings(...)

  expect_snapshot(error = TRUE, {
    painter(by = "group")
    painter(blend = "screen")
    painter(monochrome = "yes")
    painter(pooling = -1)
    painter(dpi = 0)
  })
})
