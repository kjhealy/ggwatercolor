test_that("ribbon_vertices() traces the top and then the bottom", {
  ribbon <- data.frame(
    x = c(2, 1, 3),
    ymin = c(0, 0, 0),
    ymax = c(5, 4, 6),
    group = 1,
    fill = "red",
    alpha = 0.5
  )

  vertices <- ribbon_vertices(ribbon)

  expect_equal(vertices$x, c(1, 2, 3, 3, 2, 1))
  expect_equal(vertices$y, c(4, 5, 6, 0, 0, 0))
  expect_equal(unique(vertices$fill), "red")
})

test_that("ribbon_vertices() handles groups, missing values and flipping", {
  ribbons <- data.frame(
    x = c(1, 2, 3, 1, 2),
    ymin = c(0, 0, NA, 1, 1),
    ymax = c(2, 3, 4, 5, 6),
    group = c(1, 1, 1, 2, 2),
    fill = c("red", "red", "red", "blue", "blue"),
    alpha = 0.5
  )

  vertices <- ribbon_vertices(ribbons)
  expect_equal(as.vector(table(vertices$group)), c(4, 4))

  flipped <- data.frame(
    y = c(1, 2),
    xmin = c(0, 0),
    xmax = c(3, 4),
    group = 1,
    fill = "red",
    alpha = 0.5
  )
  vertices <- ribbon_vertices(flipped, flipped_aes = TRUE)
  expect_equal(vertices$y, c(1, 2, 2, 1))
  expect_equal(vertices$x, c(3, 4, 0, 0))
})

test_that("ribbon_vertices() returns no rows for empty data", {
  empty <- data.frame(
    x = numeric(),
    ymin = numeric(),
    ymax = numeric(),
    group = integer(),
    fill = character(),
    alpha = numeric()
  )

  expect_equal(nrow(ribbon_vertices(empty)), 0)
})

test_that("geom_area_watercolor() paints one unit per group", {
  series <- data.frame(
    x = rep(1:5, 2),
    y = c(1, 3, 2, 4, 3, 2, 2, 3, 1, 2),
    kind = rep(c("a", "b"), each = 5)
  )
  p <- ggplot2::ggplot(series, ggplot2::aes(x, y, fill = kind)) +
    geom_area_watercolor(seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomAreaWatercolor")
  expect_s3_class(grob, "paint_grob")
  expect_length(grob$geometry, 2)
  expect_equal(max(ggplot2::layer_data(p)$ymax), 5)
})

test_that("geom_density_watercolor() computes densities without stacking", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg, fill = factor(am))) +
    geom_density_watercolor(blend = "multiply", adjust = 2, seed = 1)
  layer <- p$layers[[1]]
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(layer$stat, "StatDensity")
  expect_s3_class(layer$position, "PositionIdentity")
  expect_equal(layer$stat_params$adjust, 2)
  expect_length(grob$geometry, 2)
  expect_equal(grob$settings$blend, "multiply")
})

test_that("geom_density_watercolor() works along the y axis", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(y = mpg)) +
    geom_density_watercolor(seed = 1)

  expect_length(ggplot2::layer_grob(p)[[1]]$geometry, 1)
})

test_that("area and density geoms render to a device", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg, fill = factor(am))) +
    geom_density_watercolor(blend = "multiply", dpi = 72, seed = 1) +
    theme_paper()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("area and density geoms validate their arguments", {
  expect_snapshot(error = TRUE, {
    geom_area_watercolor(blend = "screen")
    geom_density_watercolor(grain_size = 0)
  })
})
