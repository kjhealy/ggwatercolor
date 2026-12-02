test_that("draw_key_watercolor() paints a swatch with the layer's settings", {
  paint <- paint_settings(wobble = 0.2, blend = "multiply", seed = 3)
  key <- draw_key_watercolor(
    data.frame(fill = "#4E9DB5", alpha = 0.4),
    params = list(paint = paint),
    size = 5
  )

  expect_s3_class(key, "paint_grob")
  expect_equal(key$fill, "#4E9DB5")
  expect_equal(key$alpha, 0.4)
  expect_equal(key$settings$wobble, 0.2)
  expect_equal(key$settings$blend, "over")
})

test_that("draw_key_watercolor() has defaults for missing values", {
  key <- draw_key_watercolor(data.frame(x = 1), params = list(), size = 5)

  expect_s3_class(key, "paint_grob")
  expect_equal(key$fill, "#B9794F")
  expect_equal(key$alpha, 0.5)
})

test_that("watercolor geoms use painted keys in a rendered legend", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), fill = factor(am))) +
    geom_col_watercolor(stat = "count", dpi = 72, seed = 1)
  file <- withr::local_tempfile(fileext = ".png")

  key <- p$layers[[1]]$geom$draw_key(
    data.frame(fill = "#4E9DB5", alpha = 0.5),
    params = list(),
    size = 5
  )
  expect_s3_class(key, "paint_grob")
  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)
  expect_gt(file.size(file), 0)
})
