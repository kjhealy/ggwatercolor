series <- function() {
  data.frame(
    x = c(3, 1, 2, 3, 1, 2),
    y = c(3, 1, 2, 1, 3, 2),
    kind = rep(c("a", "b"), each = 3)
  )
}

test_that("geom_line_watercolor() paints one stroke per group, in x order", {
  p <- ggplot2::ggplot(series(), ggplot2::aes(x, y, colour = kind)) +
    geom_line_watercolor(seed = 1) +
    ggplot2::scale_colour_manual(values = c("#B9794F", "#4E9DB5"))
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomLineWatercolor")
  expect_s3_class(grob, "brush_grob")
  expect_length(grob$paths, 2)
  expect_equal(grob$colour, c("#B9794F", "#4E9DB5"))
  expect_equal(grob$width, c(1.2, 1.2))
  expect_false(is.unsorted(grob$paths[[1]][, 1]))
  expect_false(is.unsorted(grob$paths[[2]][, 1]))
})

test_that("geom_path_watercolor() keeps the order of the data", {
  p <- ggplot2::ggplot(series()[1:3, ], ggplot2::aes(x, y)) +
    geom_path_watercolor(seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomPathWatercolor")
  expect_true(is.unsorted(grob$paths[[1]][, 1]))
})

test_that("geom_line_watercolor() follows the orientation", {
  p <- ggplot2::ggplot(series()[1:3, ], ggplot2::aes(x, y)) +
    geom_line_watercolor(orientation = "y", seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_false(is.unsorted(grob$paths[[1]][, 2]))
})

test_that("line geoms pass settings and aesthetics to the grob", {
  p <- ggplot2::ggplot(series(), ggplot2::aes(x, y, group = kind)) +
    geom_line_watercolor(
      linewidth = 2,
      alpha = 0.5,
      pigment_variation = 0.4,
      dry_brush = 0.6,
      monochrome = TRUE,
      seed = 3
    )
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_equal(grob$width, c(2, 2))
  expect_equal(grob$alpha, c(0.5, 0.5))
  expect_equal(grob$settings$pigment_variation, 0.4)
  expect_equal(grob$settings$dry_brush, 0.6)
  expect_true(grob$settings$monochrome)
  expect_equal(grob$settings$seed, 3)
})

test_that("line geoms draw nothing for single points", {
  p <- ggplot2::ggplot(series()[1, ], ggplot2::aes(x, y)) +
    geom_line_watercolor(seed = 1)

  expect_s3_class(ggplot2::layer_grob(p)[[1]], "zeroGrob")
})

test_that("line geoms render to a device with a legend", {
  p <- ggplot2::ggplot(series(), ggplot2::aes(x, y, colour = kind)) +
    geom_line_watercolor(dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("the line key is a short brush stroke", {
  key <- draw_key_line_watercolor(
    data.frame(colour = "#B9794F", alpha = 0.6, linewidth = 2),
    params = list(brush = brush_settings(taper = 4, seed = 1)),
    size = 5
  )

  expect_s3_class(key, "brush_grob")
  expect_equal(key$colour, "#B9794F")
  expect_equal(key$width, 2)
  expect_equal(key$settings$taper, 1)
})

test_that("line geoms validate their arguments", {
  expect_snapshot(error = TRUE, {
    geom_line_watercolor(width_variation = -1)
    geom_path_watercolor(pigment_variation = 3)
  })
})
