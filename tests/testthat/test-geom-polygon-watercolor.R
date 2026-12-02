triangles <- function() {
  data.frame(
    x = c(0, 4, 2, 2, 6, 4),
    y = c(0, 0, 3, 1, 1, 4),
    shape = rep(c("a", "b"), each = 3)
  )
}

test_that("geom_polygon_watercolor() paints one unit per group", {
  p <- ggplot2::ggplot(triangles(), ggplot2::aes(x, y, group = shape)) +
    geom_polygon_watercolor(seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomPolygonWatercolor")
  expect_s3_class(grob, "paint_grob")
  expect_length(grob$geometry, 2)
  expect_equal(grob$settings$seed, 1)
})

test_that("geom_polygon_watercolor() passes fills and settings to the grob", {
  p <- ggplot2::ggplot(triangles(), ggplot2::aes(x, y, fill = shape)) +
    geom_polygon_watercolor(blend = "multiply", wobble = 0, alpha = 0.3) +
    ggplot2::scale_fill_manual(values = c(a = "#B9794F", b = "#4E9DB5"))
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_equal(grob$fill, c("#B9794F", "#4E9DB5"))
  expect_equal(grob$alpha, c(0.3, 0.3))
  expect_equal(grob$settings$blend, "multiply")
  expect_equal(grob$settings$wobble, 0)
})

test_that("geom_polygon_watercolor() skips groups that are not polygons", {
  line <- data.frame(x = c(0, 1), y = c(0, 1))
  p <- ggplot2::ggplot(line, ggplot2::aes(x, y)) +
    geom_polygon_watercolor(seed = 1)

  expect_s3_class(ggplot2::layer_grob(p)[[1]], "zeroGrob")
})

test_that("geom_polygon_watercolor() renders to a device", {
  p <- ggplot2::ggplot(triangles(), ggplot2::aes(x, y, fill = shape)) +
    geom_polygon_watercolor(blend = "multiply", dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_polygon_watercolor() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_polygon_watercolor(by = "group")
    geom_polygon_watercolor(blend = "screen")
    geom_polygon_watercolor(wobble = -1)
  })
})
