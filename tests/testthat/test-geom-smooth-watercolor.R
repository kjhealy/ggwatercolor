smooth_plot <- function(...) {
  ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) +
    geom_smooth_watercolor(method = "lm", formula = y ~ x, seed = 1, ...)
}

test_that("geom_smooth_watercolor() paints a band and a stroke", {
  p <- smooth_plot()
  grob <- ggplot2::layer_grob(p)[[1]]
  band <- grob$children[[1]]
  stroke <- grob$children[[2]]

  expect_s3_class(p$layers[[1]]$geom, "GeomSmoothWatercolor")
  expect_s3_class(p$layers[[1]]$stat, "StatSmooth")
  expect_s3_class(band, "paint_grob")
  expect_length(band$geometry, 1)
  expect_equal(band$fill, "#4E9DB5")
  expect_equal(band$alpha, 0.3)
  expect_equal(stroke$page_shapes$kind, "strokes")
  expect_equal(stroke$page_shapes$width, 1.2)
  expect_equal(stroke$alpha, 0.7)
})

test_that("geom_smooth_watercolor() paints only a stroke without se", {
  grob <- ggplot2::layer_grob(smooth_plot(se = FALSE))[[1]]

  expect_length(grob$children, 1)
  expect_equal(grob$children[[1]]$page_shapes$kind, "strokes")
})

test_that("geom_smooth_watercolor() paints one stroke per group", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(am))) +
    geom_smooth_watercolor(method = "lm", formula = y ~ x, seed = 1) +
    ggplot2::scale_colour_manual(values = c("#B9794F", "#4E9DB5"))
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_length(grob$children[[1]]$geometry, 2)
  expect_equal(grob$children[[1]]$fill, c("#B9794F", "#4E9DB5"))
  expect_length(grob$children[[2]]$page_shapes$paths, 2)
  expect_equal(grob$children[[2]]$fill, c("#B9794F", "#4E9DB5"))
})

test_that("geom_smooth_watercolor() takes a separate band colour and widths", {
  grob <- ggplot2::layer_grob(
    smooth_plot(fill = "#D9B25A", linewidth = 2, stroke_alpha = 0.9)
  )[[1]]

  expect_equal(grob$children[[1]]$fill, "#D9B25A")
  expect_equal(grob$children[[2]]$fill, "#4E9DB5")
  expect_equal(grob$children[[2]]$page_shapes$width, 2)
  expect_equal(grob$children[[2]]$alpha, 0.9)
})

test_that("geom_smooth_watercolor() renders to a device with a legend", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(am))) +
    geom_smooth_watercolor(method = "lm", formula = y ~ x, dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("the smooth key shows a stroke, and a band if there is one", {
  data <- data.frame(
    colour = "#4E9DB5",
    fill = NA,
    alpha = 0.3,
    linewidth = 1.2
  )

  with_band <- draw_key_smooth_watercolor(data, list(se = TRUE), 5)
  without_band <- draw_key_smooth_watercolor(data, list(se = FALSE), 5)

  expect_length(with_band$children, 2)
  expect_s3_class(without_band, "paint_grob")
  expect_equal(without_band$page_shapes$kind, "strokes")
})

test_that("geom_smooth_watercolor() validates its arguments", {
  expect_snapshot(error = TRUE, {
    geom_smooth_watercolor(stroke_alpha = 2)
    geom_smooth_watercolor(blend = "screen")
  })
})
