# A cone of land 40 km across in a metric CRS, 4000 m high.
cone_raster <- function() {
  grid <- terra::rast(
    nrows = 80,
    ncols = 80,
    xmin = 0,
    xmax = 4e4,
    ymin = 0,
    ymax = 4e4,
    crs = "EPSG:32604"
  )
  centre <- 2e4
  xy <- terra::xyFromCell(grid, seq_len(terra::ncell(grid)))
  distance <- sqrt((xy[, 1] - centre)^2 + (xy[, 2] - centre)^2)
  terra::values(grid) <- pmax(4000 - distance * 0.2, 0)
  grid
}

hachure_settings <- function(...) {
  utils::modifyList(
    list(
      colour = "#7A4A2A",
      alpha = 0.85,
      linewidth = c(0.12, 0.6),
      separation = 1,
      min_slope = 3,
      steep_slope = 35,
      smoothing = 0,
      min_length = 1,
      monochrome = FALSE,
      seed = 1
    ),
    list(...)
  )
}

test_that("map_scale() measures the ground covered by the panel", {
  metric <- map_scale("EPSG:32604", c(0, 1e5), c(2e6, 2.1e6), width_mm = 100)
  expect_equal(metric, 1000, tolerance = 0.01)

  degrees <- map_scale("EPSG:4326", c(-158, -157), c(21, 22), width_mm = 100)
  expect_equal(degrees, 111320 * cos(21.5 * pi / 180) / 100, tolerance = 0.01)

  expect_equal(map_scale(NA, c(0, 500), c(0, 500), width_mm = 100), 5)
})

test_that("panel_heights() resamples the raster onto the panel grid", {
  heights <- panel_heights(
    cone_raster(),
    crs = "EPSG:32604",
    x_range = c(0, 4e4),
    y_range = c(0, 4e4),
    dims = c(40, 40)
  )

  expect_equal(dim(heights), c(40, 40))
  expect_gt(heights[20, 20], heights[5, 20])
  expect_gt(heights[20, 20], 3000)
})

test_that("a hachure grob draws line segments inside the panel", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(60, "mm")
  ))
  grob <- hachure_grob(
    terra::wrap(cone_raster()),
    crs = sf::st_crs(32604),
    x_range = c(0, 4e4),
    y_range = c(0, 4e4),
    settings = hachure_settings()
  )

  content <- grid::makeContent(grob)
  strokes <- content$children[[1]]

  expect_s3_class(strokes, "segments")
  expect_gt(length(strokes$x0), 100)
  expect_true(all(as.numeric(strokes$x0) >= 0 & as.numeric(strokes$x0) <= 1))
  expect_true(all(as.numeric(strokes$y1) >= 0 & as.numeric(strokes$y1) <= 1))
  expect_equal(strokes$gp$col, ggplot2::alpha("#7A4A2A", 0.85))
})

test_that("a monochrome hachure grob draws in grey", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(40, "mm"),
    height = grid::unit(40, "mm")
  ))
  grob <- hachure_grob(
    terra::wrap(cone_raster()),
    crs = sf::st_crs(32604),
    x_range = c(0, 4e4),
    y_range = c(0, 4e4),
    settings = hachure_settings(monochrome = TRUE)
  )

  strokes <- grid::makeContent(grob)$children[[1]]

  expect_equal(strokes$gp$col, ggplot2::alpha(to_grey("#7A4A2A"), 0.85))
})

test_that("a hachure grob over level ground draws nothing", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(40, "mm"),
    height = grid::unit(40, "mm")
  ))
  level <- cone_raster()
  terra::values(level) <- 10
  grob <- hachure_grob(
    terra::wrap(level),
    crs = sf::st_crs(32604),
    x_range = c(0, 4e4),
    y_range = c(0, 4e4),
    settings = hachure_settings()
  )

  expect_length(grid::makeContent(grob)$children, 0)
})
