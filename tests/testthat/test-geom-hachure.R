small_cone <- function() {
  grid <- terra::rast(
    nrows = 40,
    ncols = 40,
    xmin = 0,
    xmax = 2e4,
    ymin = 0,
    ymax = 2e4,
    crs = "EPSG:32604"
  )
  xy <- terra::xyFromCell(grid, seq_len(terra::ncell(grid)))
  distance <- sqrt((xy[, 1] - 1e4)^2 + (xy[, 2] - 1e4)^2)
  terra::values(grid) <- pmax(3000 - distance * 0.3, 0)
  grid
}

test_that("geom_hachure() adds a hachure layer that covers the raster", {
  p <- ggplot2::ggplot() + geom_hachure(small_cone(), seed = 1)
  grob <- ggplot2::layer_grob(p)[[1]]

  expect_s3_class(p$layers[[1]]$geom, "GeomHachure")
  expect_s3_class(p$coordinates, "CoordSf")
  expect_s3_class(grob, "hachure_grob")
  expect_lte(min(grob$x_range), 0)
  expect_gte(max(grob$x_range), 2e4)
  expect_equal(grob$settings$seed, 1)
  expect_null(grob$settings$elevation)
})

test_that("geom_hachure() renders to a device", {
  p <- ggplot2::ggplot() +
    geom_hachure(small_cone(), separation = 1, monochrome = TRUE, seed = 1) +
    theme_paper_void()
  file <- withr::local_tempfile(fileext = ".png")

  ggplot2::ggsave(file, p, width = 3, height = 3, dpi = 72)

  expect_gt(file.size(file), 0)
})

test_that("geom_hachure() fixes a seed and sorts the line widths", {
  layer <- geom_hachure(small_cone(), linewidth = c(0.8, 0.2))[[1]]
  relief <- layer$geom_params$relief

  expect_true(rlang::is_integerish(relief$seed, n = 1))
  expect_equal(relief$linewidth, c(0.2, 0.8))
})

test_that("geom_hachure() has no light by default and passes one on", {
  plain <- geom_hachure(small_cone())[[1]]$geom_params$relief
  lit <- geom_hachure(small_cone(), light = 315, light_strength = 0.4)[[1]]
  lit <- lit$geom_params$relief

  expect_null(plain$light)
  expect_equal(lit$light, 315)
  expect_equal(lit$light_strength, 0.4)
})

test_that("geom_hachure() passes the exaggeration to the grob", {
  relief <- function(...) {
    geom_hachure(small_cone(), ...)[[1]]$geom_params$relief
  }

  expect_equal(relief()$exaggeration, 1)
  expect_equal(relief(exaggeration = 8)$exaggeration, 8)
  expect_equal(relief(exaggeration = "auto")$exaggeration, "auto")
})

test_that("geom_hachure() passes a mask to the grob", {
  east <- sf::st_sfc(
    sf::st_polygon(list(rbind(
      c(1e4, 0),
      c(2e4, 0),
      c(2e4, 2e4),
      c(1e4, 2e4),
      c(1e4, 0)
    ))),
    crs = 32604
  )
  p <- ggplot2::ggplot() + geom_hachure(small_cone(), mask = east, seed = 1)

  grob <- ggplot2::layer_grob(p)[[1]]
  limits <- sf::st_bbox(grob$mask)

  expect_null(grob$settings$mask)
  expect_true(is.na(sf::st_crs(grob$mask)))
  expect_equal(limits[["xmin"]], 0.5, tolerance = 0.05)
  expect_gt(limits[["xmax"]], 0.9)
})

test_that("geom_hachure() passes a clip to the grob", {
  east <- sf::st_sfc(
    sf::st_polygon(list(rbind(
      c(1e4, 0),
      c(2e4, 0),
      c(2e4, 2e4),
      c(1e4, 2e4),
      c(1e4, 0)
    ))),
    crs = 32604
  )
  p <- ggplot2::ggplot() + geom_hachure(small_cone(), clip = east, seed = 1)

  grob <- ggplot2::layer_grob(p)[[1]]
  limits <- sf::st_bbox(grob$clip)

  expect_null(grob$settings$clip)
  expect_null(grob$mask)
  expect_equal(limits[["xmin"]], 0.5, tolerance = 0.05)
  expect_gt(limits[["xmax"]], 0.9)
})

test_that("geom_hachure() validates its arguments", {
  no_crs <- small_cone()
  terra::crs(no_crs) <- ""

  expect_snapshot(error = TRUE, {
    geom_hachure(matrix(1:4, nrow = 2))
    geom_hachure(no_crs)
    geom_hachure(small_cone(), colour = c("red", "blue"))
    geom_hachure(small_cone(), linewidth = 1)
    geom_hachure(small_cone(), separation = 0)
    geom_hachure(small_cone(), monochrome = "yes")
    geom_hachure(small_cone(), light = "north")
    geom_hachure(small_cone(), mask = "land")
    geom_hachure(small_cone(), clip = "land")
    geom_hachure(small_cone(), exaggeration = "lots")
    geom_hachure(small_cone(), exaggeration = 0)
    geom_hachure(small_cone(), light = 315, light_strength = 2)
  })
})

test_that("hawaii_elevation() reads the example raster", {
  elevation <- hawaii_elevation()

  expect_s4_class(elevation, "SpatRaster")
  expect_equal(names(elevation), "elevation")
  expect_equal(sf::st_crs(terra::crs(elevation))$epsg, 4326)
  expect_gte(terra::global(elevation, "min", na.rm = TRUE)[[1]], 0)
  expect_gt(terra::global(elevation, "max", na.rm = TRUE)[[1]], 4000)
})
