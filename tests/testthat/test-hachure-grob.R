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

test_that("a lit hachure grob draws heavier lines away from the light", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(60, "mm")
  ))
  lit_grob <- function(...) {
    hachure_grob(
      terra::wrap(cone_raster()),
      crs = sf::st_crs(32604),
      x_range = c(0, 4e4),
      y_range = c(0, 4e4),
      settings = hachure_settings(...)
    )
  }

  plain <- grid::makeContent(lit_grob())$children[[1]]
  lit <- grid::makeContent(lit_grob(light = 315, light_strength = 0.6))
  strokes <- lit$children[[1]]
  run_x <- as.numeric(strokes$x1) - as.numeric(strokes$x0)
  run_y <- as.numeric(strokes$y1) - as.numeric(strokes$y0)
  south_east <- run_x > 0 & run_y < 0
  north_west <- run_x < 0 & run_y > 0

  # The light changes the weight of the lines and not their positions.
  expect_equal(strokes$x0, plain$x0)
  expect_gt(mean(strokes$gp$lwd[south_east]), mean(plain$gp$lwd[south_east]))
  expect_lt(mean(strokes$gp$lwd[north_west]), mean(plain$gp$lwd[north_west]))
  expect_gte(min(strokes$gp$lwd), 0.06 * ggplot2::.pt)
})

test_that("a hachure grob draws more lines with more exaggeration", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(60, "mm")
  ))
  # A low cone: 400 m high and 40 km across, a slope of about 1 degree.
  low_cone <- cone_raster() / 10
  segments <- function(exaggeration) {
    grob <- hachure_grob(
      terra::wrap(low_cone),
      crs = sf::st_crs(32604),
      x_range = c(0, 4e4),
      y_range = c(0, 4e4),
      settings = hachure_settings(exaggeration = exaggeration)
    )
    content <- grid::makeContent(grob)
    if (length(content$children) == 0) {
      return(0)
    }
    length(content$children[[1]]$x0)
  }

  expect_equal(segments(1), 0)
  expect_gt(segments(10), 100)
  expect_gt(segments("auto"), 100)
})

test_that("mask_heights() removes the heights under a mask", {
  heights <- matrix(1, nrow = 4, ncol = 6)
  right_half <- sf::st_sfc(sf::st_polygon(list(rbind(
    c(0.5, 0),
    c(1, 0),
    c(1, 1),
    c(0.5, 1),
    c(0.5, 0)
  ))))

  masked <- mask_heights(heights, right_half)

  expect_identical(mask_heights(heights, NULL), heights)
  expect_true(all(is.na(masked[, 4:6])))
  expect_true(all(masked[, 1:3] == 1))
})

test_that("a hachure grob draws no lines under its mask", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(60, "mm")
  ))
  right_half <- sf::st_sfc(sf::st_polygon(list(rbind(
    c(0.5, 0),
    c(1, 0),
    c(1, 1),
    c(0.5, 1),
    c(0.5, 0)
  ))))
  grob <- hachure_grob(
    terra::wrap(cone_raster()),
    crs = sf::st_crs(32604),
    x_range = c(0, 4e4),
    y_range = c(0, 4e4),
    settings = hachure_settings(),
    mask = right_half
  )

  strokes <- grid::makeContent(grob)$children[[1]]

  expect_gt(length(strokes$x0), 50)
  expect_lte(max(as.numeric(strokes$x1)), 0.52)
})

test_that("clip_heights() removes the heights outside the clip", {
  heights <- matrix(1, nrow = 4, ncol = 6)
  right_half <- sf::st_sfc(sf::st_polygon(list(rbind(
    c(0.5, 0),
    c(1, 0),
    c(1, 1),
    c(0.5, 1),
    c(0.5, 0)
  ))))

  clipped <- clip_heights(heights, right_half)

  expect_identical(clip_heights(heights, NULL), heights)
  expect_true(all(is.na(clip_heights(heights, sf::st_sfc()))))
  expect_true(all(is.na(clipped[, 1:3])))
  expect_true(all(clipped[, 4:6] == 1))
})

test_that("a hachure grob keeps smoothed lines inside its clip", {
  withr::local_pdf(NULL)
  grid::pushViewport(grid::viewport(
    width = grid::unit(60, "mm"),
    height = grid::unit(60, "mm")
  ))
  # Land that slopes down to the east, with a level sea of 0 beyond it.
  shore <- cone_raster()
  xy <- terra::xyFromCell(shore, seq_len(terra::ncell(shore)))
  on_land <- xy[, 1] < 2e4
  terra::values(shore) <- ifelse(on_land, 5000 - xy[, 1] * 0.2, 0)
  left_half <- sf::st_sfc(sf::st_polygon(list(rbind(
    c(0, 0),
    c(0.5, 0),
    c(0.5, 1),
    c(0, 1),
    c(0, 0)
  ))))
  reach <- function(clip) {
    grob <- hachure_grob(
      terra::wrap(shore),
      crs = sf::st_crs(32604),
      x_range = c(0, 4e4),
      y_range = c(0, 4e4),
      settings = hachure_settings(smoothing = 2),
      clip = clip
    )
    max(as.numeric(grid::makeContent(grob)$children[[1]]$x1))
  }

  expect_gt(reach(NULL), 0.55)
  expect_lte(reach(left_half), 0.52)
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
