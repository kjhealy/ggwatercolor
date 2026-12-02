test_that("point_radius() matches the size of ggplot2 points", {
  # A point of size 1 has a diameter of three quarters of 1 mm of font size.
  expect_equal(point_radius(1), 0.375, tolerance = 0.01)
  expect_equal(point_radius(c(2, 4)), c(0.75, 1.5), tolerance = 0.01)
})

test_that("geom_point_watercolor() paints one disc per point", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    geom_point_watercolor(seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomPointWatercolor")
  expect_s3_class(grob, "paint_grob")
  expect_null(grob$geometry)
  expect_equal(grob$page_shapes$kind, "discs")
  expect_length(grob$page_shapes$x, nrow(mtcars))
  expect_equal(unique(grob$page_shapes$radius), point_radius(3.5))
})

test_that("geom_point_watercolor() maps colour, alpha and size", {
  p <- ggplot2::ggplot(
    mtcars,
    ggplot2::aes(wt, mpg, colour = factor(am), size = cyl)
  ) +
    geom_point_watercolor(alpha = 0.3, blend = "multiply", seed = 1) +
    ggplot2::scale_colour_manual(values = c("#B9794F", "#4E9DB5"))
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_setequal(grob$fill, c("#B9794F", "#4E9DB5"))
  expect_equal(unique(grob$alpha), 0.3)
  expect_gt(length(unique(grob$page_shapes$radius)), 1)
  expect_equal(grob$settings$blend, "multiply")
})

test_that("geom_point_watercolor() uses point-scale paint by default", {
  paint <- geom_point_watercolor()$geom_params$paint

  expect_equal(paint$wobble, 0.15)
  expect_equal(paint$pooling_size, 3)
  expect_equal(geom_point_watercolor(wobble = 0)$geom_params$paint$wobble, 0)
})

test_that("geom_point_watercolor() drops missing points", {
  some_missing <- data.frame(x = c(1, 2, NA), y = c(1, NA, 3))
  p <- ggplot2::ggplot(some_missing, ggplot2::aes(x, y)) +
    geom_point_watercolor(na.rm = TRUE, seed = 1)

  expect_length(ggplot2::layer_grob(p)[[1]]$page_shapes$x, 1)
})

test_that("geom_point_watercolor() renders to a device with a legend", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(am))) +
    geom_point_watercolor(blend = "multiply", dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("the point key is a painted disc", {
  key <- draw_key_point_watercolor(
    data.frame(colour = "#4E9DB5", alpha = 0.4, size = 4),
    params = list(),
    size = 5
  )

  expect_s3_class(key, "paint_grob")
  expect_equal(key$fill, "#4E9DB5")
  expect_equal(key$page_shapes$radius, point_radius(4))
})

test_that("geom_point_watercolor() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_point_watercolor(by = "point")
    geom_point_watercolor(rim = -1)
  })
})
